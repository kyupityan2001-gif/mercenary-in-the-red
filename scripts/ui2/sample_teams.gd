class_name SampleTeams
extends RefCounted
# 友人戦（管理者モード）で、コードを貼らなくても戦える「見本の相手」。
# テスターの遠征の終わりの画面から写した団。画面に見えなかった札は、その職・道の札で埋めてある。

const CURSED_BLADE_ID:= "sample_cursed_blade"
const GOSWIN_ID:= "sample_goswin"
const TAKAYA_ID:= "sample_takaya"
const HELGE_ID:= "sample_helge"
const ALPHA_ID:= "sample_alpha_ghost"
const GIDO_ID:= "sample_gido"


# 手で写した団（テスターの遠征の終わりの画面から）。友人戦の見本の相手で、
# 管理者の「試し用の団を作る」でも、この順に自分の団として作られる。
static func list() -> Array:
	return [cursed_blade(), goswin(), takaya(), helge(), alpha_ghost(), gido()]


# 弓兵隊・死者の行進・難しさ2（影の射手4人・毒矢使い）。札と仕込みは image_teams.json の通り
static func helge() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc_auto("shadow_archer", "ヘルゲ", "undying", "", "pin_arrow", "repeater", "thick_leather"))
	mercs.append(_merc_auto("poisoner", "ティーロ", "old_hand", "", "shadow_veil", "poison_quiver", "death_shroud"))
	mercs.append(_merc_auto("shadow_archer", "ギュンター", "rearguard", "", "pin_arrow", "repeater", ""))
	mercs.append(_merc_auto("shadow_archer", "オットー", "rearguard", "", "shadow_veil", "kings_bow", "hunter_leather"))
	mercs.append(_merc_auto("shadow_archer", "アルフレート", "unscathed", "", "night_archer", "wp_black_quiver", "monk_robe"))
	return _team(HELGE_ID, "helge", "archers", 2, mercs)


# 弓兵隊・死者の行進・難しさ4（毒矢使い2人・影の射手3人）。札は画面では読めないので、道の札で埋めてある
static func gido() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc_auto("poisoner", "ギード", "", "", "shadow_veil", "", "hunter_leather", 7))
	mercs.append(_merc_auto("poisoner", "エルンスト", "head_taker", "", "shadow_veil", "guide_staff", "layered_tunic", 7))
	mercs.append(_merc_auto("shadow_archer", "エンゲルベルト", "penniless", "", "shadow_veil", "appraiser_dagger", "fur_cloak", 9))
	mercs.append(_merc_auto("shadow_archer", "ヴェンデル", "", "", "pin_arrow", "wp_black_quiver", "leather_armor", 8))
	mercs.append(_merc_auto("shadow_archer", "ティーロ", "old_hand", "", "shadow_veil", "poison_quiver", "great_cloak", 8))
	return _team(GIDO_ID, "gido", "archers", 4, mercs, ["origin_archers"])


# 王国の脱走兵・緑肌の大移動・難しさ20（αテストの古い記録から）。
# 騎士・両手剣兵（無敗のゴットフリート）・槍騎士・軍旗兵・魔弾の射手。備品は破城槌・長槍の束・赤い覆面
static func alpha_ghost() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc_auto("knight", "ロルフ", "old_hand", "", "shield_strike", "barrow_shield", "vanguard_plate", 8))
	mercs.append(_merc_auto("greatswordsman", "ゴットフリート", "", "gottfried", "coup_de_grace", "war_axe", "thick_leather", 8))
	mercs.append(_merc_auto("lance_knight", "ヴィリ", "quick", "", "lc_long_charge", "giant_spear", "light_mail", 7))
	mercs.append(_merc_auto("standard_bearer", "ハンス", "undying", "", "bn_rouse", "old_banner_spear", "captain_cloak", 8))
	mercs.append(_merc_auto("magic_archer", "クルト", "unscathed", "", "read_move", "wp_far_bow", "black_leather", 8))
	var team:= _team(ALPHA_ID, "alpha_ghost", "deserters", 20, mercs, ["origin_deserters", "ration_cart", "big_cart", "haggle_scale", "muster_writ",
		"sp_dried_mushroom", "siege_lore", "sp_red_mask", "loot_sack", "battering_ram", "generals_baton", "ledger", "pike_bundle", "sp_golden_idol", "rope_coil", "tactics_book"])
	team["relics"] = ["battering_ram", "pike_bundle", "sp_red_mask"]
	return team


# 生き残り・黒旗団の襲来・難しさ0（剣豪・重装歩兵・戦斧兵・軍旗兵・影の射手）
static func goswin() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc_auto("sword_master", "ゴスヴィン", "head_taker", "", "sw_bare_cut", "war_axe", "reinforced_armor", 8))
	mercs.append(_merc_auto("man_at_arms", "ラドルフ", "penniless", "", "sh_unmoving", "headsman_axe", "smith_apron", 7))
	mercs.append(_merc_auto("war_axeman", "ダーフィト", "old_hand", "", "frenzy", "whet_blade", "smoke_padding", 8))
	mercs.append(_merc_auto("standard_bearer", "キリアン", "unscathed", "", "bn_under_flag", "first_spear", "smoke_padding", 7))
	mercs.append(_merc_auto("shadow_archer", "オットー", "rearguard", "", "shadow_veil", "poison_quiver", "monk_robe", 8))
	return _team(GOSWIN_ID, "goswin", "survivors", 0, mercs, ["origin_survivors", "ration_cart", "muster_writ", "old_survey", "guild_license", "thick_cloak",
		"gambling_tiles", "spare_tent", "ledger", "drill_manual", "generals_baton", "stew_pot", "war_drum", "flint", "standing_orders", "veteran_oath"])


# 自警団・緑肌の大移動・難しさ1（重装歩兵・戦斧兵タカヤ・軍旗兵・毒矢使い・狙撃兵）
static func takaya() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc_auto("man_at_arms", "ゲオルク", "iron_wall", "", "stand", "headsman_axe", "ar_castellan_plate", 9))
	mercs.append(_merc_auto("war_axeman", "タカヤ", "", "takaya", "frenzy", "nameless_blade", "iron_gauntlet", 8))
	mercs.append(_merc_auto("standard_bearer", "キリアン", "unscathed", "", "bn_under_flag", "wp_wolf_spear", "iron_gauntlet", 9))
	mercs.append(_merc_auto("poisoner", "オットー", "rearguard", "", "shadow_veil", "poison_quiver", "hunter_leather", 8))
	mercs.append(_merc_auto("sniper", "イーヴォ", "unscathed", "", "ricochet", "great_bow", "monk_robe", 8))
	return _team(TAKAYA_ID, "takaya", "militia", 1, mercs, ["origin_militia", "referral_letter", "big_cart", "cauldron", "royal_charter", "head_bag",
		"sp_red_mask", "watch_horn", "long_tent", "saving_glass", "master_letter", "ledger", "peddler_pass", "duty_roster", "maul_head", "company_banner",
		"spare_tent", "guild_ledger", "sp_dried_mushroom", "sp_golden_idol"])


# supplies：画面に写っていた備品すべて（自分の団に取り込むと、試合ではこの中から3つ選ぶ）。相手として出るときは、この中から3つ
static func _team(id: String, key: String, origin: String, difficulty: int, mercs: Array, supplies: Array = []) -> Dictionary:
	var members:= _members(id, mercs)
	var owned: Array = supplies.filter(func(one): return Supplies.SUPPLIES.has(String(one)))
	return {
		"id": id, "name": L.t("ui2.friend.sample.%s" % key), "origin": origin, "difficulty": difficulty,
		"members": members, "relics": BetData.pick_relics(id, owned), "supplies": owned,
		"owner": L.t("ui2.friend.sample.%s_owner" % key), "hitokoto": L.t("ui2.friend.sample.%s_hitokoto" % key), "emblem": 0, "stats": {}, "game": "",
	}


# 画像の写し（image_teams.json）があれば、札と仕込みをその通りにして記録の形にする
static func _members(id: String, mercs: Array) -> Array:
	var members: Array = []
	for merc in mercs:
		ImageTeams.apply(id, merc)
		var member:= { "name": merc.called(), "type_id": merc.type_id, "tier": merc.tier, "pack": SaveGame.pack_merc(merc) }
		if ImageTeams.has_team(id):
			member["fit_fixed"] = true
		members.append(member)
	return members


# 札は画面では読めないので、その職の道の札（決まった順）を★に見合う数だけ持たせる。効果も道の効果から★に見合う数。
static func _merc_auto(type_id: String, name: String, epithet: String, notable: String, technique: String, weapon: String, armor: String, deck_size: int = 0) -> Merc:
	var path:= Paths.path_of_job(type_id)
	var merc:= Merc.new(type_id, name)
	var picked: Array = []
	var perks: Array = []
	if path != "":
		var offer: Array = Paths.ordered_cards(path)
		picked = offer.slice(0, mini(Paths.cards_due(merc.tier), offer.size()))
		var perk_offer: Array = Paths.info(path).get("perks", [])
		perks = perk_offer.slice(0, mini(Paths.perks_due(merc.tier), perk_offer.size()))
	var merc_made:= _merc(type_id, name, epithet, notable, path, technique, weapon, armor, picked, perks)
	# 画面の札の枚数に合わせる（足りなければ道の札を続きから足す）
	if path != "":
		var offer: Array = Paths.ordered_cards(path)
		var next:= picked.size()
		while merc_made.card_count() < deck_size and next < offer.size():
			merc_made.learned.append(String(offer[next]))
			merc_made.refresh_cards()
			next += 1
		merc_made.hp = merc_made.max_hp
	return merc_made


# 呪いの剣の担い手・緑肌の大移動・難しさ0 の団（旗頭3人・城取り・炎の竜）
static func cursed_blade() -> Dictionary:
	var mercs: Array = []
	mercs.append(_merc("banner_lord", "マルテ", "penniless", "", "banner", "bn_under_flag",
		CursedBlade.item_id(5, "spear"), "reinforced_armor", ["bn_raise_flag", "command", "bn_drum", "bn_all_out"], ["standard", "tactics"]))
	mercs.append(_merc("banner_lord", "エンゲルベルト", "old_hand", "", "banner", "aegis",
		"guard_spear", "spiked_pauldron", ["bn_hold", "bn_x_forward", "bn_order", "bn_shout"], ["bn_under", "deft_command"]))
	mercs.append(_merc("en_castellan", "ハイン", "iron_wall", "", "en_fort", "en_big_fence",
		"siege_pick", "monk_robe", ["enf_raise", "enf_abatis", "enf_order", "enf_brace"], ["en_quick_build", "en_sturdy_timber"]))
	mercs.append(_merc("banner_lord", "イルゼ", "", "ilse", "banner", "war_cry",
		"chase_spear", "iron_gauntlet", ["command", "bn_drum", "bn_pole_strike"], ["standard", "tactics"]))
	mercs.append(_dragon())
	var members:= _members(CURSED_BLADE_ID, mercs)
	# 画面に写っていた備品（26のうち、画面の外にはみ出した4つは分からないので入れていない）
	var owned: Array = ["origin_cursed_blade", "ration_cart", "matching_cloaks", "sp_golden_idol", "haggle_scale", "standing_orders", "watch_horn",
		"shadow_cloak", "guild_license", "spare_timber", "spare_tent", "spear_rack", "stolen_crown", "medicine_chest", "sp_red_mask", "siege_lore",
		"maul_head", "abatis", "spare_powder", "trap_parts", "sp_dried_mushroom", "elite_necklace"]
	return {
		"id": CURSED_BLADE_ID, "name": L.t("ui2.friend.sample.cursed_blade"), "origin": "cursed_blade", "difficulty": 0,
		"members": members, "relics": BetData.pick_relics(CURSED_BLADE_ID, owned), "supplies": owned,
		"owner": L.t("ui2.friend.sample.owner"), "hitokoto": L.t("ui2.friend.sample.hitokoto"), "emblem": 0, "stats": {}, "game": "",
	}


static func _merc(type_id: String, name: String, epithet: String, notable: String, path: String, technique: String,
		weapon: String, armor: String, picked: Array, perks: Array) -> Merc:
	var merc:= Merc.new(type_id, name)
	merc.epithet = epithet
	merc.notable = notable
	merc.path = path
	merc.technique = technique
	merc.perks = perks.duplicate()
	merc.picked_cards = picked.duplicate()
	if Equipment.ITEMS.has(weapon):
		merc.equip(weapon)
	if Equipment.ITEMS.has(armor):
		merc.equip(armor)
	merc.refresh_cards()
	merc.hp = merc.max_hp
	return merc


# 炎の竜（★5の飛竜）。竜の札は遠征の卵の中身で決まるので、ここでは覚えた札として持たせる。
static func _dragon() -> Merc:
	var merc:= Merc.new("drj_wyvern", L.t("egg.dragon_name.fire_3"))
	merc.set_kin("dragon_fire_star5")
	merc.equip("black_leather")
	var have:= merc.cards.keys().map(func(path): return String(path).get_file().get_basename())
	for id in ["dr_fire_sweep", "dr_roar", "dr_sky_dive", "dr_inferno", "dr_fire_breath", "dr_crush", "dr_bite", "dr_wing", "dr_scale"]:
		if merc.card_count() >= 13:
			break
		if id in have and id not in ["dr_bite", "dr_wing", "dr_scale"]:
			continue
		merc.learned.append(id)
		merc.refresh_cards()
	merc.hp = merc.max_hp
	return merc
