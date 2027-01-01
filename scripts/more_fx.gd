class_name MoreFx
extends RefCounted
# 専用の演出が無かった物を、部品の組み合わせで1つずつ作る（1/1「全部実装して。漏れがないか」）。
# 書き方：「部品@場所#色*数」を空白で並べる。場所は u 使った者・t 当てた相手・a 味方全員・f 敵全員・l 手を貸した味方（無ければ u）。
# 例 "roar@u#red smash@t#gold coins@u*6"
# - CARDS：名のある傭兵の専用カード・必殺技・名品の札。ここに無い札は、道ごとの味付け（THEMES）が付く
# - STATUS：状態が付いた瞬間 / ACTS：敵の特別な行動 / POUCH：道具袋 / EVENTS：出自の仕組みなど

const C:= {
	"white": Color(1, 1, 1), "gold": Color(1.0, 0.82, 0.3), "red": Color(1.0, 0.25, 0.2), "blood": Color(0.86, 0.08, 0.12), "orange": Color(1.0, 0.55, 0.15),
	"green": Color(0.45, 1.0, 0.5), "poison": Color(0.55, 0.9, 0.3), "blue": Color(0.5, 0.75, 1.0), "sky": Color(0.65, 0.92, 1.0), "purple": Color(0.72, 0.42, 1.0),
	"dark": Color(0.3, 0.12, 0.45), "gray": Color(0.72, 0.74, 0.78), "brown": Color(0.62, 0.46, 0.28), "pink": Color(1.0, 0.55, 0.8), "bone": Color(0.93, 0.9, 0.78),
	"leaf": Color(0.5, 0.8, 0.35), "black": Color(0.08, 0.06, 0.1), "yellow": Color(1.0, 0.95, 0.35), "silver": Color(0.85, 0.9, 1.0),
}

const CARDS:= {
	# 名のある傭兵の専用カード
	"nb_challenge": "roar@u#gold flag@u#red up@u#gold", "nb_watch": "eye@u#gold thrust@t#white rays@t#gold", "nb_dragon_sword": "flame@u#orange cross@t#orange boom@t#orange",
	"nb_talk_out": "notes@u#sky*10 paper@u*10 zzz@f#sky*3 dark@f#blue", "nb_the_game": "rays@u#red spin@u#red paper@u*9 flame@u#red roar@u#red",
	"nb_thunder_back": "bolt@u#yellow*4 shield@u#yellow rays@u#yellow", "nb_appraise": "eye@t#gold coins@t*5", "nb_black_order": "flag@u#dark roar@u#red up@a#red",
	"nb_breath": "notes@u#sky*5 ring@a#sky heal@a", "nb_grapple": "chain@t#brown smash@t#brown stars@t#yellow", "nb_grave": "clods@t#brown*12 skull@t#bone dark@t#dark",
	"nb_hundred_paces": "target@t#red arrow@t#gold rays@t#gold", "nb_last_stab": "dark@u#dark thrust@t#red blood@t", "nb_low_song": "notes@u#purple*9 down@f#purple wave@f#purple",
	"nb_mimic": "mirror@u#silver spin@u#silver paper@u*3", "nb_name_arrow": "roar@u#gold arrow@t#sky rays@t#sky", "nb_name_call": "roar@u#gold rays@u#gold up@u#gold",
	"nb_pilfer": "chain@t#gold coins@u*8", "nb_scavenged": "claw@t#gray clods@t#gray*5", "nb_secret_keg": "smoke@t#gray boom@t#orange coins@t*3",
	"nb_shaky_thrust": "drops@u#sky*6 thrust@t#gray dust@t", "nb_stitch": "heal@l bars@l#white", "nb_threat": "eye@u#red down@t#purple dark@t#dark", "nb_trail": "leaf@u#leaf*9 speed@u#leaf up@a#leaf",
	# 必殺技（これまで専用の絵が無かった物）
	"blood_oath": "blood@u pool@u#blood up@u#red rays@u#red", "bowl_over": "speed@u#white smash@t#white clods@t#brown*10", "butt_strike": "smash@t#brown stars@t#yellow",
	"close_in": "speed@u#white thrust@t#white dust@u", "cover_fire": "arrows@f#sky*8 shield@a#blue", "en_fortress": "wall@a#gray shield@a#gray clods@a#brown*4",
	"en_siege": "wall@a#brown clods@a#brown*4 up@a#gold", "en_stakes": "spikes@f#brown*3 clods@f#brown*3", "first_spear": "speed@u#gold thrust@t#gold rays@t#gold flag@u#gold",
	"javelin": "arrow@t#white smash@t#white", "lion": "roar@u#gold claw@t#gold rays@u#gold smash@t#gold", "lure": "chain@t#purple speed@t#purple", "make_way": "wave@f#white speed@u#white dust@f",
	"mighty": "rays@u#white smash@t#white boom@t#gold", "necro_dark_pact": "dark@u#purple pool@u#purple skull@u#purple rays@u#purple", "necro_grudge": "skull@t#purple wisp@t#purple*5 dark@t#purple",
	"necro_soul_eater": "wisp@t#sky*8 skull@u#sky heal@u", "overrun": "speed@u#brown wave@f#brown clods@f#brown*6", "parry": "spin@u#silver shield@u#silver cross@t#silver",
	"pierce_arrow": "arrow@t#white thrust@t#white rays@t#sky", "rally": "flag@u#gold roar@u#gold up@a#gold", "reap": "slash@t#red*2 blood@t skull@t#bone", "rg_deep_venom": "bubbles@t#poison*16 pool@t#poison skull@t#poison",
	"rg_opening": "target@t#red thrust@t#white blood@t", "rg_twin_fang": "cross@t#white blood@t claw@t#red", "rg_venom_blade": "drops@u#poison*6 slash@t#poison*2 bubbles@t#poison*9",
	"rg_venom_shift": "chain@t#poison bubbles@f#poison*6", "rg_venom_smoke": "smoke@f#poison bubbles@f#poison*6", "rg_venom_spread": "wave@f#poison bubbles@f#poison*8", "scatter": "spin@u#white wave@f#white dust@f",
	"shadow_net": "dark@f#dark net@f#purple", "shield_wall": "wall@a#blue shield@a#blue", "signal": "roar@u#gold flag@u#gold speed@a#gold", "skewer": "thrust@t#white rays@t#red blood@t",
	"sword_dance": "spin@u#silver slash@t#silver*4 stars@t#silver", "take_root": "clods@u#brown*8 leaf@u#leaf*6 shield@u#leaf", "vital": "target@t#red thrust@t#red rays@t#red", "war_roar": "roar@u#red rays@u#red down@f#purple",
	"whirl": "spin@u#white wave@f#white slash@f#white",
	# 名品の札・とっておき（道の最後の札など）
	"cmr_hedge": "spikes@f#silver*4 flag@u#gold", "cmr_rogues": "dark@a#dark coins@a*3 up@a#purple", "cmr_sky": "arrows@f#sky*12 dark@f#dark", "cmr_steel_unity": "shield@a#silver chain@a#silver up@a#silver",
	"cmr_works": "wall@a#brown clods@a#brown*5 rays@u#gold", "lcr_break": "speed@u#gold smash@t#gold wave@f#gold", "lcr_honor": "rays@u#gold shield@u#gold flag@u#gold", "lcr_hooves": "clods@f#brown*8 speed@u#brown bolt@f#yellow",
	"spr_disarm": "spin@t#silver down@t#purple thrust@t#white", "spr_heaven": "rays@u#sky thrust@t#sky bolt@t#sky*2", "spr_tip_lesson": "target@t#gold up@a#gold", "bnr_king": "flag@u#gold rays@u#gold up@a#gold roar@u#gold",
	"bnr_under": "flag@u#red shield@a#red up@a#red", "bwr_bundle": "arrows@t#gold*9 rays@t#gold", "bwr_rain_bow": "arrows@f#sky*14 drops@f#sky*6", "rgvr_blood": "pool@u#poison drops@u#poison*8 blood@u",
	"rgvr_swamp": "pool@f#poison bubbles@f#poison*9", "sdr_abyss": "dark@f#dark pool@f#purple bubbles@f#poison*6", "sdr_burst": "skull@f#poison boom@f#poison bubbles@f#poison*8", "shr_iron_will": "shield@u#silver rays@u#silver",
	"shr_last_bastion": "wall@a#gray shield@a#gold rays@u#gold", "axr_head_hunter": "slash@t#red*2 skull@t#bone blood@t", "rgdr_blind_stab": "dark@t#dark thrust@t#red blood@t", "swr_flurry_art": "slash@t#silver*6 stars@u#silver",
	"necro_call": "clods@t#brown*5 skull@u#bone wisp@u#sky*4", "necro_corpse_call": "clods@u#brown*6 skull@u#bone", "necro_corpse_mob": "clods@u#brown*8 skull@u#bone dark@u#dark",
	"lesson_command": "up@a#gold notes@u#gold*4", "lesson_cry": "roar@u#gold up@a#gold", "lesson_read": "eye@u#sky spin@u#sky", "lesson_reckless": "flame@u#red claw@t#red", "lesson_stance": "ring@u#gold spin@u#gold",
	"lesson_stand": "shield@u#gold clods@u#brown*5", "breath_song": "notes@u#sky*9 ring@u#sky heal@u", "dread": "dark@u#dark eye@u#purple", "nightmare": "dark@u#dark eye@u#red wisp@u#purple*5", "fatigue": "zzz@u#gray*3",
	# 子竜
	"dr_bite": "claw@t#orange blood@t", "dr_crush": "smash@t#orange blood@t", "dr_fire_breath": "flame@t#orange boom@t#orange", "dr_fire_sweep": "flame@f#orange wave@f#orange", "dr_inferno": "boom@f#orange flame@f#red rays@u#orange",
	"dr_poison_spread": "smoke@f#poison bubbles@f#poison*7", "dr_roar": "roar@u#orange down@f#purple", "dr_rot_breath": "smoke@f#leaf down@f#purple bubbles@f#leaf*5", "dr_scale": "shield@u#silver stars@u#silver", "dr_scale_guard": "shield@a#silver stars@u#silver",
	"dr_sky_dive": "feather@u#orange*6 smash@t#orange clods@t#brown*8", "dr_steel_scales": "shield@u#silver rays@u#silver", "dr_steel_stand": "wall@u#silver roar@u#silver", "dr_venom_breath": "smoke@t#poison bubbles@t#poison*12",
	"ev_blood_sip": "blood@t heal@u", "ev_mist_body": "smoke@u#purple mirror@u#purple",
}

# 道・流れごとの味付け（ふつうの札の演出に、少しだけ重ねる）。札の名前の頭で決める
const THEMES:= {
	"ax": "clods@t#brown*4 blood@t", "axc": "clods@t#brown*4", "sw": "stars@t#silver", "swc": "stars@t#silver", "sh": "stars@u#blue", "shc": "ring@a#blue", "sp": "streak@t#silver", "spc": "streak@t#silver",
	"lc": "dust@u clods@u#brown*4", "lcc": "dust@u clods@u#brown*4", "bn": "up@a#red", "bnc": "up@a#red", "bw": "feather@u#leaf*3", "bwc": "feather@u#leaf*3", "sn": "target@t#red", "snc": "target@t#red",
	"sd": "smoke@u#purple", "sdc": "drops@t#poison*3", "rgd": "blood@t", "rgdc": "smoke@u#dark", "rgt": "coins@u*3", "rgtc": "dust@t", "rgv": "bubbles@t#poison*5", "rgvc": "drops@u#poison*3", "rgc": "dust@t",
	"enf": "clods@u#brown*4", "enfc": "clods@u#brown*4", "ent": "spikes@t#gray", "entc": "spikes@t#gray", "enp": "flame@t#orange", "enpc": "smoke@t#gray", "enc": "dust@u",
	"kb": "claw@t#bone dust@t", "tg": "stars@u#gold", "cm": "ring@u#gold", "bg": "dust@u",
}

# 状態が付いた瞬間（u = 付いた者）。毒・潜伏・ノックバック・狂戦士・集中は、もとから専用の絵がある
const STATUS:= {
	"vulnerable": "crack@u#orange", "weak": "down@u#purple", "frail": "crack@u#sky down@u#sky", "charm": "hearts@u#pink*6", "daze": "stars@u#yellow spin@u#yellow", "bleed": "blood@u", "burn": "flame@u#orange",
	"dull": "down@u#gray clods@u#gray*4", "bind": "bars@u#brown chain@u#brown", "provoke": "roar@u#red", "provoke_all": "roar@u#red", "vital_mark": "target@u#red", "scatter": "dust@u",
	"aim": "target@u#gold", "focus": "ring@u#sky", "dodge": "mirror@u#sky", "strength": "up@u#red", "thorns": "spikes@u#leaf", "steady": "ring@u#blue clods@u#brown*3", "brace": "shield@u#brown", "parrying": "spin@u#silver",
	"resolve": "rays@u#gold", "runup": "speed@u#brown", "spring": "leaf@u#leaf*5", "shroud": "smoke@u#gray", "taunt": "roar@u#gold shield@u#gold", "rally_next": "up@u#gold", "rally": "up@u#gold", "breath_next": "ring@u#sky", "breath": "ring@u#sky",
	"grit_guard": "shield@u#gold rays@u#gold", "veteran_foe": "stars@u#gold", "shell": "shield@u#orange", "necro_cling": "wisp@u#bone*4 bars@u#bone", "necro_mad": "flame@u#purple skull@u#purple", "necro_bell": "notes@u#purple*4",
	"r502_game": "flame@u#red rays@u#red", "r502_out": "zzz@u#gray*3 stars@u#yellow", "r502_parry": "spin@u#yellow shield@u#yellow", "r502_thunder": "bolt@u#yellow*3", "r502_tired": "zzz@u#gray*2 down@u#gray",
	"r502_listen": "notes@u#sky*4 zzz@u#sky*2",
	"necro_host": "wisp@u#purple*5", "necro_fused": "rays@u#bone", "necro_avatar": "dark@u#purple rays@u#purple",
}
const STATUS_HAVE:= ["poison", "hide", "knock", "berserk", "concentration"]

# 敵の特別な行動（u = その敵・t = 狙った傭兵・a = 敵の仲間・f = 傭兵全員）
const ACTS:= {
	"repair": "stars@u#silver clods@u#gray*4", "molt": "paper@u*6 rays@u#leaf", "flee": "speed@u#white dust@u", "breath": "ring@u#sky", "wait": "zzz@u#gray", "steal": "chain@t#gold coins@u*6", "interest": "coins@u*9", "fatigue": "zzz@f#gray",
	"knockback": "wave@t#white dust@t", "push_front": "wave@f#white dust@f", "revive": "clods@u#brown*6 wisp@a#sky*4 rays@u#purple", "call": "roar@u#gold dust@a", "call_type": "roar@u#gold dust@a", "command": "flag@u#red up@a#red", "command_all": "flag@u#red roar@u#red up@a#red",
	"provoke": "roar@u#red eye@u#red", "snipe": "target@t#red", "shake": "smash@u#brown", "break_line": "wave@f#red clods@f#brown*4", "allies_armor": "shield@a#silver", "ally_armor": "shield@a#silver", "purge": "rays@u#white ring@u#white",
	"armor_break": "crack@t#silver", "armor_shave": "crack@t#silver", "shield_break": "crack@t#blue", "phase": "mirror@u#purple wisp@t#purple*3", "lick": "drops@u#sky*5", "tend": "leaf@u#leaf*5", "heal_ally": "leaf@u#leaf*4", "heal_all": "notes@u#green*5",
	"self_damage": "blood@u", "scatter": "arrows@f#white*5", "all_hits": "wave@f#red", "spit": "drops@t#poison*6",
}

const POUCH:= {
	"pc_bandage": "bars@u#white", "pc_jerky": "stars@a#orange", "pc_splint": "bars@u#brown shield@u#brown", "pc_knife": "thrust@t#silver blood@t", "pc_stone": "clods@t#gray*6 stars@t#yellow", "pc_sand": "smoke@t#brown clods@t#brown*6",
	"pc_liquor": "flame@u#orange up@u#gold", "pc_antidote_herb": "leaf@u#leaf*7", "pc_arrows": "arrows@u#sky*6", "pc_tourniquet": "bars@u#red", "pc_poultice": "leaf@u#leaf*7 ring@u#green", "pc_salve": "drops@u#green*7 rays@u#green",
	"pc_rivets": "stars@u#silver clods@u#gray*5", "pc_whet": "slash@u#silver stars@u#silver", "pc_hook": "chain@t#gray", "pc_smoke": "smoke@a#gray mirror@a#gray", "pc_bomb": "boom@t#orange smoke@t#gray", "pc_shield": "shield@u#gold roar@u#gold",
	"pc_stakes": "spikes@u#brown clods@u#brown*6", "pc_soot": "smoke@u#black dark@u#dark", "pc_salts": "rays@u#white stars@u#white", "pc_antidote": "leaf@a#leaf*5 ring@a#green", "pc_whistle": "notes@a#gold*3 paper@a*3", "pc_keg": "smoke@t#gray clods@t#brown*5",
	"pc_net": "net@t#brown", "pc_venom_jar": "crack@f#poison bubbles@f#poison*8 smoke@f#poison", "pc_mead": "drops@a#gold*4 up@a#gold", "pc_holy": "rays@u#white heal@u stars@u#white", "pc_prayer": "rays@a#gold feather@a#white*4",
}

# 出自の仕組み・そのほかの見せ場
const EVENTS:= {
	"militia_shoulder": "shield@u#leaf chain@a#leaf", "archers_ready": "feather@u#leaf*3 ring@u#leaf", "archers_volley": "arrows@f#leaf*16 rays@f#leaf feather@a#leaf*4", "lone_wolf_howl": "roar@u#silver rays@u#silver claw@f#silver",
	"miners_fence": "clods@u#brown*9 spikes@u#brown dust@u", "swarm": "up@a#leaf claw@f#leaf roar@u#leaf", "deserters_drill": "speed@u#silver stars@u#silver", "deserters_hunted": "flag@f#red roar@f#red",
	"song": "notes@u#sky*6 ring@u#sky", "lullaby": "notes@u#sky*12 zzz@f#sky*3 dark@f#blue", "egg_hit": "crack@u#orange clods@u#bone*6", "egg_break": "boom@u#orange clods@u#bone*14 dark@a#dark", "egg_guard": "ring@u#orange",
	"blade_drink": "wisp@t#blood*6 blood@t drops@u#blood*5", "blade_grow": "rays@u#red flame@u#red skull@u#red dark@u#dark", "blade_demon": "flame@u#purple rays@u#purple", "dragon_persuade": "rays@u#orange hearts@u#orange*5 feather@u#orange*6",
	"named_enter": "rays@u#gold stars@u#gold", "surrender": "flag@u#white ring@u#white", "gear_glint": "stars@u#gold", "spared": "ring@u#white leaf@u#leaf*3", "grit": "rays@u#gold flame@u#gold shield@u#gold", "swap_free": "speed@u#sky",
}


static func has_card(id: String) -> bool:
	return CARDS.has(id)


static func theme_of(id: String) -> String:
	return String(THEMES.get(id.get_slice("_", 0), ""))


# spots：場所の名前 → 四角（Rect2）の並び
static func play(e: Effects, recipe: String, spots: Dictionary, delay: float = 0.0, scale: float = 1.0) -> bool:
	if recipe == "" or not e.card_fx_on():
		return false
	var step:= 0
	for word in recipe.split(" ", false):
		var part:= String(word)
		var n:= 0
		if part.contains("*"):
			n = int(part.get_slice("*", 1))
			part = part.get_slice("*", 0)
		var tint:= "white"
		if part.contains("#"):
			tint = part.get_slice("#", 1)
			part = part.get_slice("#", 0)
		var where:= part.get_slice("@", 1) if part.contains("@") else "u"
		var rects: Array = spots.get(where, [])
		if rects.is_empty() and where == "l":
			rects = spots.get("u", [])
		var from: Rect2 = spots["u"][0] if not (spots.get("u", []) as Array).is_empty() else Rect2()
		for i in mini(rects.size(), 8):
			_one(e, part.get_slice("@", 0), rects[i], from, C.get(tint, Color.WHITE), n, e.t(delay + 0.05 * step + 0.04 * i), scale)
		step += 1
	return true


static func _r(a: float, b: float) -> float:
	return Effects.rng.randf_range(a, b)


static func _one(e: Effects, kind: String, r: Rect2, from: Rect2, col: Color, n: int, d: float, k: float) -> void:
	if r.size == Vector2.ZERO:
		return
	var c:= r.get_center()
	var feet:= Vector2(c.x, r.end.y - 4.0)
	var head:= Vector2(c.x, r.position.y + 8.0)
	var w:= r.size.x
	var fc:= from.get_center()
	var side:= 1.0 if c.x >= fc.x else -1.0
	match kind:
		"ring":
			for q in 2:
				e._add({ "kind": "ring", "to": c, "radius": (70.0 + 34.0 * q) * k, "color": col, "width": 5.0, "life": 0.5, "delay": d + 0.08 * q })
		"glow":
			e._add({ "kind": "glow", "to": c, "radius": w * 0.6 * k, "color": Color(col, 0.35), "life": 0.5, "delay": d })
		"rays":
			for q in 14:
				e._add({ "kind": "ray", "to": c, "way": Vector2.RIGHT.rotated(TAU * q / 14.0 + _r(-0.1, 0.1)), "radius": _r(110.0, 190.0) * k, "width": 16.0, "color": Color(col, 0.75), "life": 0.55, "delay": d })
			e._add({ "kind": "glow", "to": c, "radius": w * 0.5, "color": Color(col, 0.35), "life": 0.4, "delay": d })
		"smash":
			e._add({ "kind": "ring", "to": c, "radius": 130.0 * k, "color": col, "width": 12.0, "life": 0.35, "delay": d })
			e._burst("shard", c, col, 12, 110.0 * k, 0.5, d)
			_clods(e, feet, C["brown"], 8, d)
			e._shake_at(d, 9.0 * k, 0.2)
			e.sound("fx_bash", 0.75, d)
		"slash":
			for q in maxi(n, 1):
				var ang:= -0.75 + _r(-0.5, 0.5) + (1.5 if q % 2 else 0.0)
				var dd:= d + 0.06 * q
				e._slash(c, ang, 170.0 * k, col, 15.0, 0.3, dd)
				e._slash(c, ang, 140.0 * k, Color.WHITE, 5.0, 0.24, dd)
		"cross":
			for q in 2:
				e._slash(c, -0.8 + 1.6 * q, 190.0 * k, col, 16.0, 0.34, d + 0.06 * q)
				e._slash(c, -0.8 + 1.6 * q, 150.0 * k, Color.WHITE, 5.0, 0.26, d + 0.06 * q)
		"claw":
			for q in 3:
				var at:= c + Vector2(-26.0 + 26.0 * q, -6.0 * q)
				e._add({ "kind": "line", "from": at + Vector2(34.0 * side, -62.0), "to": at - Vector2(30.0 * side, -58.0), "color": col, "width": 10.0, "life": 0.35, "delay": d + 0.03 * q })
		"thrust":
			e._add({ "kind": "line", "from": Vector2(fc.x + 20.0 * side, c.y), "to": c + Vector2(70.0 * side, 0), "color": col, "width": 13.0, "life": 0.3, "delay": d })
			e._add({ "kind": "line", "from": Vector2(fc.x + 20.0 * side, c.y), "to": c + Vector2(80.0 * side, 0), "color": Color.WHITE, "width": 4.0, "life": 0.24, "delay": d })
			e._add({ "kind": "ring", "to": c, "radius": 60.0, "color": col, "width": 5.0, "life": 0.25, "delay": d + 0.08 })
		"streak":
			for q in 3:
				e._add({ "kind": "line", "from": c - Vector2(70.0 * side, 18.0 - 18.0 * q), "to": c + Vector2(60.0 * side, -18.0 + 18.0 * q), "color": col, "width": 4.0, "life": 0.25, "delay": d + 0.03 * q })
		"arrow":
			e._add({ "kind": "arrow", "from": fc, "to": c, "color": col, "width": 6.0, "life": 0.22, "delay": d, "arc": 40.0 })
			e._burst("spark", c, col, 10, 70.0, 0.3, d + 0.2)
		"arrows":
			for q in maxi(n, 4):
				var to:= c + Vector2(_r(-w * 0.5, w * 0.5), _r(-20.0, 50.0))
				e._add({ "kind": "arrow", "from": to + Vector2(-70.0 * side, -_r(260.0, 340.0)), "to": to, "color": col, "width": 4.0, "life": 0.2, "delay": d + _r(0.0, 0.3), "arc": 0.0 })
			e.sound("fx_arrow_rain", 1.0, d)
		"flame":
			for q in 9:
				e._add({ "kind": "flame", "from": Vector2(r.position.x + w * (q + 0.5) / 9.0, r.end.y - _r(0.0, 30.0)), "size": _r(40.0, 78.0) * k, "color": col.lerp(C["red"], _r(0.0, 0.4)), "life": _r(0.45, 0.75), "delay": d + _r(0.0, 0.15) })
		"boom":
			e._add({ "kind": "glow", "to": c, "radius": 110.0 * k, "color": Color(1, 0.95, 0.75, 0.75), "life": 0.2, "delay": d })
			_one(e, "flame", r.grow(14.0), from, col, 0, d, k * 1.2)
			_one(e, "rays", r, from, col, 0, d, k)
			_one(e, "smoke", r, from, C["gray"], 0, d + 0.1, k)
			e._shake_at(d, 11.0 * k, 0.26)
			e.sound("fx_blast", 0.95, d)
		"smoke":
			for q in 7:
				e._add({ "kind": "glow", "to": c + Vector2(_r(-w * 0.5, w * 0.5), _r(-40.0, 50.0)), "radius": _r(26.0, 46.0) * k, "color": Color(col, 0.34), "life": _r(0.6, 1.0), "delay": d + _r(0.0, 0.2) })
		"dark":
			for q in 4:
				e._add({ "kind": "glow", "to": c + Vector2(0, 14.0), "radius": w * (0.75 - 0.13 * q) * k, "color": Color(col.darkened(0.55), 0.24), "life": 0.8, "delay": d })
			for q in 5:
				e._add({ "kind": "nf_wisp", "from": feet + Vector2(_r(-40.0, 40.0), 0), "to": head + Vector2(_r(-50.0, 50.0), -30.0), "color": col.lightened(0.2), "life": 0.7, "delay": d + 0.05 * q, "lift": 30.0, "size": 8.0 })
		"wisp":
			for q in maxi(n, 4):
				e._add({ "kind": "nf_wisp", "from": c + Vector2(_r(-40.0, 40.0), _r(-20.0, 40.0)), "to": (fc if from != r and from.size != Vector2.ZERO else head + Vector2(_r(-40.0, 40.0), -60.0)), "color": col, "life": 0.7, "delay": d + 0.04 * q, "lift": _r(20.0, 60.0), "size": 9.0 })
		"skull":
			e._add({ "kind": "nf_skull", "to": head - Vector2(0, 14.0), "size": 34.0 * k, "color": col, "life": 0.85, "delay": d })
		"bubbles":
			for q in maxi(n, 4):
				var at:= c + Vector2(_r(-w * 0.45, w * 0.45), _r(-10.0, 60.0))
				e._add({ "kind": "bubble", "from": at, "to": at - Vector2(0, _r(50.0, 120.0)), "size": _r(5.0, 12.0), "color": col, "life": _r(0.5, 0.9), "delay": d + _r(0.0, 0.25) })
		"drops":
			for q in maxi(n, 3):
				var x:= r.position.x + w * (q + 0.5) / maxi(n, 3)
				e._add({ "kind": "drop", "from": Vector2(x, head.y + _r(-10.0, 30.0)), "to": Vector2(x, r.end.y), "color": col, "life": 0.55, "delay": d + _r(0.0, 0.2) })
		"pool":
			e._add({ "kind": "pool", "to": feet, "radius": 56.0 * k, "color": Color(col, 0.6), "life": 1.2, "delay": d })
		"blood":
			for q in 14:
				e._add({ "kind": "blood", "from": c, "vel": Vector2(_r(-60.0, 260.0) * side, -_r(50.0, 280.0)), "size": _r(3.5, 8.0), "color": C["blood"].darkened(_r(0.0, 0.3)), "life": _r(0.5, 0.8), "delay": d })
		"heal":
			for q in 8:
				var at:= Vector2(r.position.x + w * _r(0.05, 0.95), r.end.y - _r(0.0, 40.0))
				e._add({ "kind": "plus", "from": at, "to": at - Vector2(0, _r(80.0, 140.0)), "size": _r(5.0, 9.0), "color": C["green"], "life": 0.9, "delay": d + _r(0.0, 0.25) })
		"shield":
			e._add({ "kind": "shield", "to": c, "radius": 60.0 * k, "color": col, "width": 5.0, "life": 0.6, "delay": d })
			e._add({ "kind": "ring", "to": c, "radius": 92.0 * k, "color": col.lightened(0.3), "width": 4.0, "life": 0.45, "delay": d + 0.08 })
		"wall":
			for q in 3:
				for row in 2:
					var box:= Rect2(r.position.x + w * q / 3.0 + (6.0 if row else 0.0), r.end.y - 30.0 * (row + 1), w / 3.0 - 3.0, 27.0)
					e._add({ "kind": "mf_brick", "rect": box, "color": col, "life": 0.9, "delay": d + 0.05 * (q + row * 2) })
			e.sound("fx_fence", 0.85, d)
		"spikes":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_spike", "from": Vector2(r.position.x + w * (q + 0.5) / maxi(n, 4), r.end.y), "size": _r(48.0, 72.0) * k, "color": col, "life": 0.65, "delay": d + 0.03 * q })
		"roar":
			for q in 4:
				e._add({ "kind": "ring", "to": head + Vector2(0, 24.0), "radius": (80.0 + 60.0 * q) * k, "color": Color(col, 0.9 - 0.15 * q), "width": 8.0 - 1.3 * q, "life": 0.5, "delay": d + 0.07 * q })
			e._shake_at(d, 6.0 * k, 0.25)
		"wave":
			for q in 3:
				e._add({ "kind": "line", "from": Vector2(c.x - 120.0 * side, feet.y - 14.0 - 34.0 * q), "to": Vector2(c.x + 110.0 * side, feet.y - 14.0 - 34.0 * q), "color": Color(col, 0.85), "width": 14.0 - 3.0 * q, "life": 0.4, "delay": d + 0.03 * q })
		"stars":
			for q in 9:
				var way:= Vector2.RIGHT.rotated(TAU * q / 9.0 + _r(-0.2, 0.2))
				e._add({ "kind": "star", "from": c + way * 24.0, "to": c + way * _r(70.0, 110.0) * k, "size": _r(6.0, 11.0), "color": col, "life": 0.6, "delay": d })
		"coins":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_coin", "from": c, "vel": Vector2(_r(-170.0, 170.0), -_r(190.0, 390.0)), "size": _r(8.0, 12.0), "color": C["gold"], "life": _r(0.7, 1.0), "delay": d + _r(0.0, 0.12) })
			Sfx.play("sell")
		"notes":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_note", "from": head + Vector2(_r(-30.0, 30.0), 10.0), "to": head + Vector2(_r(-130.0, 130.0), -_r(40.0, 130.0)), "size": _r(9.0, 14.0), "color": col, "life": _r(0.9, 1.4), "delay": d + 0.07 * q })
		"zzz":
			for q in maxi(n, 2):
				e._add({ "kind": "mf_z", "from": head + Vector2(18.0, 6.0), "to": head + Vector2(40.0 + 16.0 * q, -50.0 - 20.0 * q), "size": 10.0 + 5.0 * q, "color": col, "life": 1.2, "delay": d + 0.22 * q })
		"hearts":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_heart", "from": c + Vector2(_r(-40.0, 40.0), 20.0), "to": c + Vector2(_r(-60.0, 60.0), -_r(80.0, 130.0)), "size": _r(9.0, 15.0), "color": col, "life": 1.0, "delay": d + 0.06 * q })
		"eye":
			e._add({ "kind": "mf_eye", "to": head - Vector2(0, 22.0), "size": 44.0 * k, "color": col, "life": 0.9, "delay": d })
		"target":
			e._add({ "kind": "mf_target", "to": c, "size": 62.0 * k, "color": col, "life": 0.7, "delay": d })
		"chain":
			var start:= fc if from != r and from.size != Vector2.ZERO else c - Vector2(w * 0.6, 0)
			e._add({ "kind": "mf_chain", "from": start, "to": c if start != c else c + Vector2(w * 0.6, 0), "color": col, "life": 0.6, "delay": d })
		"net":
			e._add({ "kind": "mf_net", "rect": r.grow(-4.0), "color": col, "life": 0.9, "delay": d })
		"bars":
			e._add({ "kind": "mf_wrap", "rect": r, "color": col, "life": 0.8, "delay": d })
		"bolt":
			for q in maxi(n, 2):
				e._add({ "kind": "mf_bolt", "from": c + Vector2(_r(-90.0, 90.0), -_r(170.0, 260.0)), "to": c + Vector2(_r(-20.0, 20.0), _r(-10.0, 40.0)), "seed": _r(0.0, 99.0), "color": col, "life": 0.35, "delay": d + 0.09 * q })
			e._flash_rect(r.grow(30.0), Color(col, 0.3), 0.15, d)
			e.sound("fx_blast", 1.5, d)
		"spin":
			for q in 3:
				e._add({ "kind": "arc", "to": c, "radius": (58.0 + 15.0 * q) * k, "color": col, "width": 7.0, "life": 0.5, "delay": d + 0.05 * q, "spin": 1.0 if q % 2 == 0 else -1.0 })
		"up", "down":
			for q in 5:
				var x: float = r.position.x + w * [0.5, 0.18, 0.82, 0.34, 0.66][q]
				var low:= Vector2(x, r.end.y - 20.0)
				var high:= Vector2(x, r.position.y)
				e._add({ "kind": "mf_chev", "from": low if kind == "up" else high, "to": high if kind == "up" else low, "size": 15.0 * k, "turn": -1.0 if kind == "up" else 1.0, "color": col, "life": 0.7, "delay": d + 0.06 * q })
		"crack":
			for q in 5:
				var way:= Vector2.RIGHT.rotated(TAU * q / 5.0 + 0.4)
				e._add({ "kind": "mf_bolt", "from": c, "to": c + way * 70.0 * k, "seed": _r(0.0, 99.0), "color": col, "life": 0.5, "delay": d, "still": true })
			e._burst("shard", c, col, 10, 80.0, 0.5, d)
		"dust":
			for q in 4:
				e._add({ "kind": "dust", "to": feet + Vector2(-36.0 + 24.0 * q, 0), "radius": 22.0, "color": Color(0.72, 0.66, 0.54, 0.5), "life": 0.5, "delay": d + 0.03 * q })
		"clods":
			_clods(e, feet, col, maxi(n, 4), d)
		"speed":
			for q in 6:
				var y:= r.position.y + r.size.y * (0.2 + 0.13 * q)
				e._add({ "kind": "line", "from": Vector2(c.x - 130.0, y), "to": Vector2(c.x - 20.0, y), "color": Color(col, 0.85), "width": 5.0, "life": 0.35, "delay": d + 0.03 * q })
		"feather", "leaf":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_leaf", "from": head + Vector2(_r(-60.0, 60.0), -_r(0.0, 50.0)), "to": feet + Vector2(_r(-80.0, 80.0), 0), "size": _r(9.0, 15.0) * (1.4 if kind == "feather" else 1.0), "seed": _r(0.0, 6.0), "color": col, "life": _r(0.9, 1.3), "delay": d + 0.05 * q })
		"paper":
			for q in maxi(n, 4):
				e._add({ "kind": "mf_paper", "from": c, "to": c + Vector2(_r(-170.0, 170.0), -_r(40.0, 190.0)), "size": _r(13.0, 19.0), "seed": _r(0.0, 6.0), "color": C["bone"], "life": _r(0.7, 1.1), "delay": d + 0.03 * q })
		"flag":
			e._add({ "kind": "mf_flag", "to": Vector2(c.x - w * 0.34, r.end.y), "size": r.size.y * 1.05, "color": col, "life": 1.0, "delay": d })
		"mirror":
			for q in 3:
				for way in [-1.0, 1.0]:
					e._add({ "kind": "mf_ghost", "rect": r, "way": way * (16.0 + 14.0 * q), "color": Color(col, 0.34 - 0.08 * q), "life": 0.5, "delay": d + 0.04 * q })
		"icon":
			pass


static func _clods(e: Effects, feet: Vector2, col: Color, count: int, d: float) -> void:
	for q in count:
		e._add({ "kind": "clod", "from": feet + Vector2(_r(-30.0, 30.0), 0), "vel": Vector2(_r(-220.0, 220.0), -_r(150.0, 360.0)), "size": _r(6.0, 12.0), "color": col.lightened(_r(0.0, 0.25)), "life": _r(0.5, 0.75), "delay": d })


# 戦闘の外（野営・町）で出す。画面のまん中あたりに重ねて、終わったら消える
const OUTSIDE:= {
	"pilfer": "coins@u*12 smoke@u#dark speed@u#gold", "egg_hatch": "rays@u#orange clods@u#bone*16 flame@u#orange stars@u#gold", "blade_pass": "dark@u#dark wisp@u#blood*7 rays@u#red",
	"blade_fate": "rays@u#purple dark@u#dark flame@u#purple", "raise_dead": "clods@u#brown*12 skull@u#bone wisp@u#sky*7 rays@u#purple",
}


static func on_screen(host: Node, key: String, at: Vector2 = Vector2(640, 380)) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or not Effects.card_fx_on() or not OUTSIDE.has(key):
		return
	var layer:= Effects.new()
	layer.name = "OutsideFx"
	layer.z_index = 120
	layer.on_sound = func(sound_name: String, pitch: float = 1.0, _db: float = 0.0) -> void:
		var stream:= load("res://sounds/%s.wav" % sound_name) as AudioStream if ResourceLoader.exists("res://sounds/%s.wav" % sound_name) else null
		if stream == null or not is_instance_valid(layer):
			return
		var player:= AudioStreamPlayer.new()
		player.stream = stream
		player.pitch_scale = pitch
		layer.add_child(player)
		player.play()
	host.add_child(layer)
	play(layer, OUTSIDE[key], { "u": [Rect2(at - Vector2(75, 90), Vector2(150, 180))] }, 0.05, 1.5)
	# 画面が先に切り替わっても困らないよう、片付けの時計は絵の層そのものに持たせる
	var clock:= layer.create_tween()
	clock.tween_interval(2.6)
	clock.tween_callback(layer.queue_free)


# 備品が働いた：画面の上のまん中に、その備品の絵が大きく出る（続けて働いたら、横に並べる）
static var icon_row: Array = []


static func supply(e: Effects, texture: Texture2D, color: Color) -> void:
	if texture == null or not e.card_fx_on():
		return
	var now:= Time.get_ticks_msec()
	icon_row = icon_row.filter(func(at): return now - int(at[0]) < 900)
	var slot:= 0
	while icon_row.any(func(at): return at[1] == slot):
		slot += 1
	if slot >= 7:
		return
	icon_row.append([now, slot])
	var x:= 640.0 + 62.0 * ((slot + 1) / 2) * (1 if slot % 2 else -1)
	e._add({ "kind": "mf_icon", "to": Vector2(x, 112.0), "texture": texture, "size": 52.0, "color": color, "life": 1.0, "delay": e.t(0.03 * slot) })


# ---------------------------------------------------------------- 部品の描き方

static func draw_shape(e: Effects, s: Dictionary, p: float, col: Color) -> bool:
	var out:= 1.0 - (1.0 - p) * (1.0 - p)
	var rim:= Color(0.05, 0.04, 0.06, col.a * 0.7)
	match s["kind"]:
		"mf_note":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], out) + Vector2(sin(p * 9.0) * 8.0, 0)
			var z: float = s["size"]
			for pass_n in 2:
				var k:= rim if pass_n == 0 else col
				var g:= 2.5 if pass_n == 0 else 0.0
				e.draw_circle(at, z * 0.5 + g, k)
				e.draw_line(at + Vector2(z * 0.45, 0), at + Vector2(z * 0.45, -z * 1.9), k, 3.0 + g * 1.5)
				e.draw_line(at + Vector2(z * 0.45, -z * 1.9), at + Vector2(z * 1.2, -z * 1.3), k, 4.0 + g * 1.5)
		"mf_z":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], out)
			var z: float = s["size"]
			var line:= PackedVector2Array([at, at + Vector2(z, 0), at + Vector2(0, z), at + Vector2(z, z)])
			e.draw_polyline(line, rim, 7.0)
			e.draw_polyline(line, col, 3.5)
		"mf_heart":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], out) + Vector2(sin(p * 8.0) * 6.0, 0)
			var z: float = s["size"] * (0.7 + 0.4 * sin(minf(p * 3.0, 1.0) * PI * 0.5))
			e.draw_circle(at + Vector2(-z * 0.45, 0), z * 0.55, col)
			e.draw_circle(at + Vector2(z * 0.45, 0), z * 0.55, col)
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(-z, z * 0.15), at + Vector2(z, z * 0.15), at + Vector2(0, z * 1.3)]), col)
		"mf_eye":
			var at: Vector2 = s["to"]
			var z: float = s["size"]
			var open:= clampf(sin(minf(p * 1.25, 1.0) * PI) * 1.6, 0.05, 1.0)
			var pts:= PackedVector2Array()
			for k in 13:
				pts.append(at + Vector2(-z + 2.0 * z * k / 12.0, -sin(PI * k / 12.0) * z * 0.52 * open))
			for k in range(11, 0, -1):
				pts.append(at + Vector2(-z + 2.0 * z * k / 12.0, sin(PI * k / 12.0) * z * 0.52 * open))
			e.draw_colored_polygon(pts, Color(0.06, 0.04, 0.08, col.a * 0.8))
			pts.append(pts[0])
			e.draw_polyline(pts, col, 4.0, true)
			if open > 0.3:
				e.draw_circle(at, z * 0.3 * open, col)
				e.draw_circle(at, z * 0.13 * open, Color(0.05, 0.02, 0.05, col.a))
		"mf_target":
			var at: Vector2 = s["to"]
			var z: float = s["size"] * (1.7 - 0.7 * minf(p * 3.0, 1.0))
			e.draw_arc(at, z, 0.0, TAU, 32, col, 4.0, true)
			e.draw_arc(at, z * 0.55, 0.0, TAU, 24, col, 2.5, true)
			for k in 4:
				var way:= Vector2.RIGHT.rotated(PI * 0.5 * k + (1.0 - minf(p * 3.0, 1.0)))
				e.draw_line(at + way * z * 0.7, at + way * z * 1.3, col, 4.0, true)
		"mf_chain":
			var a: Vector2 = s["from"]
			var b: Vector2 = a.lerp(s["to"], minf(p * 3.0, 1.0))
			var links:= maxi(int(a.distance_to(b) / 20.0), 1)
			for k in links + 1:
				var at:= a.lerp(b, k / float(links)) + Vector2(0, sin(k * 1.3 + p * 20.0) * 3.0)
				e.draw_arc(at, 8.0, 0.0, TAU, 12, rim, 6.0)
				e.draw_arc(at, 8.0, 0.0, TAU, 12, col, 3.5, true)
		"mf_net":
			var r: Rect2 = s["rect"]
			var drop:= Vector2(0, -60.0 * (1.0 - minf(p * 4.0, 1.0)))
			for k in 7:
				var x:= r.position.x + r.size.x * k / 6.0
				var y:= r.position.y + r.size.y * k / 6.0
				e.draw_line(Vector2(x, r.position.y) + drop, Vector2(r.position.x + r.size.x * (0.15 + 0.7 * k / 6.0), r.end.y) + drop, col, 3.0, true)
				e.draw_line(Vector2(r.position.x, y) + drop, Vector2(r.end.x, y) + drop, col, 3.0, true)
		"mf_wrap":
			var r: Rect2 = s["rect"]
			for k in 4:
				var go:= clampf(p * 6.0 - k, 0.0, 1.0)
				if go <= 0.0:
					continue
				var y:= r.position.y + r.size.y * (0.42 + 0.13 * k)
				var a:= Vector2(r.position.x + 8.0, y + 8.0)
				var b:= a.lerp(Vector2(r.end.x - 8.0, y - 8.0), go)
				e.draw_line(a, b, rim, 14.0)
				e.draw_line(a, b, col, 9.0)
		"mf_bolt":
			var rng:= RandomNumberGenerator.new()
			rng.seed = int(float(s["seed"]) * 1000.0) + (0 if s.get("still", false) else int(p * 4.0))
			var a: Vector2 = s["from"]
			var b: Vector2 = s["to"]
			var side:= (b - a).normalized().orthogonal()
			var pts:= PackedVector2Array([a])
			for k in range(1, 7):
				pts.append(a.lerp(b, k / 7.0) + side * rng.randf_range(-16.0, 16.0))
			pts.append(b)
			var go:= minf(p * 5.0, 1.0) if s.get("still", false) else 1.0
			var shown:= pts.slice(0, maxi(ceili(pts.size() * go), 2))
			e.draw_polyline(shown, Color(s["color"], col.a * 0.5), 11.0, true)
			e.draw_polyline(shown, Color(1, 1, 1, col.a), 3.5, true)
		"mf_chev":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], out)
			var z: float = s["size"]
			var turn: float = s["turn"]
			for row in 2:
				var c:= at + Vector2(0, 12.0 * row)
				var pts:= PackedVector2Array([c + Vector2(-z, -z * 0.7 * turn), c, c + Vector2(z, -z * 0.7 * turn)])
				e.draw_polyline(pts, rim, 9.0, true)
				e.draw_polyline(pts, col, 5.0, true)
		"mf_coin":
			var age: float = s["age"]
			var at: Vector2 = s["from"] + s["vel"] * age + Vector2(0, 450.0 * age * age)
			var z: float = s["size"]
			var flat:= absf(cos(age * 11.0))
			e.draw_set_transform(at, 0.0, Vector2(maxf(flat, 0.15), 1.0))
			e.draw_circle(Vector2.ZERO, z + 2.0, rim)
			e.draw_circle(Vector2.ZERO, z, col)
			e.draw_circle(Vector2.ZERO, z * 0.62, col.darkened(0.25))
			e.draw_set_transform(Vector2.ZERO)
		"mf_leaf":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], p) + Vector2(sin(p * 8.0 + s["seed"]) * 26.0, 0)
			var z: float = s["size"]
			e.draw_set_transform(at, sin(p * 8.0 + s["seed"]) * 1.1, Vector2.ONE)
			e.draw_colored_polygon(PackedVector2Array([Vector2(-z, 0), Vector2(0, -z * 0.36), Vector2(z, 0), Vector2(0, z * 0.36)]), col)
			e.draw_line(Vector2(-z, 0), Vector2(z, 0), rim, 1.5)
			e.draw_set_transform(Vector2.ZERO)
		"mf_paper":
			var at: Vector2 = (s["from"] as Vector2).lerp(s["to"], out) + Vector2(0, 50.0 * p * p)
			var z: float = s["size"]
			e.draw_set_transform(at, float(s["seed"]) + p * 6.0, Vector2(maxf(absf(cos(p * 9.0 + s["seed"])), 0.2), 1.0))
			e.draw_rect(Rect2(-z * 0.5, -z * 0.7, z, z * 1.4), col)
			e.draw_rect(Rect2(-z * 0.5, -z * 0.7, z, z * 1.4), rim, false, 2.0)
			e.draw_line(Vector2(-z * 0.3, -z * 0.2), Vector2(z * 0.3, -z * 0.2), rim, 1.5)
			e.draw_line(Vector2(-z * 0.3, z * 0.15), Vector2(z * 0.3, z * 0.15), rim, 1.5)
			e.draw_set_transform(Vector2.ZERO)
		"mf_flag":
			var foot: Vector2 = s["to"]
			var tall: float = s["size"] * minf(p * 5.0, 1.0)
			var top:= foot - Vector2(0, tall)
			e.draw_line(foot, top, rim, 9.0)
			e.draw_line(foot, top, Color(0.62, 0.46, 0.28, col.a), 5.0)
			var pts:= PackedVector2Array()
			for k in 9:
				pts.append(top + Vector2(70.0 * k / 8.0, sin(k * 0.9 - p * 16.0) * 6.0 * k / 8.0))
			for k in range(8, -1, -1):
				pts.append(top + Vector2(70.0 * k / 8.0, 42.0 + sin(k * 0.9 - p * 16.0) * 6.0 * k / 8.0))
			if tall > 50.0:
				e.draw_colored_polygon(pts, col)
				pts.append(pts[0])
				e.draw_polyline(pts, rim, 2.5, true)
		"mf_brick":
			var r: Rect2 = s["rect"]
			r.position.y -= 70.0 * (1.0 - minf(p * 6.0, 1.0))
			e.draw_rect(r, col)
			e.draw_rect(Rect2(r.position, Vector2(r.size.x, 6.0)), col.lightened(0.25))
			e.draw_rect(r, rim, false, 2.5)
		"mf_spike":
			var foot: Vector2 = s["from"]
			var tall: float = s["size"] * sin(minf(p * 2.4, 1.0) * PI * 0.5)
			var pts:= PackedVector2Array([foot + Vector2(-9, 0), foot + Vector2(0, -tall), foot + Vector2(9, 0)])
			if tall > 2.0:
				e.draw_colored_polygon(pts, col)
				pts.append(pts[0])
				e.draw_polyline(pts, rim, 2.5, true)
		"mf_ghost":
			var r: Rect2 = s["rect"]
			r.position.x += float(s["way"]) * out
			e.draw_set_transform(r.get_center() + Vector2(0, r.size.y * 0.16), 0.0, Vector2(1.0, 1.0))
			e.draw_circle(Vector2(0, -r.size.y * 0.36), r.size.x * 0.2, col)
			e.draw_colored_polygon(PackedVector2Array([Vector2(-r.size.x * 0.38, r.size.y * 0.32), Vector2(-r.size.x * 0.26, -r.size.y * 0.16), Vector2(r.size.x * 0.26, -r.size.y * 0.16), Vector2(r.size.x * 0.38, r.size.y * 0.32)]), col)
			e.draw_set_transform(Vector2.ZERO)
		"mf_icon":
			var at: Vector2 = s["to"]
			var z: float = s["size"] * (1.0 + 0.5 * maxf(1.0 - p * 7.0, 0.0))
			var a:= minf(p * 10.0, 1.0) * (1.0 - clampf((p - 0.75) * 4.0, 0.0, 1.0))
			for k in 10:
				var way:= Vector2.RIGHT.rotated(TAU * k / 10.0 + p * 1.5)
				var wide:= way.orthogonal() * 7.0
				e.draw_colored_polygon(PackedVector2Array([at + wide, at + way * z * 1.05, at - wide]), Color(s["color"], 0.4 * a))
			e.draw_circle(at, z * 0.62, Color(0.08, 0.06, 0.06, 0.8 * a))
			e.draw_arc(at, z * 0.62, 0.0, TAU, 28, Color(s["color"], a), 3.0, true)
			e.draw_texture_rect(s["texture"], Rect2(at - Vector2(z, z) * 0.42, Vector2(z, z) * 0.84), false, Color(1, 1, 1, a))
		_:
			return false
	return true
