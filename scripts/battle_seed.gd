class_name BattleSeed
extends RefCounted

# 戦闘の乱数と、戦闘中の手の記録。
#
# 戦闘を始めるときにシードを user:// に保存し、戦闘の乱数（山札の順番も、Godot 全体の乱数も）は
# そのシードから決める。さらに、戦闘中の手（カードを使う・ターンを終える・入れ替える など）を
# 1手ごとに記録して保存する。
#
# 戦闘中にページを更新すると、途中セーブ（戦闘の直前）から同じ戦闘を始め直し、同じシードで
# 記録した手を順に打ち直す。乱数も手も同じなので、更新する直前の最後の 1手のあとと同じ所に戻る。
# 引き直しや、負けた戦闘のやり直しはできない。
#
# 記録は、途中セーブを書くたびに消える（新しい区切りになる。SaveGame.save が clear を呼ぶ）。

static var path:= "user://battle_seed2.dat"
static var moves_path:= "user://battle_moves2.dat"

static var rng:= RandomNumberGenerator.new()

# この戦闘のシード（手ごとの乱数は、これと手の番号から作る）。
static var base_seed:= 0
# 記録した手。[[名前, 引数], ...]
static var moves: Array = []
# 戦闘を始めたときの「団の記録」。更新して始め直したときは、これに戻してから打ち直す
# （倒した数などを二重に数えないため）。
static var records_at_start:= {}
static var key_now:= ""


# 戦闘を始めるときに呼ぶ。key は「どの戦闘か」を表す文字列。
# 保存した記録の key が同じなら、続きとして読み込んで true を返す（ページを更新して始め直した）。
# 違うか、保存が無ければ、新しいシードで記録を始めて false を返す。
static func begin(key: String) -> bool:
	key_now = key
	var saved = Vault.read(path)
	if saved is Dictionary and str(saved.get("key", "")) == key and saved.has("seed"):
		base_seed = int(saved["seed"])
		records_at_start = saved.get("records", {}) if saved.get("records", {}) is Dictionary else {}
		var logged = Vault.read(moves_path)
		moves = logged.get("moves", []) if logged is Dictionary and str(logged.get("key", "")) == key and logged.get("moves", []) is Array else []
		_seed_all(0)
		return true
	start_fresh(key)
	return false


# 新しいシードで記録を始める（戦闘の途中で区切りが変わったときにも呼ぶ）。
static func start_fresh(key: String) -> void:
	key_now = key
	base_seed = _fresh_seed()
	moves = []
	records_at_start = Records.data.duplicate(true)
	Vault.write(path, { "key": key, "seed": base_seed, "records": records_at_start })
	_write_moves()
	_seed_all(0)


# 1手を記録する（打ち直しのときは呼ばない）。
static func note(move_name: String, args: Array, turn: int = 0) -> void:
	moves.append([move_name, args, turn])
	_write_moves()


# 記録した手を、前から count 手だけ残して書き直す（デバッグの巻き戻し）。
static func keep_moves(count: int) -> void:
	moves = moves.slice(0, clampi(count, 0, moves.size()))
	_write_moves()


# n 手目を打つ直前に呼ぶ。手ごとに乱数を決め直すので、手と手のあいだに何かが乱数を使っても
# 次の手の結果は変わらない。
static func seed_move(n: int) -> void:
	_seed_all(n)


static func _seed_all(n: int) -> void:
	var mixed: int = hash([base_seed, n])
	seed(mixed)
	rng.seed = hash([base_seed, n, 1])
	Chatter.seed_with(hash([base_seed, n, 2]))


static func _write_moves() -> void:
	Vault.write(moves_path, { "key": key_now, "moves": moves })


# 途中セーブを書くとき・新しい旅を始めるとき・戦闘を離れるときに呼ぶ。
static func clear() -> void:
	moves = []
	records_at_start = {}
	key_now = ""
	for one in [path, path + ".tmp", moves_path, moves_path + ".tmp"]:
		if FileAccess.file_exists(one):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(one))


# Array.shuffle() の代わり。この乱数生成器だけで混ぜる（Fisher–Yates）。
static func shuffle(cards: Array) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j:= rng.randi_range(0, i)
		if j != i:
			var held = cards[i]
			cards[i] = cards[j]
			cards[j] = held


# 新しいシード。時刻や randomize() ではなく、OS の乱数（Crypto）から作る。
# 自動テスト用：0 でなければ、新しい戦闘のシードをこれにする（同じ種で同じ結果になるかを見る）
static var fixed_seed:= 0


static func _fresh_seed() -> int:
	if fixed_seed != 0:
		return fixed_seed
	if Daily.on() and not Run.contract.has("bet2"):
		return Daily.seed_of("battle", Daily._spot())
	return Crypto.new().generate_random_bytes(8).decode_s64(0)
