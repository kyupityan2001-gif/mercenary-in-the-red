class_name DeadBand
extends RefCounted







const Battle:= preload("res://scripts/battle.gd")

const NECRO_KIN:= "necromancer"

const ARMOR_DIVISOR:= 3
# ネクロマンサーの生まれつきの装甲（★1〜5）
const NECRO_ARMOR:= [4, 6, 10, 14, 18]

const MAX_TIER:= 5

const HUMAN_FACTIONS:= ["human", "bandit", "north", "cult", "kingdom", "black_banner", "empire", "mirror"]

const RAISE_COUNT:= { 1: 1, 2: 1, 3: 2, 4: 2, 5: 3 }


const FOE_SOULS:= 1
const BIG_FOE_SOULS:= 3
const BOSS_FOE_SOULS:= 5
const BIG_FOE_TIER:= 5

const BASE_CARDS:= { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 }

const TIER_CARDS:= { 1: ["necro_bone_burst"], 2: ["necro_bone_wall"], 3: ["necro_whisper"], 4: ["necro_soul_sip"], 5: ["necro_corpse_storm", "necro_dead_king"] }

const ROGUE_TYPES:= ["thief", "poison_blade", "machete", "bandit_lookout", "bb_scout", "bb_scout_chief", "deserter"]
const ENGINEER_TYPES:= ["trapper", "army_smith", "im_artificer", "porter", "net_thrower"]

const FLAVOR_PICK:= 70
const FLAVOR_TAGS:= ["poison", "bleed", "weak", "vulnerable", "dull", "stun"]

const NO_BONES_REST:= true





static func necro_cards(_base: Dictionary, tier: int) -> Dictionary:
	var cards:= BASE_CARDS.duplicate()
	for card_tier in TIER_CARDS:
		if tier >= card_tier:
			for id in TIER_CARDS[card_tier]:
				var path:= "res://cards/%s.tres" % id
				cards[path] = int(cards.get(path, 0)) + 1
	return cards



const AUTO_TIER_KEY:= "necro_auto_tier"



static func auto_tier(necro: Merc) -> int:
	if not necro.history.has(AUTO_TIER_KEY):
		necro.history[AUTO_TIER_KEY] = 1
	return int(necro.history[AUTO_TIER_KEY])



static func keep_old_tier_cards(merc: Merc) -> void:
	if merc.kin == NECRO_KIN and not merc.history.has(AUTO_TIER_KEY):
		merc.history[AUTO_TIER_KEY] = merc.tier



static func necromancer(party: Array = Battle.party) -> Merc:
	for merc in party:
		if merc.kin == NECRO_KIN:
			return merc
	return null


static func is_necromancer(merc: Merc) -> bool:
	return merc != null and merc.kin == NECRO_KIN



static func raise_count(party: Array = Battle.party) -> int:
	var necro:= necromancer(party)
	if necro == null:
		return 1

	return int(RAISE_COUNT.get(clampi(necro.tier, 1, 5), 1)) + (REAP_RAISE if soul_reaper(party) else 0)



static func skeletons(party: Array = Battle.party) -> Array:
	return party.filter(func(merc): return merc.undead and not merc.keystone)




static func is_raisable(enemy: Enemy, boss: bool = false, party: Array = Battle.party) -> bool:
	if enemy.tier < 1 or enemy.fled or enemy.called_once:
		return false
	if boss and kind_of_type(enemy.type_id, enemy.faction) != "":
		return false
	return raisable_type(enemy.type_id, enemy.faction, party)



static func entry_of(enemy: Enemy) -> Dictionary:

	var tier: int = mini(enemy.tier + (1 if enemy.is_elite() else 0) + (1 if reached(STEP_BONE_STAR) else 0), MAX_TIER)

	var kind:= kind_of_type(enemy.type_id, enemy.faction)
	var line:= line_of(enemy.type_id, enemy.reach)
	if kind in KINDS:
		line = KIND_BODY[kind][0]
		if kind == "goblin":
			line = "弓" if enemy.reach >= Reach.RANGED else "槍"
	return { "type_id": enemy.type_id, "name": EnemyTypes.type_name(enemy.type_id), "tier": maxi(tier, 1), "line": line,
		"tags": tags_of(enemy.type_id), "elite": enemy.is_elite(), "kind": kind }



static func line_of(type_id: String, reach: int) -> String:
	var open: Array = MercTypes.open_lines()
	if type_id in ROGUE_TYPES and "ならず者" in open:
		return "ならず者"
	if type_id in ENGINEER_TYPES and "工兵" in open:
		return "工兵"
	return "弓" if reach >= Reach.RANGED else ("槍" if reach >= 2 else "盾")



static func tags_of(type_id: String) -> Array:
	var text:= str(EnemyTypes.TYPES.get(type_id, {}).get("pattern", []))
	return FLAVOR_TAGS.filter(func(tag): return text.contains("\"%s\"" % tag))



static func make_skeleton(entry: Dictionary, taken: Array) -> Merc:

	if String(entry.get("kind", "")) in KINDS:
		return make_kind_bone(entry, taken)
	var tier: int = clampi(int(entry.get("tier", 1)), 1, MAX_TIER)
	var line: String = entry.get("line", "盾")
	if not MercTypes.LINES.has(line):
		line = "盾"
	var merc:= Merc.new(MercTypes.LINES[line][tier - 1], MercTypes.kin_name("skeleton", taken))
	merc.set_background(Backgrounds.roll())
	merc.set_kin("skeleton")
	merc.history["joined"] = L.t("camp.raise.joined", { "name": MercTypes.shown_name(entry.get("name", "")) })
	_randomize(merc, entry.get("tags", []))

	merc.hp = merc.max_hp

	if String(entry.get("kind", "")) == KIND_DEAD:
		merc.history["bone_kind"] = KIND_DEAD
		merc.history["bone_from"] = String(entry.get("type_id", ""))
		merc.add_max_hp(DEAD_HP)
	merc.undead = true

	sync_bone(merc)
	merc.history["hp"] = merc.max_hp
	return merc



static func _randomize(merc: Merc, tags: Array) -> void:
	var rolls_before:= Paths.rare_rolls
	Paths.rare_rolls = false
	var step:= Paths.next_step(merc)
	var guard:= 0
	while step != "" and guard < 20:
		guard += 1
		var options: Array = Paths.choices(merc, step)
		if options.is_empty():
			break
		var choice = options.pick_random()
		if step == Paths.CARD and not tags.is_empty() and randi() % 100 < FLAVOR_PICK:
			var near: Array = options.filter(func(id): return card_matches(String(id), tags))
			if not near.is_empty():
				choice = near.pick_random()
		Paths.apply(merc, step, choice)
		step = Paths.next_step(merc)
	Paths.rare_rolls = rolls_before
	merc.offers.clear()



static func card_matches(card_id: String, tags: Array) -> bool:
	var path:= Paths.card_path(card_id)
	if not ResourceLoader.exists(path):
		return false
	var card:= load(path) as CardData
	for tag in tags:
		if card.enemy_statuses.has(tag) or card.hit_statuses.has(tag) or card.all_enemy_statuses.has(tag):
			return true
	return false



static func room(party: Array = Battle.party) -> bool:
	return party.size() + Quests.lent_count() < Run.max_party()





static var _previews: Array = []


static func preview(entry: Dictionary) -> Merc:
	for pair in _previews:
		if is_same(pair[0], entry):
			return pair[1]
	var taken: Array = Battle.party.map(func(one): return one.display_name)
	for pair in _previews:
		taken.append(pair[1].display_name)
	var merc:= make_skeleton(entry, taken)
	_previews.append([entry, merc])
	return merc


static func raise(entry: Dictionary) -> Merc:
	var merc:= preview(entry)
	_previews = _previews.filter(func(pair): return not is_same(pair[0], entry))
	Battle.party.append(merc)
	Tally.enroll([merc], false)
	Run.raisable.erase(entry)

	if String(entry.get("kind", "")) == "wyvern":
		Run.raisable = Run.raisable.filter(func(one): return String(one.get("kind", "")) != "wyvern")
	Run.raise_left = maxi(Run.raise_left - 1, 0)
	if Run.raise_left <= 0:
		Run.raisable = []
	return merc



static func auto_raise() -> void:
	var guard:= 0
	while not Run.raisable.is_empty() and Run.raise_left > 0 and room() and guard < 5:
		guard += 1
		var best: Dictionary = Run.raisable[0]
		for entry in Run.raisable:
			if int(entry.get("tier", 1)) > int(best.get("tier", 1)):
				best = entry
		raise(best)
	Run.raisable = []
	Run.raise_left = 0



static func rule_line() -> String:
	return L.t("dead452.skeleton_rule")













const PATH_ID:= "necro"

const BONE_PATH:= "necro"
const SOUL_PATH:= "necro_soul"
const PATH_IDS:= [BONE_PATH, SOUL_PATH]



static func path_cards(path_id: String = "") -> Array:
	if path_id != "":
		return Paths.info(path_id).get("cards", [])
	var all: Array = []
	for id in PATH_IDS:
		for card_id in Paths.info(id).get("cards", []):
			if card_id not in all:
				all.append(card_id)
	return all

const TECHS:= ["necro_dark_pact", "necro_grudge", "necro_soul_eater"]

# 魂（T2.2で強く）：10 ごとに段階が上がる（前は 15 ごと）。段階ごとの伸びも大きく
const SOUL_STEP:= 10
const SOUL_TOP:= 80
const SOUL_TIERS:= [10, 20, 30, 40, 50, 60, 70, 80]


const STEP_BONE_HP:= 10
const STEP_BONE_STAR:= 30
const STEP_BODY:= 50
const STEP_CRUMBLE:= 70
const STEP_FREE_BONE:= 80

const SOUL_BONE_HP:= 8
const SOUL_HP:= 15
const SOUL_BONE_STRENGTH:= 4
const SOUL_CRUMBLE_BLOCK:= 12

const CARD_TIER_STEPS:= { 20: 3, 40: 4, 60: 5 }

const EATER_SOULS:= [2, 3, 4, 6]
const GRUDGE_DAMAGE:= 6

const KING_STRENGTH:= 4
const KING_COST_CUT:= 1
const SHROUD_EXTRA:= 5
const FINAL_TIMES:= 8
const BLAST_PER_TIER:= 5
const SIP_PER:= 10
const SIP_PLUS:= 3
const VESSEL_SOULS:= 2

const CAMP_COSTS:= { "mend": 5, "infuse": 5, "forge": 10 }

const INFUSE_COUNT:= 2


static func is_tech(id: String) -> bool:
	return id in TECHS




const BONE_CARD_TECHS:= ["necro_cling", "necro_mad_bone", "necro_beckon", "necro_veil", "necro_drain", "necro_bone_storm"]
const SOUL_CARD_TECHS:= ["necro_last_cry", "necro_bone_bullet", "necro_reaper_scythe", "necro_death_chain", "necro_hades_avatar", "necro_bone_proxy"]
const CARD_TECHS:= BONE_CARD_TECHS + SOUL_CARD_TECHS

const TECH_CARD_STEPS:= { 60: 4, 90: 5 }


static func is_card_tech(id: String) -> bool:
	return id in CARD_TECHS



static func tech_card_tier(n: int = -1) -> int:
	var souls_now: int = Run.souls if n < 0 else n
	var best: int = Techniques.FIRST_TIER
	for step in TECH_CARD_STEPS:
		if souls_now >= int(step):
			best = maxi(best, int(TECH_CARD_STEPS[step]))
	return best



static func sync_tech_cards(party: Array = Battle.party) -> void:
	for merc in party:
		if merc == null or merc.kin != NECRO_KIN or not is_card_tech(merc.technique) or merc.tier < Techniques.FIRST_TIER:
			continue
		if not merc.cards.has(Techniques.card_path(merc.technique, merc.technique_tier())):
			merc.refresh_cards()







static func fit_necro(merc: Merc) -> void:
	var chosen: bool = merc.path in PATH_IDS and String(merc.history.get("necro_path", "")) == merc.path
	if not chosen and merc.path != "":
		merc.path = ""
		merc.offers.clear()
	var keep: Array = (path_cards(merc.path) if merc.path != "" else path_cards()).duplicate()

	for rare_path in ([merc.path] if merc.path != "" else PATH_IDS):
		keep.append_array(Remake.rares_of(rare_path))
	var kept: Array = merc.picked_cards.filter(func(id): return id in keep)
	if kept.size() != merc.picked_cards.size():
		merc.picked_cards = kept
		merc.offers.clear()

	var tech_ok: Array = Paths.info(merc.path).get("techniques", []) if merc.path != "" else TECHS
	if merc.technique != "" and merc.technique not in tech_ok:
		merc.technique = ""
		merc.offers.clear()
	var tech_key:= "tech:%s" % merc.path
	if merc.offers.has(tech_key) and Array(merc.offers[tech_key]).any(func(id): return id not in tech_ok):
		merc.offers.erase(tech_key)

	var perk_keep: Array = Paths.PATHS[merc.path]["perks"] if merc.path != "" else []
	var perks_kept: Array = merc.perks.filter(func(id): return id in perk_keep)
	if perks_kept.size() != merc.perks.size():
		merc.perks = perks_kept
		merc.offers.clear()



static func active(party: Array = Battle.party) -> bool:
	return necromancer(party) != null


static func souls() -> int:
	return Run.souls



static func reached(step: int) -> bool:
	return Run.souls >= step



static func soul_tier(n: int = -1) -> int:
	return clampi(Run.souls if n < 0 else n, 0, SOUL_TOP) / SOUL_STEP



static func tech_level(n: int = -1) -> int:
	return mini(soul_tier(n) / 2, 3)



# 得る魂の数。クイックは戦闘が少ないので、3倍の速さでたまる
const QUICK_SOUL_TIMES:= 3

static func soul_gain(n: int) -> int:
	return n * QUICK_SOUL_TIMES if Run.quick and n > 0 else n



static func add_souls(n: int, party: Array = Battle.party) -> Array:
	var before:= soul_tier()
	Run.souls = maxi(Run.souls + n, 0)
	sync_body(party)
	return [before, soul_tier()]


static func can_spend(n: int) -> bool:
	return Run.souls >= n



static func spend(n: int, party: Array = Battle.party) -> bool:
	if not can_spend(n):
		return false
	add_souls(-n, party)
	return true



static func soul_card_tier(n: int = -1) -> int:
	var souls_now: int = Run.souls if n < 0 else n
	var best:= 0
	for step in CARD_TIER_STEPS:
		if souls_now >= int(step):
			best = maxi(best, int(CARD_TIER_STEPS[step]))
	return best




static func sync_body(party: Array = Battle.party) -> void:
	var necro:= necromancer(party)
	if necro == null:
		return
	var want: int = SOUL_HP if reached(STEP_BODY) else 0
	if want != Run.soul_hp:
		necro.add_max_hp(want - Run.soul_hp)
		Run.soul_hp = want

	for knight in party.filter(func(one): return is_knight(one)):
		sync_knight(knight, necro.tier)
	for bone in skeletons(party):
		sync_bone(bone, party)

	sync_tech_cards(party)




static func sync_bone(bone: Merc, party: Array = Battle.party) -> void:
	var soul_have: int = int(bone.history.get("soul_hp", 0))
	var lord_have: int = int(bone.history.get("lord_hp", 0))
	var soul_want: int = SOUL_BONE_HP if reached(STEP_BONE_HP) else 0
	var base_max: int = bone.max_hp - soul_have - lord_have
	var lord_want: int = base_max * LORD_HP_PERCENT / 100 if bone_master(party) else 0
	var change: int = soul_want + lord_want - soul_have - lord_have
	bone.history["soul_hp"] = soul_want
	bone.history["lord_hp"] = lord_want
	if change == 0:
		return
	var hp_was:= bone.hp
	bone.bonus_max_hp += change
	bone.max_hp = maxi(bone.max_hp + change, 1)
	set_bone_hp(bone, 0 if hp_was <= 0 else hp_was + maxi(change, 0))



static func tier_text(step: int) -> String:
	# 文の名前は、段階が 15 ごとだった頃の数のまま（段階の順番で引く）
	return L.t("dead470.tier.%d" % (step / SOUL_STEP * 15))



static func change_line(change: Array) -> String:
	if change[0] == change[1]:
		return ""
	if change[1] > change[0]:
		return L.t("dead470.log.up", { "n": Run.souls, "text": tier_text(int(change[1]) * SOUL_STEP) })
	return L.t("dead470.log.down", { "n": Run.souls, "text": tier_text(int(change[0]) * SOUL_STEP) })



static func soul_line() -> String:
	if Run.souls >= SOUL_TOP:
		return L.t("dead470.soul.line_max", { "n": Run.souls })
	return L.t("dead470.soul.line", { "n": Run.souls, "m": SOUL_STEP - Run.souls % SOUL_STEP })



static func tier_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for step in SOUL_TIERS:
		if reached(step):
			lines.append(L.t("dead470.soul.tier_row", { "step": step, "text": tier_text(step) }))
	return lines



static func tech_line(merc: Merc) -> String:
	if merc == null or not is_tech(merc.technique):
		return ""
	return L.t("dead470.tech_now", { "name": Techniques.technique_name(merc.technique), "lv": tech_level(),
		"text": L.t("dead470.tech.%s.lv%d" % [merc.technique, tech_level()]) })



static func info_text(party: Array = Battle.party) -> String:
	var lines: PackedStringArray = [soul_line()]
	var tiers:= tier_lines()
	lines.append_array(tiers if not tiers.is_empty() else PackedStringArray([L.t("dead470.soul.none")]))
	var tech:= tech_line(necromancer(party))
	if tech != "":
		lines.append(tech)
	return "\n".join(lines)



static func soul_chip(_merc: Merc, size: int = 20) -> Control:
	var title:= L.t("merc.kin.necromancer.name")
	var chip:= Icons.chip("kin_necromancer", title, L.t("merc.kin.necromancer.text") + "\n" + info_text(), size, Icons.SQUARE, Color(0.75, 0.9, 1.0))
	chip.name = "SoulChip"
	chip.tip_maker = func() -> String: return "%s\n%s\n%s" % [title, L.t("merc.kin.necromancer.text"), info_text()]
	var count:= SoulCount.new()
	count.name = "SoulCount"
	count.text = str(Run.souls)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = UI.px(size)
	var font_size: int = maxi(int(side * 0.5), 9)
	count.add_theme_font_size_override("font_size", font_size)
	count.add_theme_color_override("font_color", Color(0.82, 0.95, 1.0))
	count.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	count.add_theme_constant_override("outline_size", 4)

	count.set_anchors_preset(Control.PRESET_FULL_RECT)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count.add_theme_constant_override("line_spacing", -4)
	chip.add_child(count)
	return chip



class SoulCount extends Label:
	func _process(_delta: float) -> void:
		var now:= str(Run.souls)
		if text != now:
			text = now



static func set_bone_hp(bone: Merc, value: int) -> void:
	var was:= bone.undead
	bone.undead = false
	bone.hp = clampi(value, 0, bone.max_hp)
	bone.undead = was



static func mend_all(party: Array = Battle.party) -> int:
	var count:= 0

	for bone in skeletons(party):
		if bone.hp < bone.max_hp and not is_giant(bone):
			set_bone_hp(bone, bone.max_hp)
			count += 1
	return count



static func infuse(bone: Merc) -> Array:
	var done:= []
	var paths: Array = bone.cards.keys().filter(func(path): return ResourceLoader.exists(path) and bone.fitting_on(path) == "" and not (load(path) as CardData).unplayable)
	paths.shuffle()
	var pool: Array = Fittings.droppable_ids().filter(func(id): return Fittings.FITTINGS.has(id) and not Fittings.is_junk(id) and id != "keepsake_cord")
	for path in paths:
		if done.size() >= INFUSE_COUNT:
			break
		var card:= load(path) as CardData
		var fits: Array = pool.filter(func(id): return Fittings.blocked_reason(id, card) == "")
		if fits.is_empty():
			continue
		var id: String = fits.pick_random()
		bone.fittings[Fittings.key_of(path)] = id
		Fittings.after_fit(bone, path, id)
		done.append([card.shown_name(), Fittings.fitting_name(id)])
	return done



static func forge(bone: Merc) -> bool:
	if not can_forge(bone):
		return false

	if is_kind_bone(bone):
		return forge_kind(bone)
	var next:= Paths.job(bone.effective_path(), bone.line(), bone.tier + 1)
	if next == "" or not MercTypes.TYPES.has(next):
		return false
	var was:= bone.undead
	bone.undead = false
	bone._apply_type(next)
	_randomize(bone, [])
	bone.hp = bone.max_hp
	bone.undead = was
	return true



static func can_forge(bone: Merc) -> bool:
	return bone != null and bone.tier < MAX_TIER and not is_knight(bone) and not is_giant(bone)



# 骨の転生：★が上がる骸骨か、もう★5の者（★5のまま起こし直す）
static func can_rebirth(bone: Merc) -> bool:
	return bone != null and (can_forge(bone) or bone.tier >= MAX_TIER)


static func camp_ready(kind: String, party: Array = Battle.party) -> bool:
	if not can_spend(int(CAMP_COSTS.get(kind, 999))):
		return false
	var bones:= skeletons(party)
	match kind:
		"mend":
			return bones.any(func(bone): return bone.hp < bone.max_hp and not is_giant(bone))
		"forge":

			return bones.any(func(bone): return can_forge(bone))
	return not bones.is_empty()











const BONE_MASTER:= "necro_bone_master"
const LORD_HP_PERCENT:= 20
const LORD_BLOCK:= 6

const KNIGHT_LINE:= "盾"
const KNIGHT_CARDS:= ["necro_knight_shield", "necro_knight_charge", "necro_knight_guard"]

const GIANT_LINE:= "槍"
const GIANT_MAX:= 4
# 骨の巨人（T2.2で強く）：魂が安く、攻撃がよく飛び散る（縫い合わせた骨の HP はそのまま足す）
const GIANT_COSTS:= [8, 12, 16, 20]
const GIANT_SPLASH:= [40, 50, 60, 75]
const GIANT_HP_PERCENT:= 100
const GIANT_CARDS:= [4, 5, 6, 7]
const GIANT_REACH:= 2

const GIANT_HEAVY_SIZE:= 2
const GIANT_CASTLE_SIZE:= 4
const GIANT_CASTLE_CUT:= 5

const GIANT_MEND_PER:= 5

const KNIGHT_IMAGE:= "res://images/kin_bone_knight.png"
const GIANT_IMAGE:= "res://images/kin_bone_giant.png"



static func path_of(merc: Merc) -> String:
	return merc.path if is_necromancer(merc) and merc.path in PATH_IDS else ""



static func bone_army(party: Array = Battle.party) -> bool:
	return path_of(necromancer(party)) == BONE_PATH



static func bone_master(party: Array = Battle.party) -> bool:
	var necro:= necromancer(party)
	return necro != null and necro.path_perk() == BONE_MASTER


static func is_knight(merc: Merc) -> bool:
	return merc != null and merc.undead and bool(merc.history.get("knight", false))


static func is_giant(merc: Merc) -> bool:
	return merc != null and merc.undead and int(merc.history.get("giant", 0)) > 0



static func giant_size(merc: Merc) -> int:
	return int(merc.history.get("giant", 0)) if is_giant(merc) else 0


static func knight_of(party: Array = Battle.party) -> Merc:
	for merc in party:
		if is_knight(merc):
			return merc
	return null


static func giant_of(party: Array = Battle.party) -> Merc:
	for merc in party:
		if is_giant(merc):
			return merc
	return null



static func knight_cards(base: Dictionary) -> Dictionary:
	var cards:= base.duplicate()
	for id in KNIGHT_CARDS:
		cards[Paths.card_path(id)] = 1
	return cards



static func giant_cards(merc: Merc) -> Dictionary:
	var cards:= {}
	for path in merc.history.get("giant_cards", []):
		if ResourceLoader.exists(String(path)):
			cards[String(path)] = int(cards.get(String(path), 0)) + 1
	return cards



static func on_path_chosen(necro: Merc) -> void:
	if necro.path != BONE_PATH or necro not in Battle.party or knight_of() != null:
		return
	add_knight(necro)




static func add_knight(necro: Merc) -> Merc:
	var replaced: Merc = null
	if not room():
		for bone in skeletons():
			if is_knight(bone) or is_giant(bone):
				continue
			if replaced == null or bone.tier < replaced.tier or (bone.tier == replaced.tier and bone.hp < replaced.hp):
				replaced = bone
		if replaced == null:
			return null
	var tier: int = clampi(necro.tier, 1, MAX_TIER)
	var knight:= Merc.new(MercTypes.LINES[KNIGHT_LINE][tier - 1], L.t("r487.knight.name"))
	knight.set_kin("skeleton")
	knight.history["knight"] = true
	knight.history["joined"] = L.t("r487.knight.joined")
	knight.image = load(knight._image_file())
	knight.hp = knight.max_hp
	knight.undead = true
	knight.refresh_cards()
	sync_bone(knight)
	if replaced != null:
		leave_party(replaced)
	Battle.party.append(knight)
	Tally.enroll([knight], false)
	return knight



static func sync_knight(knight: Merc, necro_tier: int) -> void:
	var tier: int = clampi(necro_tier, 1, MAX_TIER)
	if knight.tier == tier:
		return
	var hp_was:= knight.hp
	var max_was:= knight.max_hp
	var was:= knight.undead
	knight.undead = false
	knight._apply_type(MercTypes.LINES[KNIGHT_LINE][tier - 1])
	knight.undead = was
	# 骸骨に戻してから持ち札を作り直す（生きた者として作ると、騎士の札が消えて斬撃と盾受けだけになる）
	knight.refresh_cards()
	set_bone_hp(knight, 0 if hp_was <= 0 else hp_was + maxi(knight.max_hp - max_was, 0))




static func knight_can_rise(knight: Merc) -> bool:
	return is_knight(knight) and not knight.history.get("knight_crumbled", false)



static func note_crumbled(bone: Merc) -> void:
	if is_knight(bone):
		bone.history["knight_crumbled"] = true



static func after_promote(necro: Merc) -> void:
	if necro in Battle.party:
		sync_body()



static func stitch_materials(party: Array = Battle.party) -> Array:
	return skeletons(party).filter(func(bone): return not is_knight(bone) and not is_giant(bone) and bone.hp > 0)



static func stitch_cost(party: Array = Battle.party) -> int:
	var size:= giant_size(giant_of(party))
	return giant_cost_at(size, party) if size < GIANT_MAX else -1



static func stitch_need(party: Array = Battle.party) -> int:
	return 2 if giant_of(party) == null else 1



static func stitch_pick(party: Array = Battle.party) -> int:
	return GIANT_CARDS[0] if giant_of(party) == null else 1



static func stitch_shown(party: Array = Battle.party) -> bool:
	return bone_army(party)



static func stitch_ready(party: Array = Battle.party) -> bool:
	var cost:= stitch_cost(party)
	return bone_army(party) and cost > 0 and can_spend(cost) and stitch_materials(party).size() >= stitch_need(party) and room_after_stitch(party)



static func room_after_stitch(_party: Array = Battle.party) -> bool:
	return true



static func stitch_card_pool(materials: Array) -> Array:
	var pool: Array = []
	for bone in materials:
		for path in bone.cards:
			if not ResourceLoader.exists(String(path)) or (load(String(path)) as CardData).unplayable:
				continue
			for i in int(bone.cards[path]):
				pool.append(String(path))
	return pool




static func stitch(materials: Array, picked: Array, party: Array = Battle.party) -> Merc:
	var cost:= stitch_cost(party)
	if cost < 0 or not can_spend(cost) or materials.size() != stitch_need(party):
		return null
	var giant:= giant_of(party)
	var size:= giant_size(giant)
	var top: int = 0
	var max_sum:= 0
	var hp_sum:= 0
	for bone in materials:
		top = maxi(top, bone.tier)
		# 縫い合わせた骨の HP は、そのまま巨人に入る（GIANT_HP_PERCENT）
		var bone_max: int = bone.max_hp - int(bone.history.get("soul_hp", 0)) - int(bone.history.get("lord_hp", 0))
		var bone_hp: int = mini(bone.hp, bone_max)
		max_sum += bone_max * GIANT_HP_PERCENT / 100
		hp_sum += bone_hp * GIANT_HP_PERCENT / 100
	spend(cost, party)
	var cards: Array = []
	var tier:= 1
	if giant == null:
		tier = mini(top + 1, MAX_TIER)
		giant = Merc.new(MercTypes.LINES[GIANT_LINE][tier - 1], L.t("r487.giant.name"))
		giant.set_kin("skeleton")
		giant.history["joined"] = L.t("r487.giant.joined")
	else:
		tier = mini(giant.tier + 1, MAX_TIER)
		cards = Array(giant.history.get("giant_cards", [])).duplicate()
		max_sum += giant.max_hp - int(giant.history.get("soul_hp", 0)) - int(giant.history.get("lord_hp", 0))
		hp_sum += mini(giant.hp, giant.max_hp - int(giant.history.get("soul_hp", 0)) - int(giant.history.get("lord_hp", 0)))
	cards.append_array(picked)
	giant.undead = false
	giant.history["giant"] = size + 1
	giant.history["giant_cards"] = cards.slice(0, GIANT_CARDS[GIANT_MAX - 1])
	giant.history["soul_hp"] = 0
	giant.history["lord_hp"] = 0
	if giant.type_id != MercTypes.LINES[GIANT_LINE][tier - 1]:
		giant._apply_type(MercTypes.LINES[GIANT_LINE][tier - 1])
	giant.bonus_max_hp = max_sum - giant.type_max_hp()
	giant.max_hp = max_sum
	giant.hp = clampi(hp_sum, 1, max_sum)
	giant.undead = true
	giant.refresh_cards()
	giant.image = load(giant._image_file())
	for bone in materials:
		leave_party(bone, party)
	if giant not in party:
		party.append(giant)
		Tally.enroll([giant], false)
	sync_bone(giant, party)
	return giant



static func leave_party(bone: Merc, party: Array = Battle.party) -> void:
	for slot in [Equipment.WEAPON, Equipment.ARMOR]:
		var previous_heir:= Heirlooms.of_merc(bone, slot)
		var id: String = bone.unequip(slot)
		if id != "":
			Heirlooms.on_unequip(bone, previous_heir, slot)
			Repair.stash_put(id, bone.last_wear if slot == Equipment.ARMOR else 0)
	Tally.note_left(bone)
	party.erase(bone)
	Run.eligible.erase(bone)



static func splash_percent(merc: Merc) -> int:
	var size:= giant_size(merc)
	return GIANT_SPLASH[size - 1] if size > 0 else 0



static func giant_mend_cost(party: Array = Battle.party) -> int:
	return giant_size(giant_of(party)) * GIANT_MEND_PER



static func giant_mend_ready(party: Array = Battle.party) -> bool:
	var giant:= giant_of(party)
	return giant != null and giant.hp > 0 and giant.hp < giant.max_hp and can_spend(giant_mend_cost(party))



static func mend_giant(party: Array = Battle.party) -> bool:
	if not giant_mend_ready(party):
		return false
	var giant:= giant_of(party)
	spend(giant_mend_cost(party), party)
	set_bone_hp(giant, giant.max_hp)
	return true



static func special_line(merc: Merc) -> String:
	if is_knight(merc):
		return L.t("r487.knight.rule", { "hp": L.t("r497.knight.hp_full" if knight_rise_full() else "r497.knight.hp_half") })
	if is_giant(merc):
		var size:= giant_size(merc)
		return L.t("r487.giant.rule", { "size": size, "max": GIANT_MAX, "splash": splash_percent(merc), "heavy": L.t("r487.giant.rule_heavy") if size >= GIANT_HEAVY_SIZE else "",
			"castle": L.t("r487.giant.rule_castle", { "n": GIANT_CASTLE_CUT }) if size >= GIANT_CASTLE_SIZE else "" })

	return kind_line(merc)













const SOUL_TRAIT:= "necro_soul_reaper"
const REAP_ATTACK:= 6
const REAP_SOULS:= 1
const REAP_RAISE:= 1
const REAP_KILL_CORPSES:= 1

const CORPSE_HP:= 10
const CORPSE_TIER:= 1

const REAP_KILL_SOULS:= 3
const CORPSE_PUPPET_DAMAGE:= 8
const CORPSE_WALL_BLOCK:= 5
const CORPSE_CHAIN_DAMAGE:= 8

const ALTAR_NEED:= 5
const ALTAR_PER_TIER:= 6
const ALTAR_SOULS:= 5



static func soul_path(party: Array = Battle.party) -> bool:
	return path_of(necromancer(party)) == SOUL_PATH



static func soul_reaper(party: Array = Battle.party) -> bool:
	var necro:= necromancer(party)
	return necro != null and necro.path_perk() == SOUL_TRAIT



static func corpse_count(hp: int) -> int:
	return ceili(maxi(hp, 0) / float(CORPSE_HP))



static func altar_damage(party: Array = Battle.party) -> int:
	var necro:= necromancer(party)
	return ALTAR_PER_TIER * (clampi(necro.tier, 1, MAX_TIER) if necro != null else 1)












const PERK_BONE_SUPPLY:= "necro_bone_supply"
const PERK_DEAD_COMMAND:= "necro_dead_command"
const PERK_BONE_BOND:= "necro_bone_bond"
const PERK_UNDYING_OATH:= "necro_undying_oath"
const PERK_SOUL_HUNGER:= "necro_soul_hunger"
const PERK_CORPSE_PILE:= "necro_corpse_pile"
const PERK_HADES_TOLL:= "necro_hades_toll"
const PERK_OFFERING_RUSH:= "necro_offering_rush"

const SUPPLY_ARMOR_NUM:= 2

const COMMAND_DAMAGE:= 3

const BOND_PERCENT:= 50

const OATH_GIANT_CUT:= 5

const HUNGER_SOULS:= 1

const PILE_CORPSES:= 2

const TOLL_CUT:= 2

const RUSH_BONE_BLOCK:= 6
const RUSH_CORPSE_BLOCK:= 3



static func necro_perk(id: String, party: Array = Battle.party) -> bool:
	var necro:= necromancer(party)
	return necro != null and id in necro.perks



static func undead_armor(value: int) -> int:
	if necro_perk(PERK_BONE_SUPPLY):
		return value * SUPPLY_ARMOR_NUM / ARMOR_DIVISOR
	return value / ARMOR_DIVISOR



static var avatar_cut:= 0



static func card_soul_cost(card: CardData, party: Array = Battle.party) -> int:
	if card == null or card.soul_cost <= 0:
		return 0
	var base: int = card.soul_cost

	if card.necro_trick == "torrent" and soul_card_tier() >= 4:
		base = TORRENT_SOULS_60

	base = maxi(base - avatar_cut, 0)
	return maxi(base - TOLL_CUT, 0) if necro_perk(PERK_HADES_TOLL, party) else base




const TORRENT_SOULS_60:= 4
const TORRENT_DRAW:= 2

static func torrent_uses() -> int:
	return 2 if soul_card_tier() >= 3 else 1

static func torrent_energy() -> int:
	return 3 if soul_card_tier() >= 5 else 2



static func knight_rise_hp(knight: Merc, party: Array = Battle.party) -> int:
	return knight.max_hp if necro_perk(PERK_UNDYING_OATH, party) else maxi(knight.max_hp / 2, 1)



static func knight_rise_full(party: Array = Battle.party) -> bool:
	return necro_perk(PERK_UNDYING_OATH, party)



static func giant_cost_at(size: int, party: Array = Battle.party) -> int:
	return GIANT_COSTS[size] - (OATH_GIANT_CUT if necro_perk(PERK_UNDYING_OATH, party) else 0)





static func extra_base(card: CardData) -> int:
	match card.necro_trick:
		"shroud":
			return SHROUD_EXTRA
		"sip":
			return SIP_PLUS
		"order":
			return CardData.BONE_ORDER_DAMAGE
		"march":
			return card.damage
		"final":
			return card.damage * FINAL_TIMES
		"kshield":
			return CardData.KNIGHT_SHIELD_BACK
		"kcharge":
			return CardData.KNIGHT_CHARGE_PER
		"puppet":
			return CORPSE_PUPPET_DAMAGE
		"rotwall":
			return CORPSE_WALL_BLOCK
		"chain":
			return CORPSE_CHAIN_DAMAGE
		"blast":
			return BLAST_PER_TIER
	return -1



static func extra_text_for(card: CardData, tier: int) -> String:
	var base:= extra_base(card)
	if base < 0 or tier <= 1:
		return ""
	return L.t("r488.extra." + card.necro_trick, { "n": card.scaled(base, tier) })













const KIND_DEAD:= "dead"

const KIND_TYPES:= {
	"wolf": ["wolf", "dire_wolf", "wild_dog", "white_wolf", "old_wolf", "gs_forest_wolf", "grave_dog", "lynx", "lynx_leader"],
	"beast": ["bear", "young_bear", "boar", "sow", "resin_boar", "bison", "great_stag", "badger", "man_eater"],
	"bird": ["great_eagle", "raven", "old_raven", "snow_eagle"],
	"bug": ["giant_spider", "giant_toad", "toad_lord"],
	"goblin": ["goblin", "goblin_archer", "goblin_firestarter"],
	"orc": ["orc", "young_orc", "scrap_orc", "maul_orc", "orc_crusher", "gs_berserker", "gs_wolf_rider", "gs_wolf_master", "gs_shaman", "gs_warchief", "gs_warlord"],
	"troll": ["troll"],
	"wraith": ["wraith", "wailing_woman", "hanged_ghost"],
	"vampire": ["vampire"],
	"wyvern": ["dr_wyvern"],
}

const KINDS:= ["wolf", "beast", "bird", "bug", "goblin", "orc", "troll", "wraith", "vampire", "wyvern"]

const HUMAN_TYPES:= ["dr_cultist", "dr_priest"]

const NO_RAISE_PREFIXES:= ["ru_", "sp_"]
const NO_RAISE_TYPES:= ["dr_head", "dr_body", "dr_tail"]
const NO_RAISE_FACTIONS:= ["quest", "ruin", "serpent"]

const KIND_BODY:= {
	"wolf": ["槍", 100, 50], "beast": ["盾", 120, 60], "bird": ["弓", 80, 0], "bug": ["槍", 90, 50], "goblin": ["弓", 80, 50],
	"orc": ["盾", 110, 80], "troll": ["盾", 150, 80], "wraith": ["弓", 60, 0], "vampire": ["槍", 100, 50], "wyvern": ["盾", 150, 100],
}

const DEAD_HP:= 10

const KIND_CARD_TIERS:= { 1: ["a", "a", "b"], 2: ["c"], 3: ["a"], 4: ["b"], 5: ["d"] }

const KIND_CARD_PREFIX:= "kb_"

const KIND_IMAGE:= "res://images/kin_bone_%s.png"



const KIND_STAR_IMAGE:= "res://images/kin_bone_%s_star%d.png"
const SKELETON_STAR_IMAGE:= "res://images/kin_skeleton_%s_star%d.png"

const SKELETON_LINE_FILES:= { "盾": "shield", "槍": "spear", "弓": "bow", "ならず者": "rogue", "工兵": "engineer", "": "spear" }

const KIND_MARK_RATIO:= 0.42

const WOLF_PACK:= 1
const ORC_RAGE:= 4
const TROLL_REGEN:= 3
const WRAITH_CUT:= 2
const BUG_POISON:= 2
const VAMPIRE_PERCENT:= 30
const SWALLOW_HP:= 20



static func is_kind_bone(merc: Merc) -> bool:
	return merc != null and String(merc.history.get("bone_kind", "")) in KINDS



static func kind_of(merc: Merc) -> String:
	if merc == null:
		return ""
	return String(merc.history.get("bone_kind", ""))



static func kind_of_type(type_id: String, faction: String) -> String:
	if faction in HUMAN_FACTIONS or type_id in HUMAN_TYPES:
		return ""
	for kind in KIND_TYPES:
		if type_id in KIND_TYPES[kind]:
			return kind

	match faction:
		"undead":
			return KIND_DEAD
		"beast":
			return "beast"
		"greenskin":
			return "orc"
	return ""



static func raisable_type(type_id: String, faction: String, party: Array = Battle.party) -> bool:
	for prefix in NO_RAISE_PREFIXES:
		if type_id.begins_with(prefix):
			return false
	if type_id in NO_RAISE_TYPES or faction in NO_RAISE_FACTIONS:
		return false
	if faction in HUMAN_FACTIONS or type_id in HUMAN_TYPES:
		return true
	var kind:= kind_of_type(type_id, faction)
	if kind == "":
		return false
	return not (kind == "wyvern" and has_wyvern(party))



static func has_wyvern(party: Array = Battle.party) -> bool:
	return party.any(func(one): return one is Merc and String(one.history.get("bone_kind", "")) == "wyvern")



static func kind_hp(merc: Merc, value: int) -> int:
	if not is_kind_bone(merc):
		return value
	return roundi(value * int(KIND_BODY[merc.history["bone_kind"]][1]) / 100.0)



static func kind_armor(merc: Merc, value: int) -> int:
	if not is_kind_bone(merc):
		return value
	return roundi(value * int(KIND_BODY[merc.history["bone_kind"]][2]) / 100.0)



static func kind_card_path(kind: String, letter: String, merc: Merc = null) -> String:
	if kind == "goblin" and letter == "a" and merc != null and merc.line() == "弓":
		return "res://cards/%sgoblin_a_far.tres" % KIND_CARD_PREFIX
	return "res://cards/%s%s_%s.tres" % [KIND_CARD_PREFIX, kind, letter]



static func kind_cards(merc: Merc) -> Dictionary:
	var cards:= {}
	var kind:= String(merc.history.get("bone_kind", ""))
	for card_tier in KIND_CARD_TIERS:
		if merc.tier < int(card_tier):
			continue
		for letter in KIND_CARD_TIERS[card_tier]:
			var path:= kind_card_path(kind, letter, merc)
			if ResourceLoader.exists(path):
				cards[path] = int(cards.get(path, 0)) + 1
	return cards



static func kind_name(kind: String) -> String:
	return L.t("r491.kind.%s.name" % kind)



static func kind_ability_line(kind: String) -> String:
	return L.t("r491.ability_line", { "name": L.t("r491.kind.%s.ability" % kind), "text": L.t("r491.kind.%s.ability_text" % kind) })



static func star_image(merc: Merc) -> String:
	if merc == null:
		return ""
	var tier:= clampi(merc.tier, 1, MAX_TIER)
	var path:= ""
	if is_kind_bone(merc):
		var kind:= String(merc.history["bone_kind"])
		path = KIND_STAR_IMAGE % [kind, tier]
		if not ResourceLoader.exists(path):
			path = KIND_IMAGE % kind
	else:
		var line:= MercTypes.line_of(merc.type_id)
		if SKELETON_LINE_FILES.has(line):
			path = SKELETON_STAR_IMAGE % [SKELETON_LINE_FILES[line], tier]
	return path if path != "" and ResourceLoader.exists(path) else ""




static var _kind_images:= {}


static func kind_image(merc: Merc, base: Texture2D) -> Texture2D:
	if base == null or not is_kind_bone(merc) or base is ImageTexture:
		return base
	var kind:= String(merc.history["bone_kind"])
	if ResourceLoader.exists(KIND_IMAGE % kind):
		return base
	var from:= String(merc.history.get("bone_from", ""))
	var mark_path: String = String(EnemyTypes.TYPES.get(from, {}).get("image", ""))
	if mark_path == "" or not ResourceLoader.exists(mark_path):
		return base
	var key:= "%s|%s" % [base.resource_path, mark_path]
	if _kind_images.has(key):
		return _kind_images[key]
	var made: Texture2D = base
	var picture:= base.get_image()
	var mark_tex:= load(mark_path) as Texture2D
	var mark: Image = mark_tex.get_image() if mark_tex != null else null
	if picture != null and not picture.is_empty() and mark != null and not mark.is_empty():
		picture = picture.duplicate()
		if picture.is_compressed():
			picture.decompress()
		picture.convert(Image.FORMAT_RGBA8)
		mark = mark.duplicate()
		if mark.is_compressed():
			mark.decompress()
		mark.convert(Image.FORMAT_RGBA8)
		var side:= maxi(int(picture.get_width() * KIND_MARK_RATIO), 8)
		var high:= maxi(int(side * mark.get_height() / float(maxi(mark.get_width(), 1))), 8)
		mark.resize(side, high, Image.INTERPOLATE_BILINEAR)

		var at:= Vector2i(picture.get_width() - side, picture.get_height() - high)
		var plate:= Image.create(side, high, false, Image.FORMAT_RGBA8)
		plate.fill(Color(0.1, 0.1, 0.1, 0.35))
		picture.blend_rect(plate, Rect2i(Vector2i.ZERO, plate.get_size()), at)
		picture.blend_rect(mark, Rect2i(Vector2i.ZERO, mark.get_size()), at)
		made = ImageTexture.create_from_image(picture)
	_kind_images[key] = made
	return made



static func make_kind_bone(entry: Dictionary, taken: Array) -> Merc:
	var kind: String = entry.get("kind", "")
	var tier: int = clampi(int(entry.get("tier", 1)), 1, MAX_TIER)
	var line: String = entry.get("line", KIND_BODY[kind][0])
	if not MercTypes.LINES.has(line):
		line = KIND_BODY[kind][0]
	var merc:= Merc.new(MercTypes.LINES[line][tier - 1], MercTypes.kin_name("skeleton", taken))
	merc.history["bone_kind"] = kind
	merc.history["bone_from"] = String(entry.get("type_id", ""))
	merc.set_kin("skeleton")
	merc.history["joined"] = L.t("camp.raise.joined", { "name": MercTypes.shown_name(entry.get("name", "")) })

	merc._apply_type(merc.type_id)
	merc.offers.clear()
	merc.hp = merc.max_hp
	merc.undead = true
	sync_bone(merc)
	merc.history["hp"] = merc.max_hp
	return merc



static func forge_kind(bone: Merc) -> bool:
	if not is_kind_bone(bone) or bone.tier >= MAX_TIER:
		return false
	var line:= bone.line()
	if not MercTypes.LINES.has(line):
		line = KIND_BODY[bone.history["bone_kind"]][0]
	var was:= bone.undead
	bone.undead = false
	bone._apply_type(MercTypes.LINES[line][bone.tier])
	bone.hp = bone.max_hp
	bone.undead = was
	return true



static func kind_line(merc: Merc) -> String:
	var kind:= kind_of(merc)
	return kind_ability_line(kind) if kind in KINDS or kind == KIND_DEAD else ""



static func entry_kind_name(entry: Dictionary) -> String:
	var kind: String = entry.get("kind", "")
	return kind_name(kind) if kind in KINDS else ""



static func kin_extra_for(card: CardData, tier: int) -> String:
	if card.kin_num <= 0 or tier <= 1 or not L.has("r491.extra." + card.kin_trick):
		return ""
	return L.t("r491.extra." + card.kin_trick, { "n": card.scaled(card.kin_num, tier) })
