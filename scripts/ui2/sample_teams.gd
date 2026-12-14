class_name SampleTeams
extends RefCounted
# 友人戦（管理者モード）で、コードを貼らなくても戦える「見本の相手」。
# テスターの遠征の終わりの画面から写した団。画面に見えなかった札は、その職・道の札で埋めてある。

const CURSED_BLADE_ID:= "sample_cursed_blade"


static func list() -> Array:
	return [cursed_blade()]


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
	var members: Array = []
	for merc in mercs:
		members.append({ "name": merc.called(), "type_id": merc.type_id, "tier": merc.tier, "pack": SaveGame.pack_merc(merc) })
	return {
		"id": CURSED_BLADE_ID, "name": L.t("ui2.friend.sample.cursed_blade"), "origin": "cursed_blade", "difficulty": 0,
		"members": members, "relics": BetData.pick_relics(CURSED_BLADE_ID, []),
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
