class_name Remake
extends RefCounted











const Battle:= preload("res://scripts/battle.gd")



const POISON:= "poison"
const POISON_PATHS:= ["shadow", "rg_venom"]

const PARTNER_CONDS:= ["combo_with", "crew", "front_with", "hit_by", "crew_all"]

const CREW_CONDS:= ["crew", "crew_all"]


const PATH_PARTNERS:= {

	"shield": ["sword", "axe", "bow", "en_fort", "banner", "ならず者"],
	"sword": ["盾", "槍", "弓", "rg_dagger", "banner", POISON, "axe"],
	"axe": ["盾", "槍", "sniper", "lance", "en_trap", "banner", "sword"],
	"spear": ["盾", "sword", "axe", "弓", "lance", "rg_dagger"],
	"banner": ["盾", "sword", "axe", "槍", "弓", "ならず者", "工兵"],
	"lance": ["rg_dagger", "en_trap", "axe", "sword", "盾", "弓", "槍"],
	"bow": ["盾", "槍", "banner", "sword", "rg_dagger", "en_fort"],
	"shadow": ["rg_dagger", "槍", "sword", "axe", "bow", "en_trap", "盾"],
	"sniper": ["盾", "槍", "banner", "sword", "axe", "rg_dagger", "bow"],
	"rg_dagger": ["槍", "lance", "盾", "shadow", "rg_venom", "sword", "rg_thief"],
	"rg_venom": ["弓", "shadow", "sword", "rg_dagger", "槍", "axe", "工兵"],
	"rg_thief": ["lance", "槍", "rg_dagger", "en_trap", "axe", "弓", "盾"],
	"en_fort": ["盾", "槍", "弓", "banner", "lance", "en_trap", "en_powder"],
	"en_trap": ["ならず者", "lance", "槍", "弓", "axe", POISON, "en_fort"],
	"en_powder": ["弓", "ならず者", "盾", "banner", "lance", "axe", "en_trap"],
}

const PARTNER_LINE_MAX:= 4



const COMBOS:= {

	"shield": ["shc_back", "shc_knock", "shc_guard_archers", "shc_by_fence", "shc_guard_flag", "shc_hide_rogue", "shc_huddle", "shc_ranks", "shc_shield_charge"],
	"sword": ["swc_from_shield", "swc_after_thrust", "swc_shot_spot", "swc_flank", "swc_under_flag", "swc_poisoned", "swc_with_axe", "swc_dance", "swc_mixed"],
	"axe": ["axc_shield_pain", "axc_after_thrust", "axc_marked_prey", "axc_moved", "axc_trapped", "axc_roar_together", "axc_cut_in", "axc_pack", "axc_van_rear"],

	"spear": ["spc_shield_gap", "spc_invite_sword", "spc_axe_gap", "spc_open_line", "spc_clear_charge", "spc_hold_down", "spc_grove", "spc_long_line", "spc_shield_tier"],
	"banner": ["bnc_shield_under", "bnc_cut_in", "bnc_smash", "bnc_push_on", "bnc_loose", "bnc_flank", "bnc_build", "bnc_grove", "bnc_motley"],
	"lance": ["lcc_drive_hunt", "lcc_into_fence", "lcc_axe_front", "lcc_melee", "lcc_shield_side", "lcc_hound", "lcc_spear_breath", "lcc_wave", "lcc_vanguard"],

	"bow": ["bwc_shield_cover", "bwc_broken_line", "bwc_banner_volley", "bwc_sword_cover", "bwc_hobble", "bwc_over_fence", "bwc_share", "bwc_rain_like", "bwc_rear"],
	"shadow": ["sdc_pouch", "sdc_spear_tip", "sdc_blade", "sdc_rot", "sdc_arrows", "sdc_trap", "sdc_shield_shade", "sdc_share", "sdc_eye"],

	"rg_dagger": ["rgdc_broken_back", "rgdc_pushed_back", "rgdc_shield_round", "rgdc_in_dark", "rgd_gouge", "rgdc_sword_gap", "rgdc_decoy", "rgdc_pincer", "rgdc_melee"],
	"rg_venom": ["rgv_pass_venom", "rgvc_brew", "rgvc_blade_poison", "rgvc_lend", "rgvc_spear", "rgvc_rot_split", "rgvc_keg", "rgvc_plague", "rgvc_rear"],
	"rg_thief": ["rgtc_trip_up", "rgtc_spear_front", "rgtc_make_back", "rgtc_lure_trap", "rgtc_axe_front", "rgtc_stand_target", "rgtc_shield_press", "rgtc_feast", "rgtc_crowd"],
	"sniper": ["snc_guarded", "snc_see_break", "snc_signal", "snc_cut_mark", "snc_crack", "snc_tell_back", "snc_two_aim", "snc_cross", "snc_all_mark"],

	"en_fort": ["enfc_shield", "enfc_spear", "enfc_archers", "enfc_battery", "enfc_gate", "enfc_trap", "enfc_powder", "enfc_split", "enfc_bastion"],
	"en_trap": ["entc_drive", "entc_shove", "entc_spear", "entc_bow", "entc_bite", "entc_poison", "entc_fence", "entc_ground", "entc_band"],
	"en_powder": ["enpc_fire", "enpc_roll", "enpc_shield", "enpc_signal", "enpc_charge", "enpc_axe", "enpc_trap", "enpc_row", "enpc_burn"],
}

const RARES:= {

	"shield": ["shr_unbroken", "shr_proxy_vow", "shr_heavy_shield"],
	"sword": ["swr_mastery", "swr_demon", "swr_flowing"],
	"axe": ["axr_split", "axr_blood_mad", "axr_blade_eater"],
	"盾": ["cmr_steel_unity"],


	"spear": ["spr_disarray", "spr_breach", "spr_forest"],
	"banner": ["bnr_unfallen", "bnr_sharp_order", "bnr_last_flag"],
	"lance": ["lcr_first_glory", "lcr_maneuver", "lcr_rut"],
	"槍": ["cmr_hedge"],

	"bow": ["bwr_quiver", "bwr_sky", "bwr_thousandth"],

	"shadow": ["sdr_miasma_arrow", "sdr_eclipse", "sdr_night_hunter"],
	"sniper": ["snr_hawk", "snr_last", "snr_sight"],
	"弓": ["cmr_sky"],


	"rg_dagger": ["rgdr_blind_walk", "rgdr_blade_dance", "rgdr_shadow_lord"],

	"rg_venom": ["rgvr_snake", "rgvr_venom_cloak", "rgv_x_venom"],
	"rg_thief": ["rgtr_sense", "rgtr_sweep", "rgtr_mirror"],
	"ならず者": ["cmr_rogues"],

	"en_fort": ["enfr_fortress", "enfr_overnight", "enfr_master"],
	"en_trap": ["entr_master", "entr_lord", "entr_net"],
	"en_powder": ["enpr_child", "enpr_big", "enpr_chain"],
	"工兵": ["cmr_works"],

	"necro": ["necro_r_legion", "necro_r_fusion", "necro_r_march_song", "necro_r_copies", "necro_r_rebirth"],
	"necro_soul": ["necro_r_doom_bell", "necro_r_soul_scale", "necro_r_possess", "necro_r_kingdom", "necro_r_death_dance"],
}

const RENAMED_CARDS:= { "enf_ballista": "", "enf_catapult": "", "enf_ram": "" }
static var extra_combos:= {}


static var combos_on:= true

static var tables_on:= true
static var extra_rares:= {}



const RARE_BASE:= 6
const RARE_STEP:= 3
const RARE_ELITE:= 10
const RARE_MAX:= 30

const COMBO_SLOTS:= 1
const AXIS_WEIGHT:= 3

const BOSS_RARES:= 4
const BOSS_RARES_PER_MERC:= 2

const EVENT_RARE_PERCENT:= 25

static var rare_enabled:= true





static func is_of(merc, key: String) -> bool:
	if merc == null:
		return false
	if key == POISON:
		return merc.path in POISON_PATHS
	if MercTypes.LINES.has(key):
		return merc.line() == key
	return merc.path == key



static func is_any(merc, keys) -> bool:
	for key in keys:
		if is_of(merc, key):
			return true
	return false



static func key_name(key: String) -> String:
	return key_long_name(key)




static func key_long_name(key: String) -> String:
	var text:= ""
	if key == POISON:
		text = L.t("remake.key.poison_long")
	elif MercTypes.LINES.has(key):
		text = L.t("remake.key.line", { "line": MercTypes.line_name(key) })
	else:
		text = Paths.path_name(key)
	return text if text.strip_edges() != "" else key



static func keys_text(keys) -> String:
	var names: PackedStringArray = []
	for key in keys:
		names.append(key_name(key))
	return L.t("remake.sep").join(names)




static func keys_badge_text(keys) -> String:
	var all_lines: bool = keys.size() >= 2
	var names: PackedStringArray = []
	for key in keys:
		if not MercTypes.LINES.has(key):
			all_lines = false
			break
		names.append(MercTypes.line_name(key))
	if not all_lines:
		return keys_text(keys)
	return L.t("remake.key.line", { "line": L.t("remake.sep").join(names) })



static func keys_long_text(keys) -> String:
	var names: PackedStringArray = []
	for key in keys:
		names.append(key_long_name(key))
	return L.t("remake.or").join(names)



static func keys_detail_text(keys) -> String:
	var names: PackedStringArray = []
	for key in keys:
		var text:= key_long_name(key)
		if MercTypes.LINES.has(key):
			var paths: PackedStringArray = []
			for path_id in Paths.for_line(key):
				paths.append(Paths.path_name(path_id))
			if not paths.is_empty():
				text = L.t("remake.key.line_paths", { "line": text, "paths": L.t("remake.sep").join(paths) })
		names.append(text)
	return L.t("remake.or").join(names)



static func pass_missing(card: CardData, party: Array = Battle.party) -> bool:
	if card == null or card.pass_with.is_empty() or party.is_empty():
		return false
	return count_in(party, card.pass_with) == 0



static func lines_of_key(key: String) -> Array:
	if key == POISON:
		return ["弓", "ならず者"]
	if MercTypes.LINES.has(key):
		return [key]
	return [Paths.PATHS[key]["line"]] if Paths.PATHS.has(key) else []



static func count_in(party: Array, keys) -> int:
	return party.filter(func(merc): return merc != null and not merc.is_dead() and not merc.escort and is_any(merc, keys)).size()



static func partners_of(card: CardData) -> PackedStringArray:
	if card == null:
		return PackedStringArray()
	if not card.partners.is_empty():
		return card.partners
	return card.cond_with if card.cond in PARTNER_CONDS else PackedStringArray()



static func partner_line(path_id: String) -> String:
	var keys: Array = PATH_PARTNERS.get(path_id, [])

	if keys.is_empty() or not combos_on:
		return ""
	var shown: Array = keys.slice(0, PARTNER_LINE_MAX)
	return L.t("remake.partner_line_more" if keys.size() > PARTNER_LINE_MAX else "remake.partner_line", { "who": keys_text(shown) })





static func combos_of(path_id: String) -> Array:
	return (COMBOS.get(path_id, []) if tables_on else []) + extra_combos.get(path_id, [])



static func rares_of(key: String) -> Array:
	return (RARES.get(key, []) if tables_on else []) + extra_rares.get(key, [])



static func is_rare_id(id: String) -> bool:
	var path:= Paths.card_path(id)
	if not ResourceLoader.exists(path):
		return false
	var card:= load(path) as CardData
	return card != null and card.rare



static func party_card_ids(party: Array = Battle.party) -> Array:
	var ids:= []
	for merc in party:
		if merc == null:
			continue
		for card_path in merc.cards:
			ids.append(String(card_path).get_file().get_basename())
	return ids



static func current_id(id: String) -> String:
	var now: String = RENAMED_CARDS.get(id, id)
	return now if now != "" and ResourceLoader.exists(Paths.card_path(now)) else ""





static func rare_rate() -> int:
	return mini(RARE_BASE + Run.rare_pity, RARE_MAX)



static func note_card_choice(offer: Array) -> void:
	if offer.any(func(id): return is_rare_id(String(id))):
		Run.rare_pity = 0
	else:
		Run.rare_pity = mini(Run.rare_pity + RARE_STEP, RARE_MAX - RARE_BASE)



static func note_elite_win() -> String:
	var before:= rare_rate()
	Run.rare_pity = mini(Run.rare_pity + RARE_ELITE, RARE_MAX - RARE_BASE)
	return L.t("remake.elite_rare") if rare_rate() > before else ""



static func rare_pool(merc: Merc, path_id: String = "", party: Array = Battle.party) -> Array:
	var path:= path_id if path_id != "" else merc.path
	var held:= party_card_ids(party)
	var pool: Array = []
	if path != "":
		pool.append_array(rares_of(path))
	pool.append_array(rares_of(merc.line()))
	if merc.line() not in MercTypes.open_lines() and path not in DeadBand.PATH_IDS:
		return []
	return pool.filter(func(id): return id not in held and ResourceLoader.exists(Paths.card_path(id)) and Paths.siege_fit(merc, id))



static func roll_rares(merc: Merc, path_id: String, offer: Array) -> bool:
	if not rare_enabled:
		return false
	var pool:= rare_pool(merc, path_id).filter(func(id): return id not in merc.picked_cards)
	pool.shuffle()
	var changed:= false
	for i in offer.size():
		if pool.is_empty():
			break
		if randi() % 100 < rare_rate():
			offer[i] = pool.pop_back()
			changed = true
	return changed





static func party_cards(party: Array = Battle.party) -> Array:
	var cards: Array = []
	for merc in party:
		if merc == null or merc.is_dead():
			continue
		for card_path in merc.cards:
			if ResourceLoader.exists(card_path):
				cards.append(load(card_path) as CardData)
	return cards



static func partner_present(card: CardData, owner: Merc, party: Array = Battle.party) -> bool:
	var keys:= partners_of(card)
	if keys.is_empty():
		return false
	for merc in party:
		if merc == null or merc.is_dead() or merc.escort:
			continue
		if merc == owner and card.cond not in CREW_CONDS:
			continue
		if is_any(merc, keys):
			return true
	return false



static func combo_weight(card: CardData, deck: Array) -> int:
	if card.axis == "" or card.role == "":
		return 1
	var starts:= deck.filter(func(one): return one != null and one.axis == card.axis and one.role == "start").size()
	var finishes:= deck.filter(func(one): return one != null and one.axis == card.axis and one.role == "finish").size()
	if card.role == "finish" and starts > 0:
		return AXIS_WEIGHT
	if card.role == "start" and finishes > starts:
		return AXIS_WEIGHT
	return 1



static func offer_combos(path_id: String) -> Array:
	return (COMBOS.get(path_id, []) if tables_on and combos_on else []) + extra_combos.get(path_id, [])




static func combo_offer(merc: Merc, path_id: String, party: Array = Battle.party) -> Array:
	var pool: Array = []
	var present: Array = []
	for id in offer_combos(path_id):
		if id in merc.picked_cards or not ResourceLoader.exists(Paths.card_path(id)):
			continue

		if not Paths.siege_fit(merc, id):
			continue
		var card:= load(Paths.card_path(id)) as CardData

		var keys:= partners_of(card)
		if not keys.is_empty() and not Array(keys).any(func(key): return lines_of_key(key).any(func(line): return line in MercTypes.open_lines())):
			continue
		pool.append(id)
		if partner_present(card, merc, party):
			present.append(id)
	var from: Array = present if not present.is_empty() else pool
	from.shuffle()
	return from.slice(0, COMBO_SLOTS)





static func combo_cards_for(candidate: Merc, party: Array = Battle.party) -> PackedStringArray:
	var names: PackedStringArray = []
	if candidate == null or not combos_on:
		return names
	for card in party_cards(party):
		var keys:= partners_of(card)
		if keys.is_empty() or not is_any(candidate, keys):
			continue
		if card.cond == "crew" and count_in(party, keys) >= card.cond_count:
			continue
		if card.shown_name() not in names:
			names.append(card.shown_name())
	return names



static func combo_line_for(candidate: Merc, party: Array = Battle.party) -> String:
	var count:= 0
	if not combos_on:
		return ""
	for card in party_cards(party):
		var keys:= partners_of(card)
		if keys.is_empty() or not is_any(candidate, keys):
			continue
		if card.cond == "crew" and count_in(party, keys) >= card.cond_count:
			continue
		count += 1
	return L.tn("remake.hire_combo", count) if count > 0 else ""


static func combo_tip(candidate: Merc, party: Array = Battle.party) -> String:
	var names:= combo_cards_for(candidate, party)
	return L.t("remake.hire_combo_tip", { "cards": L.t("remake.sep").join(names) }) if not names.is_empty() else ""



static func wanted_line(party: Array = Battle.party) -> String:
	var counts:= {}
	if not combos_on:
		return ""
	for card in party_cards(party):
		for key in partners_of(card):
			for line in lines_of_key(key):
				if line in MercTypes.open_lines():
					counts[line] = counts.get(line, 0) + 1
	var best:= ""
	for line in counts:
		if best == "" or counts[line] > counts[best]:
			best = line
	return best



static func partner_first(lines: Array, party: Array = Battle.party) -> Array:
	var wanted:= wanted_line(party)
	if wanted == "":
		return lines
	var ordered: Array = [wanted]
	for line in lines:
		if line != wanted:
			ordered.append(line)
	return ordered





static func partner_rows(card: CardData, owner: Merc = null, party: Array = Battle.party) -> Array:
	var rows: Array = []
	for key in partners_of(card):
		var here:= false
		for merc in party:
			if merc != null and not merc.is_dead() and merc != owner and is_of(merc, key):
				here = true
		rows.append({ "text": L.t("remake.partner_here" if here else "remake.partner_away", { "who": key_long_name(key) }), "here": here })
	return rows




static func glow_targets(card: CardData, owner: Merc, party: Array = Battle.party) -> Array:
	var found: Array = []
	if not combos_on:
		return found
	var keys:= partners_of(card)
	for merc in party:
		if merc == null or merc.is_dead():
			continue
		for card_path in merc.cards:
			if not ResourceLoader.exists(card_path):
				continue
			var one:= load(card_path) as CardData
			var their:= partners_of(one)

			var by_them: bool = merc != owner and is_any(merc, keys) and not their.is_empty()
			var on_owner: bool = owner != null and not their.is_empty() and is_any(owner, their) and merc != owner
			if by_them or on_owner:
				found.append(card_path)
	return found



static func tooltip_parts(card: CardData) -> PackedStringArray:
	var parts: PackedStringArray = []
	if card.rare:
		parts.append(L.t("remake.tip.rare"))
	if card.lasting:
		parts.append("%s\n%s" % [Glossary.shown_word("持続"), Glossary.text_of("持続")])
	if card.make_arrows > 0 or card.cond_make_arrows > 0 or card.lasting_turn_arrows > 0 or card.arrow or card.arrow_turn_bonus > 0:
		parts.append("%s\n%s" % [Glossary.shown_word("矢"), Glossary.text_of("矢")])
	if card.sly_draw > 0 or card.sly_energy > 0 or card.sly_dodge > 0:
		parts.append("%s\n%s" % [Glossary.shown_word("捨てると"), Glossary.text_of("捨てると")])
	if card.per_mark_damage > 0 and not card.enemy_statuses.has("vital_mark"):
		parts.append(Status.tooltip("vital_mark"))
	var keys:= partners_of(card)
	if not keys.is_empty():
		parts.append(L.t("remake.tip.partners", { "who": keys_detail_text(keys) }))

	if not card.pass_with.is_empty():
		parts.append(L.t("remake.tip.pass_to", { "who": keys_detail_text(card.pass_with) }))
		if pass_missing(card):
			parts.append(L.t("remake.tip.pass_missing", { "who": keys_long_text(card.pass_with) }))
	return parts






static func roll_boss_rares(party: Array = Battle.party) -> Array:
	var living: Array = party.filter(func(merc): return merc != null and not merc.is_dead() and not merc.escort)
	living.shuffle()
	living.sort_custom(func(a, b): return a.tier > b.tier)
	var offers: Array = []
	var used: Array = []
	var held:= party_card_ids(party)
	for merc in living.slice(0, BOSS_RARES):
		var pool: Array = rare_pool(merc, "", party).filter(func(id): return id not in used and id not in held)
		if pool.is_empty():
			continue
		var id: String = pool.pick_random()
		used.append(id)
		offers.append({ "card": id, "merc": party.find(merc) })

	if offers.size() < BOSS_RARES and living.size() < BOSS_RARES:
		for merc in living:
			if offers.size() >= BOSS_RARES:
				break
			while offers.size() < BOSS_RARES and offers.filter(func(offer): return offer["merc"] == party.find(merc)).size() < BOSS_RARES_PER_MERC:
				var more: Array = rare_pool(merc, "", party).filter(func(id): return id not in used and id not in held)
				if more.is_empty():
					break
				var extra: String = more.pick_random()
				used.append(extra)
				offers.append({ "card": extra, "merc": party.find(merc) })
	return offers



static func take_boss_rare(index: int) -> bool:
	if index < 0 or index >= Run.rare_offers.size():
		return false
	var offer: Dictionary = Run.rare_offers[index]
	var merc_index: int = int(offer.get("merc", -1))
	if merc_index < 0 or merc_index >= Battle.party.size() or Battle.party[merc_index].is_dead():
		return false
	var merc: Merc = Battle.party[merc_index]
	merc.learned.append(String(offer["card"]))
	merc.refresh_cards()
	Run.rare_offers = []
	return true



static func skip_boss_rares() -> void:
	Run.rare_offers = []



static func event_offer(merc: Merc, offer: Array) -> Array:
	if not rare_enabled or offer.is_empty() or merc == null:
		return offer
	var pool:= rare_pool(merc).filter(func(id): return id not in offer)
	if pool.is_empty() or randi() % 100 >= EVENT_RARE_PERCENT:
		return offer
	var changed:= offer.duplicate()
	changed[changed.size() - 1] = pool.pick_random()
	return changed
