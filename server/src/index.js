// 赤字の傭兵団：ランキングと団の共有の API（Cloudflare Workers + D1）
//
// POST   /v1/players                 匿名の番号と鍵をもらう            → { id, token }
// POST   /v1/teams          (鍵)     団の写しのコードを上げる          { code } → { id }
// GET    /v1/teams/mine     (鍵)     自分が上げた団                    → { teams }
// DELETE /v1/teams/:id      (鍵)     自分の団を下げる
// POST   /v1/teams/:id/report (鍵)   団を通報する（3人で見えなくなる）
// POST   /v1/daily/start    (鍵)     デイリーを始める（1日1回）         { game, owner, team_name, crest } → { run_id, seed, day }
// POST   /v1/daily/finish   (鍵)     デイリーの成果を送る（額はサーバーが計算） → { score, counted }
// GET    /v1/daily/ranking           その日の順位（日本時間）           ?day=today|yesterday&game= → { rows, total, me }
// GET    /v1/opponents      (鍵)     賭け試合の相手の候補              ?power=&n=&game= → { teams: [{ id, code, ... }] }
// POST   /v1/bet/start      (鍵)     賭け試合の挑戦を始める（種をもらう） { team_id?, team_name, owner, origin, hitokoto, game } → { run_id, seed }
// POST   /v1/bet/finish     (鍵)     挑戦の結果                        { run_id, wins, losses, gold, moves? } → { ok, rank? }
// GET    /v1/ranking                 週ごとのランキング                ?week=this|last&game= → { week, rows }
//
// POST   /v1/plays          (鍵)     遠征の戦績を送る（作者が調整のために見る） { owner, items } → { saved }
// GET    /stats                      戦績のページ（中身は合言葉が要る）
// GET    /v1/stats/rows     (合言葉) 戦績の一覧（Authorization: Stats <STATS_KEY>） ?before=
//
// 不正防止は「そこそこ」：ありえない値・ID をはじく、送る回数の制限、種はサーバーが決める、
// 早すぎる挑戦は印を付けてランキングに出さない。手の記録は保存だけ（あとで打ち直しに使える）。

import { decodeTeamCode } from "./godot.js";
import { validateTeam, maxRunGold, LIMITS, hasNgWord } from "./validate.js";
import { receivePlays, statsPage, statsRows } from "./plays.js";

const RATE = {
  players: [20, 3600], // 1時間に20人まで（同じ接続先から。番号がないので "ip:" で数える）
  teams: [10, 3600],
  report: [20, 3600],
  bet_start: [30, 3600],
  bet_finish: [30, 3600],
  daily_start: [30, 3600],
  daily_finish: [30, 3600],
  read: [600, 3600],
  plays: [120, 3600],
  stats_miss: [20, 3600], // 戦績のページの合言葉を間違えられる回数
};
const REPORTS_TO_HIDE = 3;
const TEAMS_PER_PLAYER = 30;
const RANK_ROWS = 300;
// 1試合にかかる時間の下限（秒）。これより早く終わった挑戦は、ランキングに出さない
const MIN_SECONDS_PER_FIGHT = 15;
// デイリーチャレンジの数字（points はゲームの ui_config.json の daily.points と同じにする）
const DAILY = {
  points: { square: 10, elite: 30, boss1: 100, boss2: 200, boss3: 400, survivor: 50, time_limit_seconds: 10800, time_per_minute: 2, time_max: 240 },
  squares_max: 45, squares_per_map: 13, battles_max: 80, elites_per_battle: 6, party_max: 8, debt_max: 600, gold_max: 20000,
  rank_rows: 100, moves_top: 10, moves_days: 14,
};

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
  if (method === "GET" && path === "/v1/daily/ranking") return dailyRanking(request, url, env);
  if (method === "GET" && path === "/stats") return statsPage();
  if (method === "GET" && path === "/v1/stats/rows") {
    const denied = await checkStatsKey(request, env);
    return denied || json(await statsRows(url, env), 200, { "Cache-Control": "no-store" });
  }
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
  if (method === "POST" && path === "/v1/daily/start") return dailyStart(request, env, player);
  if (method === "POST" && path === "/v1/daily/finish") return dailyFinish(request, env, player);
  if (method === "POST" && path === "/v1/plays") {
    if (!(await allow(env, player.id, "plays"))) return json({ error: "rate" }, 429);
    const { status = 200, ...answer } = await receivePlays(await readJson(request), env, player, nowSec());
    return json(answer, status);
  }
  return json({ error: "not_found" }, 404);
}

// 戦績を見る合言葉（Worker の秘密 STATS_KEY）。違うときの返事を返す。合っていれば null
async function checkStatsKey(request, env) {
  if (!env.STATS_KEY) return json({ error: "off" }, 503);
  const ip = "stats:" + (request.headers.get("CF-Connecting-IP") || "local");
  const bucket = `stats_miss:${Math.floor(nowSec() / RATE.stats_miss[1])}`;
  const row = await env.DB.prepare("SELECT count FROM rate WHERE player_id = ? AND bucket = ?").bind(ip, bucket).first();
  if (Number(row?.count ?? 0) >= RATE.stats_miss[0]) return json({ error: "rate" }, 429);
  let given = (request.headers.get("Authorization") || "").replace(/^Stats /, "");
  try {
    given = decodeURIComponent(given);
  } catch {}
  if ((await sha256(given)) === (await sha256(String(env.STATS_KEY)))) return null;
  await allow(env, ip, "stats_miss");
  return json({ error: "auth" }, 401);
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

// ---------------------------------------------------------------- デイリーチャレンジ

// 並べ方：額の高い順、同じ額なら遊んだ時間の短い順（時間が空の古い版は最後）
const DAILY_ORDER = "score DESC, play_seconds IS NULL, play_seconds ASC, finished ASC";

// 日本時間の日付（例：2026-12-26）。add 日ずらす
export function jstDay(ms = Date.now(), add = 0) {
  return new Date(ms + 9 * 3600000 + add * 86400000).toISOString().slice(0, 10);
}

// その日のシード（31ビットの正の数）。サーバーだけが知る文字列から作るので、先の日のシードは読めない
async function dailySeed(env, day, game) {
  const hex = await sha256(`${env.DAILY_SECRET}|${day}|${game}`);
  return 1 + (parseInt(hex.slice(0, 8), 16) % 0x7ffffffe);
}

// 名前（団・団長）と紋章を確かめる。{ error } か { teamName, owner, crest }
function checkedNames(body) {
  const teamName = String(body.team_name ?? "").trim();
  const owner = String(body.owner ?? "").trim();
  if ([...teamName].length > LIMITS.team_name_max || [...owner].length > LIMITS.owner_max) return { error: "name" };
  if (hasNgWord(teamName) || hasNgWord(owner)) return { error: "ng_word" };
  return { teamName, owner, crest: String(body.crest ?? "").replace(/[^0-9,]/g, "").slice(0, 32) };
}

async function dailyStart(request, env, player) {
  if (!env.DAILY_SECRET) return json({ error: "not_ready" }, 503);
  if (!(await allow(env, player.id, "daily_start"))) return json({ error: "rate" }, 429);
  const body = (await readJson(request)) ?? {};
  const game = String(body.game ?? "").slice(0, 16);
  if (!game) return json({ error: "game" }, 400);
  const names = checkedNames(body);
  if (names.error) return json({ error: names.error }, 400);
  const day = jstDay();
  const seed = await dailySeed(env, day, game);
  await env.DB.prepare(
    "INSERT OR IGNORE INTO daily_runs (id, player_id, day, game, seed, started, owner, team_name, crest) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"
  ).bind(crypto.randomUUID(), player.id, day, game, seed, nowSec(), names.owner, names.teamName, names.crest).run();
  const run = await env.DB.prepare("SELECT id, seed, game, finished FROM daily_runs WHERE player_id = ? AND day = ?").bind(player.id, day).first();
  if (run.finished) return json({ error: "finished", day, seed: Number(run.seed) }, 409);
  return json({ run_id: run.id, seed: Number(run.seed), day, game: run.game });
}

// ゲームから来た成果の数を確かめる。ありえない数なら null
export function dailyFacts(body) {
  const n = {};
  for (const key of ["squares", "elites", "survivors", "gold", "battles"]) {
    n[key] = Number(body[key]);
    if (!Number.isInteger(n[key])) return null;
  }
  // 遊んだ時間（秒）。送って来ない古い版は空のまま
  n.play_seconds = body.play_seconds === undefined || body.play_seconds === null ? null : Number(body.play_seconds);
  if (n.play_seconds !== null && (!Number.isInteger(n.play_seconds) || n.play_seconds < 0)) return null;
  for (const key of ["boss1", "boss2", "cleared"]) n[key] = body[key] === true || body[key] === 1 ? 1 : 0;
  const bosses = n.boss1 + n.boss2 + n.cleared;
  if (n.squares < 0 || n.squares > DAILY.squares_max || n.battles < 0 || n.battles > DAILY.battles_max) return null;
  if ((n.boss2 && !n.boss1) || (n.cleared && !n.boss2)) return null;
  // ボスは地図の終わりにいる：1枚ぶんのマスを進んでいないと倒せない
  if (n.squares < bosses * DAILY.squares_per_map || n.battles < bosses) return null;
  if (n.elites < 0 || n.elites > n.battles * DAILY.elites_per_battle) return null;
  if (n.survivors < 0 || n.survivors > DAILY.party_max || (n.cleared && n.survivors < 1)) return null;
  if (n.gold < -DAILY.debt_max || n.gold > DAILY.gold_max) return null;
  return n;
}

// 決算の額
export function dailyScore(n) {
  const p = DAILY.points;
  let score = n.squares * p.square + n.elites * p.elite + n.boss1 * p.boss1 + n.boss2 * p.boss2 + n.cleared * p.boss3;
  if (n.cleared) score += n.survivors * p.survivor + n.gold;
  // 早帰り：踏破したときだけ、3時間より1分早いごとに
  if (n.cleared && n.play_seconds !== null) {
    score += Math.min(p.time_max, Math.max(0, Math.floor((p.time_limit_seconds - n.play_seconds) / 60) * p.time_per_minute));
  }
  return score;
}

async function dailyFinish(request, env, player) {
  if (!(await allow(env, player.id, "daily_finish"))) return json({ error: "rate" }, 429);
  const body = (await readJson(request)) ?? {};
  const run = await env.DB.prepare("SELECT * FROM daily_runs WHERE id = ? AND player_id = ?").bind(String(body.run_id ?? ""), player.id).first();
  if (!run) return json({ error: "not_found" }, 404);
  // 送り直し（前の返事が届かなかったとき）は、記録ずみの額を返す
  if (run.finished) return json({ ok: true, score: Number(run.score), counted: Number(run.flagged) === 0, day: run.day });
  // 始めた日の翌日の終わりまで
  if (run.day < jstDay(Date.now(), -1)) return json({ error: "late" }, 400);
  const facts = dailyFacts(body);
  if (!facts) return json({ error: "facts" }, 400);
  const score = dailyScore(facts);
  const now = nowSec();
  const elapsed = now - Number(run.started);
  const play = facts.play_seconds;
  // 早すぎる記録と、実際にたった時間と合わない「遊んだ時間」は、順位に出さない
  const flagged = elapsed < facts.battles * MIN_SECONDS_PER_FIGHT || (play !== null && (play > elapsed + 60 || play < facts.battles * MIN_SECONDS_PER_FIGHT)) ? 1 : 0;
  const moves = body.moves === undefined || flagged ? null : JSON.stringify(body.moves).slice(0, 512 * 1024);
  await env.DB.prepare(
    `UPDATE daily_runs SET finished = ?, score = ?, squares = ?, elites = ?, boss1 = ?, boss2 = ?, cleared = ?, survivors = ?, gold = ?, battles = ?, play_seconds = ?, moves = ?, flagged = ?
     WHERE id = ? AND finished IS NULL`
  ).bind(now, score, facts.squares, facts.elites, facts.boss1, facts.boss2, facts.cleared, facts.survivors, facts.gold, facts.battles, play, moves, flagged, run.id).run();
  // 手の記録は、その日の上位だけ・決めた日数だけ残す
  await env.DB.batch([
    env.DB.prepare(
      `UPDATE daily_runs SET moves = NULL WHERE day = ? AND game = ? AND moves IS NOT NULL AND id NOT IN
       (SELECT id FROM daily_runs WHERE day = ? AND game = ? AND finished IS NOT NULL AND flagged = 0 ORDER BY ${DAILY_ORDER} LIMIT ?)`
    ).bind(run.day, run.game, run.day, run.game, DAILY.moves_top),
    env.DB.prepare("UPDATE daily_runs SET moves = NULL WHERE day < ? AND moves IS NOT NULL").bind(jstDay(Date.now(), -DAILY.moves_days)),
  ]);
  return json({ ok: true, score, counted: flagged === 0, day: run.day });
}

// 上位の一覧の使い回し（日付と版ごと）
const dailyCache = new Map();

async function dailyRanking(request, url, env) {
  const day = jstDay(Date.now(), url.searchParams.get("day") === "yesterday" ? -1 : 0);
  const game = String(url.searchParams.get("game") ?? "").slice(0, 16);
  const key = `${day}|${game}`;
  const keep = clampInt(env.DAILY_CACHE_SEC, 0, 3600, 60);
  let top = dailyCache.get(key);
  if (!top || nowSec() - top.at >= keep) {
    const rows = await env.DB.prepare(
      `SELECT owner, team_name, crest, score, cleared, play_seconds FROM daily_runs
       WHERE day = ? AND game = ? AND finished IS NOT NULL AND flagged = 0 ORDER BY ${DAILY_ORDER} LIMIT ?`
    ).bind(day, game, DAILY.rank_rows).all();
    const list = [];
    for (const row of rows.results ?? []) {
      const last = list[list.length - 1];
      list.push({ rank: last && last.score === row.score && last.play_seconds === row.play_seconds ? last.rank : list.length + 1, ...row });
    }
    const count = await env.DB.prepare("SELECT COUNT(*) AS n FROM daily_runs WHERE day = ? AND game = ? AND finished IS NOT NULL AND flagged = 0").bind(day, game).first();
    top = { at: nowSec(), rows: list, total: Number(count?.n ?? 0) };
    if (dailyCache.size > 20) dailyCache.clear();
    dailyCache.set(key, top);
  }
  let me = null;
  const player = request.headers.get("Authorization") ? await auth(request, env) : null;
  if (player) {
    const mine = await env.DB.prepare("SELECT score, finished, flagged, cleared, play_seconds FROM daily_runs WHERE player_id = ? AND day = ? AND game = ?").bind(player.id, day, game).first();
    if (mine) {
      me = { finished: mine.finished !== null, counted: mine.finished !== null && Number(mine.flagged) === 0, score: Number(mine.score ?? 0), cleared: Number(mine.cleared ?? 0), play_seconds: mine.play_seconds ?? null, rank: 0 };
      if (me.counted) {
        const above = await env.DB.prepare(
          `SELECT COUNT(*) AS n FROM daily_runs WHERE day = ? AND game = ? AND finished IS NOT NULL AND flagged = 0
           AND (score > ? OR (score = ? AND play_seconds < ?))`
        ).bind(day, game, me.score, me.score, me.play_seconds ?? 1e12).first();
        me.rank = Number(above?.n ?? 0) + 1;
      }
    }
  }
  return json({ day, rows: top.rows, total: Math.max(top.total, me?.rank ?? 0), me });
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
