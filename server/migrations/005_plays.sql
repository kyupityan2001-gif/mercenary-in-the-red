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
