// 遠征の戦績：遊ぶ人から受け取る（POST /v1/plays）・作者だけが見る（GET /stats と /v1/stats/rows）
import page from "./stats.html";
import names from "./names.json";

const ITEMS_MAX = 40;
const DETAIL_MAX = 60 * 1024;
const PAGE_ROWS = 500;

const int = (v, lo, hi, or) => {
  const n = Math.trunc(Number(v));
  return Number.isFinite(n) ? Math.min(hi, Math.max(lo, n)) : or;
};
const flag = (v) => (v === true || v === 1 ? 1 : 0);
const id = (v) => (typeof v === "string" && /^[\w\-./#]{1,64}$/.test(v) ? v : "");
const word = (v, n) => String(v ?? "").replace(/[\u0000-\u001f]/g, "").slice(0, n);
const ids = (v, n) => (Array.isArray(v) ? v.slice(0, n).map(id).filter(Boolean) : []);

// 送られてきた1回分を、決まった形にそろえる（おかしければ null）
export function cleanPlay(raw, now) {
  if (!raw || typeof raw !== "object") return null;
  const key = typeof raw.id === "string" && /^(past-)?[0-9a-f]{32}$/.test(raw.id) ? raw.id : "";
  const state = raw.state === "start" || raw.state === "end" ? raw.state : "";
  const origin = id(raw.origin);
  if (!key || !state || !origin) return null;
  const at = int(raw.at, 1700000000, now + 86400, now);
  const play = {
    id: key, state, origin, calamity: id(raw.calamity), game: /^[BT][0-9.]{1,8}$/.test(raw.game ?? "") ? raw.game : "", build: /^\d{4}-\d{4}$/.test(raw.build ?? "") ? raw.build : "",
    past: key.startsWith("past-") ? 1 : 0, difficulty: int(raw.difficulty, 0, 20, 0), quick: flag(raw.quick),
    cleared: flag(raw.cleared), abandoned: flag(raw.abandoned), serpent: int(raw.serpent, -1, 1, -1), act: int(raw.act, -1, 9, -1), row: int(raw.row, -1, 60, -1),
    squares: int(raw.squares, 0, 500, 0), elites: int(raw.elites, 0, 500, 0), gold: int(raw.gold, -100000, 1000000, 0), seconds: int(raw.seconds, 0, 3600 * 200, 0),
    started: state === "start" ? at : null, ended: state === "end" ? at : null, detail: "{}",
  };
  if (state === "end") {
    const team = (Array.isArray(raw.team) ? raw.team : []).slice(0, 60).filter((m) => m && typeof m === "object").map((m) => ({
      name: word(m.name, 24), type: id(m.type), tier: int(m.tier, 1, 6, 1), path: id(m.path), tech: id(m.tech), weapon: id(m.weapon), armor: id(m.armor),
      cards: ids(m.cards, 12), perks: ids(m.perks, 12), fits: ids(m.fits, 20), ...(m.dead ? { dead: 1, by: id(m.by), last: flag(m.last) } : {}),
    }));
    // [地図, 段, 相手, 頭目, ドクロ, ターン, 始めのHP%, 失ったHP%, 倒れた人数, 勝ち, 精鋭, 人数]
    const battles = (Array.isArray(raw.battles) ? raw.battles : []).slice(0, 150).filter((b) => Array.isArray(b) && b.length >= 12).map((b) => [
      int(b[0], 0, 9, 0), int(b[1], -1, 60, -1), ids(b[2], 12), id(b[3]), int(b[4], 0, 9, 0), int(b[5], 0, 999, 0), int(b[6], 0, 100, 0), int(b[7], -100, 100, 0),
      int(b[8], 0, 12, 0), flag(b[9]), flag(b[10]), int(b[11], 0, 12, 0)]);
    const detail = { team, battles, supplies: ids(raw.supplies, 60), vows: ids(raw.vows, 20), foes: ids(raw.foes, 12), boss: id(raw.boss), mid: flag(raw.beat_mid), second: flag(raw.beat_second) };
    play.detail = JSON.stringify(detail);
    if (play.detail.length > DETAIL_MAX) play.detail = JSON.stringify({ ...detail, battles: [], team: team.slice(-8) });
  }
  return play;
}

export async function receivePlays(body, env, player, now) {
  if (!Array.isArray(body?.items) || body.items.length > ITEMS_MAX) return { error: "bad", status: 400 };
  const owner = word(body.owner, 16);
  const plays = body.items.map((one) => cleanPlay(one, now)).filter(Boolean);
  if (!plays.length) return { saved: 0 };
  // 同じ番号は、同じ人からの「終わり」だけで上書きする（始めた時刻は残す）
  const sql = env.DB.prepare(
    `INSERT INTO plays (id, player_id, owner, state, game, build, past, origin, calamity, difficulty, quick, cleared, abandoned, serpent, act, map_row, squares, elites, gold, seconds, started, ended, received, detail)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(id) DO UPDATE SET owner = excluded.owner, state = excluded.state, game = excluded.game, build = excluded.build, cleared = excluded.cleared, abandoned = excluded.abandoned,
       serpent = excluded.serpent, act = excluded.act, map_row = excluded.map_row, squares = excluded.squares, elites = excluded.elites, gold = excluded.gold, seconds = excluded.seconds,
       ended = excluded.ended, received = excluded.received, detail = excluded.detail
     WHERE plays.player_id = excluded.player_id AND excluded.state = 'end'`);
  await env.DB.batch(plays.map((p) => sql.bind(p.id, player.id, owner, p.state, p.game, p.build, p.past, p.origin, p.calamity, p.difficulty, p.quick, p.cleared, p.abandoned, p.serpent,
    p.act, p.row, p.squares, p.elites, p.gold, p.seconds, p.started, p.ended, now, p.detail)));
  return { saved: plays.length };
}

export function statsPage() {
  return new Response(page.replace("/*NAMES*/{}", () => JSON.stringify(names).replace(/</g, "\\u003c")), {
    headers: {
      "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store", "X-Robots-Tag": "noindex", "Referrer-Policy": "no-referrer", "X-Frame-Options": "DENY",
      "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'",
    },
  });
}

// 新しい順に PAGE_ROWS 件ずつ。続きは ?before=<received>.<id>
export async function statsRows(url, env) {
  const m = (url.searchParams.get("before") || "").match(/^(\d+)\.([\w-]+)$/);
  const { results } = await env.DB.prepare(
    `SELECT id, substr(player_id, 1, 8) AS player, owner, state, game, build, past, origin, calamity, difficulty, quick, cleared, abandoned, serpent, act, map_row, squares, elites, gold, seconds, started, ended, received, detail
     FROM plays ${m ? "WHERE received < ?1 OR (received = ?1 AND id < ?2)" : ""} ORDER BY received DESC, id DESC LIMIT ${PAGE_ROWS}`
  ).bind(...(m ? [Number(m[1]), m[2]] : [])).all();
  const last = results[results.length - 1];
  return { rows: results, next: results.length === PAGE_ROWS ? `${last.received}.${last.id}` : "" };
}
