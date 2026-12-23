// 赤字の傭兵団：ランキングと団の共有の API（Cloudflare Workers + D1）
//
// POST   /v1/players                 匿名の番号と鍵をもらう            → { id, token }
// POST   /v1/teams          (鍵)     団の写しのコードを上げる          { code } → { id }
// GET    /v1/teams/mine     (鍵)     自分が上げた団                    → { teams }
// DELETE /v1/teams/:id      (鍵)     自分の団を下げる
// POST   /v1/teams/:id/report (鍵)   団を通報する（3人で見えなくなる）
// GET    /v1/opponents      (鍵)     賭け試合の相手の候補              ?power=&n=&game= → { teams: [{ id, code, ... }] }
// POST   /v1/bet/start      (鍵)     賭け試合の挑戦を始める（種をもらう） { team_id?, team_name, owner, origin, hitokoto, game } → { run_id, seed }
// POST   /v1/bet/finish     (鍵)     挑戦の結果                        { run_id, wins, losses, gold, moves? } → { ok, rank? }
// GET    /v1/ranking                 週ごとのランキング                ?week=this|last&game= → { week, rows }
//
// 不正防止は「そこそこ」：ありえない値・ID をはじく、送る回数の制限、種はサーバーが決める、
// 早すぎる挑戦は印を付けてランキングに出さない。手の記録は保存だけ（あとで打ち直しに使える）。

import { decodeTeamCode } from "./godot.js";
import { validateTeam, maxRunGold, LIMITS, hasNgWord } from "./validate.js";

const RATE = {
  players: [20, 3600], // 1時間に20人まで（同じ接続先から。番号がないので "ip:" で数える）
  teams: [10, 3600],
  report: [20, 3600],
  bet_start: [30, 3600],
  bet_finish: [30, 3600],
  read: [600, 3600],
};
const REPORTS_TO_HIDE = 3;
const TEAMS_PER_PLAYER = 30;
const RANK_ROWS = 300;
// 1試合にかかる時間の下限（秒）。これより早く終わった挑戦は、ランキングに出さない
const MIN_SECONDS_PER_FIGHT = 15;

export default {
  async fetch(request, env) {
    const cors = corsHeaders(request, env);
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
    try {
      const response = await route(request, env);
      for (const [k, v] of Object.entries(cors)) response.headers.set(k, v);
      return response;
    } catch (err) {
      console.error(err);
      return json({ error: "server" }, 500, cors);
    }
  },
};

async function route(request, env) {
  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, "");
  const method = request.method;
  if (method === "POST" && path === "/v1/players") return newPlayer(request, env);
  if (method === "GET" && path === "/v1/ranking") return ranking(url, env);
  // ランキングの団の中身（団の写しのコード）。押されたときだけ取り寄せる
  const teamCode = path.match(/^\/v1\/teams\/([0-9a-f-]{36})\/code$/);
  if (method === "GET" && teamCode) return publicTeamCode(env, teamCode[1]);
  if (method === "GET" && path === "/v1/health") return json({ ok: true, game: LIMITS ? "ok" : "" });

  const player = await auth(request, env);
  if (!player) return json({ error: "auth" }, 401);
  if (player.banned) return json({ error: "banned" }, 403);

  if (method === "POST" && path === "/v1/teams") return uploadTeam(request, env, player);
  if (method === "GET" && path === "/v1/teams/mine") return myTeams(env, player);
  let m = path.match(/^\/v1\/teams\/([0-9a-f-]{36})$/);
  if (method === "DELETE" && m) return deleteTeam(env, player, m[1]);
  m = path.match(/^\/v1\/teams\/([0-9a-f-]{36})\/report$/);
  if (method === "POST" && m) return reportTeam(env, player, m[1]);
  if (method === "GET" && path === "/v1/opponents") return opponents(url, env, player);
  if (method === "POST" && path === "/v1/bet/start") return betStart(request, env, player);
  if (method === "POST" && path === "/v1/bet/finish") return betFinish(request, env, player);
  return json({ error: "not_found" }, 404);
}

// ---------------------------------------------------------------- 遊ぶ人

async function newPlayer(request, env) {
  const ip = request.headers.get("CF-Connecting-IP") || "local";
  if (!(await allow(env, "ip:" + ip, "players"))) return json({ error: "rate" }, 429);
  const id = crypto.randomUUID();
  const token = randomHex(24);
  const now = nowSec();
  await env.DB.prepare("INSERT INTO players (id, token_hash, created, last_seen) VALUES (?, ?, ?, ?)")
    .bind(id, await sha256(token), now, now).run();
  return json({ id, token });
}

async function auth(request, env) {
  const header = request.headers.get("Authorization") || "";
  const m = header.match(/^Bearer ([0-9a-f-]{36})\.([0-9a-f]{48})$/);
  if (!m) return null;
  const row = await env.DB.prepare("SELECT id, token_hash, banned FROM players WHERE id = ?").bind(m[1]).first();
  if (!row || row.token_hash !== (await sha256(m[2]))) return null;
  await env.DB.prepare("UPDATE players SET last_seen = ? WHERE id = ?").bind(nowSec(), row.id).run();
  return row;
}

// ---------------------------------------------------------------- 団

async function uploadTeam(request, env, player) {
  if (!(await allow(env, player.id, "teams"))) return json({ error: "rate" }, 429);
  const body = await readJson(request);
  const code = String(body?.code ?? "").replace(/\s+/g, "");
  const payload = await decodeTeamCode(code);
  if (!payload) return json({ error: "broken" }, 400);
  const checked = validateTeam(payload);
  if (!checked.ok) return json({ error: checked.error }, 400);
  const count = await env.DB.prepare("SELECT COUNT(*) AS n FROM teams WHERE player_id = ? AND deleted = 0").bind(player.id).first();
  if (Number(count?.n ?? 0) >= TEAMS_PER_PLAYER) return json({ error: "too_many" }, 400);
  const info = checked.info;
  const id = crypto.randomUUID();
  // ベータ版だけ：「傭兵団をサーバーに登録する」。稼いだ額を高めのランダムにして、ランキングにも1行載せる
  const listed = body?.listed === true && channel(info.game) === "beta";
  // 1つの団は一度だけ登録できる（同じ人が同じ団の写しをもう一度登録しようとしたら断る）
  if (listed) {
    const same = await env.DB.prepare("SELECT 1 AS hit FROM teams t JOIN bet_runs r ON r.team_id = t.id AND r.player_id = 'listed:' || t.id WHERE t.player_id = ? AND t.code = ? AND t.deleted = 0 LIMIT 1").bind(player.id, code).first();
    if (same) return json({ error: "already_listed" }, 409);
  }
  // 賭け試合で稼いだ額（相手として出るときの格の目安）
  const earned = listed ? listedGold() : clampInt(payload.team?.earned, 0, 100000, 0);
  await env.DB.prepare(
    "INSERT INTO teams (id, player_id, name, owner, hitokoto, game, power, members, code, created, earned) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
  ).bind(id, player.id, info.name, info.owner, info.hitokoto, info.game, info.power, info.members, code, nowSec(), earned).run();
  if (listed) {
    // ランキングは1人1行なので、登録した団ごとに別の行として載せる（player_id は団ごとの印）
    const wins = 8 + Math.floor(Math.random() * 5);
    const crest = String(body.crest ?? "").replace(/[^0-9,]/g, "").slice(0, 32);
    await env.DB.prepare(
      "INSERT INTO bet_runs (id, player_id, team_id, team_name, owner, origin, hitokoto, game, seed, started, finished, wins, losses, gold, week, crest) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
    ).bind(crypto.randomUUID(), "listed:" + id, id, info.name, info.owner, String(payload.team?.origin ?? "").slice(0, 32), info.hitokoto, info.game, 1, nowSec(), nowSec(),
      wins, wins >= LIMITS.win_cap ? Math.floor(Math.random() * LIMITS.loss_cap) : LIMITS.loss_cap, earned, weekKey(new Date()), crest).run();
  }
  return json({ id, power: info.power, earned: listed ? earned : undefined });
}

// 登録した団の稼いだ額：割と高め（4000〜12000、50 刻み）
export function listedGold() {
  return 4000 + Math.floor(Math.random() * 161) * 50;
}

async function publicTeamCode(env, id) {
  const row = await env.DB.prepare("SELECT code FROM teams WHERE id = ? AND deleted = 0 AND hidden = 0").bind(id).first();
  if (!row) return json({ error: "not_found" }, 404);
  return json({ code: row.code });
}

async function myTeams(env, player) {
  const rows = await env.DB.prepare(
    "SELECT id, name, game, power, members, created, hidden FROM teams WHERE player_id = ? AND deleted = 0 ORDER BY created DESC"
  ).bind(player.id).all();
  return json({ teams: rows.results ?? [] });
}

async function deleteTeam(env, player, id) {
  const result = await env.DB.prepare("UPDATE teams SET deleted = 1 WHERE id = ? AND player_id = ?").bind(id, player.id).run();
  return result.meta.changes > 0 ? json({ ok: true }) : json({ error: "not_found" }, 404);
}

async function reportTeam(env, player, id) {
  if (!(await allow(env, player.id, "report"))) return json({ error: "rate" }, 429);
  const team = await env.DB.prepare("SELECT id, player_id FROM teams WHERE id = ? AND deleted = 0").bind(id).first();
  if (!team) return json({ error: "not_found" }, 404);
  if (team.player_id === player.id) return json({ error: "own_team" }, 400);
  const added = await env.DB.prepare("INSERT OR IGNORE INTO reports (team_id, player_id, created) VALUES (?, ?, ?)").bind(id, player.id, nowSec()).run();
  if (added.meta.changes > 0) {
    await env.DB.prepare("UPDATE teams SET reports = reports + 1, hidden = CASE WHEN reports + 1 >= ? THEN 1 ELSE hidden END WHERE id = ?")
      .bind(REPORTS_TO_HIDE, id).run();
  }
  return json({ ok: true });
}

// 強さ（★の合計）の近い団から、ランダムに n 団。自分の団・見えなくなった団・違う版の団は出さない
async function opponents(url, env, player) {
  if (!(await allow(env, player.id, "read"))) return json({ error: "rate" }, 429);
  const n = clampInt(url.searchParams.get("n"), 1, 20, 10);
  const power = clampInt(url.searchParams.get("power"), 0, 60, 15);
  const line = channel(url.searchParams.get("game"));
  const rows = await env.DB.prepare(
    `SELECT id, name, owner, hitokoto, game, power, members, code, earned FROM teams
     WHERE deleted = 0 AND hidden = 0 AND player_id != ? AND (? = '' OR ${CHANNEL_SQL("game")} = ?)
     ORDER BY ABS(power - ?) ASC, RANDOM() LIMIT ?`
  ).bind(player.id, line, line, power, n * 3).all();
  const list = rows.results ?? [];
  shuffle(list);
  return json({ teams: list.slice(0, n) });
}

// ---------------------------------------------------------------- 賭け試合

async function betStart(request, env, player) {
  if (!(await allow(env, player.id, "bet_start"))) return json({ error: "rate" }, 429);
  const body = (await readJson(request)) ?? {};
  const teamName = String(body.team_name ?? "").trim();
  const owner = String(body.owner ?? "").trim();
  const game = String(body.game ?? "").slice(0, 16);
  const origin = String(body.origin ?? "").slice(0, 32);
  const hitokoto = String(body.hitokoto ?? "").trim();
  if (!teamName || [...teamName].length > LIMITS.team_name_max || [...owner].length > LIMITS.owner_max) return json({ error: "name" }, 400);
  if ([...hitokoto].length > LIMITS.hitokoto_max) return json({ error: "hitokoto" }, 400);
  if (hasNgWord(teamName) || hasNgWord(owner) || hasNgWord(hitokoto)) return json({ error: "ng_word" }, 400);
  // 団長の紋章（形・模様・色・色2・印・印の色の番号を「,」でつないだもの）
  const crest = String(body.crest ?? "").replace(/[^0-9,]/g, "").slice(0, 32);
  const id = crypto.randomUUID();
  // 種は 31 ビットの正の数（ゲームの BattleSeed.fixed_seed に入れる）
  const seed = 1 + Math.floor(Math.random() * 0x7ffffffe);
  await env.DB.prepare(
    "INSERT INTO bet_runs (id, player_id, team_id, team_name, owner, origin, hitokoto, game, seed, started, week, crest) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
  ).bind(id, player.id, String(body.team_id ?? "").slice(0, 64), teamName, owner, origin, hitokoto, game, seed, nowSec(), weekKey(new Date()), crest).run();
  // 何人目の挑戦者か（はじめて挑戦した順。最初の挑戦者ボーナスに使う）
  const order = await env.DB.prepare(
    `SELECT COUNT(*) AS n FROM (SELECT player_id, MIN(started) AS s FROM bet_runs GROUP BY player_id)
     WHERE s <= (SELECT MIN(started) FROM bet_runs WHERE player_id = ?)`
  ).bind(player.id).first();
  return json({ run_id: id, seed, challenger_no: Number(order?.n ?? 0) });
}

async function betFinish(request, env, player) {
  if (!(await allow(env, player.id, "bet_finish"))) return json({ error: "rate" }, 429);
  const body = (await readJson(request)) ?? {};
  const run = await env.DB.prepare("SELECT * FROM bet_runs WHERE id = ? AND player_id = ?").bind(String(body.run_id ?? ""), player.id).first();
  if (!run) return json({ error: "not_found" }, 404);
  if (run.finished) return json({ error: "finished" }, 400);
  const wins = Number(body.wins);
  const losses = Number(body.losses);
  const gold = Number(body.gold);
  if (!Number.isInteger(wins) || wins < 0 || wins > LIMITS.win_cap) return json({ error: "wins" }, 400);
  if (!Number.isInteger(losses) || losses < 0 || losses > LIMITS.loss_cap) return json({ error: "losses" }, 400);
  // 1敗で終わる版（T2.0）も、2敗まで続く版（B1.6 の古いもの）もあるので、1敗以上なら終わったものとして受け取る
  if (wins < LIMITS.win_cap && losses < 1 && !body.retired) return json({ error: "not_over" }, 400);
  if (!Number.isInteger(gold) || gold < 0 || gold > maxRunGold()) return json({ error: "gold" }, 400);
  if (wins === 0 && gold > 0) return json({ error: "gold" }, 400);
  const moves = body.moves === undefined ? null : JSON.stringify(body.moves).slice(0, 512 * 1024);
  const elapsed = nowSec() - Number(run.started);
  const flagged = elapsed < (wins + losses) * MIN_SECONDS_PER_FIGHT ? 1 : 0;
  await env.DB.prepare("UPDATE bet_runs SET finished = ?, wins = ?, losses = ?, gold = ?, moves = ?, flagged = ? WHERE id = ?")
    .bind(nowSec(), wins, losses, gold, moves, flagged, run.id).run();
  // 自動で貼られた団は、いちばん稼いだ額を覚える（相手として出るときの格）
  if (!flagged && run.team_id) {
    await env.DB.prepare("UPDATE teams SET earned = MAX(earned, ?) WHERE id = ? AND player_id = ?").bind(gold, run.team_id, player.id).run();
  }
  return json({ ok: true, counted: flagged === 0 });
}

// 週ごと（月曜はじまり、UTC）。1人1行（その週のいちばん稼いだ挑戦）。同じ稼ぎなら勝ち数、早い方
async function ranking(url, env) {
  const which = url.searchParams.get("week") === "last" ? "last" : "this";
  const date = new Date();
  if (which === "last") date.setUTCDate(date.getUTCDate() - 7);
  const week = weekKey(date);
  const line = channel(url.searchParams.get("game"));
  const rows = await env.DB.prepare(
    `SELECT r.owner, r.team_name, r.origin, r.hitokoto, r.gold, r.wins, r.losses, r.crest, t.id AS team_id FROM bet_runs r
     LEFT JOIN teams t ON t.id = r.team_id AND t.deleted = 0 AND t.hidden = 0
     JOIN (SELECT player_id, MAX(gold) AS best FROM bet_runs
           WHERE week = ? AND finished IS NOT NULL AND flagged = 0 AND (? = '' OR ${CHANNEL_SQL("game")} = ?) GROUP BY player_id) b
       ON r.player_id = b.player_id AND r.gold = b.best
     WHERE r.week = ? AND r.finished IS NOT NULL AND r.flagged = 0 AND (? = '' OR ${CHANNEL_SQL("r.game")} = ?)
     GROUP BY r.player_id
     ORDER BY r.gold DESC, r.wins DESC, MIN(r.finished) ASC LIMIT ?`
  ).bind(week, line, line, week, line, line, RANK_ROWS).all();
  const list = (rows.results ?? []).map((row, i) => ({ rank: i + 1, ...row }));
  return json({ week, rows: list });
}

// ---------------------------------------------------------------- 道具

// ベータ版（版の名前が B で始まる。例 B1.6）と製品版は、対戦相手もランキングも混ぜない。
// 同じ側の中では版が違っても混ぜる（版を上げるたびに相手がいなくなるのを防ぐ）。
export function channel(game) {
  const text = String(game ?? "").trim();
  if (text === "") return "";
  return /^B/i.test(text) ? "beta" : "release";
}
const CHANNEL_SQL = (column) => `(CASE WHEN ${column} LIKE 'B%' THEN 'beta' ELSE 'release' END)`;

async function allow(env, key, kind) {
  const [limit, span] = RATE[kind];
  const bucket = `${kind}:${Math.floor(nowSec() / span)}`;
  await env.DB.prepare(
    "INSERT INTO rate (player_id, bucket, count) VALUES (?, ?, 1) ON CONFLICT(player_id, bucket) DO UPDATE SET count = count + 1"
  ).bind(key, bucket).run();
  const row = await env.DB.prepare("SELECT count FROM rate WHERE player_id = ? AND bucket = ?").bind(key, bucket).first();
  return Number(row?.count ?? 0) <= limit;
}

function corsHeaders(request, env) {
  const origin = request.headers.get("Origin") || "";
  const allowed = String(env.ALLOWED_ORIGINS || "").split(",").map((s) => s.trim()).filter(Boolean);
  const ok = allowed.includes(origin) || /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
  return {
    "Access-Control-Allow-Origin": ok ? origin : allowed[0] || "*",
    "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Authorization",
    "Access-Control-Max-Age": "86400",
    Vary: "Origin",
  };
}

function json(data, status = 200, headers = {}) {
  return new Response(JSON.stringify(data), { status, headers: { "Content-Type": "application/json; charset=utf-8", ...headers } });
}

async function readJson(request) {
  const text = await request.text();
  if (text.length > 600 * 1024) return null;
  try {
    return JSON.parse(text);
  } catch {
    return null;
  }
}

async function sha256(text) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function randomHex(bytes) {
  const buf = new Uint8Array(bytes);
  crypto.getRandomValues(buf);
  return [...buf].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function nowSec() {
  return Math.floor(Date.now() / 1000);
}

function clampInt(value, lo, hi, fallback) {
  const n = parseInt(value ?? "", 10);
  return Number.isFinite(n) ? Math.min(hi, Math.max(lo, n)) : fallback;
}

function shuffle(list) {
  for (let i = list.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [list[i], list[j]] = [list[j], list[i]];
  }
}

// ISO 週（例：2026-W51）
export function weekKey(date) {
  const d = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  const day = d.getUTCDay() || 7;
  d.setUTCDate(d.getUTCDate() + 4 - day);
  const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
  const week = Math.ceil(((d - yearStart) / 86400000 + 1) / 7);
  return `${d.getUTCFullYear()}-W${String(week).padStart(2, "0")}`;
}
