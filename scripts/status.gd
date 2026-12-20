class_name Status
extends RefCounted




const INFO:= {
	"vulnerable": {
		"name": "status.vulnerable.name",
		"color": Color(0.75, 0.35, 0.2),
		"decays": true,
		"text": "status.vulnerable.text",
	},
	"weak": {
		"name": "status.weak.name",
		"color": Color(0.45, 0.45, 0.6),
		"decays": true,
		"text": "status.weak.text",
	},
	"frail": {
		"name": "status.frail.name",
		"color": Color(0.35, 0.5, 0.7),
		"decays": true,
		"text": "status.frail.text",
	},
	"poison": {
		"name": "status.poison.name",
		"color": Color(0.3, 0.6, 0.25),
		"decays": false,
		"text": "status.poison.text",
	},
	"charm": {
		"name": "status.charm.name",
		"color": Color(0.7, 0.3, 0.55),
		"decays": true,
		"text": "status.charm.text",
	},
	"aim": {
		"name": "status.aim.name",
		"color": Color(0.3, 0.55, 0.75),
		"decays": false,
		"text": "status.aim.text",
	},
	"focus": {
		"name": "status.focus.name",
		"color": Color(0.85, 0.65, 0.2),
		"decays": false,
		"text": "status.focus.text",
	},
	"dodge": {
		"name": "status.dodge.name",
		"color": Color(0.25, 0.6, 0.6),
		"decays": false,
		"text": "status.dodge.text",
	},
	"hide": {
		"name": "status.hide.name",
		"color": Color(0.35, 0.35, 0.5),
		"decays": false,
		"text": "status.hide.text",

		"enemy_text": "status.hide.enemy_text",
	},
	"strength": {
		"name": "status.strength.name",
		"color": Color(0.8, 0.3, 0.3),
		"decays": false,
		"text": "status.strength.text",
	},
	"thorns": {
		"name": "status.thorns.name",
		"color": Color(0.6, 0.5, 0.2),
		"decays": false,
		"text": "status.thorns.text",
	},
	"steady": {
		"name": "status.steady.name",
		"color": Color(0.35, 0.6, 0.7),
		"decays": false,
		"text": "status.steady.text",
	},
	"brace": {
		"name": "status.brace.name",
		"color": Color(0.6, 0.6, 0.35),
		"decays": false,
		"text": "status.brace.text",

		"enemy_text": "status.brace.enemy_text",
	},

	"daze": {
		"name": "status.daze.name",
		"color": Color(0.75, 0.6, 0.25),
		"decays": true,
		"text": "status.daze.text",

		"enemy_text": "status.daze.enemy_text",
	},

	"bleed": {
		"name": "status.bleed.name",
		"color": Color(0.7, 0.12, 0.15),
		"decays": false,
		"text": "status.bleed.text",

		"ally_text": "status.bleed.ally_text",
	},

	"dull": {
		"name": "status.dull.name",
		"color": Color(0.55, 0.55, 0.5),
		"decays": false,
		"text": "status.dull.text",
	},

	"bind": {
		"name": "status.bind.name",
		"color": Color(0.6, 0.45, 0.25),
		"decays": true,
		"text": "status.bind.text",
	},

	"parrying": {
		"name": "status.parrying.name",
		"color": Color(0.55, 0.75, 0.9),
		"decays": false,
		"text": "status.parrying.text",
	},

	"knock": {
		"name": "status.knock.name",
		"color": Color(0.62, 0.5, 0.78),
		"decays": false,
		"text": "status.knock.text",
	},

	"resolve": {
		"name": "status.resolve.name",
		"color": Color(0.85, 0.75, 0.45),
		"decays": false,
		"text": "status.resolve.text",
	},

	"berserk": {
		"name": "status.berserk.name",
		"color": Color(0.85, 0.2, 0.2),
		"decays": false,
		"text": "status.berserk.text",
	},

	"runup": {
		"name": "status.runup.name",
		"color": Color(0.8, 0.62, 0.35),
		"decays": false,
		"text": "status.runup.text",
	},

	"concentration": {
		"name": "status.concentration.name",
		"color": Color(0.95, 0.75, 0.3),
		"decays": false,
		"text": "status.concentration.text",
	},

	"spring": {
		"name": "status.spring.name",
		"color": Color(0.7, 0.6, 0.35),
		"decays": false,
		"text": "status.spring.text",
	},

	"shroud": {
		"name": "status.shroud.name",
		"color": Color(0.85, 0.82, 0.7),
		"decays": false,
		"text": "status.shroud.text",
	},
	"taunt": {
		"name": "status.taunt.name",
		"color": Color(0.7, 0.55, 0.2),
		"decays": false,
		"text": "status.taunt.text",
	},

	"provoke": {
		"name": "status.provoke.name",
		"color": Color(0.85, 0.47, 0.23),
		"decays": false,
		"text": "status.provoke.text",
	},

	"provoke_all": {
		"name": "status.provoke_all.name",
		"color": Color(0.77, 0.27, 0.18),
		"decays": false,
		"text": "status.provoke_all.text",
	},

	"rally_next": {
		"name": "status.rally_next.name",
		"color": Color(0.85, 0.65, 0.3),
		"decays": false,
		"text": "status.rally_next.text",
	},
	"rally": {
		"name": "status.rally.name",
		"color": Color(0.95, 0.72, 0.3),
		"decays": false,
		"text": "status.rally.text",
	},
	"breath_next": {
		"name": "status.breath_next.name",
		"color": Color(0.45, 0.65, 0.85),
		"decays": false,
		"text": "status.breath_next.text",
	},
	"breath": {
		"name": "status.breath.name",
		"color": Color(0.5, 0.75, 0.95),
		"decays": false,
		"text": "status.breath.text",
	},

	"vital_mark": {
		"name": "status.vital_mark.name",
		"color": Color(0.82, 0.22, 0.25),
		"decays": false,
		"text": "status.vital_mark.text",
	},

	"necro_cling": {
		"name": "status.necro_cling.name",
		"color": Color(0.85, 0.82, 0.68),
		"decays": false,
		"text": "status.necro_cling.text",
		"enemy_text": "status.necro_cling.enemy_text",
	},
	"necro_mad": {
		"name": "status.necro_mad.name",
		"color": Color(0.85, 0.3, 0.25),
		"decays": false,
		"text": "status.necro_mad.text",
	},

	"necro_bell": {
		"name": "status.necro_bell.name",
		"color": Color(0.8, 0.75, 0.95),
		"decays": false,
		"text": "status.necro_bell.text",
	},
	"necro_host": {
		"name": "status.necro_host.name",
		"color": Color(0.75, 0.92, 1.0),
		"decays": false,
		"text": "status.necro_host.text",
	},
	"necro_fused": {
		"name": "status.necro_fused.name",
		"color": Color(0.9, 0.88, 0.75),
		"decays": false,
		"text": "status.necro_fused.text",
	},
	"necro_avatar": {
		"name": "status.necro_avatar.name",
		"color": Color(0.6, 0.85, 1.0),
		"decays": false,
		"text": "status.necro_avatar.text",
	},

	# 闘技場・友人戦：古参の意地で踏みとどまった者は、次の自分（プレイヤー）の番の始めまで、ダメージを受けない
	"grit_guard": {
		"name": "status.grit_guard.name",
		"color": Color(1.0, 0.82, 0.35),
		"decays": false,
		"text": "status.grit_guard.text",
	},
	# 闘技場・友人戦の仮の対戦相手：歴戦の猛者（数字は、攻撃・ブロック・HP・装甲の上乗せ%）
	"veteran_foe": {
		"name": "status.veteran_foe.name",
		"color": Color(0.95, 0.7, 0.35),
		"decays": false,
		"text": "status.veteran_foe.text",
	},
	"shell": {
		"name": "status.shell.name",
		"color": Color(0.7, 0.62, 0.45),
		"decays": false,
		"text": "status.shell.text",
	},
	"scatter": {
		"name": "status.scatter.name",
		"color": Color(0.55, 0.75, 0.8),
		"decays": false,
		"text": "status.scatter.text",
	},
	"burn": {
		"name": "status.burn.name",
		"color": Color(0.95, 0.5, 0.15),
		"decays": false,
		"text": "status.burn.text",
	},

	"r502_game": { "name": "status.r502_game.name", "color": Color(0.95, 0.35, 0.25), "decays": false, "text": "status.r502_game.text" },
	"r502_out": { "name": "status.r502_out.name", "color": Color(0.55, 0.5, 0.5), "decays": false, "text": "status.r502_out.text" },
	"r502_parry": { "name": "status.r502_parry.name", "color": Color(0.95, 0.85, 0.35), "decays": false, "text": "status.r502_parry.text" },
	"r502_thunder": { "name": "status.r502_thunder.name", "color": Color(1.0, 0.9, 0.3), "decays": false, "text": "status.r502_thunder.text" },
	"r502_tired": { "name": "status.r502_tired.name", "color": Color(0.45, 0.6, 0.45), "decays": false, "text": "status.r502_tired.text" },
	"r502_listen": { "name": "status.r502_listen.name", "color": Color(0.85, 0.75, 0.4), "decays": false, "text": "status.r502_listen.text" },
}



const SHORT:= {
	"vulnerable": "status.short.vulnerable",
	"weak": "status.short.weak",
	"frail": "status.short.frail",
	"poison": "status.short.poison",
	"aim": "status.short.aim",
	"focus": "status.short.focus",
	"dodge": "status.short.dodge",
	"hide": "status.short.hide",
	"strength": "status.short.strength",
	"thorns": "status.short.thorns",
	"daze": "status.short.daze",
	"bleed": "status.short.bleed",
	"dull": "status.short.dull",
	"bind": "status.short.bind",
	"spring": "status.short.spring",
	"shroud": "status.short.shroud",
	"vital_mark": "status.short.vital_mark",
	"parrying": "status.short.parrying",
	"knock": "status.short.knock",
	"resolve": "status.short.resolve",
	"berserk": "status.short.berserk",
	"runup": "status.short.runup",
	"concentration": "status.short.concentration",
	"necro_cling": "status.short.necro_cling",
	"necro_mad": "status.short.necro_mad",
	"necro_bell": "status.short.necro_bell",
	"necro_host": "status.short.necro_host",
	"necro_fused": "status.short.necro_fused",
	"necro_avatar": "status.short.necro_avatar",
	"burn": "status.short.burn",
	"shell": "status.short.shell",
	"scatter": "status.short.scatter",
}



static func display_name(id: String) -> String:
	return L.t(INFO[id]["name"])



static func term(id: String) -> String:
	return L.text_in(L.SOURCE, INFO[id]["name"])



static func text(id: String) -> String:
	return L.t(INFO[id]["text"])



static func text_for(id: String, enemy: bool) -> String:

	if not enemy and INFO[id].has("ally_text"):
		return L.t(INFO[id]["ally_text"])
	return L.t(INFO[id]["enemy_text"]) if enemy and INFO[id].has("enemy_text") else text(id)



static func short_text(id: String) -> String:
	return L.t(SHORT.get(id, ""))



static func tooltip(id: String) -> String:
	return "%s\n%s" % [display_name(id), text(id)]
