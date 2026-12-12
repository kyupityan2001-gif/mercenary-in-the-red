class_name MercFlavor
extends RefCounted





const STEPS:= [10, 30]

const TEXTS:= {

	"peasant": [
		"merc_flavor.texts.peasant.0",
		"merc_flavor.texts.peasant.1",
		"merc_flavor.texts.peasant.2",
	],
	"shieldbearer": [
		"merc_flavor.texts.shieldbearer.0",
		"merc_flavor.texts.shieldbearer.1",
		"merc_flavor.texts.shieldbearer.2",
	],
	"footman": [
		"merc_flavor.texts.footman.0",
		"merc_flavor.texts.footman.1",
		"merc_flavor.texts.footman.2",
	],
	"man_at_arms": [
		"merc_flavor.texts.man_at_arms.0",
		"merc_flavor.texts.man_at_arms.1",
		"merc_flavor.texts.man_at_arms.2",
	],
	"knight": [
		"merc_flavor.texts.knight.0",
		"merc_flavor.texts.knight.1",
		"merc_flavor.texts.knight.2",
	],
	"swordsman": [
		"merc_flavor.texts.swordsman.0",
		"merc_flavor.texts.swordsman.1",
		"merc_flavor.texts.swordsman.2",
	],
	"greatswordsman": [
		"merc_flavor.texts.greatswordsman.0",
		"merc_flavor.texts.greatswordsman.1",
		"merc_flavor.texts.greatswordsman.2",
	],
	"sword_master": [
		"merc_flavor.texts.sword_master.0",
		"merc_flavor.texts.sword_master.1",
		"merc_flavor.texts.sword_master.2",
	],
	"axeman": [
		"merc_flavor.texts.axeman.0",
		"merc_flavor.texts.axeman.1",
		"merc_flavor.texts.axeman.2",
	],
	"war_axeman": [
		"merc_flavor.texts.war_axeman.0",
		"merc_flavor.texts.war_axeman.1",
		"merc_flavor.texts.war_axeman.2",
	],
	"berserker": [
		"merc_flavor.texts.berserker.0",
		"merc_flavor.texts.berserker.1",
		"merc_flavor.texts.berserker.2",
	],

	"watchman": [
		"merc_flavor.texts.watchman.0",
		"merc_flavor.texts.watchman.1",
		"merc_flavor.texts.watchman.2",
	],
	"militia": [
		"merc_flavor.texts.militia.0",
		"merc_flavor.texts.militia.1",
		"merc_flavor.texts.militia.2",
	],
	"spearman": [
		"merc_flavor.texts.spearman.0",
		"merc_flavor.texts.spearman.1",
		"merc_flavor.texts.spearman.2",
	],
	"halberdier": [
		"merc_flavor.texts.halberdier.0",
		"merc_flavor.texts.halberdier.1",
		"merc_flavor.texts.halberdier.2",
	],
	"guard": [
		"merc_flavor.texts.guard.0",
		"merc_flavor.texts.guard.1",
		"merc_flavor.texts.guard.2",
	],
	"flag_bearer": [
		"merc_flavor.texts.flag_bearer.0",
		"merc_flavor.texts.flag_bearer.1",
		"merc_flavor.texts.flag_bearer.2",
	],
	"standard_bearer": [
		"merc_flavor.texts.standard_bearer.0",
		"merc_flavor.texts.standard_bearer.1",
		"merc_flavor.texts.standard_bearer.2",
	],
	"banner_lord": [
		"merc_flavor.texts.banner_lord.0",
		"merc_flavor.texts.banner_lord.1",
		"merc_flavor.texts.banner_lord.2",
	],
	"light_lancer": [
		"merc_flavor.texts.light_lancer.0",
		"merc_flavor.texts.light_lancer.1",
		"merc_flavor.texts.light_lancer.2",
	],
	"charger": [
		"merc_flavor.texts.charger.0",
		"merc_flavor.texts.charger.1",
		"merc_flavor.texts.charger.2",
	],
	"lance_knight": [
		"merc_flavor.texts.lance_knight.0",
		"merc_flavor.texts.lance_knight.1",
		"merc_flavor.texts.lance_knight.2",
	],

	"hunter": [
		"merc_flavor.texts.hunter.0",
		"merc_flavor.texts.hunter.1",
		"merc_flavor.texts.hunter.2",
	],
	"ranger": [
		"merc_flavor.texts.ranger.0",
		"merc_flavor.texts.ranger.1",
		"merc_flavor.texts.ranger.2",
	],
	"archer": [
		"merc_flavor.texts.archer.0",
		"merc_flavor.texts.archer.1",
		"merc_flavor.texts.archer.2",
	],
	"crossbowman": [
		"merc_flavor.texts.crossbowman.0",
		"merc_flavor.texts.crossbowman.1",
		"merc_flavor.texts.crossbowman.2",
	],
	"marksman": [
		"merc_flavor.texts.marksman.0",
		"merc_flavor.texts.marksman.1",
		"merc_flavor.texts.marksman.2",
	],
	"scout": [
		"merc_flavor.texts.scout.0",
		"merc_flavor.texts.scout.1",
		"merc_flavor.texts.scout.2",
	],
	"poisoner": [
		"merc_flavor.texts.poisoner.0",
		"merc_flavor.texts.poisoner.1",
		"merc_flavor.texts.poisoner.2",
	],
	"shadow_archer": [
		"merc_flavor.texts.shadow_archer.0",
		"merc_flavor.texts.shadow_archer.1",
		"merc_flavor.texts.shadow_archer.2",
	],
	"lookout": [
		"merc_flavor.texts.lookout.0",
		"merc_flavor.texts.lookout.1",
		"merc_flavor.texts.lookout.2",
	],
	"sniper": [
		"merc_flavor.texts.sniper.0",
		"merc_flavor.texts.sniper.1",
		"merc_flavor.texts.sniper.2",
	],
	"magic_archer": [
		"merc_flavor.texts.magic_archer.0",
		"merc_flavor.texts.magic_archer.1",
		"merc_flavor.texts.magic_archer.2",
	],

	"rg_vagrant": [
		"merc_flavor.texts.rg_vagrant.0",
		"merc_flavor.texts.rg_vagrant.1",
		"merc_flavor.texts.rg_vagrant.2",
	],
	"rg_rogue": [
		"merc_flavor.texts.rg_rogue.0",
		"merc_flavor.texts.rg_rogue.1",
		"merc_flavor.texts.rg_rogue.2",
	],
	"rg_knifer": [
		"merc_flavor.texts.rg_knifer.0",
		"merc_flavor.texts.rg_knifer.1",
		"merc_flavor.texts.rg_knifer.2",
	],
	"rg_assassin": [
		"merc_flavor.texts.rg_assassin.0",
		"merc_flavor.texts.rg_assassin.1",
		"merc_flavor.texts.rg_assassin.2",
	],
	"rg_headhunter": [
		"merc_flavor.texts.rg_headhunter.0",
		"merc_flavor.texts.rg_headhunter.1",
		"merc_flavor.texts.rg_headhunter.2",
	],
	"rg_venom_mixer": [
		"merc_flavor.texts.rg_venom_mixer.0",
		"merc_flavor.texts.rg_venom_mixer.1",
		"merc_flavor.texts.rg_venom_mixer.2",
	],
	"rg_venom_hand": [
		"merc_flavor.texts.rg_venom_hand.0",
		"merc_flavor.texts.rg_venom_hand.1",
		"merc_flavor.texts.rg_venom_hand.2",
	],
	"rg_venom_master": [
		"merc_flavor.texts.rg_venom_master.0",
		"merc_flavor.texts.rg_venom_master.1",
		"merc_flavor.texts.rg_venom_master.2",
	],
	"rg_pickpocket": [
		"merc_flavor.texts.rg_pickpocket.0",
		"merc_flavor.texts.rg_pickpocket.1",
		"merc_flavor.texts.rg_pickpocket.2",
	],
	"rg_burglar": [
		"merc_flavor.texts.rg_burglar.0",
		"merc_flavor.texts.rg_burglar.1",
		"merc_flavor.texts.rg_burglar.2",
	],
	"rg_master_thief": [
		"merc_flavor.texts.rg_master_thief.0",
		"merc_flavor.texts.rg_master_thief.1",
		"merc_flavor.texts.rg_master_thief.2",
	],

	"en_laborer": [
		"merc_flavor.texts.en_laborer.0",
		"merc_flavor.texts.en_laborer.1",
		"merc_flavor.texts.en_laborer.2",
	],
	"en_sapper": [
		"merc_flavor.texts.en_sapper.0",
		"merc_flavor.texts.en_sapper.1",
		"merc_flavor.texts.en_sapper.2",
	],
	"en_stake": [
		"merc_flavor.texts.en_stake.0",
		"merc_flavor.texts.en_stake.1",
		"merc_flavor.texts.en_stake.2",
	],
	"en_builder": [
		"merc_flavor.texts.en_builder.0",
		"merc_flavor.texts.en_builder.1",
		"merc_flavor.texts.en_builder.2",
	],
	"en_castellan": [
		"merc_flavor.texts.en_castellan.0",
		"merc_flavor.texts.en_castellan.1",
		"merc_flavor.texts.en_castellan.2",
	],
	"en_trapper": [
		"merc_flavor.texts.en_trapper.0",
		"merc_flavor.texts.en_trapper.1",
		"merc_flavor.texts.en_trapper.2",
	],
	"en_rigger": [
		"merc_flavor.texts.en_rigger.0",
		"merc_flavor.texts.en_rigger.1",
		"merc_flavor.texts.en_rigger.2",
	],
	"en_huntmaster": [
		"merc_flavor.texts.en_huntmaster.0",
		"merc_flavor.texts.en_huntmaster.1",
		"merc_flavor.texts.en_huntmaster.2",
	],
	"en_powder_carrier": [
		"merc_flavor.texts.en_powder_carrier.0",
		"merc_flavor.texts.en_powder_carrier.1",
		"merc_flavor.texts.en_powder_carrier.2",
	],
	"en_blaster": [
		"merc_flavor.texts.en_blaster.0",
		"merc_flavor.texts.en_blaster.1",
		"merc_flavor.texts.en_blaster.2",
	],
	"en_powder_master": [
		"merc_flavor.texts.en_powder_master.0",
		"merc_flavor.texts.en_powder_master.1",
		"merc_flavor.texts.en_powder_master.2",
	],

	"nc_necromancer": [
		"merc_flavor.texts.nc_necromancer.0",
		"merc_flavor.texts.nc_necromancer.1",
		"merc_flavor.texts.nc_necromancer.2",
	],
	"nc_adept": [
		"merc_flavor.texts.nc_adept.0",
		"merc_flavor.texts.nc_adept.1",
		"merc_flavor.texts.nc_adept.2",
	],
	"nc_corpse_master": [
		"merc_flavor.texts.nc_corpse_master.0",
		"merc_flavor.texts.nc_corpse_master.1",
		"merc_flavor.texts.nc_corpse_master.2",
	],
	"nc_bone_lord": [
		"merc_flavor.texts.nc_bone_lord.0",
		"merc_flavor.texts.nc_bone_lord.1",
		"merc_flavor.texts.nc_bone_lord.2",
	],
	"nc_hades_lord": [
		"merc_flavor.texts.nc_hades_lord.0",
		"merc_flavor.texts.nc_hades_lord.1",
		"merc_flavor.texts.nc_hades_lord.2",
	],

	"nc_undying_lord": [
		"merc_flavor.texts.nc_undying_lord.0",
		"merc_flavor.texts.nc_undying_lord.1",
		"merc_flavor.texts.nc_undying_lord.2",
	],
	"nc_soul_reaper": [
		"merc_flavor.texts.nc_soul_reaper.0",
		"merc_flavor.texts.nc_soul_reaper.1",
		"merc_flavor.texts.nc_soul_reaper.2",
	],
	"nc_soul_devourer": [
		"merc_flavor.texts.nc_soul_devourer.0",
		"merc_flavor.texts.nc_soul_devourer.1",
		"merc_flavor.texts.nc_soul_devourer.2",
	],
	"drj_hatchling": [
		"merc_flavor.texts.drj_hatchling.0",
		"merc_flavor.texts.drj_hatchling.1",
		"merc_flavor.texts.drj_hatchling.2",
	],
	"drj_whelp": [
		"merc_flavor.texts.drj_whelp.0",
		"merc_flavor.texts.drj_whelp.1",
		"merc_flavor.texts.drj_whelp.2",
	],
	"drj_young": [
		"merc_flavor.texts.drj_young.0",
		"merc_flavor.texts.drj_young.1",
		"merc_flavor.texts.drj_young.2",
	],
	"drj_young_big": [
		"merc_flavor.texts.drj_young_big.0",
		"merc_flavor.texts.drj_young_big.1",
		"merc_flavor.texts.drj_young_big.2",
	],
	"drj_wyvern": [
		"merc_flavor.texts.drj_wyvern.0",
		"merc_flavor.texts.drj_wyvern.1",
		"merc_flavor.texts.drj_wyvern.2",
	],
}



static func text(type_id: String, step: int) -> String:
	var texts: Array = TEXTS.get(type_id, [])
	return L.t(str(texts[step - 1])) if step >= 1 and step <= texts.size() else ""



static func open_step(hired: bool, battles: int) -> int:
	if not hired:
		return 0
	return 3 if battles >= STEPS[1] else (2 if battles >= STEPS[0] else 1)
