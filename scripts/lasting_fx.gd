class_name LastingFx
extends RefCounted



















const FX:= {
	"axr_blade_eater": 0.45, "axr_blood_mad": 0.6, "bn_drum": 0.5, "bn_raise_flag": 0.6, "bnc_grove": 0.5, "bnr_last_flag": 0.55,
	"bnr_sharp_order": 0.45, "bnr_unfallen": 0.6, "bwr_quiver": 0.45, "bwr_sky": 0.6, "cmr_hedge": 0.45, "cmr_rogues": 0.45,
	"cmr_sky": 0.55, "cmr_steel_unity": 0.5, "cmr_works": 0.5, "enf_tower": 0.55, "enfr_fortress": 0.45, "enfr_master": 0.5,
	"enfr_overnight": 0.6, "enp_ready": 0.6, "enpr_chain": 0.5, "enpr_child": 0.45, "entr_lord": 0.6, "entr_master": 0.45,
	"entr_net": 0.45, "lcr_first_glory": 0.6, "lcr_maneuver": 0.55, "lcr_rut": 0.45, "rgd_backstab_art": 0.45, "rgdr_blade_dance": 0.5,
	"rgdr_blind_walk": 0.45, "rgdr_shadow_lord": 0.55, "rgtr_sense": 0.55, "rgtr_shadow_hand": 0.55, "rgtr_sweep": 0.6, "rgtr_mirror": 0.45, "rg_sleeve": 0.45, "rgvr_venom_cloak": 0.5,
	"sdr_eclipse": 0.5, "sdr_miasma_arrow": 0.55, "sdr_night_hunter": 0.45, "shr_heavy_shield": 0.45, "shr_proxy_vow": 0.45, "shr_unbroken": 0.5,
	"snr_hawk": 0.6, "snr_sight": 0.45, "spr_breach": 0.4, "spr_disarray": 0.4, "spr_forest": 0.45, "swr_demon": 0.55,
	"swr_flowing": 0.45, "swr_mastery": 0.4, "bn_under_flag": 0.45, "en_fuse": 0.45, "en_hunting_ground": 0.45, "killing_stance": 0.55,
	"lc_runup": 0.5, "pike_wall": 0.45, "rapid": 0.6, "rg_contagion": 0.55, "rg_snatch": 0.5, "rg_venom_swamp": 0.55,
	"sh_unmoving": 0.45, "shadow_veil": 0.5, "sw_dancing_blade": 0.45,

	"necro_corpse_gather": 0.55,

	"necro_veil": 0.45, "necro_bone_proxy": 0.5, "necro_death_chain": 0.4, "necro_r_march_song": 0.45, "necro_r_possess": 0.55,
}

const IDLE:= ["bnr_king", "bwr_rain_bow", "lcr_honor", "rgvr_blood", "rgvr_swamp", "sdr_abyss", "shr_iron_will", "shr_last_bastion",
	"spr_tip_lesson", "swr_flurry_art", "kb_bug_d"]

const SMALL_FROM:= 2
const GLOW_ONLY_FROM:= 4

const BLOOD:= Color(0.9, 0.12, 0.1)
const GOLD:= Color(1.0, 0.84, 0.3)
const BLUE:= Color(0.5, 0.75, 1.0)
const STEEL:= Color(0.8, 0.85, 0.95)
const WOOD:= Color(0.62, 0.45, 0.28)
const STONE:= Color(0.62, 0.6, 0.57)
const POISON:= Color(0.5, 0.9, 0.35)
const MIASMA:= Color(0.7, 0.35, 0.9)
const SHADOW:= Color(0.12, 0.08, 0.18, 0.85)
const FIRE:= Color(1.0, 0.5, 0.15)
const FLAG_RED:= Color(0.85, 0.2, 0.18)
const WATER:= Color(0.45, 0.78, 1.0)


static var trick_log: Array = []

static var counts:= {}
static var count_key:= ""

static var glowed:= {}

static var charged:= {}


static var fx: Effects
static var sc:= 1.0
static var small:= false



static func key_of(card: CardData) -> String:
	if card == null:
		return ""
	var key:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if key.begins_with("tech_"):
		key = key.substr(5)
		var cut:= key.rfind("_")
		if cut > 0 and key.substr(cut + 1).is_valid_int():
			key = key.substr(0, cut)
	return key



static func tier_of(card: CardData) -> int:
	var file:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if file.begins_with("tech_"):
		var cut:= file.rfind("_")
		if cut > 0 and file.substr(cut + 1).is_valid_int():
			return clampi(int(file.substr(cut + 1)), 3, 5)
	return 3



static func glow_once(card: CardData) -> bool:
	var frame:= Engine.get_process_frames()
	if int(glowed.get(card, -1)) == frame:
		return false
	glowed[card] = frame
	if glowed.size() > 64:
		glowed.clear()
		glowed[card] = frame
	return true



static func play(b, card: CardData, owner, targets: Array = [], info: Dictionary = {}) -> bool:
	if not Effects.card_fx_on() or b == null or not is_instance_valid(b) or b.fx == null or not is_instance_valid(b.fx) or card == null:
		return false
	var key:= key_of(card)

	var now:= "%d:%d" % [b.get_instance_id(), int(b.turn_number)]
	if now != count_key:
		count_key = now
		counts.clear()
	counts[card] = int(counts.get(card, 0)) + 1
	var times: int = counts[card]

	if glow_once(card):
		b._lasting_glow(card)
	_hop(b, card)
	if not FX.has(key) or times >= GLOW_ONLY_FROM:
		return true
	fx = b.fx
	small = times >= SMALL_FROM
	sc = (0.7 if small else 1.0) * (1.0 + 0.12 * (tier_of(card) - 3))
	var ov = _view(b, owner)
	var tvs: Array = []
	for one in targets:
		var view = _view(b, one)
		if view != null and view not in tvs:
			tvs.append(view)

	if key == "killing_stance" and info.get("mode", "") != "release" and owner != null:
		charged[owner] = true
	var arrive: float = _play_one(b, key, ov, tvs, info)
	trick_log.append(key)
	if trick_log.size() > 40:
		trick_log.pop_front()

	if int(info.get("dealt", 0)) > 0 or int(info.get("block", 0)) > 0:
		var hit_fx: Effects = fx
		var shown: Array = tvs.filter(func(v): return v is CombatantView)
		var dealt:= int(info.get("dealt", 0))
		var block:= int(info.get("block", 0))

		var tween: Tween = hit_fx.create_tween()
		tween.tween_interval(maxf(Effects.t(arrive * (0.7 if small else 1.0)), 0.001))
		tween.tween_callback(func():
				for v in shown:
					if not is_instance_valid(v):
						continue
					var at: Vector2 = v.body.get_global_rect().get_center()
					if dealt > 0 and v.combatant is Enemy:
						hit_fx.float_text(at - Vector2(0, 20), str(dealt), Color(1.0, 0.72, 0.38), 24)
					elif block > 0 and v.combatant is Merc:
						hit_fx.float_text(at - Vector2(0, 10), "+%d" % block, Effects.GUARD_COLOR, 22))
	return true



static func _view(b, one):
	if one == null or (one is Object and not is_instance_valid(one)):
		return null
	if one is Merc:
		var view = b.merc_views.get(one)
		return view if view != null and is_instance_valid(view) and view.visible else null
	if one is Enemy:
		var at: int = b.enemies.find(one)
		if at < 0 or at >= b.enemy_views.size():
			return null
		var view = b.enemy_views[at]
		return view if is_instance_valid(view) and view.visible else null
	if one is Control:
		return one if (one as Control).is_visible_in_tree() else null
	return null



static func _hop(b, card: CardData) -> void:
	for view in b.merc_views.values():
		if not is_instance_valid(view) or card not in view.lasting:
			continue
		for chip in view.status_box.get_children():
			if chip.name.begins_with("LastingMark") and chip.get_meta("lasting_card", null) == card and not chip.is_queued_for_deletion():
				chip.pivot_offset = chip.size / 2.0
				var tween: Tween = chip.create_tween()
				tween.tween_property(chip, "scale", Vector2(1.3, 1.3), Effects.t(0.08)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(chip, "scale", Vector2.ONE, Effects.t(0.14))
				return




static func _r(v) -> Rect2:
	return fx._rect_of(v) if v != null else Rect2()


static func _c(v) -> Vector2:
	return _r(v).get_center()


static func _head(v) -> Vector2:
	var r:= _r(v)
	return Vector2(r.get_center().x, r.position.y + r.size.y * 0.18)


static func _feet(v) -> Vector2:
	var r:= _r(v)
	return Vector2(r.get_center().x, r.end.y - 6.0)



static func _front(v) -> Vector2:
	var r:= _r(v)
	var side:= -1.0 if (v is CombatantView and v.combatant is Enemy) else 1.0
	return r.get_center() + Vector2(side * r.size.x * 0.32, -r.size.y * 0.05)



static func _back(v) -> Vector2:
	var r:= _r(v)
	var side:= 1.0 if (v is CombatantView and v.combatant is Enemy) else -1.0
	return r.get_center() + Vector2(side * r.size.x * 0.45, 0)



static func _d(seconds: float) -> float:
	return Effects.t(seconds * (0.7 if small else 1.0))



static func _add(shape: Dictionary) -> void:
	shape["life"] = float(shape.get("life", 0.3)) * (0.7 if small else 1.0)
	shape["delay"] = _d(float(shape.get("delay", 0.0)))
	fx._add(shape)


static func _ring(at: Vector2, color: Color, radius: float, delay: float = 0.0, life: float = 0.3, width: float = 4.0) -> void:
	_add({ "kind": "ring", "to": at, "radius": radius * sc, "color": color, "width": width, "life": life, "delay": delay })


static func _burst(kind: String, at: Vector2, color: Color, count: int, distance: float, life: float, delay: float = 0.0) -> void:
	for n in maxi(int(count * (0.6 if small else 1.0)), 1):
		var way:= Vector2.RIGHT.rotated(TAU * n / count + Effects.rng.randf_range(-0.3, 0.3))
		_add({ "kind": kind, "from": at + way * 8.0, "to": at + way * distance * sc * Effects.rng.randf_range(0.6, 1.0),
			"color": color, "width": 3.0, "life": life, "delay": delay })


static func _line(from: Vector2, to: Vector2, color: Color, width: float, life: float, delay: float = 0.0) -> void:
	_add({ "kind": "line", "from": from, "to": to, "color": color, "width": width * sc, "life": life, "delay": delay })


static func _arrow(from: Vector2, to: Vector2, color: Color, life: float, delay: float = 0.0, arc: float = 0.0) -> void:
	_add({ "kind": "arrow", "from": from, "to": to, "color": color, "width": 3.0, "arc": arc, "life": life, "delay": delay })


static func _flash(v, color: Color, life: float = 0.25, delay: float = 0.0) -> void:
	if v != null:
		_add({ "kind": "flash", "rect": _r(v).grow(4), "color": color, "life": life, "delay": delay })


static func _sound(sound_name: String, pitch: float = 1.0, delay: float = 0.0) -> void:
	if not small:
		fx.sound(sound_name, pitch, _d(delay))


static func _enemy_views(tvs: Array) -> Array:
	return tvs.filter(func(v): return v is CombatantView and v.combatant is Enemy)


static func _merc_views(tvs: Array) -> Array:
	return tvs.filter(func(v): return v is CombatantView and v.combatant is Merc)



static func _row(b) -> Array:
	var row:= []
	for merc in b._living_mercs():
		var view = _view(b, merc)
		if view != null:
			row.append(view)
	return row



static func _spot(b, which: String) -> Vector2:
	var node: Control = null
	match which:
		"energy":
			node = b.energy_orb
		"hand":
			node = b.hand_box
		"deck":
			node = b.deck_button
	if node != null and is_instance_valid(node) and node.is_visible_in_tree():
		return node.get_global_rect().get_center()
	return Vector2(640, 660)





static func _play_one(b, key: String, ov, tvs: Array, info: Dictionary) -> float:
	var foes:= _enemy_views(tvs)
	var allies:= _merc_views(tvs)
	var t0 = tvs[0] if not tvs.is_empty() else ov
	var origin = ov if ov != null else t0
	if info.get("from") != null:
		var from_view = _view(b, info["from"])
		if from_view != null:
			origin = from_view
	if origin == null:
		return 0.0
	match key:
		"necro_veil":

			_add({ "kind": "veil", "rect": _r(origin).grow(6), "color": Color(0.2, 0.08, 0.3, 0.45), "life": 0.4 })
			for v in allies:
				_add({ "kind": "shield", "to": _c(v), "radius": _r(v).size.y * 0.28 * sc, "color": NecroFx.BONE, "width": 3.0, "life": 0.3, "delay": 0.12 })
			_sound("fx_soul", 0.65)
			return 0.15
		"necro_bone_proxy":

			for v in allies:
				_burst("shard", _c(v), NecroFx.BONE, 10, 60.0, 0.3)
				_line(_c(v), _c(origin), Color(NecroFx.BONE, 0.8), 3.0, 0.25, 0.05)
			_add({ "kind": "shield", "to": _c(origin), "radius": _r(origin).size.y * 0.35 * sc, "color": NecroFx.BONE, "width": 4.0, "life": 0.35, "delay": 0.12 })
			_sound("fx_bone", 0.9)
			return 0.15
		"necro_death_chain":

			var chain_to: Array = foes if not foes.is_empty() else [origin]
			for v in chain_to:
				_line(_head(v) + Vector2(-30, -70), _c(v), Color(NecroFx.PURPLE, 0.9), 3.0, 0.22)
				_burst("spark", _c(v), NecroFx.SOUL, 6, 34.0, 0.2, 0.12)
			_sound("fx_soul", 0.9)
			return 0.12
		"necro_r_march_song":

			var singers: Array = allies if not allies.is_empty() else [origin]
			for v in singers:
				_add({ "kind": "nf_wisp", "from": _head(v) + Vector2(-12, -14), "to": _head(v) + Vector2(12, -14), "color": NecroFx.BONE, "lift": 18.0, "size": 5.0 * sc, "life": 0.3 })
				_add({ "kind": "dust", "to": _feet(v), "radius": 12.0 * sc, "color": NecroFx.DUST, "life": 0.25, "delay": 0.1 })
			_sound("fx_bone", 1.3)
			return 0.1
		"necro_r_possess":

			for k in 4:
				var way:= Vector2.RIGHT.rotated(TAU * k / 4.0 - PI / 4)
				_add({ "kind": "nf_wisp", "from": _c(origin) + way * 80.0 * sc, "to": _c(origin), "color": NecroFx.SOUL, "lift": 20.0, "size": 6.0 * sc, "life": 0.3, "delay": 0.03 * k })
			_add({ "kind": "glow", "to": _c(origin), "radius": _r(origin).size.x * 0.35 * sc, "color": Color(NecroFx.SOUL, 0.4), "life": 0.25, "delay": 0.28 })
			_ring(_c(origin), NecroFx.SOUL, 44.0, 0.25, 0.25)
			_sound("fx_wail", 1.0)
			return 0.3
		"necro_corpse_gather":

			for v in foes:
				_burst("shard", _c(v), Color(0.75, 0.8, 0.62), 6, 40.0, 0.3)
			for k in 3:
				_add({ "kind": "puff", "to": _c(origin) + Vector2(30 + k * 14, 20), "radius": 12.0 * sc, "rise": 40.0, "color": Color(0.55, 0.7, 0.45, 0.55),
					"life": 0.4, "delay": k * 0.05 })
			_sound("fx_rally", 0.6)
			return 0.1
		"axr_blade_eater":

			for v in foes:
				var at:= _front(v)
				_add({ "kind": "lf_fang", "to": at, "size": 22.0 * sc, "color": Color(0.08, 0.06, 0.08, 0.95), "life": 0.3 })
				_burst("shard", at, STEEL, 7, 46.0, 0.3, 0.15)
			_sound("fx_bash", 1.3, 0.12)
			return 0.15
		"axr_blood_mad":
			if info.get("mode", "") == "double":

				_add({ "kind": "lf_eye", "to": _head(origin), "size": 9.0 * sc, "pair": true, "color": BLOOD, "life": 0.4 })
				for v in foes:
					var at:= _c(v)
					_line(at + Vector2(-40, -36) * sc, at + Vector2(36, 34) * sc, BLOOD, 5.0, 0.3, 0.08)
					_burst("drop", at, BLOOD, 6, 40.0, 0.3, 0.12)
				return 0.1

			for k in 4:
				_add({ "kind": "puff", "to": _c(origin) + Vector2(-24 + k * 16, 10), "radius": 14.0 * sc, "rise": 60.0, "color": Color(0.85, 0.15, 0.12, 0.5),
					"life": 0.45, "delay": k * 0.04 })
			_flash(origin, Color(1.0, 0.1, 0.1, 0.25), 0.3)
			_sound("fx_rally", 0.7)
			return 0.1
		"bn_drum":

			var drum:= _c(origin) + Vector2(-_r(origin).size.x * 0.45, -30)
			_add({ "kind": "lf_drum", "to": drum, "size": 22.0 * sc, "color": Color(0.7, 0.3, 0.2), "life": 0.5 })
			_ring(drum, GOLD, 34.0, 0.08, 0.3)
			if not small:
				fx._word(Rect2(drum - Vector2(30, 0), Vector2(60, 30)), L.t("lfx.drum"), GOLD, _d(0.08))
			for v in allies:
				_line(drum, _c(v), Color(GOLD, 0.6), 3.0, 0.25, 0.12)
				_ring(_c(v), GOLD, 40.0, 0.3, 0.2)
			_sound("fx_bash", 0.55, 0.08)
			return 0.3
		"bn_raise_flag", "bnc_grove", "bnr_unfallen":
			return _flags(b, key, origin, allies, info)
		"bnr_last_flag":

			for v in allies:
				var at:= _feet(v) + Vector2(_r(v).size.x * 0.35, 0)
				_add({ "kind": "lf_flag_drop", "to": at, "height": 80.0 * sc, "color": FLAG_RED, "life": 0.5 })
				_add({ "kind": "shield", "to": _c(v), "radius": 26.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.3, "delay": 0.22 })
			_sound("fx_guard", 0.8, 0.2)
			return 0.22
		"bnr_sharp_order":

			var tip:= _head(origin) + Vector2(_r(origin).size.x * 0.3, -10)
			_add({ "kind": "glow", "to": tip, "radius": 8.0 * sc, "color": Color(GOLD, 0.8), "life": 0.3 })
			for v in allies:
				_line(tip, _front(v), GOLD, 3.0, 0.3, 0.05)
				_add({ "kind": "glow", "to": _front(v), "radius": 14.0 * sc, "color": Color(GOLD, 0.6), "life": 0.3, "delay": 0.15 })
			_sound("fx_rally", 1.3)
			return 0.15
		"bwr_quiver":

			var quiver:= _back(origin) + Vector2(10, -20)
			_add({ "kind": "lf_quiver", "to": quiver, "size": 18.0 * sc, "color": GOLD, "life": 0.4 })
			for v in foes:
				_line(_front(origin), _c(v), Color(GOLD, 0.9), 4.0, 0.3, 0.05)
				_burst("spark", _c(v), GOLD, 5, 28.0, 0.25, 0.2)
			return 0.2
		"bwr_sky":

			_add({ "kind": "dim", "color": Color(0.05, 0.05, 0.12, 0.5), "life": 0.55 })
			var hand:= _spot(b, "hand")
			for k in mini(int(info.get("n", 0)) + 2, 6):
				_arrow(hand + Vector2(-80 + k * 30, 0), Vector2(hand.x - 60 + k * 30, 40), Color(0.95, 0.9, 0.8), 0.18, k * 0.02)
			var per:= 3 if small else 5
			for v in foes:
				var at:= _head(v)
				for k in per:
					var x:= (k - per / 2.0) * 16.0
					_arrow(Vector2(at.x + x - 60, 20), at + Vector2(x, 30 + (k % 2) * 16), Color(0.95, 0.92, 0.85), 0.22, 0.2 + k * 0.03)
				_burst("spark", _c(v), Color(1, 0.95, 0.8), 6, 30.0, 0.2, 0.4)
			fx.shake(4.0 * sc, 0.12)
			_sound("fx_bow", 0.8)
			_sound("fx_thrust", 0.9, 0.4)
			return 0.4
		"cmr_hedge":

			var color: Color = BLOOD if info.get("double", false) else STEEL
			var spears: Array = []
			for merc in b._living_mercs():
				if merc.line() == "槍" and _view(b, merc) != null:
					spears.append(_view(b, merc))
			if spears.is_empty():
				spears = [origin]
			for v in foes:
				for i in spears.size():
					_add({ "kind": "lf_spear", "from": _front(spears[i]), "to": _c(v) + Vector2(0, -12 + i * 8), "color": color, "width": 4.0 * sc, "life": 0.3, "delay": i * 0.03 })
				_burst("spark", _c(v), color, 6, 30.0, 0.2, 0.18)
			_sound("fx_thrust", 1.0, 0.1)
			return 0.18
		"cmr_rogues":

			_add({ "kind": "lf_card", "from": _feet(origin), "to": _feet(origin) + Vector2(-20, -40), "spin": 2.0, "color": Color(0.9, 0.85, 0.7), "life": 0.25 })
			for v in foes:
				_add({ "kind": "lf_knife", "from": _c(origin), "to": _c(v), "color": STEEL, "life": 0.3, "delay": 0.05 })
				_burst("spark", _c(v), STEEL, 4, 20.0, 0.15, 0.25)
			_sound("fx_slash", 1.4, 0.2)
			return 0.25
		"cmr_sky":

			for v in foes:
				var at:= _head(v)
				for k in (2 if small else 4):
					_arrow(Vector2(at.x - 50 + k * 14, 10), at + Vector2(-12 + k * 9, 20), Color(0.95, 0.9, 0.8), 0.25, 0.08 + k * 0.04)
				_burst("spark", _c(v), Color(1, 0.95, 0.8), 4, 24.0, 0.2, 0.3)
			_sound("fx_bow", 1.1)
			return 0.3
		"cmr_steel_unity":

			var shields:= allies if not allies.is_empty() else [origin]
			for i in shields.size():
				if i > 0:
					_add({ "kind": "lf_chain", "from": _c(shields[i - 1]), "to": _c(shields[i]), "color": BLUE, "life": 0.4 })
				_add({ "kind": "shield", "to": _c(shields[i]), "radius": 26.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.3, "delay": 0.15 })
			_sound("fx_guard", 1.1, 0.15)
			return 0.15
		"cmr_works":

			var at = allies[0] if not allies.is_empty() else origin
			var box:= _r(at).grow(-6)
			_add({ "kind": "lf_scaffold", "rect": box, "color": WOOD, "life": 0.45 })
			for k in 2:
				_add({ "kind": "lf_hammer", "to": box.position + Vector2(box.size.x * (0.25 + 0.5 * k), 18), "color": Color(0.25, 0.2, 0.18, 0.9), "life": 0.2, "delay": 0.1 + k * 0.12 })
				_burst("spark", box.position + Vector2(box.size.x * (0.25 + 0.5 * k), 28), GOLD, 4, 18.0, 0.15, 0.2 + k * 0.12)
			_add({ "kind": "lf_card", "from": _feet(origin), "to": _spot(b, "hand"), "spin": 1.0, "color": Color(0.95, 0.88, 0.7), "life": 0.3, "delay": 0.2 })
			_sound("fx_fence", 1.4, 0.1)
			_sound("fx_fence", 1.5, 0.22)
			return 0.2
		"enf_tower":

			var fence = _fence(b)
			var base:= _feet(fence) + Vector2(-34, 0) if fence != null else _feet(origin) + Vector2(_r(origin).size.x * 0.5, 0)
			_add({ "kind": "lf_tower", "to": base, "height": 110.0 * sc, "color": WOOD, "life": 0.55 })
			if fence != null:
				for k in 3:
					_add({ "kind": "stake", "to": _feet(fence) + Vector2(-12 + k * 12, 0), "height": 30.0, "color": WOOD.lightened(0.15), "life": 0.25, "delay": 0.25 + k * 0.06 })
			_sound("fx_fence", 1.2, 0.25)
			return 0.3
		"enfr_fortress":

			var fence = _fence(b)
			var top:= _r(fence).position + Vector2(_r(fence).size.x * 0.5, 4) if fence != null else _front(origin)
			_add({ "kind": "lf_parapet", "to": top, "width": 64.0 * sc, "color": STONE, "life": 0.4 })
			_burst("spark", top + Vector2(10, -10), Color(1, 0.9, 0.6), 7, 30.0, 0.2, 0.08)
			_sound("armor_hit", 1.0, 0.05)
			return 0.08
		"enfr_master":

			var at:= _c(t0)
			_add({ "kind": "gear", "to": at, "radius": 18.0 * sc, "color": GOLD, "life": 0.45 })
			_add({ "kind": "lf_hand", "from": at + Vector2(-50, 30), "to": at + Vector2(-10, 6), "color": Color(0.85, 0.7, 0.55, 0.9), "life": 0.35 })
			_ring(at, GOLD, 34.0, 0.2, 0.25)
			_sound("fx_fence", 1.6)
			return 0.2
		"enfr_overnight":

			var fence = _fence(b)
			var base:= _feet(fence) if fence != null else _feet(origin)
			for v in foes:
				_add({ "kind": "lf_castle", "from": base, "to": _feet(v), "height": 150.0 * sc, "color": Color(0.5, 0.47, 0.52, 0.9), "life": 0.55 })
				_burst("shard", _c(v), STONE, 8, 50.0, 0.25, 0.35)
				_add({ "kind": "dust", "to": _feet(v), "radius": 30.0 * sc, "color": Effects.DUST_COLOR, "life": 0.25, "delay": 0.35 })
			fx.shake(5.0 * sc, 0.15)
			_sound("fx_bash", 0.5, 0.35)
			return 0.38
		"enp_ready":

			for v in foes:
				_add({ "kind": "lf_keg", "from": _feet(origin) + Vector2(20, -10), "to": _feet(v) + Vector2(-26, -10), "size": 11.0 * sc, "color": Effects.KEG_COLOR, "life": 0.4 })
				_burst("spark", _feet(v) + Vector2(-26, -30), Effects.EMBER_COLOR, 6, 18.0, 0.18, 0.38)
			_sound("fx_card", 0.7)
			return 0.38
		"enpr_chain":

			for v in foes:
				_burst("spark", _c(v), FIRE, 8, 40.0, 0.25)
				_add({ "kind": "lf_keg", "from": _c(v), "to": _feet(v) + Vector2(-24, -10), "size": 10.0 * sc, "color": WOOD, "life": 0.35, "delay": 0.12 })
			return 0.3
		"enpr_child":

			for v in foes:
				_add({ "kind": "glow", "to": _c(v), "radius": 50.0 * sc, "color": Color(1.0, 0.45, 0.1, 0.5), "life": 0.3 })
				_ring(_c(v), Color(1.0, 0.2, 0.1), 70.0, 0.0, 0.35, 5.0)
				_ring(_c(v), Color(1.0, 0.3, 0.1), 100.0, 0.1, 0.35, 4.0)
			return 0.05
		"entr_lord":

			for v in foes:
				var r:= _r(v)
				_add({ "kind": "spiral", "to": r.get_center(), "width": r.size.x * 0.7, "height": r.size.y * 0.7, "color": Color(0.15, 0.4, 0.15, 0.85), "life": 0.4 })
				for k in maxi(int(info.get("n", 2)), 1):
					_add({ "kind": "lf_bloom", "to": _head(v) + Vector2(-18 + k * 36, -14), "size": 10.0 * sc, "color": [MIASMA, Color(1.0, 0.6, 0.2), POISON][k % 3], "life": 0.3, "delay": 0.25 + k * 0.05 })
			_sound("poison", 0.9, 0.1)
			return 0.3
		"entr_master":

			var line: Array = b._line_enemies()
			var from_at:= _tile_spot(b, line, int(info.get("tile", 0)))
			var to_at:= _tile_spot(b, line, int(info.get("near", 1)))
			_add({ "kind": "jaw", "to": from_at, "color": Color(0.2, 0.15, 0.25, 0.8), "life": 0.3 })
			_add({ "kind": "lf_slide", "from": from_at, "to": to_at, "color": Color(0.2, 0.15, 0.25, 0.8), "life": 0.4 })
			_sound("fx_card", 1.2)
			return 0.3
		"entr_net":

			for v in foes:
				_add({ "kind": "net", "rect": _r(v).grow(-10), "color": Color(0.85, 0.85, 0.9, 0.9), "life": 0.4 })
				_flash(v, Color(1.0, 1.0, 0.85, 0.25), 0.2, 0.25)
			_sound("fx_card", 0.8)
			return 0.25
		"lcr_first_glory":

			var start:= _feet(origin) + Vector2(-_r(origin).size.x * 1.2, 0)
			var goal:= _feet(origin)
			for k in 4:
				var at:= start.lerp(goal, k / 3.0)
				_add({ "kind": "hoof", "to": at + Vector2(0, -4), "size": 9.0 * sc, "color": GOLD, "life": 0.35, "delay": k * 0.06 })
				_add({ "kind": "hoof", "to": at + Vector2(14, 6), "size": 9.0 * sc, "color": GOLD, "life": 0.35, "delay": k * 0.06 + 0.03 })
			_add({ "kind": "flag", "to": _front(origin) + Vector2(10, 0), "height": 50.0 * sc, "color": GOLD, "life": 0.4, "delay": 0.15 })
			_sound("fx_hooves", 1.2)
			return 0.2
		"lcr_maneuver":

			var at:= _c(origin)
			_add({ "kind": "arc", "to": at, "radius": 60.0 * sc, "spin": -1.0, "color": Color(0.85, 0.75, 0.55, 0.8), "width": 5.0, "life": 0.4 })
			for k in 3:
				_add({ "kind": "dust", "to": _feet(origin) + Vector2(-30 + k * 30, 0), "radius": 18.0 * sc, "color": Effects.DUST_COLOR, "life": 0.35, "delay": 0.05 + k * 0.06 })
			_add({ "kind": "exclaim", "to": _head(origin) + Vector2(20, -24), "size": 20.0 * sc, "color": GOLD, "life": 0.3 })
			_sound("fx_hooves", 0.9)
			return 0.2
		"lcr_rut":

			for v in foes:
				_add({ "kind": "lf_rut", "to": _feet(v), "width": _r(v).size.x * 0.9, "color": Color(0.3, 0.2, 0.12, 0.95), "life": 0.4 })
				_add({ "kind": "lf_rut", "to": _feet(v), "width": _r(v).size.x * 0.9, "color": Color(GOLD, 0.8), "life": 0.25, "delay": 0.15 })
			_sound("fx_bash", 0.8, 0.12)
			return 0.12
		"rgd_backstab_art":

			for v in foes:
				_ghost(origin, _r(v).get_center() + Vector2(_r(v).size.x * 0.5, 0), 0.0)
				_slash(_back(v), PI * 0.75, 50.0, Color(1.0, 0.85, 0.4), 0.2)
			return 0.2
		"rgdr_blade_dance":

			_add({ "kind": "blades", "to": _c(origin), "count": 4, "radius": 46.0 * sc, "color": STEEL, "life": 0.4 })
			for v in foes:
				for k in 2:
					_slash(_c(v) + Vector2(-10 + k * 16, -8 + k * 12), PI * (0.2 + 0.4 * k), 34.0, BLOOD, 0.15 + k * 0.06)
			_sound("fx_slash", 1.5, 0.15)
			return 0.15
		"rgdr_blind_walk":

			_add({ "kind": "puff", "to": _c(origin), "radius": 26.0 * sc, "rise": 10.0, "color": SHADOW, "life": 0.3 })
			for v in foes:
				_add({ "kind": "puff", "to": _back(v), "radius": 22.0 * sc, "rise": 10.0, "color": SHADOW, "life": 0.3, "delay": 0.1 })
				_slash(_back(v), PI * 0.85, 46.0, Color(0.85, 0.75, 1.0), 0.18)
			return 0.18
		"rgdr_shadow_lord":

			for v in foes:
				_add({ "kind": "snake", "from": _feet(v), "to": _feet(origin), "color": SHADOW, "life": 0.35 })
			for k in 3:
				_add({ "kind": "puff", "to": _c(origin) + Vector2(-20 + k * 20, 10), "radius": 22.0 * sc, "rise": 30.0, "color": SHADOW, "life": 0.3, "delay": 0.25 })
			return 0.25
		"rgtr_sense":

			var finger:= _front(origin)
			_add({ "kind": "glow", "to": finger, "radius": 9.0 * sc, "color": GOLD, "life": 0.35 })
			_add({ "kind": "lf_card", "from": _spot(b, "deck"), "to": finger, "spin": 1.0, "color": Color(0.95, 0.88, 0.7), "life": 0.3 })
			_add({ "kind": "lf_card", "from": finger, "to": _back(origin) + Vector2(0, 20), "spin": -1.0, "color": Color(0.6, 0.55, 0.5, 0.8), "life": 0.25, "delay": 0.28 })
			_sound("fx_card", 1.2)
			return 0.3
		"rgtr_shadow_hand":

			for v in foes:
				_add({ "kind": "lf_hand", "from": _c(origin), "to": _c(v), "color": SHADOW, "life": 0.35 })
				_add({ "kind": "coin", "from": _c(v), "to": _head(origin), "lift": 50.0, "size": 7.0, "color": Effects.COIN_COLOR, "life": 0.25, "delay": 0.28 })
			_sound("ui_coin", 1.2, 0.3)
			return 0.28
		"rgtr_mirror":

			var hand_at:= _spot(b, "hand")
			_add({ "kind": "glow", "to": _head(origin), "radius": 14.0 * sc, "color": Color(0.8, 0.9, 1.0), "life": 0.3 })
			_add({ "kind": "lf_card", "from": _head(origin), "to": hand_at, "spin": 1.0, "color": Color(0.85, 0.92, 1.0), "life": 0.3, "delay": 0.1 })
			_sound("fx_card", 1.3)
			return 0.15
		"rg_sleeve":

			var hand_to:= _spot(b, "hand")
			_add({ "kind": "glow", "to": _front(origin), "radius": 9.0 * sc, "color": GOLD, "life": 0.3 })
			_add({ "kind": "lf_card", "from": _front(origin), "to": hand_to, "spin": -1.0, "color": Color(0.95, 0.88, 0.7), "life": 0.3, "delay": 0.08 })
			_sound("fx_card", 1.1)
			return 0.15
		"rgtr_sweep":

			for v in foes:
				for k in (4 if small else 7):
					_add({ "kind": "coin", "from": _c(v), "to": _head(origin) + Vector2(-20 + k * 6, 0), "lift": 70.0 + k * 8, "size": 6.0, "color": Effects.COIN_COLOR,
						"life": 0.35, "delay": k * 0.03 })
			_sound("ui_coin", 1.0)
			_sound("ui_coin", 1.2, 0.2)
			return 0.3
		"rgvr_venom_cloak":

			_add({ "kind": "cloth", "to": _c(origin), "width": _r(origin).size.x * 0.8, "height": 50.0 * sc, "color": Color(0.2, 0.35, 0.18), "life": 0.3 })
			for v in foes:
				for k in 6:
					_add({ "kind": "drop", "from": _front(origin), "to": _c(v) + Vector2(Effects.rng.randf_range(-20, 20), Effects.rng.randf_range(-20, 20)),
						"color": POISON, "life": 0.25, "delay": 0.1 + k * 0.025 })
			_sound("poison", 1.1, 0.1)
			return 0.3
		"sdr_eclipse":

			for v in foes:
				_add({ "kind": "lf_disc", "to": _head(v) + Vector2(0, -6), "size": 20.0 * sc, "color": Color(0.95, 0.9, 0.7), "life": 0.45 })
				_add({ "kind": "glow", "to": _c(v), "radius": 40.0 * sc, "color": Color(0.1, 0.05, 0.15, 0.35), "life": 0.35, "delay": 0.15 })
			_sound("poison", 0.7)
			return 0.2
		"sdr_miasma_arrow":

			var src = _view(b, info.get("src"))
			if src == null:
				return 0.0
			for k in 4:
				_add({ "kind": "puff", "to": _c(src) + Vector2.RIGHT.rotated(TAU * k / 4.0) * 16.0, "radius": 16.0 * sc, "rise": 14.0, "color": Color(MIASMA, 0.55), "life": 0.3 })
			_add({ "kind": "glow", "to": _c(src), "radius": 36.0 * sc, "color": Color(MIASMA, 0.4), "life": 0.3 })
			for v in foes:
				if v == src:
					continue
				_add({ "kind": "snake", "from": _c(src), "to": _c(v), "color": Color(MIASMA, 0.8), "life": 0.35, "delay": 0.1 })
				_add({ "kind": "puff", "to": _c(v), "radius": 16.0 * sc, "rise": 10.0, "color": Color(MIASMA, 0.5), "life": 0.2, "delay": 0.35 })
			_sound("poison", 1.0)
			return 0.35
		"sdr_night_hunter":

			_add({ "kind": "dim", "color": Color(0.03, 0.02, 0.1, 0.45), "life": 0.3 })
			for v in foes:
				_line(_front(origin), _c(v), Color(1, 1, 1), 4.0, 0.25, 0.05)
				_add({ "kind": "glow", "to": _c(v), "radius": 16.0 * sc, "color": Color(1, 1, 1, 0.7), "life": 0.2, "delay": 0.15 })
			return 0.15
		"shr_heavy_shield":

			for v in foes:
				_add({ "kind": "lf_shield_fall", "from": _head(v) + Vector2(0, -90), "to": _head(v), "size": 22.0 * sc, "color": Color(0.2, 0.22, 0.3, 0.85), "life": 0.3 })
				_add({ "kind": "orbit", "to": _head(v) + Vector2(0, -10), "count": clampi(int(info.get("n", 2)), 1, 6), "radius": 30.0, "color": Effects.KNOCK_COLOR, "life": 0.3, "delay": 0.15 })
			_sound("fx_bash", 0.7, 0.12)
			return 0.15
		"shr_proxy_vow":

			for v in allies:
				_add({ "kind": "lf_chain", "from": _c(origin), "to": _c(v), "color": GOLD, "life": 0.35 })
			_add({ "kind": "shield", "to": _front(origin), "radius": 30.0 * sc, "color": Effects.GUARD_COLOR, "width": 4.0, "life": 0.35, "delay": 0.08 })
			_sound("fx_guard", 0.9, 0.08)
			return 0.1
		"shr_unbroken":

			_add({ "kind": "shield", "to": _c(origin), "radius": 34.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.25 })
			_add({ "kind": "crack", "to": _c(origin), "radius": 26.0 * sc, "color": Color(0.85, 0.95, 1.0), "life": 0.2, "delay": 0.05 })
			_add({ "kind": "shield", "to": _c(origin), "radius": 34.0 * sc, "color": STONE, "width": 6.0, "life": 0.3, "delay": 0.2 })
			_sound("armor_hit", 0.8, 0.2)
			return 0.2
		"snr_hawk":

			for v in foes:
				_add({ "kind": "lf_bird", "to": _head(v) + Vector2(0, -40), "radius": 40.0 * sc, "size": 16.0 * sc, "color": Color(0.15, 0.12, 0.1, 0.85), "life": 0.5 })
				_line(_head(v), _head(origin), Color(BLUE, 0.8), 3.0, 0.3, 0.25)
			_add({ "kind": "glow", "to": _head(origin), "radius": 12.0 * sc, "color": BLUE, "life": 0.25, "delay": 0.35 })
			return 0.4
		"snr_sight":

			_add({ "kind": "lf_eye", "to": _head(origin) + Vector2(0, -12), "size": 11.0 * sc, "color": BLUE, "life": 0.45 })
			_ring(_head(origin) + Vector2(0, -12), BLUE, 24.0, 0.05, 0.3)
			_sound("fx_rally", 1.5)
			return 0.1
		"spr_breach":

			for v in foes:
				_add({ "kind": "crack", "to": _c(v), "radius": 34.0 * sc, "color": Color(1.0, 0.85, 0.5), "life": 0.35 })
				_flash(v, Color(1.0, 0.85, 0.5, 0.2), 0.2, 0.1)
			_sound("armor_hit", 1.2)
			return 0.08
		"spr_disarray":

			for v in foes:
				for k in 3:
					var base:= _feet(v) + Vector2(-26 + k * 26, 4)
					_add({ "kind": "lf_spear", "from": base + Vector2(0, 10), "to": base + Vector2(k * 6 - 6, -60 * sc), "color": STEEL, "width": 3.5, "life": 0.3, "delay": k * 0.04 })
			_sound("fx_thrust", 1.3, 0.05)
			return 0.12
		"spr_forest":

			for v in foes:
				for k in (3 if small else 5):
					var base:= _feet(origin) + Vector2(-30 + k * 16, 0)
					_add({ "kind": "lf_spear", "from": base, "to": _c(v) + Vector2(-10, -30 + k * 14), "color": STEEL, "width": 3.0, "life": 0.3, "delay": k * 0.03 })
				_burst("spark", _c(v), STEEL, 5, 24.0, 0.2, 0.2)
			_sound("fx_thrust", 0.9, 0.12)
			return 0.18
		"swr_demon":

			var mask:= _c(origin) + Vector2(-_r(origin).size.x * 0.25, -_r(origin).size.y * 0.25)
			_add({ "kind": "lf_mask", "to": mask, "size": 28.0 * sc, "color": Color(0.75, 0.1, 0.1, 0.85), "life": 0.5 })
			_add({ "kind": "drop", "from": mask, "to": _spot(b, "energy"), "color": BLOOD, "life": 0.3, "delay": 0.15 })
			_add({ "kind": "drop", "from": mask, "to": _spot(b, "hand"), "color": BLOOD, "life": 0.3, "delay": 0.2 })
			_sound("fx_bash", 0.6)
			return 0.3
		"swr_flowing":

			_add({ "kind": "ripple", "to": _feet(origin), "radius": 50.0 * sc, "color": WATER, "width": 2.0, "life": 0.4 })
			_add({ "kind": "arc", "to": _c(origin), "radius": 44.0 * sc, "spin": 1.0, "color": WATER, "width": 4.0, "life": 0.35, "delay": 0.05 })
			_add({ "kind": "arc", "to": _c(origin), "radius": 44.0 * sc, "spin": -1.0, "color": WATER, "width": 4.0, "life": 0.35, "delay": 0.1 })
			_sound("fx_guard", 1.4)
			return 0.1
		"swr_mastery":

			_ghost(origin, _c(origin) + Vector2(14, 0), 0.0)
			for v in foes:
				for k in clampi(int(info.get("n", 2)), 1, 4):
					_slash(_c(v) + Vector2(-8 + k * 8, -10 + k * 8), PI * (0.15 + 0.25 * k), 50.0, Color(1, 1, 0.94), k * 0.05)
			_sound("fx_slash", 1.2, 0.05)
			return 0.1
		"bn_under_flag":

			_add({ "kind": "cloth", "to": _head(origin) + Vector2(0, -40), "width": 56.0 * sc, "height": 26.0 * sc, "color": FLAG_RED, "life": 0.4 })
			var hitter = allies[0] if not allies.is_empty() else origin
			_add({ "kind": "glow", "to": _front(hitter), "radius": 12.0 * sc, "color": Color(FLAG_RED, 0.8), "life": 0.3, "delay": 0.1 })
			return 0.1
		"en_fuse":

			if foes.is_empty():
				return 0.0
			_add({ "kind": "glow", "to": _feet(foes[0]), "radius": 16.0 * sc, "color": Color(FIRE, 0.6), "life": 0.25 })
			for v in foes.slice(1):
				_line(_feet(foes[0]), _feet(v), FIRE, 3.0, 0.3)
				_add({ "kind": "glow", "to": _feet(v), "radius": 10.0 * sc, "color": Effects.EMBER_COLOR, "life": 0.2, "delay": 0.2 })
				_burst("spark", _feet(v), Effects.EMBER_COLOR, 5, 18.0, 0.2, 0.22)
			_sound("fx_card", 0.6)
			return 0.22
		"en_hunting_ground":

			for v in foes:
				for k in 4:
					var side:= -1.0 if k % 2 == 0 else 1.0
					var grass:= _feet(v) + Vector2(side * (50 + k * 6), 0)
					_add({ "kind": "lf_bloom", "to": grass, "size": 7.0, "color": Color(0.3, 0.55, 0.2), "life": 0.2 })
					_arrow(grass, _c(v) + Vector2(side * 6, -6 + k * 5), POISON if k >= 2 else Color(0.95, 0.9, 0.8), 0.2, 0.05 + k * 0.03)
			_sound("fx_thrust", 1.2, 0.1)
			return 0.2
		"killing_stance":
			if info.get("mode", "") == "release":

				for v in foes:
					_line(_front(origin), _c(v), BLUE, 7.0, 0.3)
					_ring(_c(v), BLUE, 50.0, 0.12, 0.3, 5.0)
				_burst("spark", _front(origin), BLUE, 8, 36.0, 0.25)
				_sound("fx_bow", 0.7)
				return 0.12

			var power:= clampf(int(info.get("n", 12)) / 30.0, 0.3, 1.5)
			var bow:= _front(origin)
			_add({ "kind": "glow", "to": bow, "radius": (10.0 + 12.0 * power) * sc, "color": Color(BLUE, 0.6), "life": 0.55 })
			for k in 6:
				var way:= Vector2.RIGHT.rotated(TAU * k / 6.0)
				_add({ "kind": "line", "from": bow + way * 50.0, "to": bow + way * 8.0, "color": Color(BLUE, 0.8), "width": 2.5, "life": 0.3, "delay": k * 0.03 })
			_sound("fx_rally", 1.2)
			return 0.3
		"lc_runup":

			for k in 2:
				_add({ "kind": "dust", "to": _feet(origin) + Vector2(-20 + k * 30, 0), "radius": 16.0 * sc, "color": Effects.DUST_COLOR, "life": 0.35, "delay": k * 0.08 })
			for k in clampi(int(info.get("n", 1)), 1, 6):
				_add({ "kind": "hoof", "to": _feet(origin) + Vector2(-30 + k * 12, 12), "size": 7.0, "color": GOLD, "life": 0.35, "delay": 0.1 + k * 0.04 })
			_sound("fx_hooves", 0.8)
			return 0.2
		"pike_wall":

			for v in foes:
				for k in 3:
					_add({ "kind": "lf_spear", "from": _front(origin) + Vector2(0, -18 + k * 18), "to": _c(v) + Vector2(-16, -18 + k * 18), "color": STEEL, "width": 4.0 * sc, "life": 0.3, "delay": k * 0.03 })
				_add({ "kind": "chevron", "to": _c(v) + Vector2(30, 0), "side": 1.0, "color": Effects.KNOCK_COLOR, "life": 0.25, "delay": 0.15 })
			_sound("fx_thrust", 0.8, 0.08)
			return 0.15
		"rapid":

			var hand:= _spot(b, "hand")
			for k in clampi(int(info.get("n", 2)), 1, 4):
				_arrow(_back(origin) + Vector2(0, -20), hand + Vector2(-30 + k * 30, -20), Color(0.95, 0.9, 0.8), 0.3, k * 0.06, 60.0)
				_add({ "kind": "lf_card", "from": hand + Vector2(-30 + k * 30, -20), "to": hand + Vector2(-30 + k * 30, 0), "spin": 0.0, "color": Color(0.95, 0.88, 0.7), "life": 0.2, "delay": 0.3 + k * 0.06 })
			_sound("fx_bow", 1.3)
			return 0.35
		"rg_contagion":

			var src = _view(b, info.get("src"))
			if src == null:
				return 0.0
			_burst("bubble_pop", _c(src), POISON, 8, 36.0, 0.25)
			for v in foes:
				if v == src:
					continue
				for k in 3:
					_add({ "kind": "drop", "from": _c(src) + Vector2(0, -10 * k), "to": _c(v) + Vector2(-10 + k * 10, -10), "color": Color(POISON, 0.85), "life": 0.3, "delay": 0.1 + k * 0.05 })
			_sound("poison", 1.2)
			return 0.35
		"rg_snatch":

			var hand:= _spot(b, "hand")
			for v in foes:
				_add({ "kind": "lf_card", "from": hand, "to": hand + (_c(v) - hand) * 0.35, "spin": 2.0, "color": Color(0.95, 0.88, 0.7), "life": 0.15 })
				_add({ "kind": "lf_knife", "from": hand + (_c(v) - hand) * 0.35, "to": _c(v), "color": STEEL, "life": 0.2, "delay": 0.12 })
				_add({ "kind": "coin", "from": _c(v), "to": _head(origin), "lift": 50.0, "size": 6.0, "color": Effects.COIN_COLOR, "life": 0.25, "delay": 0.25 })
			_sound("fx_slash", 1.3, 0.2)
			return 0.25
		"rg_venom_swamp":

			for v in foes:
				_add({ "kind": "lf_swamp", "to": _feet(v), "width": _r(v).size.x * 1.1, "color": Color(0.45, 0.2, 0.55, 0.75), "life": 0.5 })
				for k in 3:
					_add({ "kind": "bubble", "to": _feet(v) + Vector2(-20 + k * 20, -4), "radius": 5.0, "color": MIASMA, "life": 0.3, "delay": 0.15 + k * 0.05 })
			_sound("poison", 0.8)
			return 0.25
		"sh_unmoving":

			_add({ "kind": "crack", "to": _feet(origin), "radius": 40.0 * sc, "flat": 0.3, "color": STONE, "life": 0.4 })
			_add({ "kind": "ripple", "to": _feet(origin), "radius": 60.0 * sc, "color": STONE.lightened(0.2), "width": 2.0, "life": 0.4, "delay": 0.05 })
			_add({ "kind": "shield", "to": _c(origin), "radius": 30.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.3, "delay": 0.1 })
			_sound("fx_guard", 0.7)
			return 0.1
		"shadow_veil":

			for v in foes:
				_add({ "kind": "veil", "rect": _r(v).grow(-6), "color": Color(0.1, 0.07, 0.14, 0.55), "life": 0.45 })
				_add({ "kind": "puff", "to": _head(v), "radius": 18.0 * sc, "rise": 16.0, "color": Color(0.1, 0.07, 0.14, 0.5), "life": 0.3, "delay": 0.15 })
			_sound("poison", 0.6)
			return 0.2
		"sw_dancing_blade":

			var ally = allies[0] if not allies.is_empty() else origin
			var at:= _c(ally) + Vector2(0, -_r(ally).size.y * 0.3)
			_slash(at, PI * 0.2, 60.0, Color(0.9, 0.92, 1.0), 0.0)
			if ally != origin:
				_line(at, _c(origin), Color(0.85, 0.9, 1.0, 0.8), 3.0, 0.25, 0.15)
			_ring(_c(origin), Color(0.85, 0.9, 1.0), 30.0, 0.3, 0.15)
			_sound("fx_slash", 1.6)
			return 0.3
	return 0.0



static func _flags(b, key: String, origin, allies: Array, info: Dictionary) -> float:
	var row: Array = allies if not allies.is_empty() else _row(b)
	match key:
		"bn_raise_flag":

			var base:= _feet(origin) + Vector2(_r(origin).size.x * 0.4, 0)
			_add({ "kind": "flag", "to": base, "height": 90.0 * sc, "color": FLAG_RED, "life": 0.55 })
			_add({ "kind": "dust", "to": base, "radius": 16.0, "color": Effects.DUST_COLOR, "life": 0.25 })
			for i in row.size():
				_add({ "kind": "shield", "to": _c(row[i]), "radius": 26.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.3, "delay": 0.15 + i * 0.05 })
			_ring(base + Vector2(0, -40), Effects.GUARD_COLOR, 90.0, 0.12, 0.35)
			_sound("fx_rally", 0.9)
			return 0.2
		"bnc_grove":

			var burning:= Remake.count_in(b._crew(), ["banner"]) >= 2
			for i in row.size():
				for k in 2:
					var at:= _feet(row[i]) + Vector2(-16 + k * 32, 0)
					_add({ "kind": "flag", "to": at, "height": 38.0 * sc, "color": FIRE if burning else Color(0.3, 0.45, 0.8), "life": 0.45, "delay": i * 0.04 + k * 0.03 })
					if burning:
						_burst("spark", at + Vector2(-20, -40), Effects.EMBER_COLOR, 3, 20.0, 0.25, 0.15 + i * 0.04)
				_add({ "kind": "shield", "to": _c(row[i]), "radius": 24.0 * sc, "color": Effects.GUARD_COLOR, "width": 3.0, "life": 0.25, "delay": 0.2 })
			_sound("fx_rally", 1.2)
			return 0.2
		_:

			if row.is_empty():
				return 0.0
			var left:= _r(row[0]).position.x
			var right:= _r(row[-1]).end.x
			var top:= INF
			var ground:= 0.0
			for v in row:
				top = minf(top, _r(v).position.y)
				ground = maxf(ground, _r(v).end.y)
			var at:= Vector2((left + right) * 0.5, ground - 6.0)
			var lone: bool = info.get("outlive", false)
			_add({ "kind": "lf_bigflag", "to": at, "height": maxf(ground - top - 10.0, 60.0), "width": minf(right - left, 260.0) * 0.5 * sc, "color": Color(0.6, 0.6, 0.6) if lone else FLAG_RED, "life": 0.6 })
			for v in row:
				for k in 3:
					_add({ "kind": "drop", "from": Vector2(_c(v).x - 20 + k * 20, top - 20), "to": _c(v) + Vector2(-20 + k * 20, 0), "color": GOLD, "life": 0.35, "delay": 0.15 + k * 0.05 })
			_sound("fx_rally", 0.8)
			return 0.3



static func _fence(b):
	for one in b.fence_views:
		if one != null and is_instance_valid(one) and (one as Control).is_visible_in_tree():
			return one
	return null



static func _tile_spot(b, line: Array, tile: int) -> Vector2:
	if tile >= 0 and tile < line.size():
		var view = _view(b, line[tile])
		if view != null:
			return _feet(view)
	if not line.is_empty():
		var last = _view(b, line[-1])
		if last != null:
			return _feet(last) + Vector2(_r(last).size.x * (tile - line.size() + 1), 0)
	return Vector2(900, 500)



static func _ghost(v, to_center: Vector2, delay: float) -> void:
	if not (v is CombatantView) or v.body.texture == null:
		return
	var rect: Rect2 = v.body.get_global_rect()
	_add({ "kind": "after", "texture": v.body.texture, "flip": v.body.flip_h, "rect": Rect2(to_center - rect.size * 0.5, rect.size),
		"color": Color(0.45, 0.35, 0.7, 0.6), "life": 0.3, "delay": delay })


static func _slash(at: Vector2, angle: float, length: float, color: Color, delay: float) -> void:
	var way:= Vector2.RIGHT.rotated(angle) * length * sc * 0.5
	_add({ "kind": "line", "from": at - way, "to": at + way, "color": color, "width": 4.0 * sc, "life": 0.25, "delay": delay })





static func on_hit(b, card: CardData, user, enemy, killed: bool) -> void:
	if not Effects.card_fx_on() or card == null or user == null or enemy == null or card.damage <= 0:
		return
	for entry in b._lasting_live():
		var held: CardData = entry["card"]
		var own: bool = entry["owner"] == user
		if held.lasting_frenzy_loss > 0 and own and b.is_wounded(user):
			b._lfx(held, user, [enemy], { "mode": "double" })
		if held.lasting_arrow_plus > 0 and card.arrow:
			b._lfx(held, entry["owner"], [enemy], { "from": user })
		if (held.lasting_moved_plus > 0 or held.lasting_moved_percent > 0) and enemy in b.moved_enemies:
			b._lfx(held, entry["owner"], [enemy])
		if held.lasting_team_attack > 0:
			b._lfx(held, entry["owner"], [user, enemy])
		if held.lasting_behind_first > 0 and own and b.behind_on(user, enemy):
			b._lfx(held, user, [enemy])
		if held.lasting_always_behind and own:
			b._lfx(held, user, [enemy])
		if held.lasting_hidden_double and own and user.get_status("hide") > 0:
			b._lfx(held, user, [enemy])
		if held.lasting_third_hits > 0 and b.attack_cards_this_turn >= 2 and not b.echoing:
			b._lfx(held, entry["owner"], [enemy], { "n": held.lasting_third_hits })
		if held.lasting_charge_double and own and b.path_charge_now.has(user):
			b._lfx(held, user, [enemy])
		if held.lasting_kill_hide > 0 and own and killed:
			b._lfx(held, user, [enemy])
		if held.lasting_idle_focus > 0 and own and charged.has(user):
			charged.erase(user)
			b._lfx(held, user, [enemy], { "mode": "release" })



static func on_struck(b, attacker, target) -> void:
	if not Effects.card_fx_on() or not (attacker is Enemy) or not (target is Merc):
		return
	if not b.fences.is_empty():
		for entry in b._lasting_with("lasting_fort_cut"):
			b._lfx(entry["card"], entry["owner"], [attacker])
	for entry in b._lasting_with("lasting_proxy_vow", target):
		var living: Array[Merc] = b._living_mercs()
		var meant = b._taunt_cover(b._aimed_target(attacker, living), living)
		if meant != null and meant != target and absi(living.find(meant) - living.find(target)) == 1:
			b._lfx(entry["card"], target, [meant])



static func on_parry(b, target, attacker) -> void:
	if not Effects.card_fx_on() or not (target is Merc):
		return
	for entry in b._lasting_with("lasting_parry_keep", target):
		b._lfx(entry["card"], target, [attacker])



static func on_reload(b, engine: Dictionary) -> void:
	if not Effects.card_fx_on():
		return
	var at: int = b.engines.find(engine)
	var view = b.siege_views[at] if at >= 0 and at < b.siege_views.size() and is_instance_valid(b.siege_views[at]) else null
	for entry in b._lasting_with("lasting_fast_reload"):
		b._lfx(entry["card"], entry["owner"], [view] if view != null else [])



static func turn_start(b) -> void:
	if not Effects.card_fx_on():
		return
	for entry in b._lasting_with("lasting_keep_block"):
		if entry["owner"].block > 0:
			b._lfx(entry["card"], entry["owner"])





static func draw_shape(e: Effects, shape: Dictionary, p: float, color: Color) -> bool:
	match shape["kind"]:
		"lf_fang":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"]
			var close:= minf(p * 3.0, 1.0)
			for side in [-1.0, 1.0]:
				var y: float = at.y + side * s * (1.0 - close * 0.7)
				var pts:= PackedVector2Array()
				for k in 4:
					pts.append(Vector2(at.x - s + k * s * 0.66, y))
					pts.append(Vector2(at.x - s * 0.67 + k * s * 0.66, y - side * s * 0.8))
				pts.append(Vector2(at.x + s * 1.0, y))
				e.draw_colored_polygon(PackedVector2Array([Vector2(at.x - s, y), Vector2(at.x + s, y), Vector2(at.x + s, y + side * s * 0.25), Vector2(at.x - s, y + side * s * 0.25)]), color)
				e.draw_polyline(pts, color, 3.0, true)
				for k in 3:
					var tip:= Vector2(at.x - s * 0.67 + k * s * 0.66, y - side * s * 0.8)
					e.draw_colored_polygon(PackedVector2Array([Vector2(tip.x - s * 0.25, y), Vector2(tip.x + s * 0.25, y), tip]), color)
		"lf_eye":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"]
			var open:= sin(minf(p * 1.4, 1.0) * PI) * 0.6 + 0.4
			var spots: Array = [at + Vector2(-s * 0.9, 0), at + Vector2(s * 0.9, 0)] if shape.get("pair", false) else [at]
			for spot in spots:
				e.draw_set_transform(spot, 0.0, Vector2(1.0, 0.45 * open))
				e.draw_circle(Vector2.ZERO, s, Color(color, color.a * 0.5))
				e.draw_circle(Vector2.ZERO, s * 0.55, color)
				e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				e.draw_circle(spot, s * 0.2, Color(1, 1, 1, color.a))
		"lf_drum":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"] * (1.0 + 0.15 * absf(sin(p * PI * 3.0)))
			e.draw_rect(Rect2(at - Vector2(s, s * 0.7), Vector2(s * 2.0, s * 1.4)), color)
			e.draw_set_transform(at - Vector2(0, s * 0.7), 0.0, Vector2(1.0, 0.35))
			e.draw_circle(Vector2.ZERO, s, Color(0.95, 0.88, 0.7, color.a))
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			e.draw_rect(Rect2(at - Vector2(s, s * 0.7), Vector2(s * 2.0, s * 1.4)), Color(0.3, 0.15, 0.08, color.a), false, 2.0)
			e.draw_line(at + Vector2(s * 0.4, -s * 2.2), at + Vector2(s * 0.1, -s * 0.8), Color(0.5, 0.35, 0.2, color.a), 3.0, true)
		"lf_flag_drop":

			var base: Vector2 = shape["to"]
			var fall:= minf(p * 3.0, 1.0)
			var h: float = shape["height"]
			var foot:= base - Vector2(0, 160.0 * (1.0 - fall * fall))
			var top:= foot - Vector2(0, h)
			e.draw_line(foot, top, Color(0.45, 0.32, 0.2, color.a), 4.0, true)
			var wave:= sin(p * 14.0) * 3.0
			e.draw_colored_polygon(PackedVector2Array([top + Vector2(0, 4), top + Vector2(-42, 6 + wave), top + Vector2(-34, 18 + wave), top + Vector2(-44, 30 + wave),
				top + Vector2(-20, 26), top + Vector2(-14, 34 + wave), top + Vector2(0, 32)]), color)
		"lf_bigflag":

			var at: Vector2 = shape["to"]
			var w: float = shape["width"]
			var rise:= minf(p * 3.0, 1.0)
			var foot:= at
			var top:= at - Vector2(0, float(shape.get("height", 120.0)) * rise)
			e.draw_line(foot, top, Color(0.45, 0.32, 0.2, color.a), 6.0, true)
			var upper:= PackedVector2Array()
			var lower:= PackedVector2Array()
			for k in 9:
				var x:= w * k / 8.0
				var wave:= sin(p * 12.0 + k * 0.8) * (3.0 + k * 0.8)
				upper.append(top + Vector2(x, 4.0 + wave))
				lower.append(top + Vector2(x, 4.0 + w * 0.45 + wave))
			lower.reverse()
			e.draw_colored_polygon(upper + lower, color)
			e.draw_circle(top, 5.0, Color(GOLD, color.a))
		"lf_quiver":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"]
			var pts:= PackedVector2Array([at + Vector2(-s * 0.4, -s), at + Vector2(s * 0.4, -s * 1.1), at + Vector2(s * 0.7, s), at + Vector2(-s * 0.1, s * 1.1)])
			e.draw_colored_polygon(pts, Color(0.5, 0.32, 0.18, color.a))
			e.draw_polyline(pts + PackedVector2Array([pts[0]]), color, 3.0, true)
			for k in 3:
				e.draw_line(at + Vector2(-s * 0.3 + k * s * 0.3, -s), at + Vector2(-s * 0.5 + k * s * 0.3, -s * 1.7), Color(0.95, 0.95, 0.9, color.a), 2.0, true)
		"lf_spear":

			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var reach:= minf(p * 4.0, 1.0)
			var tip:= from.lerp(to, reach)
			var way:= (to - from).normalized()
			e.draw_line(from, tip, Color(0.55, 0.4, 0.25, color.a), shape.get("width", 3.0), true)
			e.draw_colored_polygon(PackedVector2Array([tip + way * 16.0, tip + way.orthogonal() * 5.0, tip - way.orthogonal() * 5.0]), color)
		"lf_knife":

			var q:= minf(p * 1.6, 1.0)
			var at: Vector2 = shape["from"].lerp(shape["to"], q)
			var way:= Vector2.RIGHT.rotated(q * TAU * 2.0 if q < 1.0 else (shape["to"] - shape["from"]).angle())
			e.draw_line(at - way * 10.0, at + way * 4.0, Color(0.4, 0.3, 0.2, color.a), 3.0, true)
			e.draw_colored_polygon(PackedVector2Array([at + way * 4.0, at + way * 16.0 + way.orthogonal() * 2.0, at + way * 4.0 + way.orthogonal() * 4.0]), color)
		"lf_card":

			var q:= minf(p * 1.4, 1.0)
			var at: Vector2 = shape["from"].lerp(shape["to"], q)
			var angle: float = shape.get("spin", 0.0) * q * PI
			e.draw_set_transform(at, angle, Vector2.ONE)
			e.draw_rect(Rect2(-8, -11, 16, 22), color)
			e.draw_rect(Rect2(-8, -11, 16, 22), Color(0.35, 0.25, 0.15, color.a), false, 1.5)
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lf_chain":

			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var reach:= minf(p * 3.0, 1.0)
			var n:= maxi(int(from.distance_to(to) / 16.0), 2)
			for k in int(n * reach) + 1:
				var at:= from.lerp(to, float(k) / n)
				e.draw_set_transform(at, (to - from).angle(), Vector2(1.0, 0.55) if k % 2 == 0 else Vector2(1.0, 0.25))
				e.draw_arc(Vector2.ZERO, 7.0, 0.0, TAU, 12, color, 2.5, true)
				e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lf_scaffold":

			var rect: Rect2 = shape["rect"]
			var up:= minf(p * 3.0, 1.0)
			var box:= Rect2(Vector2(rect.position.x, rect.end.y - rect.size.y * up), Vector2(rect.size.x, rect.size.y * up))
			e.draw_rect(box, color, false, 3.0)
			e.draw_line(box.position, box.end, Color(color, color.a * 0.8), 2.0, true)
			e.draw_line(Vector2(box.end.x, box.position.y), Vector2(box.position.x, box.end.y), Color(color, color.a * 0.8), 2.0, true)
			var y:= box.end.y - 30.0
			while y > box.position.y:
				e.draw_line(Vector2(box.position.x, y), Vector2(box.end.x, y), color, 2.0)
				y -= 30.0
		"lf_hammer":

			var at: Vector2 = shape["to"]
			var angle:= lerpf(-1.2, 0.3, minf(p * 2.5, 1.0))
			var head:= at + Vector2(cos(angle - PI * 0.5), sin(angle - PI * 0.5)) * -22.0
			e.draw_line(at + Vector2(0, -2), head, Color(0.45, 0.32, 0.2, color.a), 3.0, true)
			e.draw_set_transform(head, angle, Vector2.ONE)
			e.draw_rect(Rect2(-9, -5, 18, 10), color)
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lf_tower":

			var base: Vector2 = shape["to"]
			var h: float = shape["height"] * minf(p * 2.5, 1.0)
			var w:= 46.0
			var top:= base - Vector2(0, h)
			e.draw_line(base + Vector2(-w * 0.5, 0), top + Vector2(-w * 0.35, 0), color, 4.0, true)
			e.draw_line(base + Vector2(w * 0.5, 0), top + Vector2(w * 0.35, 0), color, 4.0, true)
			var y:= base.y - 26.0
			while y > top.y + 6.0:
				var q:= (base.y - y) / maxf(h, 1.0)
				e.draw_line(Vector2(base.x - w * (0.5 - 0.15 * q), y), Vector2(base.x + w * (0.5 - 0.15 * q), y), color.darkened(0.2), 3.0, true)
				y -= 26.0
			if h > 30.0:
				e.draw_rect(Rect2(top + Vector2(-w * 0.55, -16), Vector2(w * 1.1, 16)), color.lightened(0.1))
				e.draw_rect(Rect2(top + Vector2(-w * 0.55, -16), Vector2(w * 1.1, 16)), Color(0.3, 0.2, 0.12, color.a), false, 2.0)
		"lf_parapet":

			var at: Vector2 = shape["to"]
			var w: float = shape["width"]
			var drop:= minf(p * 5.0, 1.0)
			var y: float = at.y - 26.0 * (1.0 - drop)
			var pts:= PackedVector2Array([Vector2(at.x - w * 0.5, y + 6)])
			for k in 5:
				var x0: float = at.x - w * 0.5 + w * k / 5.0
				pts.append(Vector2(x0, y - 22))
				pts.append(Vector2(x0 + w * 0.1, y - 22))
				pts.append(Vector2(x0 + w * 0.1, y - 12))
				pts.append(Vector2(x0 + w * 0.2, y - 12))
			pts.append(Vector2(at.x + w * 0.5, y - 22))
			pts.append(Vector2(at.x + w * 0.5, y + 6))
			e.draw_colored_polygon(pts, color)
			e.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.3, 0.28, 0.26, color.a), 2.0, true)
		"lf_castle":

			var base: Vector2 = shape["from"]
			var h: float = shape["height"]
			var rise:= minf(p * 2.5, 1.0)
			var tilt:= clampf((p - 0.4) / 0.5, 0.0, 1.0)
			var reach: float = shape["to"].x - base.x
			var angle:= tilt * tilt * PI * 0.5 * signf(reach if reach != 0.0 else 1.0)
			e.draw_set_transform(base, angle, Vector2(1.0, rise))
			var w:= 70.0
			var body:= PackedVector2Array([Vector2(-w * 0.5, 0), Vector2(-w * 0.5, -h * 0.6), Vector2(-w * 0.5, -h * 0.75), Vector2(-w * 0.32, -h * 0.75),
				Vector2(-w * 0.32, -h * 0.65), Vector2(-w * 0.12, -h * 0.65), Vector2(-w * 0.12, -h), Vector2(w * 0.12, -h), Vector2(w * 0.12, -h * 0.65),
				Vector2(w * 0.32, -h * 0.65), Vector2(w * 0.32, -h * 0.75), Vector2(w * 0.5, -h * 0.75), Vector2(w * 0.5, 0)])
			e.draw_colored_polygon(body, color)
			e.draw_polyline(body + PackedVector2Array([body[0]]), Color(0.9, 0.85, 0.75, color.a), 2.5, true)
			e.draw_rect(Rect2(-6, -h * 0.85, 12, 14), Color(1.0, 0.75, 0.3, color.a))
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lf_keg":

			var q:= minf(p * 1.4, 1.0)
			var at: Vector2 = shape["from"].lerp(shape["to"], 1.0 - (1.0 - q) * (1.0 - q))
			var s: float = shape["size"]
			var spin: float = q * TAU * 1.5
			e.draw_circle(at, s, color)
			for k in 2:
				var way:= Vector2.RIGHT.rotated(spin + PI * k)
				e.draw_line(at - way * s, at + way * s, Color(0.25, 0.15, 0.08, color.a), 2.0, true)
			e.draw_arc(at, s, 0.0, TAU, 16, Color(0.25, 0.15, 0.08, color.a), 2.0, true)
			if q >= 1.0:
				e.draw_line(at + Vector2(0, -s), at + Vector2(4, -s - 10), Color(0.4, 0.3, 0.2, color.a), 2.0, true)
				e.draw_circle(at + Vector2(4, -s - 10), 3.0 + sin(p * 40.0) * 1.5, Color(1.0, 0.75, 0.25, color.a))
		"lf_rut":

			var at: Vector2 = shape["to"]
			var w: float = shape["width"] * minf(p * 3.0, 1.0)
			for k in 2:
				var y:= at.y - 4.0 + k * 9.0
				e.draw_line(Vector2(at.x - w * 0.5, y), Vector2(at.x + w * 0.5, y), color, 4.0, true)
		"lf_hand":

			var from: Vector2 = shape["from"]
			var reach:= minf(p * 2.2, 1.0)
			var at: Vector2 = from.lerp(shape["to"], reach)
			var way:= (Vector2(shape["to"]) - from).normalized()
			var side:= way.orthogonal()
			e.draw_line(from, at, color, 8.0, true)
			e.draw_circle(at, 9.0, color)
			for k in 4:
				var finger_way:= way.rotated(-0.6 + k * 0.4)
				e.draw_line(at, at + finger_way * (14.0 + (k % 2) * 4.0), color, 4.0, true)
			e.draw_line(at, at - side * 12.0 + way * 4.0, color, 4.0, true)
		"lf_disc":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"]
			e.draw_circle(at, s, color)
			e.draw_circle(at + Vector2(s * 2.0 * (1.0 - minf(p * 2.0, 1.0)) + s * 0.2, 0), s * 1.02, Color(0.08, 0.04, 0.12, color.a))
		"lf_shield_fall":

			var q:= minf(p * 3.0, 1.0)
			var c: Vector2 = shape["from"].lerp(shape["to"], q * q)
			var r: float = shape["size"]
			var outline:= PackedVector2Array([c + Vector2(-r * 0.75, -r), c + Vector2(r * 0.75, -r), c + Vector2(r * 0.75, r * 0.2),
				c + Vector2(0, r), c + Vector2(-r * 0.75, r * 0.2), c + Vector2(-r * 0.75, -r)])
			e.draw_colored_polygon(outline, color)
			e.draw_polyline(outline, Color(0.7, 0.75, 0.85, color.a), 2.0, true)
		"lf_bird":

			var angle:= p * TAU * 0.9
			var at: Vector2 = shape["to"] + Vector2(cos(angle) * shape["radius"], sin(angle) * shape["radius"] * 0.35)
			var s: float = shape["size"]
			var flap:= sin(p * 30.0) * 0.3
			var wings:= PackedVector2Array([at + Vector2(-s, -s * (0.3 + flap)), at + Vector2(-s * 0.4, -s * 0.05), at, at + Vector2(s * 0.4, -s * 0.05),
				at + Vector2(s, -s * (0.3 + flap))])
			e.draw_polyline(wings, Color(0.95, 0.88, 0.7, color.a * 0.8), 7.0, true)
			e.draw_polyline(wings, color, 4.0, true)
			e.draw_circle(at, 3.5, color)
		"lf_mask":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"] * (0.8 + 0.2 * minf(p * 4.0, 1.0))
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(-s * 0.55, -s * 0.6), at + Vector2(-s * 0.75, -s * 1.3), at + Vector2(-s * 0.25, -s * 0.8)]), color)
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(s * 0.55, -s * 0.6), at + Vector2(s * 0.75, -s * 1.3), at + Vector2(s * 0.25, -s * 0.8)]), color)
			e.draw_circle(at, s * 0.8, color)
			var dark:= Color(0.08, 0.02, 0.02, color.a)
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(-s * 0.5, -s * 0.2), at + Vector2(-s * 0.12, -s * 0.05), at + Vector2(-s * 0.45, s * 0.05)]), Color(1.0, 0.85, 0.3, color.a))
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(s * 0.5, -s * 0.2), at + Vector2(s * 0.12, -s * 0.05), at + Vector2(s * 0.45, s * 0.05)]), Color(1.0, 0.85, 0.3, color.a))
			e.draw_arc(at + Vector2(0, s * 0.55), s * 0.35, PI * 1.1, PI * 1.9, 10, dark, 3.0, true)
		"lf_swamp":

			var at: Vector2 = shape["to"]
			var w: float = shape["width"] * 0.5 * minf(p * 3.0, 1.0)
			e.draw_set_transform(at, 0.0, Vector2(1.0, 0.25))
			e.draw_circle(Vector2.ZERO, maxf(w, 1.0), color)
			e.draw_arc(Vector2.ZERO, maxf(w, 1.0), 0.0, TAU, 24, Color(0.8, 0.5, 0.9, color.a), 3.0, true)
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lf_bloom":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"] * minf(p * 4.0, 1.0)
			for k in 5:
				e.draw_circle(at + Vector2.UP.rotated(TAU * k / 5.0) * s * 0.6, s * 0.45, color)
			e.draw_circle(at, s * 0.35, Color(1.0, 0.95, 0.6, color.a))
		"lf_slide":

			var at: Vector2 = shape["from"].lerp(shape["to"], minf(p * 1.8, 1.0))
			e.draw_set_transform(at, 0.0, Vector2(1.0, 0.35))
			e.draw_circle(Vector2.ZERO, 24.0, Color(color, color.a * 0.6))
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for side in [-1.0, 1.0]:
				var pts:= PackedVector2Array()
				for k in 4:
					pts.append(at + Vector2(side * 14.0, -18.0 + k * 10.0))
					pts.append(at + Vector2(side * 6.0, -13.0 + k * 10.0))
				e.draw_polyline(pts, color, 3.0, true)
		_:
			return false
	return true
