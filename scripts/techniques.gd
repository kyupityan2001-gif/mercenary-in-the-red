class_name Techniques
extends RefCounted











const FIRST_TIER:= 3
const LAST_TIER:= 5


const TECHNIQUES:= {
	"stand": { "line": "盾", "path": "shield", "name": "technique.stand.name", "summary": "technique.stand.summary" },
	"rally": { "line": "盾", "path": "shield", "name": "technique.rally.name", "summary": "technique.rally.summary" },
	"shield_wall": { "line": "盾", "path": "shield", "name": "technique.shield_wall.name", "summary": "technique.shield_wall.summary" },
	"mighty": { "line": "盾", "path": "sword", "name": "technique.mighty.name", "summary": "technique.mighty.summary" },
	"flurry": { "line": "盾", "path": "sword", "name": "technique.flurry.name", "summary": "technique.flurry.summary" },
	"lion": { "line": "盾", "path": "sword", "name": "technique.lion.name", "summary": "technique.lion.summary" },
	"skewer": { "line": "槍", "path": "spear", "name": "technique.skewer.name", "summary": "technique.skewer.summary" },
	"vital": { "line": "槍", "path": "spear", "name": "technique.vital.name", "summary": "technique.vital.summary" },
	"whirl": { "line": "槍", "path": "spear", "name": "technique.whirl.name", "summary": "technique.whirl.summary" },
	"pike_wall": { "line": "槍", "path": "spear", "name": "technique.pike_wall.name", "summary": "technique.pike_wall.summary" },
	"signal": { "line": "槍", "path": "banner", "name": "technique.signal.name", "summary": "technique.signal.summary" },
	"aegis": { "line": "槍", "path": "banner", "name": "technique.aegis.name", "summary": "technique.aegis.summary" },
	"sure_shot": { "line": "弓", "path": "bow", "name": "technique.sure_shot.name", "summary": "technique.sure_shot.summary" },
	"arrow_rain": { "line": "弓", "path": "bow", "name": "technique.arrow_rain.name", "summary": "technique.arrow_rain.summary" },
	"rapid": { "line": "弓", "path": "bow", "name": "technique.rapid.name", "summary": "technique.rapid.summary" },
	"cover_fire": { "line": "弓", "path": "shadow", "name": "technique.cover_fire.name", "summary": "technique.cover_fire.summary" },
	"poison_rain": { "line": "弓", "path": "shadow", "name": "technique.poison_rain.name", "summary": "technique.poison_rain.summary" },
	"shadow_bind": { "line": "弓", "path": "shadow", "name": "technique.shadow_bind.name", "summary": "technique.shadow_bind.summary" },
	"frenzy": { "line": "盾", "path": "axe", "name": "technique.frenzy.name", "summary": "technique.frenzy.summary" },
	"take_down": { "line": "盾", "path": "axe", "name": "technique.take_down.name", "summary": "technique.take_down.summary" },
	"blood_oath": { "line": "盾", "path": "axe", "name": "technique.blood_oath.name", "summary": "technique.blood_oath.summary" },
	"scatter": { "line": "槍", "path": "lance", "name": "technique.scatter.name", "summary": "technique.scatter.summary" },
	"first_spear": { "line": "槍", "path": "lance", "name": "technique.first_spear.name", "summary": "technique.first_spear.summary" },
	"lure": { "line": "槍", "path": "lance", "name": "technique.lure.name", "summary": "technique.lure.summary" },
	"killing_stance": { "line": "弓", "path": "sniper", "name": "technique.killing_stance.name", "summary": "technique.killing_stance.summary" },
	"one_arrow": { "line": "弓", "path": "sniper", "name": "technique.one_arrow.name", "summary": "technique.one_arrow.summary" },
	"head_hunt": { "line": "弓", "path": "sniper", "name": "technique.head_hunt.name", "summary": "technique.head_hunt.summary" },

	"rg_stabs": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_stabs.name", "summary": "technique.rg_stabs.summary",
		"flavor": "technique.rg_stabs.flavor" },
	"rg_backstab": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_backstab.name", "summary": "technique.rg_backstab.summary",
		"flavor": "technique.rg_backstab.flavor" },
	"rg_throat": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_throat.name", "summary": "technique.rg_throat.summary",
		"flavor": "technique.rg_throat.flavor" },
	"rg_venom_blade": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_blade.name", "summary": "technique.rg_venom_blade.summary",
		"flavor": "technique.rg_venom_blade.flavor" },
	"rg_venom_smoke": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_smoke.name", "summary": "technique.rg_venom_smoke.summary",
		"flavor": "technique.rg_venom_smoke.flavor" },
	"rg_corrode": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_corrode.name", "summary": "technique.rg_corrode.summary",
		"flavor": "technique.rg_corrode.flavor" },
	"rg_snatch": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_snatch.name", "summary": "technique.rg_snatch.summary",
		"flavor": "technique.rg_snatch.flavor" },
	"rg_confuse": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_confuse.name", "summary": "technique.rg_confuse.summary",
		"flavor": "technique.rg_confuse.flavor" },
	"rg_smoke_bomb": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_smoke_bomb.name", "summary": "technique.rg_smoke_bomb.summary",
		"flavor": "technique.rg_smoke_bomb.flavor" },

	"lc_long_charge": { "line": "槍", "path": "lance", "name": "technique.lc_long_charge.name", "summary": "technique.lc_long_charge.summary", "flavor": "technique.lc_long_charge.flavor" },

	"bw_taut": { "line": "弓", "path": "bow", "name": "technique.bw_taut.name", "summary": "technique.bw_taut.summary", "flavor": "technique.bw_taut.flavor" },
	"rg_final_stab": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_final_stab.name", "summary": "technique.rg_final_stab.summary", "flavor": "technique.rg_final_stab.flavor" },

	"rg_shadow_hide": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_shadow_hide.name", "summary": "technique.rg_shadow_hide.summary", "flavor": "technique.rg_shadow_hide.flavor" },
	"lc_hoof_wave": { "line": "槍", "path": "lance", "name": "technique.lc_hoof_wave.name", "summary": "technique.lc_hoof_wave.summary", "flavor": "technique.lc_hoof_wave.flavor" },
	"lc_runup": { "line": "槍", "path": "lance", "name": "technique.lc_runup.name", "summary": "technique.lc_runup.summary", "flavor": "technique.lc_runup.flavor" },
	"lc_circle": { "line": "槍", "path": "lance", "name": "technique.lc_circle.name", "summary": "technique.lc_circle.summary", "flavor": "technique.lc_circle.flavor" },
	"lc_scatter": { "line": "槍", "path": "lance", "name": "technique.lc_scatter.name", "summary": "technique.lc_scatter.summary", "flavor": "technique.lc_scatter.flavor" },
	"lc_hoof_strike": { "line": "槍", "path": "lance", "name": "technique.lc_hoof_strike.name", "summary": "technique.lc_hoof_strike.summary", "flavor": "technique.lc_hoof_strike.flavor" },

	"sp_stir": { "line": "槍", "path": "spear", "name": "technique.sp_stir.name", "summary": "technique.sp_stir.summary", "flavor": "technique.sp_stir.flavor" },
	"sp_hook_spear": { "line": "槍", "path": "spear", "name": "technique.sp_hook_spear.name", "summary": "technique.sp_hook_spear.summary", "flavor": "technique.sp_hook_spear.flavor" },
	"sp_break_thrust": { "line": "槍", "path": "spear", "name": "technique.sp_break_thrust.name", "summary": "technique.sp_break_thrust.summary", "flavor": "technique.sp_break_thrust.flavor" },
	"sp_chain_thrust": { "line": "槍", "path": "spear", "name": "technique.sp_chain_thrust.name", "summary": "technique.sp_chain_thrust.summary", "flavor": "technique.sp_chain_thrust.flavor" },
	"sp_ready_thrust": { "line": "槍", "path": "spear", "name": "technique.sp_ready_thrust.name", "summary": "technique.sp_ready_thrust.summary", "flavor": "technique.sp_ready_thrust.flavor" },
	"sp_throw": { "line": "槍", "path": "spear", "name": "technique.sp_throw.name", "summary": "technique.sp_throw.summary", "flavor": "technique.sp_throw.flavor" },

	"bn_under_flag": { "line": "槍", "path": "banner", "name": "technique.bn_under_flag.name", "summary": "technique.bn_under_flag.summary", "flavor": "technique.bn_under_flag.flavor" },
	"bn_rouse": { "line": "槍", "path": "banner", "name": "technique.bn_rouse.name", "summary": "technique.bn_rouse.summary", "flavor": "technique.bn_rouse.flavor" },

	"sw_mince": { "line": "盾", "path": "sword", "name": "technique.sw_mince.name", "summary": "technique.sw_mince.summary", "flavor": "technique.sw_mince.flavor" },
	"sw_bare_cut": { "line": "盾", "path": "sword", "name": "technique.sw_bare_cut.name", "summary": "technique.sw_bare_cut.summary", "flavor": "technique.sw_bare_cut.flavor" },
	"sw_dancing_blade": { "line": "盾", "path": "sword", "name": "technique.sw_dancing_blade.name", "summary": "technique.sw_dancing_blade.summary", "flavor": "technique.sw_dancing_blade.flavor" },

	"ax_skull_split": { "line": "盾", "path": "axe", "name": "technique.ax_skull_split.name", "summary": "technique.ax_skull_split.summary", "flavor": "technique.ax_skull_split.flavor" },
	"ax_berserk": { "line": "盾", "path": "axe", "name": "technique.ax_berserk.name", "summary": "technique.ax_berserk.summary", "flavor": "technique.ax_berserk.flavor" },
	"ax_whirl": { "line": "盾", "path": "axe", "name": "technique.ax_whirl.name", "summary": "technique.ax_whirl.summary", "flavor": "technique.ax_whirl.flavor" },

	"sh_unmoving": { "line": "盾", "path": "shield", "name": "technique.sh_unmoving.name", "summary": "technique.sh_unmoving.summary", "flavor": "technique.sh_unmoving.flavor" },
	"sh_iron_charge": { "line": "盾", "path": "shield", "name": "technique.sh_iron_charge.name", "summary": "technique.sh_iron_charge.summary", "flavor": "technique.sh_iron_charge.flavor" },
	"sh_cut_between": { "line": "盾", "path": "shield", "name": "technique.sh_cut_between.name", "summary": "technique.sh_cut_between.summary", "flavor": "technique.sh_cut_between.flavor" },
	"sh_challenge": { "line": "盾", "path": "shield", "name": "technique.sh_challenge.name", "summary": "technique.sh_challenge.summary", "flavor": "technique.sh_challenge.flavor" },

	"rg_venom_end": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_end.name", "summary": "technique.rg_venom_end.summary",
		"flavor": "technique.rg_venom_end.flavor" },
	"rg_miasma_jar": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_miasma_jar.name", "summary": "technique.rg_miasma_jar.summary",
		"flavor": "technique.rg_miasma_jar.flavor" },
	"rg_contagion": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_contagion.name", "summary": "technique.rg_contagion.summary",
		"flavor": "technique.rg_contagion.flavor" },
	"rg_venom_swamp": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_swamp.name", "summary": "technique.rg_venom_swamp.summary",
		"flavor": "technique.rg_venom_swamp.flavor" },
	"rg_venom_veil": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_veil.name", "summary": "technique.rg_venom_veil.summary",
		"flavor": "technique.rg_venom_veil.flavor" },
	"rg_scent_mask": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_scent_mask.name", "summary": "technique.rg_scent_mask.summary",
		"flavor": "technique.rg_scent_mask.flavor" },

	"shadow_veil": { "line": "弓", "path": "shadow", "name": "technique.shadow_veil.name", "summary": "technique.shadow_veil.summary",
		"flavor": "technique.shadow_veil.flavor" },
	"night_archer": { "line": "弓", "path": "shadow", "name": "technique.night_archer.name", "summary": "technique.night_archer.summary",
		"flavor": "technique.night_archer.flavor" },

	"en_big_fence": { "line": "工兵", "path": "en_fort", "name": "technique.en_big_fence.name", "summary": "technique.en_big_fence.summary",
		"flavor": "technique.en_big_fence.flavor" },
	"en_abatis_camp": { "line": "工兵", "path": "en_fort", "name": "technique.en_abatis_camp.name", "summary": "technique.en_abatis_camp.summary",
		"flavor": "technique.en_abatis_camp.flavor" },
	"en_fortress": { "line": "工兵", "path": "en_fort", "name": "technique.en_fortress.name", "summary": "technique.en_fortress.summary",
		"flavor": "technique.en_fortress.flavor" },
	"en_hunting_ground": { "line": "工兵", "path": "en_trap", "name": "technique.en_hunting_ground.name", "summary": "technique.en_hunting_ground.summary",
		"flavor": "technique.en_hunting_ground.flavor" },
	"en_bear_trap": { "line": "工兵", "path": "en_trap", "name": "technique.en_bear_trap.name", "summary": "technique.en_bear_trap.summary",
		"flavor": "technique.en_bear_trap.flavor" },
	"en_cornered": { "line": "工兵", "path": "en_trap", "name": "technique.en_cornered.name", "summary": "technique.en_cornered.summary",
		"flavor": "technique.en_cornered.flavor" },
	"en_demolish": { "line": "工兵", "path": "en_powder", "name": "technique.en_demolish.name", "summary": "technique.en_demolish.summary",
		"flavor": "technique.en_demolish.flavor" },
	"en_magazine": { "line": "工兵", "path": "en_powder", "name": "technique.en_magazine.name", "summary": "technique.en_magazine.summary",
		"flavor": "technique.en_magazine.flavor" },
	"en_scorch": { "line": "工兵", "path": "en_powder", "name": "technique.en_scorch.name", "summary": "technique.en_scorch.summary",
		"flavor": "technique.en_scorch.flavor" },

	"parry": { "line": "盾", "path": "shield", "name": "technique.parry.name", "summary": "technique.parry.summary",
		"flavor": "technique.parry.flavor" },
	"shield_strike": { "line": "盾", "path": "shield", "name": "technique.shield_strike.name", "summary": "technique.shield_strike.summary",
		"flavor": "technique.shield_strike.flavor" },
	"take_root": { "line": "盾", "path": "shield", "name": "technique.take_root.name", "summary": "technique.take_root.summary",
		"flavor": "technique.take_root.flavor" },
	"coup_de_grace": { "line": "盾", "path": "sword", "name": "technique.coup_de_grace.name", "summary": "technique.coup_de_grace.summary",
		"flavor": "technique.coup_de_grace.flavor" },
	"return_cut": { "line": "盾", "path": "sword", "name": "technique.return_cut.name", "summary": "technique.return_cut.summary",
		"flavor": "technique.return_cut.flavor" },
	"sword_dance": { "line": "盾", "path": "sword", "name": "technique.sword_dance.name", "summary": "technique.sword_dance.summary",
		"flavor": "technique.sword_dance.flavor" },
	"reap": { "line": "盾", "path": "axe", "name": "technique.reap.name", "summary": "technique.reap.summary",
		"flavor": "technique.reap.flavor" },
	"war_roar": { "line": "盾", "path": "axe", "name": "technique.war_roar.name", "summary": "technique.war_roar.summary",
		"flavor": "technique.war_roar.flavor" },
	"shatter": { "line": "盾", "path": "axe", "name": "technique.shatter.name", "summary": "technique.shatter.summary",
		"flavor": "technique.shatter.flavor" },
	"close_in": { "line": "槍", "path": "spear", "name": "technique.close_in.name", "summary": "technique.close_in.summary",
		"flavor": "technique.close_in.flavor" },
	"butt_strike": { "line": "槍", "path": "spear", "name": "technique.butt_strike.name", "summary": "technique.butt_strike.summary",
		"flavor": "technique.butt_strike.flavor" },
	"javelin": { "line": "槍", "path": "spear", "name": "technique.javelin.name", "summary": "technique.javelin.summary",
		"flavor": "technique.javelin.flavor" },
	"command": { "line": "槍", "path": "banner", "name": "technique.command.name", "summary": "technique.command.summary",
		"flavor": "technique.command.flavor" },
	"war_cry": { "line": "槍", "path": "banner", "name": "technique.war_cry.name", "summary": "technique.war_cry.summary",
		"flavor": "technique.war_cry.flavor" },
	"rally_flag": { "line": "槍", "path": "banner", "name": "technique.rally_flag.name", "summary": "technique.rally_flag.summary",
		"flavor": "technique.rally_flag.flavor" },
	"make_way": { "line": "槍", "path": "lance", "name": "technique.make_way.name", "summary": "technique.make_way.summary",
		"flavor": "technique.make_way.flavor" },
	"bowl_over": { "line": "槍", "path": "lance", "name": "technique.bowl_over.name", "summary": "technique.bowl_over.summary",
		"flavor": "technique.bowl_over.flavor" },
	"overrun": { "line": "槍", "path": "lance", "name": "technique.overrun.name", "summary": "technique.overrun.summary",
		"flavor": "technique.overrun.flavor" },
	"scatter_shot": { "line": "弓", "path": "bow", "name": "technique.scatter_shot.name", "summary": "technique.scatter_shot.summary",
		"flavor": "technique.scatter_shot.flavor" },
	"quick_draw": { "line": "弓", "path": "bow", "name": "technique.quick_draw.name", "summary": "technique.quick_draw.summary",
		"flavor": "technique.quick_draw.flavor" },
	"pierce_arrow": { "line": "弓", "path": "bow", "name": "technique.pierce_arrow.name", "summary": "technique.pierce_arrow.summary",
		"flavor": "technique.pierce_arrow.flavor" },
	"shadow_run": { "line": "弓", "path": "shadow", "name": "technique.shadow_run.name", "summary": "technique.shadow_run.summary",
		"flavor": "technique.shadow_run.flavor" },
	"pin_arrow": { "line": "弓", "path": "shadow", "name": "technique.pin_arrow.name", "summary": "technique.pin_arrow.summary",
		"flavor": "technique.pin_arrow.flavor" },
	"shadow_net": { "line": "弓", "path": "shadow", "name": "technique.shadow_net.name", "summary": "technique.shadow_net.summary",
		"flavor": "technique.shadow_net.flavor" },
	"read_move": { "line": "弓", "path": "sniper", "name": "technique.read_move.name", "summary": "technique.read_move.summary",
		"flavor": "technique.read_move.flavor" },
	"ricochet": { "line": "弓", "path": "sniper", "name": "technique.ricochet.name", "summary": "technique.ricochet.summary",
		"flavor": "technique.ricochet.flavor" },
	"vital_shot": { "line": "弓", "path": "sniper", "name": "technique.vital_shot.name", "summary": "technique.vital_shot.summary",
		"flavor": "technique.vital_shot.flavor" },
	"rg_twin_fang": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_twin_fang.name", "summary": "technique.rg_twin_fang.summary",
		"flavor": "technique.rg_twin_fang.flavor" },
	"rg_vital_stab": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_vital_stab.name", "summary": "technique.rg_vital_stab.summary",
		"flavor": "technique.rg_vital_stab.flavor" },
	"rg_opening": { "line": "ならず者", "path": "rg_dagger", "name": "technique.rg_opening.name", "summary": "technique.rg_opening.summary",
		"flavor": "technique.rg_opening.flavor" },
	"rg_venom_spread": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_spread.name", "summary": "technique.rg_venom_spread.summary",
		"flavor": "technique.rg_venom_spread.flavor" },
	"rg_venom_shift": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_venom_shift.name", "summary": "technique.rg_venom_shift.summary",
		"flavor": "technique.rg_venom_shift.flavor" },
	"rg_deep_venom": { "line": "ならず者", "path": "rg_venom", "name": "technique.rg_deep_venom.name", "summary": "technique.rg_deep_venom.summary",
		"flavor": "technique.rg_deep_venom.flavor" },
	"rg_pickpocket": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_pickpocket.name", "summary": "technique.rg_pickpocket.summary",
		"flavor": "technique.rg_pickpocket.flavor" },
	"rg_switch": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_switch.name", "summary": "technique.rg_switch.summary",
		"flavor": "technique.rg_switch.flavor" },
	"rg_lift": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_lift.name", "summary": "technique.rg_lift.summary",
		"flavor": "technique.rg_lift.flavor" },

	"rg_sleeve": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_sleeve.name", "summary": "technique.rg_sleeve.summary", "flavor": "technique.rg_sleeve.flavor" },
	"rg_scavenge": { "line": "ならず者", "path": "rg_thief", "name": "technique.rg_scavenge.name", "summary": "technique.rg_scavenge.summary", "flavor": "technique.rg_scavenge.flavor" },
	"en_siege": { "line": "工兵", "path": "en_fort", "name": "technique.en_siege.name", "summary": "technique.en_siege.summary",
		"flavor": "technique.en_siege.flavor" },
	"en_rampart": { "line": "工兵", "path": "en_fort", "name": "technique.en_rampart.name", "summary": "technique.en_rampart.summary",
		"flavor": "technique.en_rampart.flavor" },
	"en_stakes": { "line": "工兵", "path": "en_fort", "name": "technique.en_stakes.name", "summary": "technique.en_stakes.summary",
		"flavor": "technique.en_stakes.flavor" },

	"en_ballista": { "line": "工兵", "path": "en_fort", "name": "technique.en_ballista.name", "summary": "technique.en_ballista.summary",
		"flavor": "technique.en_ballista.flavor" },
	"en_catapult": { "line": "工兵", "path": "en_fort", "name": "technique.en_catapult.name", "summary": "technique.en_catapult.summary",
		"flavor": "technique.en_catapult.flavor" },
	"en_ram": { "line": "工兵", "path": "en_fort", "name": "technique.en_ram.name", "summary": "technique.en_ram.summary",
		"flavor": "technique.en_ram.flavor" },
	"en_trap_chain": { "line": "工兵", "path": "en_trap", "name": "technique.en_trap_chain.name", "summary": "technique.en_trap_chain.summary",
		"flavor": "technique.en_trap_chain.flavor" },
	"en_lure_in": { "line": "工兵", "path": "en_trap", "name": "technique.en_lure_in.name", "summary": "technique.en_lure_in.summary",
		"flavor": "technique.en_lure_in.flavor" },
	"en_reset": { "line": "工兵", "path": "en_trap", "name": "technique.en_reset.name", "summary": "technique.en_reset.summary",
		"flavor": "technique.en_reset.flavor" },
	"en_time_keg": { "line": "工兵", "path": "en_powder", "name": "technique.en_time_keg.name", "summary": "technique.en_time_keg.summary",
		"flavor": "technique.en_time_keg.flavor" },
	# ★3 が、使わなくても同じ（樽は元から隣へ燃え移る）ので、いったん選択に出さない（作者 1/2）。持っている者はそのまま使える
	"en_fuse": { "line": "工兵", "path": "en_powder", "retired": true, "name": "technique.en_fuse.name", "summary": "technique.en_fuse.summary",
		"flavor": "technique.en_fuse.flavor" },
	"en_chain_blast": { "line": "工兵", "path": "en_powder", "name": "technique.en_chain_blast.name", "summary": "technique.en_chain_blast.summary",
		"flavor": "technique.en_chain_blast.flavor" },



	"necro_dark_pact": { "line": "特殊", "path": "necro_soul", "retired": true, "name": "technique.necro_dark_pact.name", "summary": "technique.necro_dark_pact.summary",
		"flavor": "technique.necro_dark_pact.flavor" },
	"necro_grudge": { "line": "特殊", "path": "necro_soul", "retired": true, "name": "technique.necro_grudge.name", "summary": "technique.necro_grudge.summary",
		"flavor": "technique.necro_grudge.flavor" },
	"necro_soul_eater": { "line": "特殊", "path": "necro_soul", "retired": true, "name": "technique.necro_soul_eater.name", "summary": "technique.necro_soul_eater.summary",
		"flavor": "technique.necro_soul_eater.flavor" },

	"necro_cling": { "line": "特殊", "path": "necro", "name": "technique.necro_cling.name", "summary": "technique.necro_cling.summary",
		"flavor": "technique.necro_cling.flavor" },
	"necro_mad_bone": { "line": "特殊", "path": "necro", "name": "technique.necro_mad_bone.name", "summary": "technique.necro_mad_bone.summary",
		"flavor": "technique.necro_mad_bone.flavor" },
	"necro_beckon": { "line": "特殊", "path": "necro", "name": "technique.necro_beckon.name", "summary": "technique.necro_beckon.summary",
		"flavor": "technique.necro_beckon.flavor" },
	"necro_veil": { "line": "特殊", "path": "necro", "name": "technique.necro_veil.name", "summary": "technique.necro_veil.summary",
		"flavor": "technique.necro_veil.flavor" },
	"necro_drain": { "line": "特殊", "path": "necro", "name": "technique.necro_drain.name", "summary": "technique.necro_drain.summary",
		"flavor": "technique.necro_drain.flavor" },
	"necro_bone_storm": { "line": "特殊", "path": "necro", "name": "technique.necro_bone_storm.name", "summary": "technique.necro_bone_storm.summary",
		"flavor": "technique.necro_bone_storm.flavor" },

	"necro_last_cry": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_last_cry.name", "summary": "technique.necro_last_cry.summary",
		"flavor": "technique.necro_last_cry.flavor" },
	"necro_bone_bullet": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_bone_bullet.name", "summary": "technique.necro_bone_bullet.summary",
		"flavor": "technique.necro_bone_bullet.flavor" },
	"necro_reaper_scythe": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_reaper_scythe.name", "summary": "technique.necro_reaper_scythe.summary",
		"flavor": "technique.necro_reaper_scythe.flavor" },
	"necro_death_chain": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_death_chain.name", "summary": "technique.necro_death_chain.summary",
		"flavor": "technique.necro_death_chain.flavor" },
	"necro_hades_avatar": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_hades_avatar.name", "summary": "technique.necro_hades_avatar.summary",
		"flavor": "technique.necro_hades_avatar.flavor" },
	"necro_bone_proxy": { "line": "特殊", "path": "necro_soul", "name": "technique.necro_bone_proxy.name", "summary": "technique.necro_bone_proxy.summary",
		"flavor": "technique.necro_bone_proxy.flavor" },

}



static func card_path(id: String, tier: int) -> String:
	return "res://cards/tech_%s_%d.tres" % [id, clampi(tier, FIRST_TIER, LAST_TIER)]


static func technique_name(id: String) -> String:
	return L.t(TECHNIQUES[id]["name"]) if id != "" else L.t("technique.none")



static func technique_summary(id: String) -> String:
	return L.t(TECHNIQUES.get(id, {}).get("summary", ""))



static func technique_flavor(id: String) -> String:
	return L.t(TECHNIQUES.get(id, {}).get("flavor", ""))



static func for_line(line: String) -> Array:
	var ids:= []
	for id in TECHNIQUES:
		if TECHNIQUES[id]["line"] == line and not TECHNIQUES[id].get("retired", false):
			ids.append(id)
	return ids



static func form_lines(id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	for tier in range(FIRST_TIER, LAST_TIER + 1):
		var card:= load(card_path(id, tier)) as CardData
		lines.append(L.t("technique.form_line", { "stars": "★".repeat(tier), "card": card.shown_name(), "cost": card.cost,
			"text": card.describe_for_tier(tier).replace("\n", L.t("card.join")) }))
	return lines
