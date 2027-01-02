class_name Merc
extends Combatant

# 賭け試合・友人戦で、相手の団（ゴースト）に置かれた火薬樽と罠（足もとの絵にも出る）。戦闘の始めに空にする
var barrel: Dictionary = {}
var traps: Array = []




var type_id: String

var job_name: String:
	get:


		if undead and int(history.get("giant", 0)) > 0:
			return L.t("r487.giant.job", { "size": int(history.get("giant", 0)) })

		if DeadBand.is_kind_bone(self):
			return DeadBand.kind_name(String(history["bone_kind"]))
		return MercTypes.job_name(type_id)

var tier: int

var image: Texture2D:
	set(value):
		image = DeadBand.kind_image(self, value) if not history.is_empty() else value

var image_size: Vector2

var cards: Dictionary



var traits: Array = []

var look:= 0

var epithet:= ""

var kills:= 0
var unhurt_streak:= 0

var first_kills:= 0
var rear_streak:= 0
var broke_streak:= 0

var background:= ""

var trait_id: String:
	get:
		return traits[0] if not traits.is_empty() else ""
	set(value):
		traits = [value] if value != "" else []


var technique:= ""
# 前の団の形見：ほかの傭兵が使っていた必殺技（自分の必殺技とは別に 1枚持てる）
var heir_tech:= ""

var path:= ""

var picked_cards: Array = []

var perks: Array = []

var learned: Array = []

var wounds:= 0

var nightmares:= 0

var burdens:= 0
var dreads:= 0
var bonds:= 0

var junk:= {}

var innate_cards: Array = []

var armor_boost:= 0

var oath_mate:= ""
var oath_strength:= 0

var escort:= false

var dragon_egg:= false

var pruned: Array = []

var keepsakes: Array = []

const MIN_CARDS:= 3

var offers: Dictionary = {}


var armor_item:= ""

var bonus_max_hp:= 0
var bonus_wage:= 0

var battles_survived:= 0

var merit:= 0


var merit_taken:= 0

# 遺志を継ぐ者：倒れた★3以上の傭兵の名前（名前の横に印が付く）と、雇ったときに受け取る戦功
var will_of:= ""
var will_merit:= 0

var slain_by:= ""

var started_tier:= 0

var old_guard:= {}

var keystone:= false

var notable:= ""

# 戦役で連れてきた、待機所の傭兵の名簿の番号（data/ui2/recruits.json の id）
var recruit:= ""

var proven:= false

var fled_shame:= 0


var personality:= ""

var memories: Array = []



const SECOND_FITTING:= "#2"
const RECRUIT_IMAGE:= "res://images/recruits/%s.png"

const BONE_TINT:= Color(0.86, 0.86, 0.74)

func portrait_tint() -> Color:
	return BONE_TINT if undead and kin != "skeleton" else Color.WHITE


const WOUND_CARD:= "res://cards/old_wound.tres"
const NIGHTMARE_CARD:= "res://cards/nightmare.tres"
const BURDEN_CARD:= "res://cards/heavy_load.tres"
const DREAD_CARD:= "res://cards/dread.tres"
const BOND_CARD:= "res://cards/debt_bond.tres"

const BREATH_CARD:= "res://cards/breath_song.tres"


static var innate_armor_enabled:= true






var history:= {}


func _init(p_type_id: String, personal_name: String) -> void:
	super(personal_name, MercTypes.TYPES[p_type_id]["max_hp"])
	_apply_type(p_type_id)
	started_tier = tier
	history = { "joined": "", "type_id": type_id, "job": job_name, "tier": tier, "hp": max_hp,
		"leaders": 0, "elites": 0, "dealt": 0, "guarded": 0 }



func add_history(key: String, amount: int) -> void:
	history[key] = history.get(key, 0) + amount

	if key == "dealt":
		Hearth.note_hit(self, amount)



func growth_text() -> String:
	return L.t("merc.growth", { "from": _first_job(), "from_stars": "★".repeat(history.get("tier", tier)),
		"from_hp": history.get("hp", max_hp), "job": job_name, "stars": "★".repeat(tier), "hp": max_hp })



func _first_job() -> String:
	var first:= String(history.get("type_id", ""))
	return MercTypes.job_name(first) if MercTypes.TYPES.has(first) else history.get("job", job_name)



func journey_entry() -> Dictionary:
	return { "name": called(), "from_type": history.get("type_id", type_id), "from_job": _first_job(),
		"from_tier": history.get("tier", tier), "from_hp": history.get("hp", max_hp), "joined": history.get("joined", ""),
		"type_id": type_id, "job": job_name, "tier": tier, "hp": max_hp, "look": look,
		"survived": battles_survived, "kills": kills, "leaders": history.get("leaders", 0), "elites": history.get("elites", 0),

		"changes": Array(history.get("changes", [])).duplicate(true) }



func _apply_type(p_type_id: String) -> void:
	var type: Dictionary = MercTypes.TYPES[p_type_id]

	var new_max: int = type_max_hp(p_type_id) + bonus_max_hp
	hp = clampi(hp + new_max - max_hp, 0, new_max)
	max_hp = new_max
	type_id = p_type_id
	tier = type["tier"]
	image = load(_image_file())
	image_size = type["size"]
	_refresh_cards()



func type_max_hp(p_type_id: String = "") -> int:
	var base: int = MercTypes.TYPES[p_type_id if p_type_id != "" else type_id]["max_hp"]


	base = base * kin_hp_percent(kin) / 100
	# 死者の団：序盤の骸骨（★1・★2）は HP 1.5倍（序盤が越えにくかったので）
	if kin == "skeleton" and int(MercTypes.TYPES[p_type_id if p_type_id != "" else type_id]["tier"]) <= EARLY_BONE_TIER:
		base = base * EARLY_BONE_HP_PERCENT / 100

	base = base * crown_hp_percent() / 100
	# デイリー「背水の陣」：最大HP は 3分の2（昇進・途中の加入でも同じように掛かる）
	if Daily.rule("last_stand"):
		base = (base * 2 + 2) / 3

	var total: int = DeadBand.kind_hp(self, base * Notables.stat(self, "max_hp_percent", 100) / 100 * (100 - mini(gear_stat("max_hp_cut"), 90)) / 100)
	# 頑丈・病弱：固定の分は bonus_max_hp に入っているので、割合で増えた分だけをここで足す（昇進のたびに計算し直される）
	return total + Traits.scaled_sum(traits, "max_hp", total) - trait_stat("max_hp")



func gear_hp_cut() -> int:
	var raw: int = MercTypes.TYPES[type_id]["max_hp"] * kin_hp_percent(kin) / 100 * crown_hp_percent() / 100 * Notables.stat(self, "max_hp_percent", 100) / 100
	return raw - raw * (100 - mini(gear_stat("max_hp_cut"), 90)) / 100




func refit_max_hp(cut_before: int) -> void:
	var change: int = cut_before - gear_hp_cut()
	if change == 0:
		return
	max_hp = maxi(max_hp + change, 1)
	hp = clampi(hp + change, mini(hp, 1), max_hp)



func rebuild() -> void:
	_apply_type(type_id)



func full_name() -> String:
	return L.t("merc.full_name", { "name": called(), "job": job_name })



func set_look(number: int) -> void:
	look = number

	image = load(_image_file())



func about() -> String:
	var parts: PackedStringArray = []
	if Notables.has(notable):
		parts.append(L.t("merc.about.notable", { "power": L.t(Notables.NOTABLES[notable]["power"]) }))
	if background != "":
		parts.append(Backgrounds.background_name(background))
	if not traits.is_empty():
		parts.append(Traits.names(traits))
	if undead:
		parts.append(L.t("merc.about.undead"))
	return L.t("merc.about.sep").join(parts)



# 名前の横の印（遺志を継いだ者は †）
const WILL_MARK:= " †"


func shown_mark_name() -> String:
	return MercTypes.shown_name(display_name) + (WILL_MARK if will_of != "" else "")


# これまでに得た戦功の合計（いまの戦功＋昇進と鍛錬に使った分）
func lifetime_merit() -> int:
	var total:= maxi(merit, 0)
	var promotions: Dictionary = MercTypes.promotion_merit()
	for t in range(maxi(started_tier, 1), tier):
		total += int(promotions.get(t, 0))
	for i in drills.size():
		total += drill_merit(i)
	return total


func called() -> String:
	return called_from(display_name, epithet, notable)



static func called_from(p_name: String, p_epithet: String, p_notable: String) -> String:


	var shown:= MercTypes.shown_name(p_name)
	if p_epithet == "half_twin":
		return L.t("merc.called", { "epithet": Epithets.epithet_name(p_epithet), "name": shown })

	if Notables.has(p_notable) and Notables.NOTABLES[p_notable]["title"] != "":
		return L.t("notable.called", { "title": L.t(Notables.NOTABLES[p_notable]["title"]), "name": shown })
	return L.t("merc.called", { "epithet": Epithets.epithet_name(p_epithet), "name": shown }) if p_epithet != "" else shown



const NAME_LIMIT:= 8



static func clean_name(text: String) -> String:
	var name:= text.strip_edges()
	while name.begins_with("　"):
		name = name.substr(1).strip_edges()
	while name.ends_with("　"):
		name = name.substr(0, name.length() - 1).strip_edges()
	if name == "" or name.length() > NAME_LIMIT:
		return ""
	return name





func rename(text: String, party: Array = []) -> bool:
	var new_name:= clean_name(text)
	if new_name == "":
		return false
	var old_name:= display_name
	history["renamed"] = true
	if new_name == old_name:
		return true
	display_name = new_name
	for other in party:
		if other != self and other is Merc and (other as Merc).oath_mate == old_name:
			(other as Merc).oath_mate = new_name
	if DragonEgg.is_dragon(self) and String(Run.egg.get("dragon_name", "")) == old_name:
		Run.egg["dragon_name"] = new_name
	return true



func set_epithet(id: String) -> void:
	if epithet != "" or not Epithets.EPITHETS.has(id):
		return
	epithet = id

	Run.named.append(called())

	Deeds.note(Deeds.EPITHET, self)


func card_count() -> int:
	var count:= 0
	for path in cards:
		count += cards[path]
	return count



func sturdy() -> int:


	return Equipment.stat(armor_item, "sturdy") + temp_sturdy + battle_sturdy + Notables.stat(self, "sturdy")



var temp_sturdy:= 0

var battle_sturdy:= 0
var temp_thorns:= 0



func wage() -> int:

	if undead or DragonEgg.is_dragon(self):
		return 0

	if Supplies.stat("no_wages") > 0:
		return 0

	if Notables.stat(self, "debt_free_wage") > 0 and Run.gold < 0:
		return 0


	var wage_tier: int = Notables.stat(self, "wage_tier", tier)
	var pay: int = maxi(MercTypes.WAGES[wage_tier] + bonus_wage + trait_wage() + Backgrounds.stat(background, "wage"), 1)

	pay = maxi((pay * Origins.stat(Run.origin, "wage_percent", 100) + 99) / 100, 1)

	pay = maxi((pay * kin_wage_percent(kin) + 99) / 100, 1)

	pay = maxi((pay * Notables.stat(self, "wage_percent", 100) + 99) / 100, 1)

	if Notables.stat(self, "profit_wage_percent") > 0 and Run.gold >= 0:
		pay = maxi((pay * Notables.stat(self, "profit_wage_percent") + 99) / 100, 1)

	if gear_stat("no_wage") > 0:
		return 0
	return (pay * (100 + gear_stat("wage_percent")) + 99) / 100



func merit_needed() -> int:

	if Notables.stat(self, "no_promote") > 0:
		return 0

	if tier >= tier_cap():
		return 0
	var need: int = MercTypes.promotion_merit().get(tier, 0)

	if tier == 1:
		need = maxi(need - Origins.stat(Run.origin, "promotion_discount"), 1)

	if need > 0 and Notables.stat(self, "promote_merit_cut") > 0:
		need = maxi(need - Notables.stat(self, "promote_merit_cut"), 1)

	if need > 0 and Notables.stat(self, "merit_cut_percent") > 0:
		need = maxi(need - roundi(need * Notables.stat(self, "merit_cut_percent") / 100.0), 1)

	if need > 0:
		need = maxi(need - Supplies.stat("promotion_discount"), 1)
	return need



var undead:= false



func _heal_locked() -> bool:
	return undead



func _block_locked() -> bool:

	return String(history.get("bone_kind", "")) == "wraith"


var kin:= ""



var crown:= ""



func crown_hp_percent() -> int:
	return Crowns.GIANT_HP_PERCENT if crown == "giant" else 100



func set_crown(value: String) -> void:
	var before:= type_max_hp()
	crown = value
	var change:= type_max_hp() - before
	if change != 0:
		max_hp = maxi(max_hp + change, 1)
		hp = clampi(hp + change, mini(hp, 1), max_hp)





const KIN_HP_PERCENT:= { "orc": 130, "goblin": 90, "necromancer": 110 }
const EARLY_BONE_TIER:= 2
const EARLY_BONE_HP_PERCENT:= 150
const KIN_DAMAGE:= { "orc": 2 }
const KIN_WAGE_PERCENT:= { "orc": 150, "goblin": 80 }


static func kin_hp_percent(value: String) -> int:
	return KIN_HP_PERCENT.get(value, 100)


static func kin_damage(value: String) -> int:
	return KIN_DAMAGE.get(value, 0)


static func kin_wage_percent(value: String) -> int:
	return KIN_WAGE_PERCENT.get(value, 100)



static func kin_line(value: String) -> String:
	return L.t("merc.kin_line", { "name": L.t("merc.kin." + value + ".name"), "text": L.t("merc.kin." + value + ".text") }) if value in KIN_HP_PERCENT else ""



func set_kin(value: String) -> void:
	var before:= type_max_hp()
	var was_singer:= kin == "singer"
	var was_necro:= kin == DeadBand.NECRO_KIN
	var was_dragon:= String(kin).begins_with("dragon_")
	var type_before:= type_id
	kin = value
	image = load(_image_file())

	if was_singer != (kin == "singer") or was_necro != (kin == DeadBand.NECRO_KIN) or was_dragon or kin.begins_with("dragon_"):
		refresh_cards()
	var change:= type_max_hp() - before

	if type_id != type_before:
		change = 0
	if change != 0:
		var joined_now: bool = int(history.get("hp", -1)) == max_hp and int(history.get("tier", -1)) == tier
		max_hp = maxi(max_hp + change, 1)
		hp = clampi(hp + change, mini(hp, 1), max_hp)

		if joined_now:
			history["hp"] = max_hp



func _image_file() -> String:
	if recruit != "" and ResourceLoader.exists(RECRUIT_IMAGE % recruit):
		return RECRUIT_IMAGE % recruit
	var plain:= MercTypes.image_path(type_id, look)
	if notable == "" and kin != "":
		var kin_path:= MercTypes.kin_image(kin, MercTypes.line_of(type_id), tier)

		if kin == "skeleton" and bool(history.get("knight", false)):
			kin_path = DeadBand.KNIGHT_IMAGE
		elif kin == "skeleton" and int(history.get("giant", 0)) > 0:
			kin_path = DeadBand.GIANT_IMAGE


		elif kin == "skeleton" and DeadBand.star_image(self) != "":
			kin_path = DeadBand.star_image(self)
		if kin_path != "" and ResourceLoader.exists(kin_path):
			plain = kin_path
	return Notables.image_path(notable, plain)




const DRILL_MERIT:= 10
const DRILL_STEP:= 2
const DRILL_PERCENT:= 10

const DRILL_MIN_ARMOR:= 3
const DRILL_ARMOR_PERCENT:= 15
const DRILLS:= {
	"body": { "name": "merc.drills.body.name", "text": "merc.drills.body.text" },
	"arm": { "name": "merc.drills.arm.name", "text": "merc.drills.arm.text" },
	"armor": { "name": "merc.drills.armor.name", "text": "merc.drills.armor.text" },
}

var drills: Array = []



func can_drill() -> bool:

	return drilling() and (merit >= drill_merit() or Dev.free_merit())





func drill_merit(nth: int = -1) -> int:
	var count:= drills.size() if nth < 0 else nth
	return maxi(DRILL_MERIT + DRILL_STEP * count - Supplies.stat("drill_merit_cut"), 1)



func drill_next_text() -> String:
	return L.t("merc.drill_next", { "nth": drills.size() + 1, "amount": drill_merit() })



func drilling() -> bool:


	# いちばん上の★まで育った者（★4で止まる自警団・ゴブリンなどは★4で）
	return tier >= tier_cap() and merit_needed() == 0 and not undead and not DragonEgg.is_dragon(self) and Notables.stat(self, "no_promote") == 0




func tier_cap() -> int:
	var kins: Array = Origins.ORIGINS.get(Run.origin, {}).get("tier_cap_kins", [])
	var my_kin: String = kin if kin != "" else String(Notables.NOTABLES.get(notable, {}).get("cap_kin", ""))
	if not kins.is_empty() and my_kin not in kins:
		return 5 if not Daily.rule("early") else Daily.num("early_cap", 4)
	var top: int = Origins.stat(Run.origin, "tier_cap", 5)
	# 自警団：★5 になれるのは、団に1人だけ（いなくなれば、次の者がなれる）
	if top < 5 and (tier >= 5 or _five_open(Origins.stat(Run.origin, "tier_cap_spare"))):
		top = 5
	return mini(top, Daily.num("early_cap", 4) if Daily.rule("early") else 5)


func _five_open(spare: int) -> bool:
	if spare <= 0:
		return false
	var count: int = load("res://scripts/battle.gd").party.filter(func(one): return one is Merc and one != self and not one.is_dead() and one.tier >= 5).size()
	# 貸し出している者も数える
	for entry in Quests.held_of(Quests.LEND):
		if int(MercTypes.TYPES.get(String(entry.get("pack", {}).get("type_id", "")), {}).get("tier", 0)) >= 5:
			count += 1
	return count < spare



func tier_capped() -> bool:
	return tier_cap() < 5 and tier >= tier_cap() and not undead



func merit_goal() -> int:
	# 育たない者（骸骨など）は、戦功の目標を出さない
	if not merit_useful():
		return 0
	if merit_needed() > 0:
		return merit_needed()
	return drill_merit() if drilling() else 0



func drill_count_text() -> String:
	return L.t("merc.drill_done", { "count": drills.size() }) if drilling() else ""



func drill_gain(kind: String) -> int:
	match kind:
		"body":
			return maxi((MercTypes.TYPES[type_id]["max_hp"] * DRILL_PERCENT + 50) / 100, 1)
		# 鎧の鍛錬：生まれつきだけでなく、装備も合わせた今の装甲の DRILL_ARMOR_PERCENT%（最低 DRILL_MIN_ARMOR）
		"armor":
			return maxi((max_armor() * DRILL_ARMOR_PERCENT + 50) / 100, DRILL_MIN_ARMOR)
	return DRILL_PERCENT



func drill(kind: String) -> void:
	if not can_drill() or not DRILLS.has(kind):
		return
	var gain:= drill_gain(kind)
	if not Dev.free_merit():
		merit -= drill_merit()
	drills.append(kind)
	if kind == "body":
		add_max_hp(gain)
	elif kind == "armor":
		bonus_armor += gain



func drill_text() -> String:
	var parts: PackedStringArray = []
	for kind in DRILLS:
		if drills.count(kind) > 0:
			parts.append(L.t("merc.drill_count", { "name": drill_name(kind), "count": drills.count(kind) }))
	return L.t("merc.drill_sep").join(parts)



static func drill_name(kind: String) -> String:
	return L.t(DRILLS[kind]["name"]) if DRILLS.has(kind) else kind


static func drill_about(kind: String) -> String:
	return L.t(DRILLS[kind]["text"]) if DRILLS.has(kind) else ""



func card_damage(card: CardData) -> int:
	var value:= card_value(card, card.damage)
	var arms: int = drills.count("arm")
	return (value * (100 + DRILL_PERCENT * arms) + 50) / 100 if arms > 0 else value



func merit_useful() -> bool:

	return not undead and Notables.stat(self, "no_promote") == 0




var afflictions: Array = []

var foundling:= false

var free_promotions:= 0


func can_promote() -> bool:



	return not undead and not DragonEgg.is_dragon(self) and merit_needed() > 0 and (merit >= merit_needed() or free_promotions > 0 or Dev.free_merit())




func promote() -> void:
	if not can_promote():
		return

	if free_promotions > 0:
		free_promotions -= 1
	elif not Dev.free_merit():
		merit -= merit_needed()
	_apply_type(next_type())

	if tier >= 5:
		Hearth.note(self, "star5")

	if kin == DeadBand.NECRO_KIN:
		DeadBand.after_promote(self)




func next_type() -> String:

	if tier >= (MercTypes.LINES[line()].size() if MercTypes.LINES.has(line()) else 5) or Notables.stat(self, "no_promote") > 0:
		return ""
	return Paths.job(effective_path(), line(), tier + 1)



func effective_path() -> String:
	if path != "":
		return path
	var from_job:= Paths.path_of_job(type_id)
	return from_job if from_job != "" else Paths.for_line(line())[0]



func set_path(path_id: String) -> void:


	_move_path_fittings(path, path_id)
	path = path_id

	if kin == DeadBand.NECRO_KIN:
		history["necro_path"] = path_id
	refresh_cards()
	if tier >= Paths.FIRST_JOB_TIER and type_id != Paths.job(path_id, line(), tier):
		_apply_type(Paths.job(path_id, line(), tier))

	if kin == DeadBand.NECRO_KIN:
		DeadBand.on_path_chosen(self)







func change_path(path_id: String) -> Array:
	var ratio: float = float(hp) / float(maxi(max_hp, 1))
	var was_alive:= hp > 0
	var old_path:= effective_path()

	_move_path_fittings(path, path_id)
	var old_paths: Array = picked_cards.map(func(id): return Paths.card_path(id))

	pruned = pruned.filter(func(one): return one not in old_paths)
	picked_cards.clear()
	technique = ""
	perks.clear()
	offers.clear()
	path = path_id
	_apply_type(Paths.job(path_id, Paths.PATHS[path_id]["line"], tier))
	if was_alive:
		hp = clampi(roundi(ratio * max_hp), 1, max_hp)
	fit_armor_lost()
	var lost:= []
	for key in fittings.keys():
		var base: String = String(key).trim_suffix(SECOND_FITTING)
		if not cards.keys().any(func(one): return Fittings.key_of(one) == base):
			lost.append(fittings[key])
			fittings.erase(key)
	var changes: Array = history.get("changes", [])
	changes.append({ "from": old_path, "to": path_id })
	history["changes"] = changes
	return lost



func needs_choice() -> bool:
	return Paths.next_step(self) != ""






func _move_path_fittings(old_path: String, new_path: String) -> void:
	var old_pairs: Array = Paths.swap_pairs(old_path, line()) if old_path != "" else []
	var new_pairs: Array = Paths.swap_pairs(new_path, line())
	var used:= {}
	var seen:= {}
	for pair in new_pairs:
		var nth: int = seen.get(pair[0], 0)
		seen[pair[0]] = nth + 1
		var src: String = pair[0]
		var count:= 0
		for i in old_pairs.size():
			if old_pairs[i][0] == pair[0]:
				if count == nth:
					src = old_pairs[i][1]
					used[i] = true
					break
				count += 1
		_move_fittings(src, pair[1])
	for i in old_pairs.size():
		if not used.has(i):
			_move_fittings(old_pairs[i][1], old_pairs[i][0])


func _move_fittings(from_id: String, to_id: String) -> void:
	if from_id == "" or to_id == "" or from_id == to_id:
		return
	for suffix in ["", SECOND_FITTING]:
		if fittings.has(from_id + suffix) and not fittings.has(to_id + suffix):
			fittings[to_id + suffix] = fittings[from_id + suffix]
			fittings.erase(from_id + suffix)



func swaps_base_card() -> bool:

	if path == "" or tier < 2 or Paths.base_ids(path).is_empty():
		return false
	return not (Notables.has(notable) and Notables.NOTABLES[notable].has("base_cards"))





const STRONGEST_X:= 3



func crown_card(card: CardData) -> bool:
	if crown != "stunning" or card == null:
		return false
	var own: String = card.source_path if card.source_path != "" else card.resource_path
	return own != "" and own == strongest_attack_path()


func strongest_attack_path() -> String:
	var best:= ""
	var best_damage:= 0
	var best_cost:= -1
	for card_path in cards:
		var card:= load(card_path) as CardData
		if card == null or card.damage <= 0 or card.unplayable:
			continue
		var amount: int = card.scaled(card.damage, tier) * maxi(card.hits, 1)
		var cost: int = card.cost
		if card.cost_x:
			amount *= STRONGEST_X
			cost = STRONGEST_X
		if amount > best_damage or (amount == best_damage and cost > best_cost):
			best = card_path
			best_damage = amount
			best_cost = cost
	return best



func path_perk() -> String:
	return Paths.trait_of(path) if tier >= Paths.FIRST_JOB_TIER else ""



func all_perks() -> Array:
	return ([path_perk()] if path_perk() != "" else []) + perks



func perk_stat(key: String, fallback: int = 0) -> int:

	return Perks.stat(all_perks(), key, fallback, tier) + (int(boon[key]) if boon.has(key) and boon[key] is int else 0)


# 賭け試合のごほうび（BetBoons）：試合のあいだの上乗せ。毎試合、傭兵を作り直すたびに入れ直す（保存しない）
var boon:= {}








func line() -> String:
	return MercTypes.line_of(type_id)




var heir:= -1
var armor_heir:= -1




func item() -> String:
	return weapon if weapon != "" else armor_item



func slot_item(slot: String) -> String:
	return armor_item if slot == Equipment.ARMOR else weapon



func gear() -> Array:
	var list:= []
	for id in [weapon, armor_item]:
		if id != "" and id not in list:
			list.append(id)
	return list



func gear_stat(key: String) -> int:
	var total:= 0
	for id in gear():
		total += Equipment.stat(id, key)
	return total



func gear_with(key: String) -> String:
	for id in gear():
		if Equipment.stat(id, key) != 0:
			return id
	return ""



func heir_in(slot: String) -> int:
	return armor_heir if slot == Equipment.ARMOR else heir


func set_heir(slot: String, value: int) -> void:
	if slot == Equipment.ARMOR:
		armor_heir = value
	else:
		heir = value




func gear_locked(slot: String = "") -> bool:
	if slot == "":
		return gear().any(func(id): return Equipment.bound(id) and not Equipment.keystone_only(id))
	var id:= slot_item(slot)
	return id != "" and Equipment.bound(id) and not Equipment.keystone_only(id)



func all_gear_locked() -> bool:
	return gear_locked(Equipment.WEAPON) and gear_locked(Equipment.ARMOR)




func can_equip(id: String) -> bool:


	return not gear_locked(Equipment.ITEMS[id]["slot"]) and (not Equipment.bound(id) or (Equipment.keystone_only(id) and keystone)) and not Vows.active("no_gear") and can_wear(id)



func can_wear(id: String) -> bool:
	return Equipment.line_can_wear(line(), id)





func equip(id: String, wear: int = 0) -> String:
	var slot: String = Equipment.ITEMS[id]["slot"]
	var previous:= slot_item(slot)
	var cut_before:= gear_hp_cut()
	if slot == Equipment.ARMOR:
		last_wear = armor_wear
		armor_item = id
		armor_wear = maxi(wear, 0)
	else:
		weapon = id
	refit_max_hp(cut_before)
	fit_armor_lost()
	return previous




func unequip(slot: String = "") -> String:
	if slot == "":
		slot = Equipment.WEAPON if weapon != "" else Equipment.ARMOR
	if gear_locked(slot):
		return ""
	var previous:= slot_item(slot)
	var cut_before:= gear_hp_cut()
	if slot == Equipment.ARMOR:
		last_wear = armor_wear
		armor_item = ""
		armor_wear = 0
	else:
		weapon = ""
	refit_max_hp(cut_before)
	fit_armor_lost()
	return previous



func unequip_all() -> Array:
	var removed:= []
	var wear_out:= 0
	for slot in Equipment.SLOTS:
		var id:= unequip(slot)
		if id != "":
			removed.append(id)
			if slot == Equipment.ARMOR:
				wear_out = last_wear
	last_wear = wear_out
	return removed



func add_status(id: String, amount: int) -> void:
	if amount > 0 and is_immune(id):
		return
	# 毒除けの防具：受ける毒を減らす（切り捨て。0 になれば付かない）
	if id == "poison" and amount > 0 and poison_resist_percent() > 0:
		amount = amount * (100 - poison_resist_percent()) / 100
		if amount <= 0:
			return

	if id == "concentration" and amount > 0:
		amount += perk_stat("focus_plus")

	if amount > 0 and id in RESOLVE_BLOCKS:
		if get_status("berserk") > 0:
			return
		if get_status("resolve") > 0:
			add_status("resolve", -1)
			shroud_saved += 1
			return

	if amount > 0 and id in SHROUD_BLOCKS and get_status("shroud") > 0:
		statuses.erase("shroud")
		shroud_saved += 1
		return
	if id == "shroud":
		amount = mini(amount, 1 - get_status("shroud"))
		if amount <= 0:
			return

	if amount > 0 and id == "daze" and gear_stat("daze_ward") > 0 and not daze_warded:
		daze_warded = true
		shroud_saved += 1
		return

	var before:= get_status(id)
	super(id, amount)

	if status_watch.is_valid() and get_status(id) > before:
		status_watch.call(self, id, get_status(id) - before)



static var status_watch:= Callable()



const SHROUD_BLOCKS:= ["daze", "weak"]

const RESOLVE_BLOCKS:= ["poison", "weak", "vulnerable", "frail", "daze", "charm", "bind", "bleed", "dull"]
var shroud_saved:= 0

var daze_warded:= false


var armor_wear:= 0

var last_wear:= 0

var gear_form:= 234



# この毒を受けたら、実際に何点付くか（効かない・毒除けの防具を入れて）
func poison_taken(amount: int) -> int:
	if amount <= 0 or is_immune("poison"):
		return 0
	return amount * (100 - poison_resist_percent()) / 100


# 装備で受ける毒を減らす割合（重ねても 100 まで）
func poison_resist_percent() -> int:
	var total:= 0
	for gear_id in gear():
		total += int(Equipment.ITEMS.get(gear_id, {}).get("poison_resist", 0))
	return mini(total, 100)


func is_immune(id: String) -> bool:

	if undead and id == "poison":
		return true

	if id == "burn" and String(history.get("bone_kind", "")) == "wyvern":
		return true

	if id == "poison" and perk_stat("poison_immune") > 0:
		return true

	if id == "poison" and Run.no_poison:
		return true
	for trait_key in traits:
		if id in Traits.TRAITS[trait_key].get("immune", []):
			return true
	return gear().any(func(gear_id): return id in Equipment.ITEMS[gear_id].get("immune", []))




var bonus_armor:= 0


func innate_armor() -> int:

	# ネクロマンサー：柔らかすぎたので、★に合わせた生まれつきの装甲を持つ（1/1）
	if kin == DeadBand.NECRO_KIN:
		return DeadBand.NECRO_ARMOR[clampi(tier, 1, 5) - 1] + bonus_armor
	if dragon_egg:
		return 0
	if not innate_armor_enabled:
		return DeadBand.undead_armor(bonus_armor) if undead else bonus_armor


	var value: int = MercTypes.TYPES[type_id].get("armor", 0) * perk_stat("armor_percent", 100) / 100 + perk_stat("armor") + trait_armor() + Backgrounds.stat(background, "armor") + bonus_armor

	value += DragonEgg.scale_armor(self)

	value = DeadBand.kind_armor(self, value)

	return DeadBand.undead_armor(value) if undead else value




func starting_armor() -> int:
	return innate_armor() + gear_armor()



func gear_armor() -> int:
	if armor_item == "":
		return 0
	var value:= Equipment.stat(armor_item, "armor")
	if Run.act == 2:
		value += Equipment.stat(armor_item, "snow_armor")


	if armor_boost > 0 and value > 0:
		value += (value * armor_boost + 99) / 100

	return DeadBand.undead_armor(value) if undead else value





var armor_lost:= 0

var armor_mended:= 0

var battle_armor_top:= 0

static var carry_armor_enabled:= true







const FALL_PERCENTS:= [50, 75, 100, 150, 200]

const FALL_MARK:= "merc.fall_mark"
const FALL_TABLE:= "merc.fall_table"



static func fall_percent(fallen: Merc) -> int:
	if fallen == null or fallen.escort or fallen.undead:
		return 0
	return FALL_PERCENTS[clampi(fallen.tier, 1, 5) - 1]



static func fall_amount(base: int, fallen: Merc) -> int:
	return scaled_by_fall(base, fall_percent(fallen))



static func scaled_by_fall(base: int, percent: int) -> int:
	if percent <= 0 or base <= 0:
		return 0
	return maxi(ceili(base * percent / 100.0), 1)



static func with_fall_table(text: String) -> String:

	if not text.contains(L.t(FALL_MARK)) or text.contains(L.t(FALL_TABLE)):
		return text
	return text + "\n" + L.t(FALL_TABLE)



func max_armor() -> int:
	return starting_armor()



func lost_armor() -> int:
	return innate_lost() + worn_lost() if carry_armor_enabled else 0



func innate_lost() -> int:
	return clampi(armor_lost, 0, innate_armor()) if carry_armor_enabled else 0



func worn_lost() -> int:
	return clampi(armor_wear, 0, gear_armor()) if carry_armor_enabled else 0




func change_lost(delta: int) -> void:
	if delta > 0:
		var to_gear:= mini(delta, gear_armor() - worn_lost())
		armor_wear = worn_lost() + to_gear
		armor_lost = mini(innate_lost() + delta - to_gear, innate_armor())
	elif delta < 0:
		var back:= -delta
		var from_gear:= mini(back, worn_lost())
		armor_wear = worn_lost() - from_gear
		armor_lost = maxi(innate_lost() - (back - from_gear), 0)
	fit_armor_lost()



func set_lost(total: int) -> void:
	change_lost(clampi(total, 0, max_armor()) - lost_armor())



func armor_now() -> int:
	return max_armor() - lost_armor()



func fit_armor_lost() -> void:
	armor_lost = clampi(armor_lost, 0, innate_armor())
	armor_wear = clampi(armor_wear, 0, gear_armor())



func armor_text() -> String:
	return "%d/%d" % [armor_now(), max_armor()]



func _gear_number(value: int) -> int:
	return value + Backgrounds.stat(background, "weapon_damage") if value > 0 else value


func weapon_stat(key: String) -> int:
	var value:= super(key)


	return _gear_number(value) if key == "damage" else value




func prepare_for_battle() -> void:
	temp_sturdy = 0
	battle_sturdy = 0
	temp_thorns = 0
	prevented = 0
	hurt = 0
	block = 0
	statuses.clear()
	fit_armor_lost()
	armor = armor_now() if carry_armor_enabled else starting_armor()
	armor_mended = 0
	daze_warded = false

	for gear_id in gear():
		var start: Dictionary = Equipment.ITEMS[gear_id].get("start_statuses", {})
		for id in start:
			add_status(id, start[id])



func healed(amount: int) -> int:
	var percent:= gear_stat("heal_percent")
	return (amount * percent + 99) / 100 if percent > 0 and amount > 0 else amount



func add_max_hp(amount: int) -> void:
	bonus_max_hp += amount
	max_hp = maxi(max_hp + amount, 1)
	hp = clampi(hp + maxi(amount, 0), mini(hp, 1), max_hp)






var fittings:= {}

var kept_block:= 0

var sash_block:= 0



func fitting_on(card_path: String) -> String:
	return fittings.get(Fittings.key_of(card_path), "")




func second_fitting_on(card_path: String) -> String:
	return fittings.get(Fittings.key_of(card_path) + SECOND_FITTING, "")


func card_data(card_path: String) -> CardData:
	return Fittings.applied(Fittings.applied(load(card_path) as CardData, fitting_on(card_path)), second_fitting_on(card_path))



func fitted_cards() -> Array:
	var found:= []
	for card_path in cards:
		for fitting_id in [fitting_on(card_path), second_fitting_on(card_path)]:
			if fitting_id != "":
				found.append([(load(card_path) as CardData).shown_name(), fitting_id])
	return found


func refresh_cards() -> void:
	var before:= cards.duplicate()


	var special:= Paths.special_path_of(self)
	if special != "":
		if kin == DeadBand.NECRO_KIN:
			DeadBand.fit_necro(self)
		else:
			path = special
		var want:= Paths.job(special, MercTypes.SPECIAL_LINE, tier)
		if type_id != want and MercTypes.TYPES.has(want):
			_apply_type(want)
			return
	cards = MercTypes.base_cards(line()).duplicate()


	if kin == DeadBand.NECRO_KIN:
		DeadBand.fit_necro(self)

		cards = DeadBand.necro_cards(cards, DeadBand.auto_tier(self))

	if DeadBand.is_knight(self):
		cards = DeadBand.knight_cards(cards)
	elif DeadBand.is_giant(self):
		cards = DeadBand.giant_cards(self)

	elif DeadBand.is_kind_bone(self):
		cards = DeadBand.kind_cards(self)

	if DragonEgg.is_dragon(self):
		cards = DragonEgg.dragon_cards()

	if Notables.has(notable):
		if Notables.NOTABLES[notable].has("base_cards"):
			cards = Notables.NOTABLES[notable]["base_cards"].duplicate()
		cards[Notables.card_path(notable)] = 1



	if swaps_base_card():

		for pair in Paths.swap_pairs(path, line()):
			if String(pair[0]) == "" or String(pair[1]) == "":
				continue
			var from_path:= Paths.card_path(pair[0])
			var to_path:= Paths.card_path(pair[1])
			if int(cards.get(from_path, 0)) > pruned.count(from_path) and ResourceLoader.exists(to_path):
				cards[from_path] -= 1
				if cards[from_path] <= 0:
					cards.erase(from_path)
					_move_fittings(pair[0], pair[1])
				cards[to_path] = cards.get(to_path, 0) + 1

	if Notables.stat(self, "no_attack_cards") > 0:
		for card_path in cards.keys():
			if card_path == Notables.card_path(notable) or not ResourceLoader.exists(card_path):
				continue
			if (load(card_path) as CardData).damage > 0:
				cards.erase(card_path)
	# デイリー「二枚組」：選んだカードは 2枚ずつ入る
	for card_id in picked_cards:
		var card_path:= Paths.card_path(card_id)
		cards[card_path] = cards.get(card_path, 0) + (2 if Daily.rule("twin") else 1)


	if technique != "" and tier >= Techniques.FIRST_TIER and not DeadBand.is_tech(technique):
		cards[Techniques.card_path(technique, technique_tier())] = 1
	if heir_card() != "":
		cards[heir_card()] = cards.get(heir_card(), 0) + 1

	# ネクロマンサーは守りの札が多すぎたので、墓掘りの「土をかける」は持たない（1/1）
	if Backgrounds.card_path(background) != "" and not (kin == DeadBand.NECRO_KIN and background == "gravedigger"):
		cards[Backgrounds.card_path(background)] = 1

	if kin == "singer":
		cards[BREATH_CARD] = 1

	for card_id in learned:
		var learned_path:= Paths.card_path(card_id)
		cards[learned_path] = cards.get(learned_path, 0) + 1
	if wounds > 0:
		cards[WOUND_CARD] = wounds
	if nightmares > 0:
		cards[NIGHTMARE_CARD] = nightmares
	if burdens > 0:
		cards[BURDEN_CARD] = burdens
	if dreads > 0:
		cards[DREAD_CARD] = dreads
	if bonds > 0:
		cards[BOND_CARD] = bonds

	for junk_id in junk:
		var junk_path:= Paths.card_path(junk_id)
		if int(junk[junk_id]) > 0 and ResourceLoader.exists(junk_path):
			cards[junk_path] = int(junk[junk_id])

	for pruned_path in pruned:
		if cards.has(pruned_path):
			cards[pruned_path] -= 1
			if cards[pruned_path] <= 0:
				cards.erase(pruned_path)

	for kept in keepsakes:
		var kept_path: String = kept.get("path", "")
		if kept_path != "" and ResourceLoader.exists(kept_path):
			cards[kept_path] = cards.get(kept_path, 0) + 1
	_watch_cap(before)



func keepsake_names(card_path: String) -> Array:
	return keepsakes.filter(func(kept): return kept.get("path", "") == card_path).map(func(kept): return str(kept.get("from", "")))



static func as_keepsake(card: CardData, from_name: String) -> CardData:
	var copy:= card.duplicate() as CardData
	copy.keepsake_from = from_name
	if copy.source_path == "":
		copy.source_path = card.resource_path
	return copy



func heir_card() -> String:
	return Techniques.card_path(heir_tech, tier) if Techniques.TECHNIQUES.has(heir_tech) else ""



func can_prune(card_path: String) -> bool:
	if not cards.has(card_path) or card_count() <= MIN_CARDS or card_path == heir_card():
		return false
	return not (technique != "" and tier >= Techniques.FIRST_TIER and card_path == Techniques.card_path(technique, technique_tier()))



func prune(card_path: String) -> bool:
	if not can_prune(card_path):
		return false
	if card_path == WOUND_CARD:
		wounds -= 1
	elif card_path == NIGHTMARE_CARD:
		nightmares -= 1
	elif card_path == BURDEN_CARD:
		burdens -= 1
	elif card_path == DREAD_CARD:
		dreads -= 1
	elif card_path == BOND_CARD:
		bonds -= 1
	elif junk.has(card_path.get_file().get_basename()):

		var junk_id:= card_path.get_file().get_basename()
		junk[junk_id] = int(junk[junk_id]) - 1
		if int(junk[junk_id]) <= 0:
			junk.erase(junk_id)
		Ev313.on_junk_gone(self, junk_id)
	elif keepsakes.any(func(kept): return kept.get("path", "") == card_path):

		var marks: Array = keepsakes.filter(func(kept): return kept.get("path", "") == card_path)
		keepsakes.erase(marks[-1])
	else:
		pruned.append(card_path)
	refresh_cards()
	if not cards.has(card_path):
		fittings.erase(Fittings.key_of(card_path))
		fittings.erase(Fittings.key_of(card_path) + SECOND_FITTING)

	while innate_cards.count(card_path) > int(cards.get(card_path, 0)):
		innate_cards.erase(card_path)
	return true


func _refresh_cards() -> void:
	refresh_cards()









const CARD_LIMIT:= 9

var cap_pending: Array = []

var _cap_seen:= -1



func _watch_cap(before: Dictionary) -> void:
	var now:= card_count()
	var was:= 0
	for one in before:
		was += int(before[one])
	if _cap_seen >= 0 and not escort:
		var cap:= maxi(CARD_LIMIT, was)
		var over:= now - cap
		if over > 0:
			var added: Array = []
			for one in cards:
				for i in maxi(int(cards[one]) - int(before.get(one, 0)), 0):
					added.append(one)
			for i in over:
				var path_in: String = added[added.size() - over + i] if added.size() >= over else (added[-1] if not added.is_empty() else "")
				cap_pending.append({ "path": path_in, "cap": cap })
	_cap_seen = now



func settle_cap_watch() -> void:
	cap_pending.clear()
	_cap_seen = card_count()



static func is_bad_card(card_path: String) -> bool:
	if card_path in [WOUND_CARD, NIGHTMARE_CARD, BURDEN_CARD, DREAD_CARD, BOND_CARD]:
		return true
	return card_path.get_file().begins_with("junk_")



func can_cap_drop(card_path: String) -> bool:
	if not cards.has(card_path) or is_bad_card(card_path) or card_path == heir_card():
		return false
	return not (technique != "" and tier >= Techniques.FIRST_TIER and card_path == Techniques.card_path(technique, technique_tier()))



func next_cap() -> Dictionary:
	while not cap_pending.is_empty():
		var entry: Dictionary = cap_pending[0]
		if card_count() <= int(entry.get("cap", CARD_LIMIT)) or not cards.keys().any(func(one): return can_cap_drop(one)):

			cap_pending.pop_front()
			continue
		return entry
	return {}



func cap_new_droppable(entry: Dictionary) -> bool:
	return can_cap_drop(String(entry.get("path", "")))




func cap_drop(card_path: String) -> bool:
	if not can_cap_drop(card_path):
		return false
	var card_id:= card_path.get_file().get_basename()
	var learned_count:= learned.count(card_id)
	var kept_marks: Array = keepsakes.filter(func(kept): return kept.get("path", "") == card_path)
	if learned_count > 0 and Paths.card_path(card_id) == card_path:
		learned.remove_at(learned.rfind(card_id))
	elif not kept_marks.is_empty():
		keepsakes.erase(kept_marks[-1])
	else:
		pruned.append(card_path)
	refresh_cards()
	if not cards.has(card_path):
		fittings.erase(Fittings.key_of(card_path))
		fittings.erase(Fittings.key_of(card_path) + SECOND_FITTING)
	while innate_cards.count(card_path) > int(cards.get(card_path, 0)):
		innate_cards.erase(card_path)
	if not cap_pending.is_empty():
		cap_pending.pop_front()
	return true




func auto_settle_cap() -> void:
	for guard in 40:
		var entry:= next_cap()
		if entry.is_empty():
			return
		var pick:= String(entry.get("path", ""))
		if not can_cap_drop(pick):
			pick = cap_choices()[0] if not cap_choices().is_empty() else ""
		if pick == "" or not cap_drop(pick):
			cap_pending.pop_front()



func cap_choices() -> Array:
	return cards.keys().filter(func(one): return can_cap_drop(one))



func card_value(card: CardData, value: int) -> int:
	return card.scaled(value, card_tier())





func card_tier() -> int:
	if soul_tiered():
		return maxi(DeadBand.soul_card_tier(), 1)
	return tier



func soul_tiered() -> bool:
	return kin == DeadBand.NECRO_KIN or DeadBand.is_knight(self) or bool(history.get("necro_host", false))



func learn(technique_id: String) -> void:
	technique = technique_id
	refresh_cards()



func technique_card() -> CardData:
	if technique == "" or tier < Techniques.FIRST_TIER:
		return null
	return load(Techniques.card_path(technique, technique_tier())) as CardData



func technique_tier() -> int:
	if kin == DeadBand.NECRO_KIN and DeadBand.is_card_tech(technique):
		return DeadBand.tech_card_tier()
	return tier







func set_trait(id: String) -> void:
	if id == "" or id in traits:
		return
	var before:= type_max_hp()
	traits.append(id)
	_grow_max_hp(type_max_hp() - before)
	if Traits.stat(id, "max_hp") != 0:
		add_max_hp(Traits.stat(id, "max_hp"))
	bonus_damage += Traits.stat(id, "damage")



func remove_trait(id: String) -> void:
	if id not in traits:
		return
	var before:= type_max_hp()
	traits.erase(id)
	_grow_max_hp(type_max_hp() - before)
	if Traits.stat(id, "max_hp") != 0:
		add_max_hp(-Traits.stat(id, "max_hp"))
	bonus_damage -= Traits.stat(id, "damage")



func set_background(id: String) -> void:
	if id == "":
		return
	background = id
	if Backgrounds.stat(id, "max_hp") != 0:
		add_max_hp(Backgrounds.stat(id, "max_hp"))
	merit += Backgrounds.stat(id, "merit")

	if Backgrounds.BACKGROUNDS[id].get("gear", false):
		var gear_id:= Equipment.roll_weapon(line(), 1)
		if gear_id != "" and weapon == "" and can_equip(gear_id):
			equip(gear_id)
	refresh_cards()


func set_traits(ids: Array) -> void:
	for id in ids:
		set_trait(id)



func trait_stat(key: String) -> int:
	return Traits.stat(traits, key)


func _grow_max_hp(change: int) -> void:
	if change != 0:
		max_hp = maxi(max_hp + change, 1)
		hp = clampi(hp + maxi(change, 0), mini(hp, 1), max_hp)


# 倹約家・欲張り・大食い：★ごとの日当に割合が掛かる
func trait_wage() -> int:
	return Traits.scaled_sum(traits, "wage", MercTypes.WAGES[Notables.stat(self, "wage_tier", tier)])


# 骨太：装甲は職で大きく違うので、割合ではなく★ごとの決まった数
func trait_armor() -> int:
	var total:= trait_stat("armor")
	for id in traits:
		if Traits.TRAITS[id].has("armor_by_tier"):
			total += int(Traits.TRAITS[id]["armor_by_tier"][clampi(tier, 1, 5) - 1]) - int(Traits.TRAITS[id]["armor"])
	return total


# 戦闘の外で見せる、カード1発のダメージ（plus は仕込みなどの足し算）。怪力は足し終えた数に掛ける
func shown_hit(card: CardData, plus: int = 0) -> int:
	var fixed:= trait_stat("damage")
	var amount: int = card_damage(card) + weapon_stat("damage") + bonus_damage - fixed + plus
	return amount + Traits.scaled_sum(traits, "damage", amount)
