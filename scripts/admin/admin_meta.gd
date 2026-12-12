class_name AdminMeta
extends RefCounted

# 管理者モードの新要素のデータ（砦の金庫・施設・倉庫・クリアした団・戦役・賭け試合の記録）。
# 管理者モードのときだけ読み書きする、専用のファイル。通常のセーブには一切さわらない。

static var path:= "user://admin_meta.dat"

static var data:= {}


static func fresh() -> Dictionary:
	return { "vault": 0, "built": [], "storage": [], "bands": [], "campaign": {}, "campaign_seen": false,
		"bet": {}, "bet_best": [], "seq": 0 }


static func ensure() -> void:
	if not data.is_empty():
		return
	data = fresh()
	var saved = Vault.read(path)
	if saved is Dictionary:
		for key in saved:
			data[key] = saved[key]


static func save() -> void:
	if not AdminMode.on:
		return
	Vault.write(path, data)


static func next_id() -> int:
	ensure()
	data["seq"] = int(data["seq"]) + 1
	return int(data["seq"])


# ---- 金庫 ----

static func vault() -> int:
	ensure()
	return int(data["vault"])


static func spend(amount: int) -> bool:
	ensure()
	if vault() < amount:
		return false
	data["vault"] = vault() - amount
	save()
	return true


static func earn(amount: int) -> void:
	ensure()
	data["vault"] = vault() + amount
	save()


# ---- 施設 ----

static func built(id: String) -> bool:
	ensure()
	return id in data["built"]


static func can_build(id: String) -> String:
	var info: Dictionary = AdminConfig.FACILITIES[id]
	if built(id):
		return "建設済み"
	if Records.fame() < int(info["fame"]):
		return "名声 %d で開放" % int(info["fame"])
	if vault() < int(info["cost"]):
		return "金が足りない"
	return ""


static func build(id: String) -> bool:
	if can_build(id) != "":
		return false
	if not spend(int(AdminConfig.FACILITIES[id]["cost"])):
		return false
	data["built"].append(id)
	save()
	return true


# ---- クリアした団 ----

# 遠征をクリアしたときに呼ぶ。団をそのまま記録する（戦役・賭け試合に出す）。
static func record_band(party: Array, difficulty: int, origin: String, gold_left: int) -> void:
	ensure()
	var members: Array = []
	for merc in party:
		if merc != null and not merc.is_dead():
			members.append(SaveGame.pack_merc(merc))
	if members.is_empty():
		return
	data["bands"].append({ "id": next_id(), "name": "%s の団 #%d" % [Origins.origin_name(origin, origin), int(data["seq"])],
		"difficulty": clampi(difficulty, 0, AdminConfig.DIFFICULTY_MAX), "members": members, "sorties": 0, "lost": [] })
	earn(gold_left * AdminConfig.CLEAR_GOLD_TO_VAULT_PERCENT / 100 + AdminConfig.CLEAR_GOLD_BONUS)
	save()


static func bands() -> Array:
	ensure()
	return data["bands"]


static func band(id: int) -> Dictionary:
	for one in bands():
		if int(one["id"]) == id:
			return one
	return {}


static func campaign_open() -> bool:
	return not bands().is_empty()


# ---- 倉庫（斡旋で出たもの）----

static func storage() -> Array:
	ensure()
	return data["storage"]


static func add_item(item_id: String) -> void:
	ensure()
	data["storage"].append(item_id)
	save()


static func take_item(index: int) -> String:
	ensure()
	if index < 0 or index >= storage().size():
		return ""
	var item: String = storage()[index]
	data["storage"].remove_at(index)
	save()
	return item


static func item_info(item_id: String) -> Dictionary:
	for item in AdminConfig.GACHA_ITEMS:
		if item["id"] == item_id:
			return item
	return {}


static func rarity_name(rarity_id: String) -> String:
	for rarity in AdminConfig.RARITIES:
		if rarity["id"] == rarity_id:
			return rarity["name"]
	return rarity_id
