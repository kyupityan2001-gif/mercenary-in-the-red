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
  owner TEXT NOT NULL DEFAULT '',
  team_name TEXT NOT NULL DEFAULT '',
  crest TEXT NOT NULL DEFAULT '',
  moves TEXT,
  flagged INTEGER NOT NULL DEFAULT 0,
  UNIQUE (player_id, day)
);
CREATE INDEX IF NOT EXISTS daily_rank ON daily_runs (day, game, flagged, score);
