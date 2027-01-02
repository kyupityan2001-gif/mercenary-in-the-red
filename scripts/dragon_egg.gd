class_name DragonEgg
extends RefCounted










const Battle:= preload("res://scripts/battle.gd")

const ORIGIN:= "egg_bearers"
const KINDS:= ["fire", "poison", "steel"]
const FULL_WARMTH:= 100
const WIN_WARMTH:= 5
const CAMP_WARMTH:= 15
const STONE_WARMTH:= 20
const STONE_PRICE:= 20

const BREAK_WOUNDS:= 3


const EGG_HP:= 30
const WARM_HEAL:= 10
const THIEF_HIT:= 6
const WOUND_HP:= 10

const DESPAIR:= 2

const THIEVES_MIN:= 2
const THIEVES_MAX:= 3
const THIEF_CHANCE:= 45
const DRAKE_CHANCE:= 34
const THIEF_TYPE:= "egg_thief"
const DRAKE_TYPE:= "egg_drake"



const STAGE_FOOD:= [0, 5, 11, 18, 26]
const WIN_FOOD:= 1



const STAGE_TYPES:= ["drj_hatchling", "drj_whelp", "drj_young", "drj_young_big", "drj_wyvern"]

const PATH_ID:= "dragon"

const FOOD_KINDS:= ["meat", "poison", "steel", "fire"]
const FOOD_CARDS:= { "meat": "dr_crush", "poison": "dr_venom_breath", "steel": "dr_scale_guard", "fire": "dr_fire_breath" }

const KIND_CARDS:= { "fire": "dr_fire_sweep", "poison": "dr_poison_spread", "steel": "dr_steel_stand" }

const BASE_CARDS:= { "dr_bite": 2, "dr_wing": 1, "dr_scale": 1 }

const SKY_CARD:= "dr_sky_dive"

const ROAR_CARD:= "dr_roar"
const ULTIMATE_CARDS:= { "fire": "dr_inferno", "poison": "dr_rot_breath", "steel": "dr_steel_scales" }

const SPREAD_EXTRA:= 2

const STAND_THORNS:= 4
const SCALES_ARMOR:= 10
const SCALES_STURDY:= 2

const BLOOD_VULNERABLE:= 1
const POISON_BLOOD:= 2

const SCALE_ARMOR:= [6, 10, 15]

static var grew_note:= ""

const POISON_GOODS:= ["tr_herb"]
const STEEL_GOODS:= ["tr_scrap"]
const MEAT_GOODS:= ["tr_fur"]

const ANGRY_STRENGTH:= 3

const PERSUADE_PERCENT:= 50
const FIGHT:= "fight"
const PERSUADE:= "persuade"
const EGG_COLOR:= Color(0.95, 0.75, 0.45)
const KIND_COLORS:= { "fire": Color(1.0, 0.55, 0.35), "poison": Color(0.55, 0.85, 0.4), "steel": Color(0.7, 0.78, 0.9) }


static func active() -> bool:
	return not Run.egg.is_empty()



static func carrying() -> bool:
	return active() and not Run.egg.get("hatched", false) and not Run.egg.get("broken", false)


static func is_dragon(merc: Combatant) -> bool:
	return merc is Merc and String(merc.kin).begins_with("dragon_")



static func dragon(party: Array = Battle.party) -> Merc:
	for merc in party:
		if is_dragon(merc):
			return merc
	return null


static func start(origin: String) -> void:
	Run.egg = {}
	if origin != ORIGIN:
		return
	Run.egg = { "warmth": 0, "wounds": 0, "broken": false, "despair_act": -1, "feeds": { "fire": 0, "poison": 0, "steel": 0 },
		"hatched": false, "kind": "", "food": 0, "learned": [], "thieves_left": 0, "thief_act": -1, "warmed_at": "",
		"scene": "", "slayer": false, "dragon_name": "", "hp": EGG_HP }



static func cargo_slots() -> int:
	return 1 if carrying() else 0





static func roll_thief(contract: Dictionary) -> String:
	if not carrying() or contract.is_empty() or contract.has("boss") or contract.has("endless") or contract.has("town_duel") or contract.has("defend"):
		return ""
	if int(Run.egg.get("thief_act", -1)) != Run.act:
		Run.egg["thief_act"] = Run.act
		Run.egg["thieves_left"] = QUICK_THIEVES if Run.quick else THIEVES_MIN + randi() % (THIEVES_MAX - THIEVES_MIN + 1)
	if int(Run.egg.get("thieves_left", 0)) <= 0 or randi() % 100 >= THIEF_CHANCE:
		return ""
	Run.egg["thieves_left"] = int(Run.egg["thieves_left"]) - 1
	return DRAKE_TYPE if randi() % 100 < DRAKE_CHANCE else THIEF_TYPE


static func is_thief(enemy: Enemy) -> bool:
	return enemy != null and enemy.type_id in [THIEF_TYPE, DRAKE_TYPE]



static func egg_hp() -> int:
	if not active() or Run.egg.get("broken", false):
		return 0
	return clampi(int(Run.egg.get("hp", EGG_HP - WOUND_HP * int(Run.egg.get("wounds", 0)))), 0, EGG_HP)



static func set_egg_hp(value: int) -> String:
	if not carrying():
		return ""
	Run.egg["hp"] = clampi(value, 0, EGG_HP)
	if int(Run.egg["hp"]) > 0:
		return ""
	Run.egg["broken"] = true
	Run.egg["despair_act"] = Run.act
	return L.t("egg.broken")



static func hurt_egg(amount: int) -> String:
	return set_egg_hp(egg_hp() - amount)



static func heal_egg(amount: int) -> void:
	if carrying():
		Run.egg["hp"] = mini(egg_hp() + amount, EGG_HP)



static func wound() -> String:
	return hurt_egg(THIEF_HIT)



static func egg_image() -> String:
	var at:= egg_hp()
	return "res://images/egg_%d.png" % (0 if at > EGG_HP * 2 / 3 else (1 if at > EGG_HP / 3 else 2))



static func make_unit() -> Merc:
	var unit:= Merc.new("peasant", L.t("egg.unit.name"))
	unit.display_name = L.t("egg.unit.name")
	unit.dragon_egg = true
	unit.escort = true
	unit.traits = []
	unit.max_hp = EGG_HP
	unit.hp = egg_hp()
	unit.armor = 0
	unit.cards = {}
	unit.image = load(egg_image())
	unit.image_size = Vector2(120, 144)
	return unit



static func despair() -> bool:
	return active() and int(Run.egg.get("despair_act", -1)) == Run.act




static func warmth() -> int:
	return int(Run.egg.get("warmth", 0))


static func add_warmth(amount: int, feed: String = "") -> void:
	if not carrying():
		return
	Run.egg["warmth"] = mini(warmth() + amount, FULL_WARMTH)
	if feed in KINDS:
		Run.egg["feeds"][feed] = int(Run.egg["feeds"].get(feed, 0)) + 1




static func after_win(party: Array = Battle.party) -> Array:
	add_warmth(win_warmth())
	var merc:= dragon(party)
	if merc == null or not active():
		return []
	Run.egg["food"] = food() + win_food()
	settle_kind()
	if needs_grow(merc):
		grow(merc)
		var said:= grew_note
		grew_note = ""
		return [said]
	return []



static func can_warm(stay: String) -> bool:
	return carrying() and (warmth() < FULL_WARMTH or egg_hp() < EGG_HP) and String(Run.egg.get("warmed_at", "")) != stay


static func warm(stay: String) -> void:
	if not can_warm(stay):
		return
	Run.egg["warmed_at"] = stay
	add_warmth(camp_warmth(), "fire")

	heal_egg(WARM_HEAL)



static func buy_stone() -> bool:
	if Run.gold < STONE_PRICE or (not carrying() and dragon() == null):
		return false
	Run.spend("other", STONE_PRICE)
	if carrying():
		add_warmth(stone_warmth(), "fire")
	else:
		feed_dragon("fire")
	return true



# 毒か鋼を 3つ食べさせると、そちらの竜になる（両方 3つ以上なら多いほう。同じなら後から 3つに届いたほう＝毒を先に見る）。
# どちらも足りなければ炎
const KIND_NEED:= 3
# クイックモードは戦闘が少ないので、早く育ち、卵狙いも少ない
const QUICK_KIND_NEED:= 2
# クイックは戦闘が少ない（1枚目で 2〜4回）ので、温もりは 2倍。中ボスの前にかえる
const QUICK_WARMTH_TIMES:= 2
const QUICK_WIN_FOOD:= 3
const QUICK_FEED_TIMES:= 2
const QUICK_THIEVES:= 1


static func kind_need() -> int:
	return QUICK_KIND_NEED if Run.quick else KIND_NEED


static func win_warmth() -> int:
	return WIN_WARMTH * (QUICK_WARMTH_TIMES if Run.quick else 1)


static func camp_warmth() -> int:
	return CAMP_WARMTH * (QUICK_WARMTH_TIMES if Run.quick else 1)


static func stone_warmth() -> int:
	return STONE_WARMTH * (QUICK_WARMTH_TIMES if Run.quick else 1)


static func win_food() -> int:
	return QUICK_WIN_FOOD if Run.quick else WIN_FOOD

static func leaning() -> String:
	var feeds: Dictionary = Run.egg.get("feeds2", {})
	var best:= "fire"
	var best_n:= 0
	for kind in ["poison", "steel"]:
		var n:= int(feeds.get(kind, 0))
		if n >= kind_need() and n > best_n:
			best = kind
			best_n = n
	return best


static func kind_progress() -> String:
	var feeds: Dictionary = Run.egg.get("feeds2", {})
	return L.t("egg.panel.kind_progress", { "poison": mini(int(feeds.get("poison", 0)), kind_need()), "steel": mini(int(feeds.get("steel", 0)), kind_need()), "need": kind_need() })



static func leaning_text() -> String:
	var feeds: Dictionary = Run.egg.get("feeds", {})
	if KINDS.all(func(kind): return int(feeds.get(kind, 0)) == 0):
		return ""
	return L.t("egg.leaning." + leaning())



static func good_kind(good_id: String) -> String:
	if good_id in POISON_GOODS:
		return "poison"
	if good_id in STEEL_GOODS:
		return "steel"
	if good_id in MEAT_GOODS:
		return "meat"
	return ""



static func egg_food(good_id: String) -> bool:
	return good_kind(good_id) in ["poison", "steel"]



static func give_cargo_to_egg(index: int) -> bool:
	if not carrying() or index < 0 or index >= Run.cargo.size():
		return false
	var good_id: String = _cargo_id(Run.cargo[index])
	if not egg_food(good_id):
		return false
	Run.cargo.remove_at(index)
	Run.egg["feeds"][good_kind(good_id)] = int(Run.egg["feeds"].get(good_kind(good_id), 0)) + 1
	return true



static func give_armor_to_egg(stash_index: int) -> bool:
	if not carrying() or stash_index < 0 or stash_index >= Run.stash.size():
		return false
	var kind:= gear_kind(Run.stash[stash_index])
	if kind == "":
		return false
	Run.stash.remove_at(stash_index)
	Run.egg["feeds"][kind] = int(Run.egg["feeds"].get(kind, 0)) + 1
	return true


# 毒の含まれた仕込みを卵に与える（毒がたまる）
static func give_fitting_to_egg(index: int) -> bool:
	if not carrying() or index < 0 or index >= Run.fittings.size() or not poison_fitting(Run.fittings[index]):
		return false
	Run.fittings.remove_at(index)
	Run.egg["feeds"]["poison"] = int(Run.egg["feeds"].get("poison", 0)) + 1
	return true


# 中身に「毒」が入っているか（キーや値に poison を含む）
static func _has_poison(value) -> bool:
	if value is Dictionary:
		for key in value:
			if String(key).contains("poison") or _has_poison(value[key]):
				return true
	elif value is Array:
		for one in value:
			if _has_poison(one):
				return true
	elif value is String:
		return value == "poison" or value.contains("poison")
	return false


# 装備が竜の何になるか：毒の入った装備は毒、ほかの鎧は鋼。それ以外は食べない
static func gear_kind(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS.get(id, {})
	if item.is_empty() or Equipment.bound(id):
		return ""
	var data:= item.duplicate()
	data.erase("name")
	data.erase("flavor")
	data.erase("perk_text")
	if _has_poison(data):
		return "poison"
	return "steel" if item.get("slot", "") == Equipment.ARMOR else ""


# 仕込みは効き目が中身に書いてあるので、効き目の文（元の言葉）に「毒」があるかで見る
static func poison_fitting(id: String) -> bool:
	var data: Dictionary = Fittings.FITTINGS.get(id, {})
	if data.is_empty():
		return false
	var text:= L.text_in(L.SOURCE, String(data.get("text", "")))
	var regex:= RegEx.create_from_string("毒\\s?[0-9０-９]|毒を")
	return id.contains("poison") or regex.search(text) != null


static func _cargo_id(entry) -> String:
	return String(entry.get("id", "")) if entry is Dictionary else String(entry)





static func hatch_due() -> bool:
	return carrying() and (warmth() >= FULL_WARMTH or Run.act >= 2)



static func hatch(party: Array = Battle.party) -> Merc:
	if not carrying():
		return null
	# 卵が★1。かえると★2の子竜で、まだ種類は無い。★2のあいだに食べた物で、★3になるときに種類が決まる
	var kind:= ""
	Run.egg["hatched"] = true
	Run.egg["kind"] = kind
	Run.egg["feeds2"] = {}
	Run.egg["food"] = maxi(food(), int(STAGE_FOOD[1]))
	var merc:= Merc.new(STAGE_TYPES[1], name_of(kind, 2))
	Run.egg["dragon_name"] = merc.display_name
	merc.set_kin(kin_of(kind, 2))
	merc.history["joined"] = L.t("egg.joined")
	merc.hp = merc.max_hp
	party.append(merc)
	return merc



static func kin_of(kind: String, stage: int) -> String:
	if kind == "":
		return "dragon_young_star2"
	return "dragon_%s_star%d" % [kind, clampi(stage, 1, STAGE_FOOD.size())]


# ★3 になったのに種類が決まっていなければ、★2のあいだに食べた物で決める
static func settle_kind() -> void:
	if String(Run.egg.get("kind", "fire")) == "" and stage() >= 3:
		Run.egg["kind"] = leaning()



static func form(at: int = -1) -> int:
	if at < 0:
		at = stage()
	return 1 if at <= 2 else (2 if at <= 4 else 3)




static func name_of(kind: String, at: int) -> String:
	if kind == "":
		return L.t("egg.dragon_name.none")
	var shape:= form(at)
	return L.t("egg.dragon_name." + kind) if shape <= 1 else L.t("egg.dragon_name.%s_%d" % [kind, shape])


static func food() -> int:
	return int(Run.egg.get("food", 0))



static func stage(amount: int = -1) -> int:
	if amount < 0:
		amount = food()
	var at:= 1
	for i in STAGE_FOOD.size():
		if amount >= int(STAGE_FOOD[i]):
			at = i + 1
	return at


static func food_to_next() -> int:
	var now:= stage()
	return int(STAGE_FOOD[now]) - food() if now < STAGE_FOOD.size() else 0



static func feed_dragon(kind: String) -> String:
	var merc:= dragon()
	if merc == null:
		return ""
	Run.egg["food"] = food() + feed_amount(kind)
	if String(Run.egg.get("kind", "fire")) == "" and kind in ["poison", "steel"]:
		var feeds2: Dictionary = Run.egg.get("feeds2", {})
		feeds2[kind] = int(feeds2.get(kind, 0)) + 1
		Run.egg["feeds2"] = feeds2
	settle_kind()
	var learned: Array = Run.egg.get("learned", [])
	var new_card:= ""
	if kind in FOOD_KINDS and kind not in learned:
		learned.append(kind)
		Run.egg["learned"] = learned
		new_card = FOOD_CARDS[kind]
	if needs_grow(merc):
		grow(merc)
	else:
		merc.refresh_cards()
	return new_card




static func needs_grow(merc: Merc) -> bool:
	return merc != null and (merc.type_id != String(STAGE_TYPES[stage() - 1]) or merc.kin != kin_of(String(Run.egg.get("kind", "fire")), stage()))



static func refit_loaded(party: Array = Battle.party) -> void:
	var merc:= dragon(party)
	if merc == null or not active() or not Run.egg.get("hatched", false):
		return
	settle_kind()
	if needs_grow(merc):
		grow(merc)
		grew_note = ""



static func grow(merc: Merc) -> void:
	var at:= stage()
	var type_id: String = STAGE_TYPES[at - 1]
	var grown: bool = MercTypes.TYPES.has(merc.type_id) and int(MercTypes.TYPES[merc.type_id]["tier"]) < at
	if merc.type_id != type_id:
		merc._apply_type(type_id)
	var kind:= String(Run.egg.get("kind", "fire"))
	merc.set_kin(kin_of(kind, at))

	var old_name:= merc.display_name
	var new_name:= name_of(kind, at)

	if bool(merc.history.get("renamed", false)):
		new_name = old_name
	if old_name != new_name:
		merc.display_name = new_name
		Run.egg["dragon_name"] = new_name
		grew_note = L.t("egg.grew", { "old": MercTypes.shown_name(old_name), "name": MercTypes.shown_name(new_name) })
	elif grown:

		grew_note = L.t("egg.grew_star", { "name": MercTypes.shown_name(new_name), "tier": at })
	merc.refresh_cards()



static func dragon_cards() -> Dictionary:
	var cards:= {}
	for id in BASE_CARDS:
		cards["res://cards/%s.tres" % id] = BASE_CARDS[id]
	var kind:= String(Run.egg.get("kind", "fire"))
	if KIND_CARDS.has(kind):
		cards["res://cards/%s.tres" % KIND_CARDS[kind]] = 1
	for food_kind in Run.egg.get("learned", []):
		if FOOD_CARDS.has(food_kind):
			cards["res://cards/%s.tres" % FOOD_CARDS[food_kind]] = 1

	if form() >= 2:
		cards["res://cards/%s.tres" % ROAR_CARD] = 1
	if form() >= 3:
		cards["res://cards/%s.tres" % SKY_CARD] = 1
		if ULTIMATE_CARDS.has(kind):
			cards["res://cards/%s.tres" % ULTIMATE_CARDS[kind]] = 1
	return cards





static func dragon_kind(merc: Combatant) -> String:
	return String(Run.egg.get("kind", "")) if is_dragon(merc) and active() else ""



static func scale_armor(merc: Combatant) -> int:
	if dragon_kind(merc) != "steel":
		return 0
	return int(SCALE_ARMOR[form() - 1])



static func trait_line(kind: String = "") -> String:
	if kind == "":
		kind = String(Run.egg.get("kind", "fire"))
	if kind == "":
		return L.t("egg.trait.none")
	return L.t("egg.trait." + kind, { "n": BLOOD_VULNERABLE, "poison": POISON_BLOOD, "armor": SCALE_ARMOR[form() - 1] })



static func food_list() -> Array:
	var list:= []
	for i in Run.cargo.size():
		var good_id:= _cargo_id(Run.cargo[i])
		list.append({ "label": Trade.good_name(good_id), "kind": good_kind(good_id) if good_kind(good_id) != "" else "goods", "from": "cargo", "index": i, "id": good_id })
	for i in Run.goods.size():
		if Goods.GOODS.get(String(Run.goods[i]), {}).get("side", "") == "beast":
			list.append({ "label": Goods.good_name(String(Run.goods[i])), "kind": "meat", "from": "goods", "index": i, "id": String(Run.goods[i]) })
	for i in Run.stash.size():
		var item_id: String = Run.stash[i]
		if Equipment.ITEMS.has(item_id) and not Equipment.bound(item_id):
			var kind:= gear_kind(item_id)
			list.append({ "label": Equipment.item_name(item_id), "kind": kind if kind != "" else "goods", "from": "stash", "index": i, "id": item_id })
	for i in Run.fittings.size():
		var fit_id: String = Run.fittings[i]
		if poison_fitting(fit_id):
			list.append({ "label": Fittings.fitting_name(fit_id), "kind": "poison", "from": "fitting", "index": i, "id": fit_id })
	return list





const STONE_ID:= "fire_stone"

const BAR_TOP:= 30



static func feed_amount(kind: String) -> int:
	return (2 if kind == "meat" else 1) * (QUICK_FEED_TIMES if Run.quick else 1)



static func shelf(with_stone: bool = false) -> Array:
	var tiles:= []
	if with_stone:
		tiles.append({ "key": "stone", "label": L.t("egg.feed.stone_name"), "kind": "fire", "from": "stone", "id": STONE_ID, "count": 1,
			"entry": { "from": "stone", "kind": "fire", "id": STONE_ID } })
	var by_key:= {}
	for one in food_list():
		var key:= "%s:%s" % [one["from"], one["id"]]
		if by_key.has(key):
			by_key[key]["count"] = int(by_key[key]["count"]) + 1
			continue
		var tile:= { "key": key, "label": one["label"], "kind": one["kind"], "from": one["from"], "id": one["id"], "count": 1, "entry": one }
		by_key[key] = tile
		tiles.append(tile)
	return tiles



static func new_kind(kind: String) -> bool:
	return kind in FOOD_KINDS and kind not in Run.egg.get("learned", [])



static func after_line(kind: String) -> String:
	var now:= food()
	var after:= now + feed_amount(kind)
	var line:= L.t("egg.feed.after", { "from": now, "to": after })
	var star_after:= stage(after)
	if star_after > stage(now):
		var kind_now:= String(Run.egg.get("kind", "fire"))
		if form(star_after) > form(stage(now)):
			line += L.t("egg.feed.after_form", { "tier": star_after, "name": MercTypes.shown_name(name_of(kind_now, star_after)) })
		else:
			line += L.t("egg.feed.after_star", { "tier": star_after })
	return line



static func feed_tile(tile: Dictionary) -> String:
	if String(tile.get("from", "")) == "stone":
		var learned_before: Array = Run.egg.get("learned", []).duplicate()
		if not buy_stone():
			return ""
		return FOOD_CARDS["fire"] if "fire" not in learned_before and "fire" in Run.egg.get("learned", []) else ""
	return feed(tile.get("entry", {}))



static func feed(entry: Dictionary) -> String:
	var index:= int(entry.get("index", -1))
	match String(entry.get("from", "")):
		"cargo":
			if index < 0 or index >= Run.cargo.size():
				return ""
			Run.cargo.remove_at(index)
		"goods":
			if index < 0 or index >= Run.goods.size():
				return ""
			Run.goods.remove_at(index)
		"stash":
			if index < 0 or index >= Run.stash.size():
				return ""
			Run.stash.remove_at(index)
		"fitting":
			if index < 0 or index >= Run.fittings.size():
				return ""
			Run.fittings.remove_at(index)
		_:
			return ""
	return feed_dragon(String(entry.get("kind", "goods")))



static func auto_tend(stay: String) -> void:
	if carrying():
		warm(stay)
	elif dragon() != null:
		var list:= food_list()
		if not list.is_empty():
			feed(list[0])





static func mother_angry() -> bool:
	return active() and (Run.egg.get("broken", false) or (Run.egg.get("hatched", false) and dragon() == null))



static func scene_due() -> bool:
	return active() and Run.act == 2 and String(Run.egg.get("scene", "")) == "" and dragon() != null and form() >= 2 and WorldMap.rows_to_boss() <= 1


static func persuading() -> bool:
	return active() and String(Run.egg.get("scene", "")) == PERSUADE and dragon() != null



static func ending_line() -> String:
	if not active():
		return ""
	if String(Run.egg.get("scene", "")) == PERSUADE and Run.egg.get("persuaded", false):
		return L.t("egg.ending.persuade", { "name": MercTypes.shown_name(String(Run.egg.get("dragon_name", ""))) })
	if Run.egg.get("slayer", false):
		return L.t("egg.ending.slayer", { "name": MercTypes.shown_name(String(Run.egg.get("dragon_name", ""))) })
	return ""
