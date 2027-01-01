class_name SaveGame
extends RefCounted












const Battle:= preload("res://scripts/battle.gd")


static var path:= "user://savegame2.dat"

static var enabled:= true


const MERC_KEYS:= ["kin",
	"hp", "merit", "weapon", "armor_item", "bonus_max_hp", "bonus_wage", "bonus_damage", "bonus_armor",
	"technique", "heir_tech", "trait_id", "traits", "background", "look", "epithet", "kills", "unhurt_streak", "first_kills", "rear_streak", "broke_streak", "battles_survived", "keystone",
	"path", "picked_cards", "perks", "offers", "started_tier", "old_guard", "fittings", "history", "learned", "wounds", "pruned", "free_promotions", "undead", "drills", "afflictions", "foundling",
	"notable", "proven", "heir", "recruit",

	"fled_shame",

	"armor_lost", "armor_mended",

	"keepsakes",

	"merit_taken",

	"will_of", "will_merit",

	"nightmares",

	"burdens", "dreads", "bonds", "oath_mate", "oath_strength",

	"armor_heir", "armor_wear", "gear_form",

	"personality",

	"crown",

	"junk", "innate_cards", "armor_boost",

	"memories",
]




const VERSION:= 7



static func save(phase: String) -> void:
	if not enabled:
		return
	# 途中セーブを書くと、戦闘の手の記録は役目を終える（ここが新しい区切り）。
	BattleSeed.clear()
	var state:= { "version": VERSION, "phase": phase, "stage": Battle.stage, "run": Run.snapshot(), "party": [] }
	for merc in Battle.party:
		state["party"].append(pack_merc(merc))

	state["eligible"] = Run.eligible.map(func(merc): return Battle.party.find(merc))

	var camp:= Run.camp_state.duplicate()
	if camp.has("recruits"):
		camp["recruits"] = camp["recruits"].map(func(merc): return pack_merc(merc) if merc != null else null)
	state["camp"] = camp
	state["event"] = _pack_event(Run.pending_event)

	state["provisions"] = Run.provisions.map(func(offer: Dictionary) -> Dictionary:
		var packed:= offer.duplicate()
		if packed.has("recruit"):
			packed["recruit"] = pack_merc(packed["recruit"])
		if packed.has("target"):
			packed["target"] = Battle.party.find(packed["target"])
		return packed)

	if Daily.on():
		Daily.count_save(_daily_mark(state))
		state["run"]["daily"] = Run.daily
	Vault.write(path, state, 1)
	if Daily.on():
		Daily.reseed_after_save(phase)
		return
	reseed_from(state)


# デイリー：セーブの中身の印（遊んだ時間とセーブの回数は外す）。読み直しただけなら同じになる
static func _daily_mark(state: Dictionary) -> int:
	var shape:= state.duplicate()
	shape["run"] = Dictionary(state["run"]).duplicate()
	for key in ["play_seconds", "daily"]:
		shape["run"].erase(key)
	return hash(var_to_bytes(shape))



# 書いた中身から乱数の種を決め直す。読み込み直して同じ手を打てば、同じ結果が出る
# （合成・目利き・野営地の運試しを、更新で引き直せないようにするため）。遊んだ時間は外す。
static func reseed_from(state: Dictionary) -> void:
	var run: Dictionary = state.get("run", {}).duplicate()
	run.erase("play_seconds")
	var shape:= state.duplicate()
	shape["run"] = run
	seed(hash([hash(var_to_bytes(shape)), "after_save"]))



static func exists() -> bool:
	return not _read().is_empty()


static func erase() -> void:
	BattleSeed.clear()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	Vault.remove_backups(path)
	WebKeep.gone(path)



static var recovery_note:= ""




# 前の版の途中セーブを、この版で続けられる形に直す（タイトル画面で 1回呼ぶ）。
# - 前の版のセーブは消さずに、この版の形に直して続けられるようにする。直す前のものは
#   「savegame_before_v<版>.dat」として別に残す。
# - どうしても読めない（中身が壊れている・今は無い職の傭兵がいる など）ときだけ、
#   別名で残してから片付け、新しく始められるようにする。
# - 新しい版のセーブ（古い版に戻して遊んだとき）は、消さずにそのまま残す。
# セーブの形を変えるときは VERSION を 1つ上げ、_migrate_step に直し方を足すこと（消さない）。
static func discard_old() -> bool:
	if not FileAccess.file_exists(path):
		return false
	var state = Vault.read(path)
	if not state is Dictionary:
		return false
	var version:= int(state.get("version", 0))
	if version == VERSION:
		return false
	if version > VERSION:
		recovery_note = L.t("save.load.newer_version")
		return false
	Vault.keep_named(path, "before_v%d" % VERSION)
	var moved:= migrate(state)
	if _usable(moved):
		Vault.write(path, moved, 1)
		recovery_note = L.t("save.load.migrated")
		return false
	Vault.keep_named(path, "unreadable_v%d" % version)
	erase()
	recovery_note = L.t("save.load.old_version")
	return true


# 古い版のセーブを、1版ずつこの版の形に直す。
static func migrate(state: Dictionary) -> Dictionary:
	var moved:= state.duplicate(true)
	var version:= int(moved.get("version", 0))
	while version < VERSION:
		version = _migrate_step(moved, version)
	moved["version"] = VERSION
	return moved


# version の形を、version + 1 の形に直す。足りない項目は読み込むときに決まった値で埋まる
# （Run.restore・unpack_merc は無い項目を初期値にする。無くなったカード・特技も読み込むときに外す）。
static func _migrate_step(state: Dictionary, version: int) -> int:
	if not state.has("phase"):
		state["phase"] = "map"
	if not state.has("stage"):
		state["stage"] = 0
	return version + 1


static func _read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var state = Vault.read(path)
	if not state is Dictionary:

		for candidate in [path + ".tmp", path + ".bak1"]:
			var older = Vault.read(candidate)
			if _usable(older):
				recovery_note = L.t("save.load.from_backup")
				return older
		return {}
	return state if _usable(state) else {}



static func _usable(state) -> bool:
	return state is Dictionary and state.get("version", 0) == VERSION and state.has("party") and state.has("run") \
		and not state["run"].get("map", {}).is_empty() and _sound_shape(state)


# 読み込んでも止まらない形か（前の版のセーブを直したあとの確かめにも使う）。
static func _sound_shape(state: Dictionary) -> bool:
	if not state["party"] is Array or not state["run"] is Dictionary:
		return false
	for packed in state["party"]:
		if not packed is Dictionary or not MercTypes.TYPES.has(String(packed.get("type_id", ""))) or not packed.has("name"):
			return false
	var map = state["run"].get("map", {})
	if not map is Dictionary or not map.get("rows", null) is Array or (map["rows"] as Array).is_empty() or not map.get("boss", null) is Dictionary:
		return false
	for row in map["rows"]:
		if not row is Array:
			return false
		for node in row:
			if not node is Dictionary or not node.has("kind") or not node.has("row") or not node.has("col"):
				return false
	return true




static func load_game() -> String:
	var state:= _read()
	if state.is_empty():
		return ""
	Run.reset()
	Run.restore(state["run"])
	var party: Array[Merc] = []
	for packed in state["party"]:
		party.append(unpack_merc(packed))
	Battle.party = party

	DragonEgg.refit_loaded(party)

	DeadBand.sync_body(party)

	for merc in party:
		strip_unwearable(merc)
	Battle.stage = state["stage"]
	Battle.dev_variant = -1
	var eligible: Array[Merc] = []
	for index in state.get("eligible", []):
		if index >= 0 and index < party.size():
			eligible.append(party[index])
	Run.eligible = eligible
	var camp: Dictionary = state.get("camp", {}).duplicate()
	if camp.has("recruits"):
		camp["recruits"] = camp["recruits"].map(func(packed): return unpack_merc(packed) if packed != null else null)
	Run.camp_state = camp
	Run.pending_event = _unpack_event(state.get("event", {}), party)
	var provisions:= []
	for packed in state.get("provisions", []):
		var offer: Dictionary = packed.duplicate()
		if offer.has("recruit"):
			offer["recruit"] = unpack_merc(offer["recruit"])
		if offer.has("target"):
			offer["target"] = party[clampi(offer["target"], 0, party.size() - 1)]
		provisions.append(offer)
	Run.provisions = provisions
	if Daily.on():
		Daily.reseed_after_save(state["phase"])
	if state["phase"] in ["camp", "map"]:
		return state["phase"]
	return "event" if not Run.pending_event.is_empty() else "battle"





static func strip_unwearable(merc: Merc) -> bool:
	var moved:= false
	var weapon_id:= merc.weapon
	if weapon_id != "" and not merc.can_wear(weapon_id) and not merc.gear_locked(Equipment.WEAPON) and merc.heir < 0:
		merc.unequip(Equipment.WEAPON)
		Repair.stash_put(weapon_id)
		moved = true
	var id:= merc.armor_item
	if id == "" or merc.can_wear(id) or merc.gear_locked(Equipment.ARMOR) or merc.armor_heir >= 0:
		return moved
	merc.unequip(Equipment.ARMOR)
	Repair.stash_put(id, merc.last_wear)
	return true



static func pack_merc(merc: Merc) -> Dictionary:
	var packed:= { "type_id": merc.type_id, "name": merc.display_name }

	Chatter.mood_of(merc)
	for key in MERC_KEYS:
		packed[key] = merc.get(key)
	return packed



static func unpack_merc(packed: Dictionary) -> Merc:
	var merc:= Merc.new(packed["type_id"], packed["name"])

	for key in MERC_KEYS:
		if packed.has(key):
			merc.set(key, packed[key])
	for key in merc.fittings:
		if String(merc.fittings[key]) == "card_case":
			merc.fittings[key] = "clasp"

	if not packed.has("gear_form"):
		_adopt_two_slots(merc)

	if merc.personality == "":
		merc.personality = Chatter.decide(merc, Chatter.name_roll(merc))

	_drop_lost_cards(merc)

	replace_old_perks(merc)

	DeadBand.keep_old_tier_cards(merc)
	merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
	merc.hp = clampi(packed.get("hp", merc.max_hp), 0, merc.max_hp)
	merc._refresh_cards()
	merc.set_look(merc.look)

	merc.settle_cap_watch()
	return merc



static func replace_old_perks(merc: Merc) -> void:
	var now: Array = []
	for id in merc.perks:
		var new_id: String = Perks.REPLACED.get(String(id), String(id))
		if new_id not in now:
			now.append(new_id)
	merc.perks = now
	for key in merc.offers.keys():
		var offer = merc.offers[key]
		if String(key).begins_with("perk:") and offer is Array and offer.any(func(id): return Perks.REPLACED.has(String(id))):
			merc.offers.erase(key)




static func _drop_lost_cards(merc: Merc) -> void:
	var now_ids:= func(ids: Array) -> Array:
		var kept:= []
		for id in ids:
			var now:= Remake.current_id(String(id))
			if now != "":
				kept.append(now)
		return kept
	merc.picked_cards = now_ids.call(merc.picked_cards)
	merc.learned = now_ids.call(merc.learned)
	merc.pruned = merc.pruned.filter(func(card_path): return ResourceLoader.exists(String(card_path)))
	merc.innate_cards = merc.innate_cards.filter(func(card_path): return ResourceLoader.exists(String(card_path)))
	merc.keepsakes = merc.keepsakes.filter(func(kept): return kept is Dictionary and ResourceLoader.exists(String(kept.get("path", ""))))
	for key in merc.offers.keys():
		var offer = merc.offers[key]
		if not Paths.PATHS.has(String(key).get_slice(":", 0)) or not offer is Array:
			continue
		if offer.any(func(id): return Remake.current_id(String(id)) != String(id)):
			merc.offers.erase(key)






static func _adopt_two_slots(merc: Merc) -> void:
	var held: Array = []
	for id in [merc.weapon, merc.armor_item]:
		if id != "" and id not in held and Equipment.ITEMS.has(id):
			held.append(id)
	var old_heir:= merc.heir
	merc.weapon = ""
	merc.armor_item = ""
	merc.heir = -1
	merc.armor_heir = -1
	for id in held:
		var slot: String = Equipment.ITEMS[id]["slot"]
		if merc.slot_item(slot) == "":
			if slot == Equipment.ARMOR:
				merc.armor_item = id
			else:
				merc.weapon = id
			merc.set_heir(slot, old_heir)
	if "lone_gear" in held and merc.weapon == "":
		merc.weapon = "lone_blade"
	var old_lost: int = maxi(merc.armor_lost, 0)
	merc.armor_wear = mini(old_lost, merc.gear_armor())
	merc.armor_lost = old_lost - merc.armor_wear
	merc.fit_armor_lost()
	merc.gear_form = 234



static func _pack_event(context: Dictionary) -> Dictionary:
	if context.is_empty():
		return {}
	var packed:= {}
	for key in context:
		var value = context[key]
		if key in ["party", "p", "q", "h", "card"]:
			continue
		if value is Merc:

			var index:= Battle.party.find(value)
			packed[key] = { "_merc": index } if index >= 0 else { "_new": pack_merc(value) }
		elif value is Array and not value.is_empty() and value[0] is Merc:
			packed[key] = { "_news": value.map(func(merc): return pack_merc(merc)) }
		else:
			packed[key] = _pack_nested(value)
	return packed




static func _pack_nested(value: Variant) -> Variant:
	if value is Merc:
		var index:= Battle.party.find(value)
		return { "_merc": index } if index >= 0 else { "_new": pack_merc(value) }
	if not _has_merc(value):
		return value
	if value is Array:
		return value.map(func(one): return _pack_nested(one))
	var out:= {}
	for inner in value:
		out[inner] = _pack_nested(value[inner])
	return out


static func _has_merc(value: Variant) -> bool:
	if value is Merc:
		return true
	if value is Array:
		return value.any(func(one): return _has_merc(one))
	if value is Dictionary:
		return value.values().any(func(one): return _has_merc(one))
	return false



static func _unpack_nested(value: Variant, party: Array) -> Variant:
	if value is Dictionary:
		if value.has("_merc") and value.size() == 1:
			return party[clampi(int(value["_merc"]), 0, party.size() - 1)] if not party.is_empty() else null
		if value.has("_new") and value.size() == 1:
			return unpack_merc(value["_new"])
		if not _has_packed(value):
			return value
		var out:= {}
		for inner in value:
			out[inner] = _unpack_nested(value[inner], party)
		return out
	if value is Array and _has_packed(value):
		return value.map(func(one): return _unpack_nested(one, party))
	return value


static func _has_packed(value: Variant) -> bool:
	if value is Dictionary:
		if (value.has("_merc") or value.has("_new")) and value.size() == 1:
			return true
		return value.values().any(func(one): return _has_packed(one))
	if value is Array:
		return value.any(func(one): return _has_packed(one))
	return false


static func _unpack_event(packed: Dictionary, party: Array) -> Dictionary:
	if packed.is_empty():
		return {}
	var context:= { "party": party }
	for key in packed:
		var value = packed[key]
		if value is Dictionary and value.has("_merc"):
			context[key] = party[clampi(value["_merc"], 0, party.size() - 1)]
		elif value is Dictionary and value.has("_new"):
			context[key] = unpack_merc(value["_new"])
		elif value is Dictionary and value.has("_news"):
			context[key] = value["_news"].map(func(one): return unpack_merc(one))
		else:
			context[key] = _unpack_nested(value, party)
	return context
