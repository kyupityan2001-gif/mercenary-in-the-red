// サーバーの API を手元で動かして確かめる（wrangler dev --local）。
// 走らせ方：server/ で  npm test
// 団の写しのコードは test/team_code.txt（ゲームで作った見本の団）を使う。
import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { spawn, execFileSync } from "node:child_process";
import { readFileSync, rmSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "..");
const PORT = 8799;
const BASE = `http://127.0.0.1:${PORT}`;
const ORIGIN = "https://kyupityan2001-gif.github.io";
const CODE = readFileSync(path.join(here, "team_code.txt"), "utf8").trim();
const env = { ...process.env, WRANGLER_SEND_METRICS: "false", CI: "1" };
let server;

before(async () => {
  rmSync(path.join(root, ".wrangler/state"), { recursive: true, force: true });
  execFileSync("npx", ["wrangler", "d1", "execute", "mercenary", "--local", "--file=schema.sql"], { cwd: root, env, stdio: "ignore" });
  // 子の子（workerd）まで止められるように、別のプロセスの組で動かす
  server = spawn("npx", ["wrangler", "dev", "--local", "--port", String(PORT), "--ip", "127.0.0.1", "--var", "DAILY_SECRET:test-secret", "--var", "DAILY_CACHE_SEC:0", "--var", "STATS_KEY:見せて"], { cwd: root, env, stdio: "ignore", detached: true });
  for (let i = 0; i < 120; i++) {
    try {
      const r = await fetch(`${BASE}/v1/health`);
      if (r.ok) return;
    } catch {}
    await new Promise((r) => setTimeout(r, 500));
  }
  throw new Error("server did not start");
});

after(() => {
  try {
    process.kill(-server.pid, "SIGTERM");
  } catch {}
});

function sql(command) {
  execFileSync("npx", ["wrangler", "d1", "execute", "mercenary", "--local", "--command", command], { cwd: root, env, stdio: "ignore" });
}

async function call(method, url, body, token) {
  const headers = { "Content-Type": "application/json", Origin: ORIGIN };
  if (token) headers.Authorization = `Bearer ${token}`;
  const r = await fetch(BASE + url, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  return { status: r.status, data: await r.json(), cors: r.headers.get("access-control-allow-origin") };
}

async function newPlayer() {
  const r = await call("POST", "/v1/players");
  assert.equal(r.status, 200);
  return `${r.data.id}.${r.data.token}`;
}

test("players, teams, opponents, report, delete", async () => {
  const a = await newPlayer();
  const b = await newPlayer();
  const c = await newPlayer();
  const d = await newPlayer();
  // 鍵なし・偽の鍵ははじく
  assert.equal((await call("GET", "/v1/opponents")).status, 401);
  assert.equal((await call("GET", "/v1/opponents", undefined, a.slice(0, -2) + "00")).status, 401);
  // 団を上げる
  const up = await call("POST", "/v1/teams", { code: CODE }, a);
  assert.equal(up.status, 200, JSON.stringify(up.data));
  assert.equal(up.cors, ORIGIN);
  // 壊れたコード・書き換えたコードははじく
  assert.equal((await call("POST", "/v1/teams", { code: CODE.slice(0, 200) }, a)).status, 400);
  assert.equal((await call("POST", "/v1/teams", { code: "hello" }, a)).status, 400);
  // 自分の団は相手に出ない。ほかの人には出る
  assert.equal((await call("GET", "/v1/opponents?n=5", undefined, a)).data.teams.length, 0);
  const seen = await call("GET", "/v1/opponents?n=5&power=20", undefined, b);
  assert.equal(seen.data.teams.length, 1);
  assert.ok(seen.data.teams[0].code.startsWith("MITR2F:"));
  // 自分の団の一覧
  assert.equal((await call("GET", "/v1/teams/mine", undefined, a)).data.teams.length, 1);
  // 通報：自分の団は通報できない。3人の通報で見えなくなる。同じ人の2回目は数えない
  const id = up.data.id;
  assert.equal((await call("POST", `/v1/teams/${id}/report`, {}, a)).status, 400);
  await call("POST", `/v1/teams/${id}/report`, {}, b);
  await call("POST", `/v1/teams/${id}/report`, {}, b);
  await call("POST", `/v1/teams/${id}/report`, {}, c);
  assert.equal((await call("GET", "/v1/opponents", undefined, d)).data.teams.length, 1);
  await call("POST", `/v1/teams/${id}/report`, {}, d);
  assert.equal((await call("GET", "/v1/opponents", undefined, b)).data.teams.length, 0);
  // 下げる（ほかの人の団は下げられない）
  assert.equal((await call("DELETE", `/v1/teams/${id}`, undefined, b)).status, 404);
  assert.equal((await call("DELETE", `/v1/teams/${id}`, undefined, a)).status, 200);
  assert.equal((await call("GET", "/v1/teams/mine", undefined, a)).data.teams.length, 0);
});

test("bet runs and ranking", async () => {
  const a = await newPlayer();
  const b = await newPlayer();
  const start = await call("POST", "/v1/bet/start", { team_name: "おねがいドラゴン", owner: "団長A", game: "B1.6" }, a);
  assert.equal(start.status, 200);
  assert.ok(start.data.seed > 0);
  // 何人目の挑戦者か（最初の挑戦者ボーナス）：はじめて挑んだ順。同じ人は何度挑んでも同じ番号
  const firstNo = start.data.challenger_no;
  assert.ok(firstNo >= 1);
  const again = await call("POST", "/v1/bet/start", { team_name: "おねがいドラゴン", owner: "団長A", game: "B1.6" }, a);
  assert.equal(again.data.challenger_no, firstNo);
  const other = await call("POST", "/v1/bet/start", { team_name: "べつの団", owner: "団長B", game: "B1.6" }, b);
  assert.equal(other.data.challenger_no, firstNo + 1);
  // ありえない結果ははじく
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 13, losses: 0, gold: 10 }, a)).status, 400);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 5, losses: 3, gold: 999999 }, a)).status, 400);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 5, losses: 0, gold: 300 }, a)).status, 400); // まだ終わっていない
  // ほかの人の挑戦は終えられない
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 5, losses: 2, gold: 300 }, b)).status, 404);
  // すぐ終えた挑戦は受け取るが、ランキングには出ない
  const fin = await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 5, losses: 2, gold: 300, moves: [["play_card", [0]]] }, a);
  assert.equal(fin.status, 200);
  assert.equal(fin.data.counted, false);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: start.data.run_id, wins: 5, losses: 2, gold: 300 }, a)).status, 400);
  const rank = await call("GET", "/v1/ranking?week=this");
  assert.equal(rank.status, 200);
  assert.ok(/^\d{4}-W\d{2}$/.test(rank.data.week));
  assert.equal(rank.data.rows.length, 0);
  // ランキング：印を外した挑戦と、別の人の挑戦（もっと稼いだ）を入れて、並びを見る
  sql(`UPDATE bet_runs SET flagged = 0 WHERE id = '${start.data.run_id}'`);
  const s3 = await call("POST", "/v1/bet/start", { team_name: "強い団", owner: "団長C", origin: "survivors", hitokoto: "負けない。", game: "B1.6" }, b);
  await call("POST", "/v1/bet/finish", { run_id: s3.data.run_id, wins: 12, losses: 1, gold: 1500 }, b);
  sql(`UPDATE bet_runs SET flagged = 0 WHERE id = '${s3.data.run_id}'`);
  const rank2 = await call("GET", "/v1/ranking?week=this&game=B1.6");
  assert.deepEqual(rank2.data.rows.map((r) => [r.rank, r.owner, r.gold]), [[1, "団長C", 1500], [2, "団長A", 300]]);
  // 版が違ってもベータ同士は混ぜる。製品版とは混ぜない
  assert.equal((await call("GET", "/v1/ranking?week=this&game=B1.7")).data.rows.length, 2);
  assert.equal((await call("GET", "/v1/ranking?week=this&game=1.0")).data.rows.length, 0);
  assert.equal(rank2.data.rows[0].hitokoto, "負けない。");
  assert.equal(rank2.data.rows[0].origin, "survivors");
  assert.equal((await call("GET", "/v1/ranking?week=last")).data.rows.length, 0);
  // 降参（retired）は、負けが3つでなくても終えられる。0勝で稼ぎがあるのははじく
  const s2 = await call("POST", "/v1/bet/start", { team_name: "テスト団", owner: "団長B", game: "B1.6" }, b);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: s2.data.run_id, wins: 0, losses: 1, gold: 50, retired: true }, b)).status, 400);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: s2.data.run_id, wins: 0, losses: 1, gold: 0, retired: true }, b)).status, 200);
  // 1敗で終わる版（T2.0）：retired なしの「5勝1敗」も受け取る
  const s4 = await call("POST", "/v1/bet/start", { team_name: "灰色の狼", owner: "団長", game: "T2.0" }, a);
  assert.equal(s4.status, 200);
  assert.equal((await call("POST", "/v1/bet/finish", { run_id: s4.data.run_id, wins: 5, losses: 1, gold: 300 }, a)).status, 200);
  // NG ワード
  assert.equal((await call("POST", "/v1/bet/start", { team_name: "死ね団", owner: "x", game: "B1.6" }, b)).status, 400);
  // ベータ版の「傭兵団をサーバーに登録する」：高めの稼ぎで、ランキングに団ごとの行が増える
  const before = (await call("GET", "/v1/ranking?week=this&game=B1.6")).data.rows.length;
  const listed = await call("POST", "/v1/teams", { code: CODE, listed: true }, b);
  assert.equal(listed.status, 200, JSON.stringify(listed.data));
  if (listed.data.earned !== undefined) {
    assert.ok(listed.data.earned >= 4000 && listed.data.earned <= 12000);
    const after = (await call("GET", "/v1/ranking?week=this&game=B1.6")).data.rows;
    assert.equal(after.length, before + 1);
    assert.ok(after.some((row) => row.team_id === listed.data.id && row.gold === listed.data.earned));
    // 同じ団は二度目の登録を断る
    const again = await call("POST", "/v1/teams", { code: CODE, listed: true }, b);
    assert.equal(again.status, 409);
    assert.equal(again.data.error, "already_listed");
  }
});

test("daily challenge", async () => {
  const [a, b, c] = [await newPlayer(), await newPlayer(), await newPlayer()];
  const begin = (who, game = "T2.5") => call("POST", "/v1/daily/start", { game, owner: "団長", team_name: "団" }, who);
  const good = { squares: 45, elites: 4, boss1: true, boss2: true, cleared: true, survivors: 4, gold: 300, battles: 28 };
  assert.equal((await call("POST", "/v1/daily/start", { game: "T2.5" })).status, 401);
  const s = await begin(a);
  assert.equal(s.status, 200, JSON.stringify(s.data));
  assert.ok(s.data.seed > 0);
  assert.equal(s.data.day, new Date(Date.now() + 9 * 3600000).toISOString().slice(0, 10));
  // 2回目は同じ番号とシード。ほかの人も同じシード。版が違えば別のシード
  const s2 = await begin(a);
  assert.equal(s2.data.run_id, s.data.run_id);
  const sb = await begin(b);
  assert.equal(sb.data.seed, s.data.seed);
  assert.notEqual(sb.data.run_id, s.data.run_id);
  assert.notEqual((await begin(c, "T2.6")).data.seed, s.data.seed);
  // ありえない数・ほかの人の番号は断る
  const send = (who, id, facts) => call("POST", "/v1/daily/finish", { run_id: id, moves: [[0, 0, 0, []]], ...facts }, who);
  for (const bad of [{ squares: 46 }, { boss1: false }, { squares: 20 }, { survivors: 0 }, { survivors: 9 }, { gold: 99999 }, { elites: 999 }, { gold: 1.5 }, { battles: 2 }])
    assert.equal((await send(a, s.data.run_id, { ...good, ...bad })).status, 400, JSON.stringify(bad));
  assert.equal((await send(b, s.data.run_id, good)).status, 404);
  // 早すぎる記録は受け取るが、順位に出さない。額はサーバーが計算する
  const fast = await send(a, s.data.run_id, { ...good, score: 999999 });
  assert.equal(fast.status, 200);
  assert.equal(fast.data.counted, false);
  assert.equal(fast.data.score, 450 + 120 + 700 + 200 + 300);
  assert.equal((await call("GET", "/v1/daily/ranking?day=today&game=T2.5")).data.rows.length, 0);
  // 終わったら、もう始められない。送り直しは同じ額を返す
  assert.equal((await begin(a)).status, 409);
  assert.equal((await send(a, s.data.run_id, { ...good, gold: 0 })).data.score, 1770);
  // 時間をかけた記録：全滅なら残った金と人数は足さない
  sql("UPDATE daily_runs SET started = started - 36000 WHERE finished IS NULL");
  const lost = await send(b, sb.data.run_id, { squares: 20, elites: 2, boss1: true, boss2: false, cleared: false, survivors: 0, gold: 500, battles: 10 });
  assert.equal(lost.data.score, 200 + 60 + 100);
  assert.equal(lost.data.counted, true);
  sql(`UPDATE daily_runs SET flagged = 0, score = 360 WHERE id = '${s.data.run_id}'`);
  // 同じ額は同じ順位。自分の順位と全体の人数。版は混ぜない
  const rank = await call("GET", "/v1/daily/ranking?day=today&game=T2.5", undefined, b);
  assert.deepEqual(rank.data.rows.map((r) => [r.rank, r.score]), [[1, 360], [1, 360]]);
  assert.equal(rank.data.total, 2);
  assert.equal(rank.data.me.rank, 1);
  assert.equal((await call("GET", "/v1/daily/ranking?day=today&game=T2.6", undefined, c)).data.me.finished, false);
  // 昨日始めた分は今日も送れて、昨日の順位に入る。おとといの分は断る
  const yesterday = new Date(Date.now() + 9 * 3600000 - 86400000).toISOString().slice(0, 10);
  const old = new Date(Date.now() + 9 * 3600000 - 2 * 86400000).toISOString().slice(0, 10);
  const d = await newPlayer();
  const sd = await begin(d);
  sql(`UPDATE daily_runs SET day = '${old}', started = started - 90000 WHERE id = '${sd.data.run_id}'`);
  assert.equal((await send(d, sd.data.run_id, good)).data.error, "late");
  sql(`UPDATE daily_runs SET day = '${yesterday}' WHERE id = '${sd.data.run_id}'`);
  assert.equal((await send(d, sd.data.run_id, good)).status, 200);
  assert.equal((await call("GET", "/v1/daily/ranking?day=yesterday&game=T2.5")).data.rows.length, 1);
  // 遊んだ時間：早帰り（踏破したときだけ）と、並べ方
  const timed = async (facts, hours = 10) => {
    const who = await newPlayer();
    const st = await begin(who, "T9.9");
    sql(`UPDATE daily_runs SET started = started - ${hours * 3600} WHERE id = '${st.data.run_id}'`);
    return { who, ...(await send(who, st.data.run_id, facts)) };
  };
  sql("DELETE FROM rate"); // 接続先ごとの人数の制限に当たらないように
  const base = 1770;
  for (const [sec, bonus] of [[7200, 120], [3600, 240], [1800, 240], [10800, 0], [12000, 0], [7199, 120], [7141, 120], [7140, 122]])
    assert.equal((await timed({ ...good, play_seconds: sec })).data.score, base + bonus, String(sec));
  assert.equal((await timed({ ...good, boss2: true, cleared: false, survivors: 0, play_seconds: 3600 })).data.score, 450 + 120 + 300);
  assert.equal((await timed(good)).data.score, base); // 時間を送って来ない古い版
  assert.equal((await timed({ ...good, play_seconds: -1 })).status, 400);
  assert.equal((await timed({ ...good, play_seconds: 1.5 })).status, 400);
  assert.equal((await timed({ ...good, play_seconds: 7200 }, 1)).data.counted, false); // 実際の時間より長い
  assert.equal((await timed({ ...good, play_seconds: 60 })).data.counted, false); // 戦闘の数に対して短すぎる
  sql("DELETE FROM daily_runs WHERE game = 'T9.9'; DELETE FROM rate");
  const slow = await timed({ ...good, play_seconds: 12000 });
  const none = await timed(good);
  const quick = await timed({ ...good, play_seconds: 11000 });
  const tie = await timed({ ...good, play_seconds: 11000 });
  const board = (await call("GET", "/v1/daily/ranking?day=today&game=T9.9")).data;
  assert.deepEqual(board.rows.map((r) => [r.rank, r.play_seconds]), [[1, 11000], [1, 11000], [3, 12000], [4, null]]);
  const rankOf = async (p) => (await call("GET", "/v1/daily/ranking?day=today&game=T9.9", undefined, p.who)).data.me;
  assert.deepEqual([(await rankOf(quick)).rank, (await rankOf(tie)).rank, (await rankOf(slow)).rank, (await rankOf(none)).rank], [1, 1, 3, 4]);
  assert.equal((await rankOf(slow)).play_seconds, 12000);
});

test("plays: receive, overwrite, stats page behind the key", async () => {
  const a = await newPlayer();
  const b = await newPlayer();
  const id = "0123456789abcdef0123456789abcdef";
  const start = { id, state: "start", game: "T2.5", build: "1231-1747", origin: "survivors", calamity: "dragon", difficulty: 3, quick: false, at: Math.floor(Date.now() / 1000) - 600 };
  const end = { ...start, state: "end", cleared: false, act: 1, row: 4, squares: 17, seconds: 3000, at: Math.floor(Date.now() / 1000), foes: ["wolf"], supplies: ["ledger", "<script>"],
    team: [{ name: "<b>ロルフ</b>", type: "knight", tier: 5, path: "sword", cards: ["advance"], dead: true, last: true, by: "wolf" }], battles: [[1, 4, ["wolf", "wolf"], "", 2, 6, 80, 80, 3, false, false, 4]] };
  assert.equal((await call("POST", "/v1/plays", { owner: "団長", items: [start] })).status, 401);
  assert.equal((await call("POST", "/v1/plays", { owner: "団長", items: "x" }, a)).status, 400);
  assert.deepEqual((await call("POST", "/v1/plays", { owner: "団長", items: [start, { id: "bad" }] }, a)).data, { saved: 1 });
  // ほかの人は、同じ番号を上書きできない
  await call("POST", "/v1/plays", { owner: "別人", items: [{ ...end, cleared: true }] }, b);
  await call("POST", "/v1/plays", { owner: "団長", items: [end, { ...end, id: "past-" + id, game: "", past: true }] }, a);
  // 終わったあとに「始めた」が遅れて届いても、戻らない
  await call("POST", "/v1/plays", { owner: "団長", items: [start] }, a);
  const look = (key) => fetch(BASE + "/v1/stats/rows", { headers: { Authorization: "Stats " + encodeURIComponent(key) } });
  assert.equal((await look("ちがう")).status, 401);
  const r = await look("見せて");
  assert.equal(r.status, 200);
  const { rows } = await r.json();
  assert.equal(rows.length, 2);
  const row = rows.find((x) => x.id === id);
  assert.equal(row.owner, "団長");
  assert.equal(row.state, "end");
  assert.equal(row.cleared, 0);
  assert.equal(row.build, "1231-1747");
  assert.equal(row.started, start.at);
  assert.equal(row.ended, end.at);
  const detail = JSON.parse(row.detail);
  assert.deepEqual(detail.supplies, ["ledger"]);
  assert.equal(detail.battles[0][7], 80);
  assert.equal(rows.find((x) => x.id !== id).past, 1);
  const html = await (await fetch(BASE + "/stats")).text();
  assert.ok(html.includes("傭兵団の戦績") && html.includes("黒旗") && !html.includes("ロルフ"));
  // 間違い続けると、しばらく開けない
  for (let i = 0; i < 20; i++) await look("x" + i);
  assert.equal((await look("見せて")).status, 429);
});
