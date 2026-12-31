-- 匿名の遊ぶ人（ブラウザごとに1つ。token は SHA-256 だけ持つ）
CREATE TABLE IF NOT EXISTS players (
  id TEXT PRIMARY KEY,
  token_hash TEXT NOT NULL,
  created INTEGER NOT NULL,
  last_seen INTEGER NOT NULL,
  banned INTEGER NOT NULL DEFAULT 0
);

-- 上げられた団（団の写しのコードをそのまま持つ）
CREATE TABLE IF NOT EXISTS teams (
  id TEXT PRIMARY KEY,
  player_id TEXT NOT NULL,
  name TEXT NOT NULL,
  owner TEXT NOT NULL,
  hitokoto TEXT NOT NULL,
  game TEXT NOT NULL,
  power INTEGER NOT NULL,
  members INTEGER NOT NULL,
  code TEXT NOT NULL,
  created INTEGER NOT NULL,
  reports INTEGER NOT NULL DEFAULT 0,
  hidden INTEGER NOT NULL DEFAULT 0,
  deleted INTEGER NOT NULL DEFAULT 0,
  -- 賭け試合で稼いだ額（相手の格の目安）。前からある DB には migrations/001_earned.sql で足す
  earned INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS teams_pick ON teams (game, hidden, deleted, power);
CREATE INDEX IF NOT EXISTS teams_player ON teams (player_id, deleted);

-- 通報（1人1団に1回）
CREATE TABLE IF NOT EXISTS reports (
  team_id TEXT NOT NULL,
  player_id TEXT NOT NULL,
  created INTEGER NOT NULL,
  PRIMARY KEY (team_id, player_id)
);

-- 賭け試合の挑戦。始めるときにサーバーが種を渡し、終わったら結果と手の記録を受け取る
-- （手の記録は今は保存だけ。あとで打ち直して確かめるときに使う）
CREATE TABLE IF NOT EXISTS bet_runs (
  id TEXT PRIMARY KEY,
  player_id TEXT NOT NULL,
  team_id TEXT NOT NULL,
  team_name TEXT NOT NULL,
  owner TEXT NOT NULL,
  origin TEXT NOT NULL DEFAULT '',
  hitokoto TEXT NOT NULL DEFAULT '',
  game TEXT NOT NULL,
  seed INTEGER NOT NULL,
  started INTEGER NOT NULL,
  finished INTEGER,
  wins INTEGER,
  losses INTEGER,
  gold INTEGER,
  moves TEXT,
  week TEXT NOT NULL,
  flagged INTEGER NOT NULL DEFAULT 0,
  -- 団長の紋章（番号を「,」でつないだもの）。前からある DB には migrations/002_crest.sql で足す
  crest TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS runs_rank ON bet_runs (week, game, finished, gold);

-- 送る回数の制限（1人・種類・時間の区切りごと）
CREATE TABLE IF NOT EXISTS rate (
  player_id TEXT NOT NULL,
  bucket TEXT NOT NULL,
  count INTEGER NOT NULL,
  PRIMARY KEY (player_id, bucket)
);

-- デイリーチャレンジ（1人1日1回。day は日本時間の日付。moves はその日の上位10人の分だけ残す）
CREATE TABLE IF NOT EXISTS daily_runs (
  id TEXT PRIMARY KEY,
  player_id TEXT NOT NULL,
  day TEXT NOT NULL,
  game TEXT NOT NULL,
  seed INTEGER NOT NULL,
  started INTEGER NOT NULL,
  finished INTEGER,
  score INTEGER,
  squares INTEGER,
  elites INTEGER,
  boss1 INTEGER,
  boss2 INTEGER,
  cleared INTEGER,
  survivors INTEGER,
  gold INTEGER,
  battles INTEGER,
  -- 遊んだ時間（秒）。前からある DB には migrations/004_daily_time.sql で足す
  play_seconds INTEGER,
  owner TEXT NOT NULL DEFAULT '',
  team_name TEXT NOT NULL DEFAULT '',
  crest TEXT NOT NULL DEFAULT '',
  moves TEXT,
  flagged INTEGER NOT NULL DEFAULT 0,
  UNIQUE (player_id, day)
);
CREATE INDEX IF NOT EXISTS daily_rank ON daily_runs (day, game, flagged, score);

-- 遠征の戦績（作者がバランス調整のために見る）。id はゲームが付けた番号。detail は団の中身と1戦ごとの記録（JSON）
CREATE TABLE IF NOT EXISTS plays (
  id TEXT PRIMARY KEY,
  player_id TEXT NOT NULL,
  owner TEXT NOT NULL DEFAULT '',
  state TEXT NOT NULL,
  game TEXT NOT NULL DEFAULT '',
  -- 公開した日時（build_stamp.txt。例 1231-1747）。同じ版の中で強さを変えた前後を比べるため
  build TEXT NOT NULL DEFAULT '',
  past INTEGER NOT NULL DEFAULT 0,
  origin TEXT NOT NULL DEFAULT '',
  calamity TEXT NOT NULL DEFAULT '',
  difficulty INTEGER NOT NULL DEFAULT 0,
  quick INTEGER NOT NULL DEFAULT 0,
  cleared INTEGER NOT NULL DEFAULT 0,
  abandoned INTEGER NOT NULL DEFAULT 0,
  serpent INTEGER NOT NULL DEFAULT -1,
  act INTEGER NOT NULL DEFAULT -1,
  map_row INTEGER NOT NULL DEFAULT -1,
  squares INTEGER NOT NULL DEFAULT 0,
  elites INTEGER NOT NULL DEFAULT 0,
  gold INTEGER NOT NULL DEFAULT 0,
  seconds INTEGER NOT NULL DEFAULT 0,
  started INTEGER,
  ended INTEGER,
  received INTEGER NOT NULL,
  detail TEXT NOT NULL DEFAULT '{}'
);
CREATE INDEX IF NOT EXISTS plays_new ON plays (received, id);
CREATE INDEX IF NOT EXISTS plays_player ON plays (player_id);
