class_name MercTypes
extends RefCounted

















const TYPES:= {

	"peasant": {
		"name": "job.peasant.name", "tier": 1, "max_hp": 15, "armor": 10,
		"image": "res://images/peasant.png", "size": Vector2(150, 180),
		"summary": "job.peasant.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"watchman": {
		"name": "job.watchman.name", "tier": 1, "max_hp": 11, "armor": 5,
		"image": "res://images/watchman.png", "size": Vector2(150, 180),
		"summary": "job.watchman.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"hunter": {
		"name": "job.hunter.name", "tier": 1, "max_hp": 9, "armor": 1,
		"image": "res://images/hunter.png", "size": Vector2(150, 180),
		"summary": "job.hunter.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"shieldbearer": {
		"name": "job.shieldbearer.name", "tier": 2, "max_hp": 23, "armor": 15,
		"image": "res://images/shieldbearer.png", "size": Vector2(150, 180),
		"summary": "job.shieldbearer.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"militia": {
		"name": "job.militia.name", "tier": 2, "max_hp": 17, "armor": 7,
		"image": "res://images/militia.png", "size": Vector2(150, 180),
		"summary": "job.militia.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"ranger": {
		"name": "job.ranger.name", "tier": 2, "max_hp": 13, "armor": 1,
		"image": "res://images/ranger.png", "size": Vector2(150, 180),
		"summary": "job.ranger.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"footman": {
		"name": "job.footman.name", "tier": 3, "max_hp": 30, "armor": 25,
		"image": "res://images/footman.png", "size": Vector2(150, 180),
		"summary": "job.footman.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"spearman": {
		"name": "job.spearman.name", "tier": 3, "max_hp": 25, "armor": 14,
		"image": "res://images/spearman.png", "size": Vector2(150, 180),
		"summary": "job.spearman.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"archer": {
		"name": "job.archer.name", "tier": 3, "max_hp": 22, "armor": 4,
		"image": "res://images/archer.png", "size": Vector2(150, 180),
		"summary": "job.archer.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"man_at_arms": {
		"name": "job.man_at_arms.name", "tier": 4, "max_hp": 41, "armor": 35,
		"image": "res://images/man_at_arms.png", "size": Vector2(150, 180),
		"summary": "job.man_at_arms.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"halberdier": {
		"name": "job.halberdier.name", "tier": 4, "max_hp": 34, "armor": 19,
		"image": "res://images/halberdier.png", "size": Vector2(150, 180),
		"summary": "job.halberdier.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"crossbowman": {
		"name": "job.crossbowman.name", "tier": 4, "max_hp": 30, "armor": 6,
		"image": "res://images/crossbowman.png", "size": Vector2(150, 180),
		"summary": "job.crossbowman.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"knight": {
		"name": "job.knight.name", "tier": 5, "max_hp": 55, "armor": 47,
		"image": "res://images/knight.png", "size": Vector2(160, 192),
		"summary": "job.knight.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"guard": {
		"name": "job.guard.name", "tier": 5, "max_hp": 45, "armor": 25,
		"image": "res://images/guard.png", "size": Vector2(160, 192),
		"summary": "job.guard.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"marksman": {
		"name": "job.marksman.name", "tier": 5, "max_hp": 40, "armor": 8,
		"image": "res://images/marksman.png", "size": Vector2(160, 192),
		"summary": "job.marksman.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"swordsman": {
		"name": "job.swordsman.name", "tier": 3, "max_hp": 27, "armor": 14,
		"image": "res://images/swordsman.png", "size": Vector2(150, 180),
		"summary": "job.swordsman.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"greatswordsman": {
		"name": "job.greatswordsman.name", "tier": 4, "max_hp": 37, "armor": 19,
		"image": "res://images/greatswordsman.png", "size": Vector2(150, 180),
		"summary": "job.greatswordsman.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"sword_master": {
		"name": "job.sword_master.name", "tier": 5, "max_hp": 50, "armor": 26,
		"image": "res://images/sword_master.png", "size": Vector2(160, 192),
		"summary": "job.sword_master.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"flag_bearer": {
		"name": "job.flag_bearer.name", "tier": 3, "max_hp": 25, "armor": 10,
		"image": "res://images/flag_bearer.png", "size": Vector2(150, 180),
		"summary": "job.flag_bearer.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"standard_bearer": {
		"name": "job.standard_bearer.name", "tier": 4, "max_hp": 34, "armor": 14,
		"image": "res://images/standard_bearer.png", "size": Vector2(150, 180),
		"summary": "job.standard_bearer.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"banner_lord": {
		"name": "job.banner_lord.name", "tier": 5, "max_hp": 45, "armor": 18,
		"image": "res://images/banner_lord.png", "size": Vector2(160, 192),
		"summary": "job.banner_lord.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"scout": {
		"name": "job.scout.name", "tier": 3, "max_hp": 17, "armor": 2,
		"image": "res://images/scout.png", "size": Vector2(150, 180),
		"summary": "job.scout.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},
	"poisoner": {
		"name": "job.poisoner.name", "tier": 4, "max_hp": 23, "armor": 3,
		"image": "res://images/poisoner.png", "size": Vector2(150, 180),
		"summary": "job.poisoner.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},
	"shadow_archer": {
		"name": "job.shadow_archer.name", "tier": 5, "max_hp": 31, "armor": 4,
		"image": "res://images/shadow_archer.png", "size": Vector2(160, 192),
		"summary": "job.shadow_archer.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},

	"axeman": {
		"name": "job.axeman.name", "tier": 3, "max_hp": 32, "armor": 6,
		"image": "res://images/axeman.png", "size": Vector2(150, 180),
		"summary": "job.axeman.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"war_axeman": {
		"name": "job.war_axeman.name", "tier": 4, "max_hp": 44, "armor": 9,
		"image": "res://images/war_axeman.png", "size": Vector2(150, 180),
		"summary": "job.war_axeman.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},
	"berserker": {
		"name": "job.berserker.name", "tier": 5, "max_hp": 60, "armor": 12,
		"image": "res://images/berserker.png", "size": Vector2(160, 192),
		"summary": "job.berserker.summary",
		"cards": {
			"res://cards/slash.tres": 2,
			"res://cards/shield_block.tres": 1,
		},
	},

	"light_lancer": {
		"name": "job.light_lancer.name", "tier": 3, "max_hp": 28, "armor": 11,
		"image": "res://images/light_lancer.png", "size": Vector2(150, 180),
		"summary": "job.light_lancer.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"charger": {
		"name": "job.charger.name", "tier": 4, "max_hp": 38, "armor": 15,
		"image": "res://images/charger.png", "size": Vector2(150, 180),
		"summary": "job.charger.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},
	"lance_knight": {
		"name": "job.lance_knight.name", "tier": 5, "max_hp": 50, "armor": 20,
		"image": "res://images/lance_knight.png", "size": Vector2(160, 192),
		"summary": "job.lance_knight.summary",
		"cards": {
			"res://cards/thrust.tres": 2,
			"res://cards/brace.tres": 1,
		},
	},

	"lookout": {
		"name": "job.lookout.name", "tier": 3, "max_hp": 21, "armor": 3,
		"image": "res://images/lookout.png", "size": Vector2(150, 180),
		"summary": "job.lookout.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},
	"sniper": {
		"name": "job.sniper.name", "tier": 4, "max_hp": 28, "armor": 5,
		"image": "res://images/sniper.png", "size": Vector2(150, 180),
		"summary": "job.sniper.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},
	"magic_archer": {
		"name": "job.magic_archer.name", "tier": 5, "max_hp": 38, "armor": 6,
		"image": "res://images/magic_archer.png", "size": Vector2(160, 192),
		"summary": "job.magic_archer.summary",
		"cards": {
			"res://cards/shoot.tres": 1,
			"res://cards/take_cover.tres": 1,
			"res://cards/poison_arrow.tres": 1,
		},
	},


	"rg_vagrant": {
		"name": "job.rg_vagrant.name", "tier": 1, "max_hp": 13, "armor": 1,
		"image": "res://images/rg_vagrant.png", "size": Vector2(150, 180),
		"summary": "job.rg_vagrant.summary",
		"flavor": "job.rg_vagrant.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_rogue": {
		"name": "job.rg_rogue.name", "tier": 2, "max_hp": 18, "armor": 2,
		"image": "res://images/rg_rogue.png", "size": Vector2(150, 180),
		"summary": "job.rg_rogue.summary",
		"flavor": "job.rg_rogue.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_knifer": {
		"name": "job.rg_knifer.name", "tier": 3, "max_hp": 19, "armor": 3,
		"image": "res://images/rg_knifer.png", "size": Vector2(150, 180),
		"summary": "job.rg_knifer.summary",
		"flavor": "job.rg_knifer.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_assassin": {
		"name": "job.rg_assassin.name", "tier": 4, "max_hp": 26, "armor": 5,
		"image": "res://images/rg_assassin.png", "size": Vector2(150, 180),
		"summary": "job.rg_assassin.summary",
		"flavor": "job.rg_assassin.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_headhunter": {
		"name": "job.rg_headhunter.name", "tier": 5, "max_hp": 34, "armor": 6,
		"image": "res://images/rg_headhunter.png", "size": Vector2(160, 192),
		"summary": "job.rg_headhunter.summary",
		"flavor": "job.rg_headhunter.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_venom_mixer": {
		"name": "job.rg_venom_mixer.name", "tier": 3, "max_hp": 22, "armor": 3,
		"image": "res://images/rg_venom_mixer.png", "size": Vector2(150, 180),
		"summary": "job.rg_venom_mixer.summary",
		"flavor": "job.rg_venom_mixer.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_venom_hand": {
		"name": "job.rg_venom_hand.name", "tier": 4, "max_hp": 31, "armor": 3,
		"image": "res://images/rg_venom_hand.png", "size": Vector2(150, 180),
		"summary": "job.rg_venom_hand.summary",
		"flavor": "job.rg_venom_hand.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_venom_master": {
		"name": "job.rg_venom_master.name", "tier": 5, "max_hp": 41, "armor": 5,
		"image": "res://images/rg_venom_master.png", "size": Vector2(160, 192),
		"summary": "job.rg_venom_master.summary",
		"flavor": "job.rg_venom_master.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_pickpocket": {
		"name": "job.rg_pickpocket.name", "tier": 3, "max_hp": 21, "armor": 4,
		"image": "res://images/rg_pickpocket.png", "size": Vector2(150, 180),
		"summary": "job.rg_pickpocket.summary",
		"flavor": "job.rg_pickpocket.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_burglar": {
		"name": "job.rg_burglar.name", "tier": 4, "max_hp": 28, "armor": 6,
		"image": "res://images/rg_burglar.png", "size": Vector2(150, 180),
		"summary": "job.rg_burglar.summary",
		"flavor": "job.rg_burglar.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},
	"rg_master_thief": {
		"name": "job.rg_master_thief.name", "tier": 5, "max_hp": 38, "armor": 8,
		"image": "res://images/rg_master_thief.png", "size": Vector2(160, 192),
		"summary": "job.rg_master_thief.summary",
		"flavor": "job.rg_master_thief.flavor",
		"cards": { "res://cards/rg_hamstring.tres": 1, "res://cards/rg_stab.tres": 1, "res://cards/rg_sidestep.tres": 1 },
	},


	"en_laborer": {
		"name": "job.en_laborer.name", "tier": 1, "max_hp": 11, "armor": 5,
		"image": "res://images/en_laborer.png", "size": Vector2(150, 180),
		"summary": "job.en_laborer.summary",
		"flavor": "job.en_laborer.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_sapper": {
		"name": "job.en_sapper.name", "tier": 2, "max_hp": 17, "armor": 7,
		"image": "res://images/en_sapper.png", "size": Vector2(150, 180),
		"summary": "job.en_sapper.summary",
		"flavor": "job.en_sapper.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_stake": {
		"name": "job.en_stake.name", "tier": 3, "max_hp": 25, "armor": 11,
		"image": "res://images/en_stake.png", "size": Vector2(150, 180),
		"summary": "job.en_stake.summary",
		"flavor": "job.en_stake.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_builder": {
		"name": "job.en_builder.name", "tier": 4, "max_hp": 34, "armor": 15,
		"image": "res://images/en_builder.png", "size": Vector2(150, 180),
		"summary": "job.en_builder.summary",
		"flavor": "job.en_builder.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_castellan": {
		"name": "job.en_castellan.name", "tier": 5, "max_hp": 45, "armor": 20,
		"image": "res://images/en_castellan.png", "size": Vector2(160, 192),
		"summary": "job.en_castellan.summary",
		"flavor": "job.en_castellan.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_trapper": {
		"name": "job.en_trapper.name", "tier": 3, "max_hp": 25, "armor": 8,
		"image": "res://images/en_trapper.png", "size": Vector2(150, 180),
		"summary": "job.en_trapper.summary",
		"flavor": "job.en_trapper.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_rigger": {
		"name": "job.en_rigger.name", "tier": 4, "max_hp": 34, "armor": 11,
		"image": "res://images/en_rigger.png", "size": Vector2(150, 180),
		"summary": "job.en_rigger.summary",
		"flavor": "job.en_rigger.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_huntmaster": {
		"name": "job.en_huntmaster.name", "tier": 5, "max_hp": 45, "armor": 15,
		"image": "res://images/en_huntmaster.png", "size": Vector2(160, 192),
		"summary": "job.en_huntmaster.summary",
		"flavor": "job.en_huntmaster.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_powder_carrier": {
		"name": "job.en_powder_carrier.name", "tier": 3, "max_hp": 25, "armor": 8,
		"image": "res://images/en_powder_carrier.png", "size": Vector2(150, 180),
		"summary": "job.en_powder_carrier.summary",
		"flavor": "job.en_powder_carrier.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_blaster": {
		"name": "job.en_blaster.name", "tier": 4, "max_hp": 34, "armor": 11,
		"image": "res://images/en_blaster.png", "size": Vector2(150, 180),
		"summary": "job.en_blaster.summary",
		"flavor": "job.en_blaster.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},
	"en_powder_master": {
		"name": "job.en_powder_master.name", "tier": 5, "max_hp": 45, "armor": 15,
		"image": "res://images/en_powder_master.png", "size": Vector2(160, 192),
		"summary": "job.en_powder_master.summary",
		"flavor": "job.en_powder_master.flavor",
		"cards": { "res://cards/en_hammer.tres": 2, "res://cards/en_timber.tres": 1 },
	},



	"nc_necromancer": {
		"name": "job.nc_necromancer.name", "tier": 1, "max_hp": 9, "armor": 1,
		"image": "res://images/kin_necromancer_1.png", "size": Vector2(150, 180),
		"summary": "job.nc_necromancer.summary", "flavor": "job.nc_necromancer.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_adept": {
		"name": "job.nc_adept.name", "tier": 2, "max_hp": 13, "armor": 1,
		"image": "res://images/kin_necromancer_1.png", "size": Vector2(150, 180),
		"summary": "job.nc_adept.summary", "flavor": "job.nc_adept.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_corpse_master": {
		"name": "job.nc_corpse_master.name", "tier": 3, "max_hp": 22, "armor": 4,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(150, 180),
		"summary": "job.nc_corpse_master.summary", "flavor": "job.nc_corpse_master.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_bone_lord": {
		"name": "job.nc_bone_lord.name", "tier": 4, "max_hp": 30, "armor": 6,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(150, 180),
		"summary": "job.nc_bone_lord.summary", "flavor": "job.nc_bone_lord.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_hades_lord": {
		"name": "job.nc_hades_lord.name", "tier": 5, "max_hp": 40, "armor": 8,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(160, 192),
		"summary": "job.nc_hades_lord.summary", "flavor": "job.nc_hades_lord.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},

	"nc_undying_lord": {
		"name": "job.nc_undying_lord.name", "tier": 5, "max_hp": 40, "armor": 8,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(160, 192),
		"summary": "job.nc_undying_lord.summary", "flavor": "job.nc_undying_lord.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_soul_reaper": {
		"name": "job.nc_soul_reaper.name", "tier": 3, "max_hp": 22, "armor": 4,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(150, 180),
		"summary": "job.nc_soul_reaper.summary", "flavor": "job.nc_soul_reaper.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},
	"nc_soul_devourer": {
		"name": "job.nc_soul_devourer.name", "tier": 4, "max_hp": 30, "armor": 6,
		"image": "res://images/kin_necromancer_3.png", "size": Vector2(150, 180),
		"summary": "job.nc_soul_devourer.summary", "flavor": "job.nc_soul_devourer.flavor",
		"cards": { "res://cards/necro_bone_bolt.tres": 1, "res://cards/necro_hex.tres": 1, "res://cards/necro_shroud.tres": 1 },
	},

	"drj_hatchling": {
		"name": "job.drj_hatchling.name", "tier": 1, "max_hp": 15, "armor": 10,
		"image": "res://images/kin_dragon_fire_star1.png", "size": Vector2(150, 180),
		"summary": "job.drj_hatchling.summary", "flavor": "job.drj_hatchling.flavor",
		"cards": { "res://cards/dr_bite.tres": 2, "res://cards/dr_wing.tres": 1, "res://cards/dr_scale.tres": 1 },
	},
	"drj_whelp": {
		"name": "job.drj_whelp.name", "tier": 2, "max_hp": 23, "armor": 15,
		"image": "res://images/kin_dragon_fire_star2.png", "size": Vector2(150, 180),
		"summary": "job.drj_whelp.summary", "flavor": "job.drj_whelp.flavor",
		"cards": { "res://cards/dr_bite.tres": 2, "res://cards/dr_wing.tres": 1, "res://cards/dr_scale.tres": 1 },
	},
	"drj_young": {
		"name": "job.drj_young.name", "tier": 3, "max_hp": 30, "armor": 25,
		"image": "res://images/kin_dragon_fire_star3.png", "size": Vector2(150, 180),
		"summary": "job.drj_young.summary", "flavor": "job.drj_young.flavor",
		"cards": { "res://cards/dr_bite.tres": 2, "res://cards/dr_wing.tres": 1, "res://cards/dr_scale.tres": 1 },
	},
	"drj_young_big": {
		"name": "job.drj_young_big.name", "tier": 4, "max_hp": 41, "armor": 35,
		"image": "res://images/kin_dragon_fire_star4.png", "size": Vector2(150, 180),
		"summary": "job.drj_young_big.summary", "flavor": "job.drj_young_big.flavor",
		"cards": { "res://cards/dr_bite.tres": 2, "res://cards/dr_wing.tres": 1, "res://cards/dr_scale.tres": 1 },
	},
	"drj_wyvern": {
		"name": "job.drj_wyvern.name", "tier": 5, "max_hp": 55, "armor": 47,
		"image": "res://images/kin_dragon_fire_star5.png", "size": Vector2(160, 192),
		"summary": "job.drj_wyvern.summary", "flavor": "job.drj_wyvern.flavor",
		"cards": { "res://cards/dr_bite.tres": 2, "res://cards/dr_wing.tres": 1, "res://cards/dr_scale.tres": 1 },
	},
}


static func job_name(type_id: String) -> String:
	return L.t(TYPES[type_id]["name"]) if TYPES.has(type_id) else ""


static func job_summary(type_id: String) -> String:
	return L.t(TYPES.get(type_id, {}).get("summary", ""))


static func job_flavor(type_id: String) -> String:
	return L.t(TYPES.get(type_id, {}).get("flavor", ""))




static var _person_keys:= {}


static func shown_name(name: String) -> String:
	if name == "" or L.lang == L.SOURCE:
		return name
	if _person_keys.is_empty():
		for key in L.keys():
			if String(key).begins_with("person."):
				_person_keys[L.text_in(L.SOURCE, key)] = key
	return L.t(_person_keys[name]) if _person_keys.has(name) else name



const STARTING_PARTY:= ["shieldbearer", "watchman", "hunter"]



const NAMES:= [
	"ハンス", "ゲルト", "オットー", "コンラート", "ロータル",
	"ヴィム", "エルンスト", "フリッツ", "ディルク", "ヨルグ",
	"クルト", "ベルント", "ウーヴェ", "ライナー", "マルテ",
	"ヨハン", "フランツ", "マルクス", "ルーカス", "パウル",
	"ヘルマン", "ディーター", "ホルスト", "ヴァルター", "ルドルフ",
	"レオ", "マックス", "フェリクス", "トーマス", "ミヒャエル",
	"ハイン", "ゼップ", "ウルリヒ", "ベンノ", "テオ",
	"エーリヒ", "オスカー", "ヴィリ", "フォルカー", "デトレフ",
	"ギード", "ロルフ", "ヤーコプ", "ザムエル", "ノルベルト",

	"アーダルベルト", "アルブレヒト", "アルフレート", "アントン", "アルミン",
	"アウグスト", "バルドゥイン", "バルタザール", "ベネディクト", "ボード",
	"ボリス", "クレメンス", "コルネリウス", "ダミアン", "ダーフィト",
	"エドガー", "エックハルト", "エーミル", "エンゲルベルト", "エーベルハルト",
	"ファビアン", "ファルク", "フロリアン", "フランク", "フリードリヒ",
	"ゲープハルト", "ゲルハルト", "ギーゼルベルト", "ゴットロープ", "ゴットハルト",
	"グスタフ", "ハーラルト", "ヘルゲ", "ヘンニング", "ヘルベルト",
	"ヒルマー", "ホルガー", "フーベルト", "イグナーツ", "イェンス",
	"ヨースト", "ユルゲン", "カスパー", "キリアン", "コルビニアン",
	"クヌート", "ランベルト", "マグヌス", "マンフレート", "マリウス",
	"メルヒオル", "モーリッツ", "ニコ", "ノア", "オーラフ",
	"オルトヴィン", "パスカル", "フィリップ", "クイリン", "ラファエル",
	"ローラント", "ルーペルト", "ルーディ", "ジーモン", "ジークムント",
	"シュテファン", "ゼバスティアン", "ティーロ", "ティモ", "ティル",
	"ウド", "ウルフ", "ファレンティン", "ファイト", "ヴェンデル",
	"ヴェルナー", "ヴィンフリート", "ザヴァー", "ツァハリアス", "ベーダ",
	"ディートマー", "アルヌルフ", "ゴーデハルト", "ラドルフ", "ロッホス",
	"ブラジウス", "ヴィガント", "エギーノ", "メーノ", "アードルフ",
	"ラスロ", "ベルノルト", "ゴスヴィン", "レムベルト", "オード",
	"ヴァルデマー", "ハーゲン", "ゲロルト", "ヴィーラント", "エルマー",
]





const REGULAR_CHANCE:= 35
const REGULARS:= [
	{ "name": "ルイツ", "line": "盾", "traits": ["strong", "drunk"] },
	{ "name": "カール", "line": "盾", "traits": ["tough", "clumsy"] },
	{ "name": "ブルーノ", "line": "盾", "traits": ["big_boned", "glutton"] },
	{ "name": "ヴォルフ", "line": "盾", "traits": ["cornered", "firebrand"] },
	{ "name": "ゲオルク", "line": "盾", "traits": ["rearguard", "enduring"] },
	{ "name": "ニクラス", "line": "盾", "traits": ["strong", "squeamish"] },
	{ "name": "フーゴ", "line": "槍", "traits": ["thrifty", "sickly"] },
	{ "name": "マティアス", "line": "槍", "traits": ["first_strike", "bored"] },
	{ "name": "アルノ", "line": "槍", "traits": ["support", "teamwork"] },
	{ "name": "トビアス", "line": "槍", "traits": ["showoff", "greedy"] },
	{ "name": "クラウス", "line": "槍", "traits": ["tough", "lonely"] },
	{ "name": "ペーター", "line": "槍", "traits": ["learner", "awkward"] },
	{ "name": "ヤン", "line": "弓", "traits": ["nimble", "coward"] },
	{ "name": "ギュンター", "line": "弓", "traits": ["sharp_eyed", "careful"] },
	{ "name": "イーヴォ", "line": "弓", "traits": ["finisher", "lone"] },
	{ "name": "エミール", "line": "弓", "traits": ["iron_stomach", "opener"] },
]



static func open_regulars(taken_names: Array, fixed_line: String = "") -> Array:
	var gone: Array = taken_names.duplicate()
	for entry in Run.fallen_log:
		gone.append(entry.get("merc", entry.get("name", "")))
	return REGULARS.filter(func(regular):
		if fixed_line != "" and regular["line"] != fixed_line:
			return false

		return not gone.any(func(taken): return String(taken).contains(regular["name"])))



static func make_starting_party() -> Array[Merc]:
	var names:= NAMES.duplicate()
	names.shuffle()
	var party: Array[Merc] = []
	for i in STARTING_PARTY.size():
		party.append(Merc.new(STARTING_PARTY[i], names[i]))
	return party



const MOUNTED:= ["light_lancer", "charger", "lance_knight"]


const LINES:= {
	"盾": ["peasant", "shieldbearer", "footman", "man_at_arms", "knight"],
	"槍": ["watchman", "militia", "spearman", "halberdier", "guard"],
	"弓": ["hunter", "ranger", "archer", "crossbowman", "marksman"],

	"ならず者": ["rg_vagrant", "rg_rogue", "rg_knifer", "rg_assassin", "rg_headhunter"],

	"工兵": ["en_laborer", "en_sapper", "en_stake", "en_builder", "en_castellan"],
}

const BASE_LINES:= ["盾", "槍", "弓"]



const SPECIAL_LINE:= "特殊"


const LINE_ICONS:= { "盾": "line_shield", "槍": "line_spear", "弓": "line_bow", "ならず者": "line_rogue", "工兵": "line_engineer", "特殊": "line_special" }

const LINE_REACH:= { "盾": 1, "槍": 2, "弓": 99, "ならず者": 1, "工兵": 2 }



static func open_lines() -> Array:
	return LINES.keys().filter(func(line): return line in BASE_LINES or Records.line_open(line))



const FAVORED_LINE_WEIGHT:= 2



static func recruit_line_order() -> Array:
	var left: Array = open_lines()
	var favored: Array = Supplies.favored_lines()
	var order:= []
	while not left.is_empty():
		var weights: Array = left.map(func(line): return FAVORED_LINE_WEIGHT if line in favored else 1)
		var roll: int = randi() % weights.reduce(func(a, b): return a + b, 0)
		for i in left.size():
			roll -= weights[i]
			if roll < 0:
				order.append(left[i])
				left.remove_at(i)
				break
	return order


const PROMOTION_MERIT:= { 1: 3, 2: 7, 3: 13, 4: 19 }

const OLD_PROMOTION_MERIT:= { 1: 2, 2: 4, 3: 6, 4: 8 }
static var old_merit:= false
# クイックモードの昇進の戦功（短い遠征でも★5まで届くように）
const QUICK_PROMOTION_MERIT:= { 1: 1, 2: 2, 3: 4, 4: 6 }


static func promotion_merit() -> Dictionary:
	if Run.quick:
		return QUICK_PROMOTION_MERIT
	var table: Dictionary = OLD_PROMOTION_MERIT if old_merit else PROMOTION_MERIT
	# デイリー「早熟」：昇進に要る戦功が半分（切り上げ）
	if Daily.rule("early"):
		var half:= {}
		for tier in table:
			half[tier] = (int(table[tier]) + 1) / 2
		return half
	return table


const WAGES:= { 1: 5, 2: 10, 3: 18, 4: 30, 5: 45 }

const HIRE_COSTS:= { 1: 20, 2: 45, 3: 80, 4: 130, 5: 200 }

const RECRUIT_TIERS:= [1, 1, 1, 1, 1, 1, 2, 2, 2, 3]



static func next_type(type_id: String) -> String:
	for line in LINES.values():
		var index: int = line.find(type_id)
		if index >= 0 and index + 1 < line.size():
			return line[index + 1]
	return ""



static var regulars_enabled:= true





static func make_recruit(taken_names: Array, fixed_tier: int = 0, fixed_line: String = "", allow_regular: bool = true) -> Merc:

	var tiers: Array = RECRUIT_TIERS
	var tier: int = fixed_tier if fixed_tier > 0 else tiers.pick_random()
	var line: Array = LINES[fixed_line] if fixed_line != "" else LINES[recruit_line_order()[0]]
	var names:= []
	for candidate in NAMES:
		if candidate not in taken_names:
			names.append(candidate)

	var regulars: Array = open_regulars(taken_names, fixed_line) if Traits.enabled and regulars_enabled and allow_regular else []
	var merc: Merc
	if not regulars.is_empty() and randi() % 100 < REGULAR_CHANCE:
		var regular: Dictionary = regulars.pick_random()
		merc = Merc.new(LINES[regular["line"]][tier - 1], regular["name"])
		merc.set_traits(regular["traits"].duplicate())
	else:
		merc = Merc.new(line[tier - 1], names.pick_random())
		merc.set_traits(Traits.roll_many())
	merc.set_background(Backgrounds.roll())
	merc.set_look(roll_look())

	var kin:= recruit_kin()
	if kin != "":
		merc.display_name = kin_name(kin, taken_names)
		merc.set_kin(kin)

	Paths.randomize(merc)
	return merc




const KIN_IMAGES:= {
	"goblin": { "": ["res://images/kin_goblin_rogue_1.png", "res://images/kin_goblin_rogue_3.png"],
		"盾": ["res://images/kin_goblin_shield_1.png", "res://images/kin_goblin_shield_3.png"],
		"槍": ["res://images/kin_goblin_spear_1.png", "res://images/kin_goblin_spear_3.png"],
		"弓": ["res://images/kin_goblin_bow_1.png", "res://images/kin_goblin_bow_3.png"],
		"ならず者": ["res://images/kin_goblin_rogue_1.png", "res://images/kin_goblin_rogue_3.png"],
		"工兵": ["res://images/kin_goblin_engineer_1.png", "res://images/kin_goblin_engineer_3.png"] },
	"orc": { "": ["res://images/kin_orc.png", "res://images/kin_orc_shield_3.png"],
		"盾": ["res://images/kin_orc_shield.png", "res://images/kin_orc_shield_3.png"],
		"槍": ["res://images/kin_orc_spear.png", "res://images/kin_orc_spear_3.png"],
		"弓": ["res://images/kin_orc_bow.png", "res://images/kin_orc_bow_3.png"],
		"ならず者": ["res://images/kin_orc_rogue.png", "res://images/kin_orc_rogue_3.png"],
		"工兵": ["res://images/kin_orc_engineer.png", "res://images/kin_orc_engineer_3.png"] },
	"kingdom": { "": "res://images/kin_kingdom_shield.png", "槍": "res://images/kin_kingdom_spear.png", "弓": "res://images/kin_kingdom_bow.png" },

	"skeleton": { "": "res://images/kin_skeleton.png", "盾": "res://images/kin_skeleton_shield.png", "槍": "res://images/kin_skeleton.png",
		"弓": "res://images/kin_skeleton_bow.png", "ならず者": "res://images/kin_skeleton_rogue.png", "工兵": "res://images/kin_skeleton_engineer.png" },

	"necromancer": { "": ["res://images/kin_necromancer_1.png", "res://images/kin_necromancer_3.png"] },

	"dragon_fire_1": { "": "res://images/kin_dragon_fire_1.png" }, "dragon_fire_2": { "": "res://images/kin_dragon_fire_2.png" }, "dragon_fire_3": { "": "res://images/kin_dragon_fire_3.png" },
	"dragon_poison_1": { "": "res://images/kin_dragon_poison_1.png" }, "dragon_poison_2": { "": "res://images/kin_dragon_poison_2.png" }, "dragon_poison_3": { "": "res://images/kin_dragon_poison_3.png" },
	"dragon_steel_1": { "": "res://images/kin_dragon_steel_1.png" }, "dragon_steel_2": { "": "res://images/kin_dragon_steel_2.png" }, "dragon_steel_3": { "": "res://images/kin_dragon_steel_3.png" },

	"dragon_young_star2": { "": "res://images/kin_dragon_fire_star2.png" }, "dragon_fire_star1": { "": "res://images/kin_dragon_fire_star1.png" }, "dragon_fire_star2": { "": "res://images/kin_dragon_fire_star2.png" }, "dragon_fire_star3": { "": "res://images/kin_dragon_fire_star3.png" }, "dragon_fire_star4": { "": "res://images/kin_dragon_fire_star4.png" }, "dragon_fire_star5": { "": "res://images/kin_dragon_fire_star5.png" },
	"dragon_poison_star1": { "": "res://images/kin_dragon_poison_star1.png" }, "dragon_poison_star2": { "": "res://images/kin_dragon_poison_star2.png" }, "dragon_poison_star3": { "": "res://images/kin_dragon_poison_star3.png" }, "dragon_poison_star4": { "": "res://images/kin_dragon_poison_star4.png" }, "dragon_poison_star5": { "": "res://images/kin_dragon_poison_star5.png" },
	"dragon_steel_star1": { "": "res://images/kin_dragon_steel_star1.png" }, "dragon_steel_star2": { "": "res://images/kin_dragon_steel_star2.png" }, "dragon_steel_star3": { "": "res://images/kin_dragon_steel_star3.png" }, "dragon_steel_star4": { "": "res://images/kin_dragon_steel_star4.png" }, "dragon_steel_star5": { "": "res://images/kin_dragon_steel_star5.png" },
	"heretic": { "": "res://images/kin_heretic.png",
		"盾": ["res://images/kin_heretic_shield_1.png", "res://images/kin_heretic_shield_3.png"],
		"槍": ["res://images/kin_heretic_spear_1.png", "res://images/kin_heretic_spear_3.png"],
		"弓": ["res://images/kin_heretic_bow_1.png", "res://images/kin_heretic_bow_3.png"],
		"ならず者": ["res://images/kin_heretic_rogue_1.png", "res://images/kin_heretic_rogue_3.png"],
		"工兵": ["res://images/kin_heretic_engineer_1.png", "res://images/kin_heretic_engineer_3.png"] },
	"singer": { "": "res://images/kin_singer.png" },
}



const SINGER_NAMES:= ["リーゼ", "アンナ", "グレーテ", "エルザ", "ハンナ", "ミーナ", "ローザ", "クララ", "フリーダ", "ヘレナ"]
const GREEN_NAMES:= ["グルック", "ザグ", "ブリッツ", "ノグ", "ラズ", "モグ", "スニク", "ゴルム", "ウルグ", "ギット", "ドラブ", "クラグ", "ヤズ", "ボグ", "フィンク", "グリム"]




const KIN_HIGH_TIER:= 3


static func kin_image(kin: String, line: String, tier: int = 1) -> String:
	var table: Dictionary = KIN_IMAGES.get(kin, {})
	var picture = table.get(line, table.get("", ""))
	if picture is Array:
		return picture[1] if tier >= KIN_HIGH_TIER and picture.size() > 1 else picture[0]
	return picture



static func kin_name(kin: String, taken_names: Array) -> String:
	var names: Array = GREEN_NAMES if kin in ["goblin", "orc"] else (SINGER_NAMES if kin == "singer" else NAMES)
	var pool: Array = names.filter(func(candidate): return candidate not in taken_names)
	return pool.pick_random() if not pool.is_empty() else names.pick_random()



static func recruit_kin() -> String:
	if Origins.ORIGINS.get(Run.origin, {}).get("recruit_kin", "") == "greenskin":
		return "orc" if randi() % 100 < 30 else "goblin"
	return ""



const LOOK_COUNT:= 7
const LOOKS_DIR:= "res://images/looks/"



static func roll_look() -> int:
	return randi() % LOOK_COUNT



static func image_path(type_id: String, look: int) -> String:
	var look_path:= "%s%s_%d.png" % [LOOKS_DIR, type_id, look]
	if look > 0 and ResourceLoader.exists(look_path):
		return look_path
	return TYPES[type_id]["image"]









static func make_old_friend(entry: Dictionary, cap_tier: int = 5, min_tier: int = 1) -> Merc:
	var packed: Dictionary = entry["pack"].duplicate(true)
	var old_tier: int = TYPES[packed["type_id"]]["tier"]
	var tier:= maxi(clampi(old_tier, 1, maxi(cap_tier, 1)), clampi(min_tier, 1, Contracts.MAX_TIER))
	packed["traits"] = Traits.old_friend_traits(packed.get("traits", []))
	packed["trait_id"] = packed["traits"][0] if not packed["traits"].is_empty() else ""
	var line:= line_of(packed["type_id"])

	if tier > old_tier and tier >= Paths.FIRST_JOB_TIER and packed.get("path", "") == "":
		packed["path"] = Paths.for_line(line).pick_random()
	packed["type_id"] = Paths.job(packed.get("path", ""), line, tier)
	packed["picked_cards"] = packed.get("picked_cards", []).slice(0, Paths.cards_due(tier))
	packed["perks"] = packed.get("perks", []).slice(0, Paths.perks_due(tier))
	for key in ["weapon", "armor_item"]:
		packed[key] = ""

	for key in ["bonus_max_hp", "bonus_wage", "bonus_damage", "bonus_armor", "merit", "battles_survived", "wounds", "free_promotions", "armor_lost", "armor_mended", "armor_wear"]:
		packed[key] = 0
	packed["heir_tech"] = ""
	for key in ["fittings", "offers"]:
		packed[key] = {}
	for key in ["learned", "pruned", "drills", "afflictions"]:
		packed[key] = []

	var own_traits: Array = packed.get("traits", [])
	packed["bonus_max_hp"] = Traits.stat(own_traits, "max_hp") + Backgrounds.stat(packed.get("background", ""), "max_hp")
	packed["bonus_damage"] = Traits.stat(own_traits, "damage")
	packed["keystone"] = false
	packed["started_tier"] = tier
	packed["old_guard"] = { "origin": entry.get("origin", ""), "calamity": entry.get("calamity", ""), "cleared": entry.get("cleared", true) }

	if String(entry.get("gid", "")) != "":
		packed["old_guard"]["gid"] = String(entry["gid"])
	packed.erase("hp")
	packed.erase("history")
	var friend:= SaveGame.unpack_merc(packed)
	if tier > old_tier:
		Paths.randomize(friend)
		friend.hp = friend.max_hp
	return friend



static func line_name(line: String) -> String:
	var key:= "line.%s.name" % str(LINE_ICONS.get(line, "")).trim_prefix("line_")
	return L.t(key) if L.has(key) else line



static func line_of(type_id: String) -> String:
	for key in LINES:
		if type_id in LINES[key]:
			return key

	var path:= Paths.path_of_job(type_id)
	return Paths.PATHS[path]["line"] if path != "" else ""



static func base_cards(line: String) -> Dictionary:

	return TYPES[LINES[line][0]]["cards"] if LINES.has(line) else {}
