class_name BattleSeed
extends RefCounted

# 戦闘の山札の順番を決める乱数。
#
# 以前は山札を Array.shuffle()（Godot 全体の乱数）で混ぜていた。全体の乱数は起動するたびに
# 別のシードになるので、戦闘中にページを更新すると、戦闘の最初に戻ったうえで
# 手札が引き直されていた（理想の初期手札が出るまでやり直せてしまう）。
#
# いまは戦闘を始めるときにシードを user:// に保存し、山札はそのシードから作った
# この乱数生成器だけで混ぜる。更新して同じ戦闘を始め直したときは、保存したシードを
# 読み込むので、同じ順番の山札（同じ初期手札）になる。
# 戦闘が終わったらシードを消すので、次の戦闘では新しいシードになる。

static var path:= "user://battle_seed.dat"

static var rng:= RandomNumberGenerator.new()


# 戦闘を始めるときに呼ぶ。key は「どの戦闘か」を表す文字列。
# 保存したシードの key が同じなら、そのシードを使う（ページを更新して始め直した）。
# 違うか、保存が無ければ、新しいシードを作って保存する。
static func begin(key: String) -> void:
	var saved = Vault.read(path)
	var battle_seed: int
	if saved is Dictionary and str(saved.get("key", "")) == key and saved.has("seed"):
		battle_seed = int(saved["seed"])
	else:
		battle_seed = _fresh_seed()
		Vault.write(path, { "key": key, "seed": battle_seed })
	rng.seed = battle_seed


# 戦闘が終わったとき（と、新しい旅を始めるとき）に呼ぶ。
static func clear() -> void:
	for one in [path, path + ".tmp"]:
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
static func _fresh_seed() -> int:
	return Crypto.new().generate_random_bytes(8).decode_s64(0)
