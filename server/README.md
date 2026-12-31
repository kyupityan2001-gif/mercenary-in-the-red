# 赤字の傭兵団：サーバー（ランキングと団の共有）

Cloudflare Workers ＋ D1（データベース）で動く小さな API です。中身は `src/index.js` の先頭に一覧があります。

- 団の共有：ゲームの「団の写し」のコードをそのまま上げる。ほかの人の賭け試合の相手として配る
- 賭け試合：挑戦を始めるときにサーバーが種を渡し、終わったら結果（と手の記録）を受け取る
- ランキング：週ごと（月曜はじまり・UTC）。1人1行、その週にいちばん稼いだ挑戦
- 不正防止（そこそこ）：ありえない ID・数・長さをはじく、送る回数の制限、通報3つで非表示、
  早すぎる挑戦はランキングに出さない。手の記録は保存だけ（あとで打ち直して確かめるときに使う）

ゲーム側は `scripts/ui2/net.gd`。`data/ui2/ui_config.json` の `net.url` が空なら、サーバーを使わず今までどおり（仮の相手と仮のランキング）。

### デイリーチャレンジ
- その日のシードは、サーバーだけが持つ文字列 `DAILY_SECRET`・日付（日本時間）・版から作る。登録は `npx wrangler secret put DAILY_SECRET`。
  **変えると、その日の途中でシードが変わるので、いじらない**
- 決算の額はサーバーが計算する（`src/index.js` の `DAILY.points`）。ゲームの `ui_config.json` の `daily.points` と同じにする
- 前からある DB には `migrations/003_daily.sql`・`004_daily_time.sql` の順に当てる

## 手元で動かす

```
cd server
npm install
npx wrangler d1 execute mercenary --local --file=schema.sql
npx wrangler dev --local --port 8799
npm test          # API のテスト（自分で手元のサーバーを立てて確かめる）
```

### つないで確かめる（ゲームとサーバー）
手元のサーバーを 8799 で動かしたまま、リポジトリの一番上で：
```
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -s tools/net_e2e.gd
```
団を10貼る → 別の人として相手を取り寄せる → 賭け試合を始めて種をもらう → 1試合始める → 結果を送る → ランキングを読む、まで通れば `RESULT true`。

## 今の本番
- URL：https://mercenary-server.kyupityan2001.workers.dev（ゲームの `net.url` に入っている）
- データベース：D1 `mercenary`（アジア太平洋）。`wrangler.toml` の `database_id`
- 仮の相手10団と見本の団4団を、種まき用の匿名の人で貼ってある（遊ぶ人の団がそろうまでの相手）。
  貼り直すときは `tools/seed_server.gd`（Godot から直接つなげる場所で）か、curl で `/v1/players` → `/v1/teams`
  （1人1時間に10団まで）。

## 本番に置く（Cloudflare のアカウントが要る）

1. Cloudflare のアカウントを作る（無料）
2. `npx wrangler login`（または API トークンを `CLOUDFLARE_API_TOKEN` に入れる）
3. `npx wrangler d1 create mercenary` → 出てきた `database_id` を `wrangler.toml` に書く
4. `npx wrangler d1 execute mercenary --remote --file=schema.sql`
5. `npx wrangler deploy` → `https://mercenary-server.<名前>.workers.dev` ができる
6. その URL を `data/ui2/ui_config.json` の `net.url` に書いて、ブラウザ版を書き出し直す

ブラウザ版を置く場所を変えたら、`wrangler.toml` の `ALLOWED_ORIGINS` も直す。

## 戦績（遠征の記録。作者だけが見る）
- 送る側：`scripts/play_log.gd`。始めたとき・終わったときに `POST /v1/plays`。開発中のテスト（エディタの Godot）からは送らない
- 見る側：`<サーバーのURL>/stats`。合言葉は Worker の秘密 `STATS_KEY`（コードにも README にも書かない）
- 本番には 2026-12-31 に入れた。もう一度作るとき：`npx wrangler d1 execute mercenary --remote --file=migrations/005_plays.sql` → `npx wrangler secret put STATS_KEY` → `npx wrangler deploy`
- 札・敵などを足したら、名前の一覧も作り直す：`godot --headless --path . -s tools/export_stat_names.gd`

## 札・装備などを足したとき
団の写しの確かめに使う ID の一覧を作り直す：
```
godot --headless --path . -s tools/export_server_data.gd
```
（`server/src/gamedata.json` が書き換わる。そのあと `npx wrangler deploy`）
