class_name Endless
extends RefCounted













const Battle:= preload("res://scripts/battle.gd")


const REST_EVERY:= 5
const REST_HEAL_PERCENT:= 30

const RARE_EVERY:= 10

const LOOP_POWER:= 0.25

const GROWTH:= 1.06
const SURGE:= 2.0
const SURGE_AFTER:= 50

const POWER_CAP:= 1000000000.0

const EMPIRE_NAMES:= ["ヴォルフラム", "ゲルトルート", "ジークフリート", "ブリュンヒルト", "ラインハルト", "エッカルト", "ヒルデガルト", "ゴットフリート",
	"クニグンデ", "リヒャルト", "ディートリヒ", "マティルデ", "ヘルムート", "ウルリケ", "コンラート", "ヴァルトラウト", "ルートヴィヒ", "イルムガルト",
	"ベルトルト", "アーデルハイト", "オットー", "フリーデリケ", "ハインリヒ", "ローゼマリー", "ギュンター", "エルフリーデ", "ヴィルヘルム", "ジークリンデ",
	"レオポルト", "ハルトムート"]


const WIN_GOLD:= 40
const BOSS_WIN_GOLD:= 60

const BOSS_MERIT:= 6

const REST_POUCH:= ["pc_bandage", "pc_rivets", "pc_salts", "pc_tourniquet", "pc_holy", "pc_splint", "pc_whistle", "pc_poultice", "pc_mead", "pc_prayer"]

const COLOR:= Color(1.0, 0.62, 0.35)





const WAVES:= [
	{ "foes": ["footman", "spearman", "archer"] },
	{ "foes": ["dire_wolf", "dire_wolf", "giant_spider"] },
	{ "foes": ["orc", "maul_orc", "goblin_archer"] },
	{ "foes": ["rusted_armor", "wraith", "skeleton_archer", "wailing_woman"] },
	{ "foes": ["machete", "bandit_chief", "deserter", "poacher"] },
	{ "foes": ["bearskin", "huscarl", "skald", "axe_thrower"] },
	{ "foes": ["altar_guard", "altar_guard", "witch", "flagellant"] },
	{ "foes": ["bear", "bison", "great_stag"] },
	{ "foes": ["man_at_arms", "halberdier", "crossbowman", "field_captain"] },

	{ "foes": ["im_knight", "im_knight", "im_eagle", "im_arbalest"] },

	{ "foes": ["orc_crusher", "maul_orc", "scrap_orc", "goblin_archer"], "elites": [[0, ["armored"]]] },
	{ "foes": ["huscarl", "huscarl", "jarl", "axe_thrower"], "elites": [[2, ["frenzied"]]] },
	{ "foes": ["white_wolf", "white_wolf", "old_wolf"], "elites": [[2, ["nimble"]]] },
	{ "foes": ["bouncer", "robber_knight", "deserter", "poacher"], "elites": [[1, ["tenacious"]]] },
	{ "foes": ["knight", "guard", "marksman", "siege_bowman"], "elites": [[0, ["giant"]]] },
	{ "foes": ["barrow_lord", "barrow_warrior", "wailing_woman", "skeleton_archer"], "elites": [[0, ["wary"]]] },
	{ "foes": ["high_priest", "altar_guard", "witch", "flagellant"], "elites": [[0, ["commanding"]]] },
	{ "foes": ["man_eater", "bear", "snow_eagle"], "elites": [[0, ["armored"]]] },
	{ "foes": ["troll", "orc_crusher", "maul_orc"], "elites": [[0, ["frenzied"]]] },

	{ "foes": ["im_cuirassier", "im_black_knight", "im_eagle", "im_artificer", "im_arbalest"], "elites": [[1, ["armored"]], [0, ["frenzied"]]], "power": 130 },

	{ "foes": ["knight", "knight", "marksman", "marksman"], "elites": [[0, ["armored"]], [2, ["wary"]]] },
	{ "foes": ["robber_knight", "noble_bandit", "bouncer", "deserter"], "elites": [[1, ["nimble", "frenzied"]]] },
	{ "foes": ["barrow_lord", "barrow_lord", "wraith", "wailing_woman"], "elites": [[0, ["giant"]], [1, ["wary"]]] },
	{ "foes": ["jarl", "huscarl", "huscarl", "skald", "axe_thrower"], "elites": [[0, ["frenzied", "armored"]]] },
	{ "foes": ["bb_veteran", "bb_bannerman", "bb_captain", "bb_crossbow", "bb_crossbow"], "leader": 2 },
	{ "foes": ["old_wolf", "man_eater", "white_wolf", "snow_eagle"], "elites": [[0, ["nimble"]], [1, ["frenzied"]]] },
	{ "foes": ["troll", "troll", "orc_crusher", "goblin_archer"], "elites": [[0, ["armored"]], [1, ["wary"]]] },
	{ "foes": ["high_priest", "high_priest", "altar_guard", "witch"], "elites": [[0, ["commanding", "wary"]]] },
	{ "foes": ["kg_knight", "kg_knight", "kg_pikeman", "kg_crossbow", "kg_drummer"], "elites": [[0, ["giant"]], [1, ["frenzied"]]] },

	{ "foes": ["im_black_knight", "im_black_knight", "im_eagle", "im_grandmaster", "im_artificer"], "leader": 3, "elites": [[0, ["giant"]], [1, ["armored"]], [2, ["tenacious"]]], "power": 130 },

	{ "foes": ["ud_corpse", "ud_corpse", "ud_archer", "ud_acolyte"], "leader": 3, "elites": [[0, ["armored"]]] },
	{ "foes": ["knight", "guard", "guard", "marksman", "rival_captain"], "elites": [[0, ["giant"]], [4, ["commanding"]]] },
	{ "foes": ["bb_soldier", "bb_soldier", "bb_bannerman", "bb_crossbow"], "leader": 2, "elites": [[0, ["armored"]], [1, ["frenzied"]]] },
	{ "foes": ["man_eater", "man_eater", "old_wolf", "snow_eagle"], "elites": [[0, ["giant"]], [2, ["nimble", "frenzied"]]] },
	{ "foes": ["ud_headless", "ud_corpse", "ud_king", "ud_archer", "ud_archer"], "leader": 2, "elites": [[0, ["armored"]]] },
	{ "foes": ["noble_bandit", "robber_knight", "robber_knight", "bouncer"], "elites": [[1, ["armored", "frenzied"]], [2, ["tenacious"]]] },
	{ "foes": ["gs_warchief", "gs_wolf_rider", "gs_wolf_rider", "gs_wolf_rider"], "leader": 0, "elites": [[1, ["nimble"]], [2, ["frenzied"]]] },
	{ "foes": ["jarl", "jarl", "huscarl", "skald", "axe_thrower"], "elites": [[0, ["giant"]], [1, ["frenzied", "wary"]]] },
	{ "foes": ["dr_cultist", "dr_cultist", "dr_cultist", "dr_wyvern"], "leader": 3, "elites": [[0, ["armored"]], [1, ["frenzied"]]] },
	{ "foes": ["kg_knight", "kg_knight", "kg_bannerman", "kg_marshal", "kg_drummer"], "leader": 3, "elites": [[0, ["giant"]]] },

	{ "foes": ["barrow_lord", "barrow_lord", "vampire", "wailing_woman"], "elites": [[0, ["giant", "tenacious"]], [1, ["armored"]]] },
	{ "foes": ["bb_veteran", "bb_bannerman", "bb_captain", "bb_crossbow", "bb_crossbow"], "leader": 2, "elites": [[0, ["giant"]], [3, ["wary"]]] },
	{ "foes": ["troll", "troll", "troll", "goblin_archer"], "elites": [[0, ["armored", "frenzied"]], [1, ["giant"]]] },
	{ "foes": ["ud_corpse", "ud_corpse", "ud_archer", "ud_acolyte"], "leader": 3, "elites": [[0, ["armored"]], [1, ["giant"]]] },
	{ "foes": ["gs_berserker", "gs_berserker", "gs_warlord", "gs_wolf_rider", "gs_shaman"], "leader": 2, "elites": [[0, ["frenzied"]], [1, ["armored"]]] },
	{ "foes": ["rival_captain", "knight", "knight", "guard", "marksman"], "elites": [[1, ["giant", "frenzied"]], [2, ["armored", "wary"]]] },
	{ "foes": ["dr_cultist", "dr_cultist", "dr_priest"], "leader": 2, "elites": [[0, ["giant"]], [1, ["frenzied"]]] },
	{ "foes": ["kg_knight", "kg_knight", "kg_knight", "kg_crossbow", "kg_drummer"], "elites": [[0, ["giant", "frenzied"]], [1, ["armored", "wary"]], [2, ["tenacious"]]] },
	{ "foes": ["ud_headless", "ud_corpse", "ud_king", "ud_archer", "ud_archer"], "leader": 2, "elites": [[0, ["giant"]], [3, ["frenzied"]]] },
	{ "foes": ["kg_knight", "kg_knight", "kg_bannerman", "kg_marshal", "kg_drummer"], "leader": 3, "elites": [[0, ["giant", "frenzied"]], [1, ["armored", "tenacious"]]] },
]



static func active() -> bool:
	return Run.endless_wave > 0



static func wins() -> int:
	return maxi(Run.endless_wave - 1, 0)



static func loop_of(wave: int) -> int:
	return maxi(wave - 1, 0) / WAVES.size()



static func base_power(wave: int) -> float:
	var n:= maxi(wave, 1)
	var scale:= pow(GROWTH, mini(n, SURGE_AFTER) - 1)
	if n > SURGE_AFTER:
		scale *= pow(SURGE, mini(n - SURGE_AFTER, 40))
	return minf(scale, POWER_CAP)



static func power(wave: int) -> Array:
	var scale:= minf(base_power(wave) * int(row(wave).get("power", 100)) / 100.0, POWER_CAP)
	return [scale, scale]



static func power_text(wave: int) -> String:
	var scale: float = power(wave)[0]
	return str(roundi(scale)) if scale >= 100.0 else "%.1f" % scale



static func surging(wave: int) -> bool:
	return wave > SURGE_AFTER



static func empire_wave(wave: int) -> bool:
	return row(wave)["foes"].any(func(id): return EnemyTypes.TYPES.get(id, {}).get("faction", "") == EnemyTypes.EMPIRE)



static func name_foes(foes: Array, made: Dictionary) -> void:
	var wave:= int(made.get("endless", 0))
	if wave <= 0:
		return
	for i in foes.size():
		var foe: Enemy = foes[i]
		if foe.faction == EnemyTypes.EMPIRE:

			var short_key:= "empire.short." + foe.type_id
			foe.display_name = L.t("empire.named", { "type": L.t(short_key) if L.has(short_key) else foe.display_name, "name": empire_name(wave, i) })



static func empire_name(wave: int, index: int) -> String:
	return EMPIRE_NAMES[posmod(wave * 11 + index * 7, EMPIRE_NAMES.size())]



static var told:= {}
static func camp_notices() -> PackedStringArray:
	var lines: PackedStringArray = []
	var wave:= Run.endless_wave
	if wave <= 0:
		return lines
	if wave == 1 and Run.difficulty > 0 and not told.has("no_hardship"):
		told["no_hardship"] = true
		lines.append(L.t("endless.no_hardship", { "level": Run.difficulty }))
	if empire_wave(wave) and not EnemyTypes.TYPES.keys().any(func(id): return EnemyTypes.TYPES[id]["faction"] == EnemyTypes.EMPIRE and Records.knows_enemy(id)) \
		and not told.has("empire_%d" % wave):
		told["empire_%d" % wave] = true
		lines.append(L.t("empire.notice"))
	if wave == SURGE_AFTER + 1 and not told.has("surge"):
		told["surge"] = true
		lines.append(L.t("endless.surge_notice"))
	return lines




const STORY:= {
	"start": [1, "endless.story.start", -1],
	"w10": [10, "endless.story.w10", 0],
	"w20": [20, "endless.story.w20", 1],
	"w30": [30, "endless.story.w30", 3],
	"w30_after": [31, "endless.story.w30_after", -1],
	"w50": [51, "endless.story.w50", -1],
}



static func story_at(wave: int) -> String:
	for id in STORY:
		if int(STORY[id][0]) == wave:
			return id
	return ""



static func story_lines(id: String) -> PackedStringArray:
	if not STORY.has(id):
		return PackedStringArray()
	var wave: int = STORY[id][0]
	var index: int = STORY[id][2]
	var who:= ""
	if index >= 0:
		var type_id: String = row(wave)["foes"][index]
		var short_key:= "empire.short." + type_id
		who = L.t("empire.named", { "type": L.t(short_key) if L.has(short_key) else EnemyTypes.type_name(type_id, type_id), "name": empire_name(wave, index) })
	return Narration.split(L.t(STORY[id][1], { "who": who }))



static func take_story() -> PackedStringArray:
	var id:= story_at(Run.endless_wave)
	if id == "" or id in Run.endless_told:
		return PackedStringArray()
	Run.endless_told.append(id)
	return story_lines(id)



static func told_before(wave: int) -> Array:
	var told_ids:= []
	for id in STORY:
		if int(STORY[id][0]) < wave:
			told_ids.append(id)
	return told_ids



static func row(wave: int) -> Dictionary:
	return WAVES[maxi(wave - 1, 0) % WAVES.size()]



static func is_boss(wave: int) -> bool:
	return row(wave).has("leader")



static func fit_crowns(type_id: String, crowns: Array) -> Array:
	var kept:= []
	for id in crowns:
		if not Crowns.CROWNS.has(id) or not Crowns.allowed(id, type_id):
			continue
		if Crowns.CONFLICTS.any(func(pair): return id in pair and (pair[0] in kept or pair[1] in kept)):
			continue
		kept.append(id)
	return kept



static func contract(wave: int) -> Dictionary:
	var line:= row(wave)
	var encounter: Array = line["foes"].duplicate()
	var boss: bool = line.has("leader")
	var skulls: int = Contracts.DANGEROUS if wave > 10 or boss else Contracts.NORMAL
	var made:= {
		"name": L.t("endless.contract", { "n": wave }),
		"faction": EnemyTypes.TYPES[encounter[0]]["faction"],
		"encounter": encounter,
		"skulls": skulls,
		"reward": BOSS_WIN_GOLD if boss else WIN_GOLD,
		"merit": BOSS_MERIT if boss else int(Contracts.MERIT[skulls]),
		"weapons": {},
		"loot": "",
		"fitting": "",
		"endless": wave,
	}
	if boss:

		made["boss"] = "endless"
		made["leader"] = int(line["leader"])

	for pair in line.get("elites", []):
		var index: int = pair[0]
		if index >= encounter.size():
			continue
		var crowns:= fit_crowns(encounter[index], pair[1])
		if crowns.is_empty():
			continue
		var picked:= { "index": index, "crowns": crowns }
		if made.has("elite"):
			var more: Array = made.get("elite_more", [])
			more.append(picked)
			made["elite_more"] = more
		else:
			made["elite"] = picked
	return made



static func foe_names(wave: int) -> String:
	var made:= contract_shape(wave)
	var names: PackedStringArray = []
	for i in made["foes"].size():
		var id: String = made["foes"][i]
		var crowns: Array = made["crowns"].get(i, [])
		names.append(Crowns.elite_name(id, crowns) if not crowns.is_empty() else EnemyTypes.type_name(id, id))
	return L.t("endless.sep").join(names)



static func contract_shape(wave: int) -> Dictionary:
	var line:= row(wave)
	var crowns:= {}
	for pair in line.get("elites", []):
		if pair[0] < line["foes"].size():
			var fitted:= fit_crowns(line["foes"][pair[0]], pair[1])
			if not fitted.is_empty():
				crowns[pair[0]] = fitted
	return { "foes": line["foes"], "crowns": crowns, "leader": int(line.get("leader", -1)) }



static func rest_left() -> int:
	var wave:= maxi(Run.endless_wave, 1)
	return REST_EVERY - (wave - 1) % REST_EVERY



static func title() -> String:
	return L.t("endless.title", { "n": Run.endless_wave, "wins": wins() })



static func next_line() -> String:
	var text:= L.t("endless.next", { "names": foe_names(Run.endless_wave) })
	if is_boss(Run.endless_wave):
		text += L.t("endless.boss_mark")

	text += L.t("endless.power_note", { "power": power_text(Run.endless_wave) })
	return text



static func start() -> void:
	Run.endless_wave = 1
	Run.endless_rest = false
	Run.endless_told = []
	told.erase("no_hardship")

	Records.note_map_seen("pass")
	Run.play_clock_on = true
	Run.contract = {}
	Run.camp_state = {}
	Run.place = "camp"
	Run.provisions = []



static func depart() -> void:
	Run.settle_merit()
	Run.contract = contract(Run.endless_wave)
	Run.camp_state = {}
	Run.place = "battle"



static func after_win() -> void:
	if Run.endless_wave % REST_EVERY == 0:
		Run.endless_rest = true
	Run.endless_wave += 1



static func rare_due(made: Dictionary) -> bool:
	return int(made.get("endless", 0)) > 0 and int(made["endless"]) % RARE_EVERY == 0



static func take_rest(party: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not Run.endless_rest:
		return lines
	for merc: Merc in party:
		if not merc.is_dead():
			Run.heal_percent(merc, REST_HEAL_PERCENT)
	lines.append(L.t("endless.rest.heal", { "percent": REST_HEAL_PERCENT }))

	var paid:= Repair.repair(party, true, true)
	Run.endless_rest = false

	Run.camp_state[Smithy.SMITHY_MARK] = true
	lines.append(L.t("endless.rest.repair", { "gold": paid }) if paid > 0 else L.t("endless.rest.no_repair"))
	var item: String = REST_POUCH[(wins() / REST_EVERY - 1 + REST_POUCH.size()) % REST_POUCH.size()]
	if Pouch.gain(item):
		lines.append(L.t("endless.rest.pouch", { "item": Pouch.item_name(item) }))
	else:
		lines.append(L.t("endless.rest.pouch_full", { "item": Pouch.item_name(item) }))
	lines.append(L.t("smithy.rest_notice"))

	Run.camp_state[Market.MERCHANT_MARK] = Market.stock_merchant(Run.endless_wave - 1)
	lines.append(L.t("endless.merchant.notice"))
	return lines



static func finish(party: Array) -> PackedStringArray:
	var notices:= Records.finish_endless(wins(), party)
	SaveGame.erase()
	Records.keep_backup()
	return notices



static func end_title() -> String:
	return L.t("endless.end_title", { "wins": wins() })



static func end_heads() -> PackedStringArray:
	var heads: PackedStringArray = [L.t("endless.end_head", { "n": Run.endless_wave, "wins": wins() })]
	var best:= Records.endless_best(Run.difficulty)
	if not best.is_empty():
		heads.append(L.t("endless.end_best", { "wins": int(best.get("wins", 0)), "level": Run.difficulty }))
	return heads
