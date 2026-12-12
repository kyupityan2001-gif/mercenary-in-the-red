class_name NecroFx
extends RefCounted














const BONE:= Color(0.93, 0.9, 0.78)
const SOUL:= Color(0.62, 0.88, 1.0)
const DARK:= Color(0.2, 0.08, 0.3, 0.7)
const PURPLE:= Color(0.66, 0.4, 0.95)
const MIST:= Color(0.5, 0.66, 0.42, 0.55)
const GRAVE:= Color(0.72, 0.82, 0.9, 0.5)
const BLOOD:= Color(0.85, 0.15, 0.2)
const DUST:= Color(0.62, 0.58, 0.5, 0.5)
const EYE_DARK:= Color(0.08, 0.02, 0.1)



static func wisp(e: Effects, from: Vector2, to: Vector2, color: Color, life: float, delay: float, lift: float = 30.0, size: float = 7.0) -> void:
	e._add({ "kind": "nf_wisp", "from": from, "to": to, "color": color, "life": life, "delay": delay, "lift": lift, "size": size })



static func bone(e: Effects, from: Vector2, to: Vector2, life: float, delay: float, size: float = 14.0, spin: float = 1.0, color: Color = BONE) -> void:
	e._add({ "kind": "nf_bone", "from": from, "to": to, "color": color, "life": life, "delay": delay, "size": size, "spin": spin,
		"angle": Effects.rng.randf_range(0.0, PI) })



static func skull(e: Effects, at: Vector2, size: float, color: Color, life: float, delay: float) -> void:
	e._add({ "kind": "nf_skull", "to": at, "size": size, "color": color, "life": life, "delay": delay })



static func claw(e: Effects, at: Vector2, height: float, color: Color, life: float, delay: float, width: float = 26.0) -> void:
	e._add({ "kind": "nf_claw", "to": at, "height": height, "color": color, "life": life, "delay": delay, "width": width })



static func crumble_at(e: Effects, r: Rect2, d: float) -> void:
	var c:= r.get_center()
	var feet:= Vector2(c.x, r.end.y - 8.0)
	for k in 3:
		e._add({ "kind": "dust", "to": feet + Vector2(-26.0 + 26.0 * k, 0), "radius": 16.0, "color": DUST, "life": 0.4, "delay": d + Effects.t(0.02 * k) })
	for k in 3:
		var side:= -1.0 if k % 2 == 0 else 1.0
		bone(e, c + Vector2(0, -10), feet + Vector2(side * (24.0 + 18.0 * k), -4.0), 0.4, d, 12.0, side)



static func corpse_rise_at(e: Effects, r: Rect2, d: float, big: bool = true) -> void:
	var feet:= Vector2(r.get_center().x, r.end.y - 6.0)
	for k in (3 if big else 2):
		claw(e, feet + Vector2(-28.0 + 28.0 * k, 0), r.size.y * 0.45, BONE, 0.45, d + Effects.t(0.05 * k), 22.0)
	for k in 3:
		e._add({ "kind": "puff", "to": feet + Vector2(-24.0 + 24.0 * k, -10.0), "radius": 16.0, "rise": 40.0, "color": MIST, "life": 0.45, "delay": d + Effects.t(0.04 * k) })



static func rise_at(e: Effects, r: Rect2, d: float) -> void:
	var c:= r.get_center()
	var feet:= Vector2(c.x, r.end.y - 8.0)
	e._add({ "kind": "ripple", "to": feet, "radius": r.size.x * 0.7, "color": SOUL, "width": 2.0, "life": 0.4, "delay": d })
	for k in 4:
		var side:= -1.0 if k % 2 == 0 else 1.0
		bone(e, feet + Vector2(side * (40.0 + 10.0 * k), -6.0), c + Vector2(0, -8.0 * k), 0.3, d + Effects.t(0.03 * k), 11.0, -side)
	e._add({ "kind": "glow", "to": c, "radius": r.size.x * 0.35, "color": Color(SOUL, 0.35), "life": 0.25, "delay": d + Effects.t(0.22) })



static func _rect_opt(opts: Dictionary, key: String, fallback: Rect2) -> Rect2:
	var got = opts.get(key, null)
	if got is Rect2 and (got as Rect2).size != Vector2.ZERO:
		return got
	return fallback



static func card_trick(e: Effects, kind: String, views: Array, opts: Dictionary, d: float) -> void:
	var t:= func(s: float) -> float: return Effects.t(s)
	var u:= e._rect_of(views[0])
	var uc:= u.get_center()
	var to_view = opts.get("to", null)
	var tr:= e._rect_of(to_view) if to_view != null and (not (to_view is Object) or is_instance_valid(to_view)) else Rect2()
	if tr.size == Vector2.ZERO:
		tr = u
		to_view = views[0]
	var tc:= tr.get_center()
	var side:= 1.0 if tc.x >= uc.x else -1.0
	var top:= Vector2(tc.x, tr.position.y)
	var feet:= Vector2(tc.x, tr.end.y - 6.0)
	var uhead:= Vector2(uc.x, u.position.y + u.size.y * 0.15)
	var ufeet:= Vector2(uc.x, u.end.y - 6.0)
	var targets:= e._views_in(opts, "targets", [to_view])
	var foes:= e._views_in(opts, "foes", targets)
	var allies:= e._views_in(opts, "allies", [views[0]])
	var bones:= e._views_in(opts, "bones", [])
	var picked_list:= e._views_in(opts, "ally", [])
	var picked = picked_list[0] if not picked_list.is_empty() else views[0]
	var pr:= e._rect_of(picked)
	var pc:= pr.get_center()
	var necro_list:= e._views_in(opts, "necro", [])
	var necro_r:= e._rect_of(necro_list[0]) if not necro_list.is_empty() else u
	var killed: bool = opts.get("killed", false)
	var n:= clampi(int(opts.get("n", 1)), 1, 8)
	var row:= allies.duplicate()
	row.sort_custom(func(a, b): return e._rect_of(a).position.x < e._rect_of(b).position.x)
	var front_r: Rect2 = e._rect_of(row[row.size() - 1]) if not row.is_empty() else u

	var crumbled:= _rect_opt(opts, "crumbled", Rect2(u.position - Vector2(u.size.x * 0.9, 0), u.size))
	var cc:= crumbled.get_center()
	var corpse:= _rect_opt(opts, "corpse", Rect2(front_r.position + Vector2(front_r.size.x * 1.05, front_r.size.y * 0.25), front_r.size * Vector2(0.8, 0.75)))
	var ccx:= corpse.get_center()
	match kind:

		"c_necro_bone_bolt":

			bone(e, uc + Vector2(side * u.size.x * 0.3, -10), tc, 0.22, d, 16.0, side * 1.5)
			e._burst("shard", tc, BONE, 6, 36.0, 0.25, d + t.call(0.2))
			e.sound("fx_bone", 1.25, d + t.call(0.2))
		"c_necro_hex":

			e._add({ "kind": "spiral", "to": tc, "width": tr.size.x * 0.9, "height": tr.size.y * 0.7, "color": Color(PURPLE, 0.8), "life": 0.4, "delay": d })
			e._add({ "kind": "ripple", "to": feet, "radius": tr.size.x * 0.7, "color": PURPLE, "width": 2.0, "life": 0.35, "delay": d })
			skull(e, top + Vector2(0, -14), 16.0, Color(PURPLE.lightened(0.3), 0.95), 0.3, d + t.call(0.18))
			e.sound("fx_soul", 0.7, d)
		"c_necro_shroud":

			e._add({ "kind": "veil", "rect": u.grow(6), "color": Color(DARK, 0.45), "life": 0.4, "delay": d })
			for k in 3:
				wisp(e, ufeet + Vector2(-24.0 + 24.0 * k, 0), uhead + Vector2(-16.0 + 16.0 * k, -10), SOUL, 0.35, d + t.call(0.05 + 0.04 * k), 10.0, 5.0)
			e.sound("fx_soul", 0.7, d)
		"c_necro_bone_burst":

			for k in 4:
				bone(e, cc + Vector2(0, -10.0 * k), tc + Vector2(Effects.rng.randf_range(-14, 14), Effects.rng.randf_range(-20, 20)), 0.22, d + t.call(0.03 * k), 15.0, 2.0)
			e._add({ "kind": "crack", "to": tc, "radius": tr.size.x * 0.45, "color": Color(BONE, 0.9), "life": 0.3, "delay": d + t.call(0.2) })
			e._burst("shard", tc, BONE, 10, 60.0, 0.28, d + t.call(0.22))
			e.sound("fx_bone", 0.8, d + t.call(0.2))
		"c_necro_bone_wall":

			var wall_at:= Vector2(front_r.end.x + 14.0, front_r.end.y - 4.0)
			e._add({ "kind": "wall", "to": wall_at, "width": 26.0, "height": front_r.size.y * 0.75, "color": Color(BONE.darkened(0.15), 0.9), "life": 0.45, "delay": d })
			e._burst("shard", wall_at + Vector2(0, -front_r.size.y * 0.3), BONE, 6, 34.0, 0.25, d + t.call(0.12))
			e.sound("fx_bone", 0.7, d)
		"c_necro_whisper":

			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				wisp(e, uhead, r.get_center(), Color(PURPLE, 0.85), 0.3, d + t.call(0.03 * i), 40.0, 6.0)
				skull(e, Vector2(r.get_center().x, r.position.y - 12.0), 15.0, Color(PURPLE.lightened(0.35), 0.9), 0.22, d + t.call(0.26 + 0.02 * i))
			e._add({ "kind": "glow", "to": uhead, "radius": 14.0, "color": Color(PURPLE, 0.5), "life": 0.3, "delay": d })
			e.sound("fx_wail", 1.15, d)
		"c_necro_soul_sip":

			for k in 4:
				wisp(e, tc + Vector2(Effects.rng.randf_range(-16, 16), Effects.rng.randf_range(-24, 10)), uc, SOUL, 0.3, d + t.call(0.15 + 0.04 * k), 36.0, 6.0)
			e._add({ "kind": "glow", "to": uc, "radius": 20.0, "color": Color(SOUL, 0.4), "life": 0.2, "delay": d + t.call(0.4) })
			e.sound("fx_soul", 1.1, d + t.call(0.15))
		"c_necro_corpse_storm":

			e._add({ "kind": "puff", "to": cc, "radius": 18.0, "rise": 30.0, "color": DUST, "life": 0.3, "delay": d })
			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				for k in 2:
					bone(e, Vector2(r.get_center().x - 30.0 + 60.0 * k, r.position.y - 90.0), r.get_center() + Vector2(-12.0 + 24.0 * k, 0), 0.25, d + t.call(0.08 + 0.03 * i + 0.04 * k), 13.0, 2.0)
				e._burst("shard", r.get_center(), BONE, 5, 34.0, 0.18, d + t.call(0.3 + 0.02 * i))
			e.sound("fx_bone", 0.75, d + t.call(0.3))
		"c_necro_dead_king":

			e._add({ "kind": "dim", "color": Color(0.06, 0.0, 0.1, 0.35), "life": 0.35, "delay": d })
			skull(e, uhead + Vector2(0, -26), 30.0, Color(PURPLE.lightened(0.4), 0.95), 0.45, d)
			e._pop_ring(uhead + Vector2(0, -26), PURPLE, 44.0, d + t.call(0.1), 0.35)
			for i in mini(bones.size(), 5):
				var r:= e._rect_of(bones[i])
				e._add({ "kind": "ripple", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": r.size.x * 0.6, "color": PURPLE, "width": 2.5, "life": 0.3, "delay": d + t.call(0.12 + 0.03 * i) })
			e.sound("fx_wail", 0.75, d)

		"c_necro_dead_march":

			var marchers: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(marchers.size(), 5):
				var r:= e._rect_of(marchers[i])
				e._add({ "kind": "dust", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": 16.0, "color": DUST, "life": 0.3, "delay": d + t.call(0.05 * i) })
				e._add({ "kind": "streak", "from": r.get_center() - Vector2(40, 0), "to": r.get_center() + Vector2(30, 0), "color": Color(BONE, 0.6), "width": 3.0, "life": 0.25, "delay": d + t.call(0.05 * i) })
			e._burst("shard", tc, BONE, 6, 40.0, 0.25, d + t.call(0.28))
			e.sound("fx_bone", 0.9, d)
		"c_necro_death_mark":

			skull(e, top + Vector2(0, -16), 22.0, Color(PURPLE.lightened(0.3), 0.95), 0.4, d)
			e._pop_ring(top + Vector2(0, -16), PURPLE, 30.0, d + t.call(0.08), 0.3)
			e.sound("fx_soul", 0.6, d)
		"c_necro_grave_chill":

			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				for k in 2:
					e._add({ "kind": "puff", "to": Vector2(r.position.x + r.size.x * (0.3 + 0.4 * k), r.end.y - 10.0), "radius": 14.0, "rise": 16.0, "color": GRAVE, "life": 0.4, "delay": d + t.call(0.04 * i) })
				e._burst("spark", r.get_center(), Color(0.85, 0.95, 1.0), 4, 26.0, 0.2, d + t.call(0.2 + 0.04 * i))
			e._add({ "kind": "puff", "to": ufeet, "radius": 14.0, "rise": 10.0, "color": GRAVE, "life": 0.3, "delay": d })
			e.sound("fx_soul", 0.6, d)
		"c_necro_deepen":

			e._add({ "kind": "spiral", "to": tc, "width": tr.size.x * 1.0, "height": tr.size.y * 0.8, "color": Color(PURPLE, 0.85), "life": 0.35, "delay": d })
			e._add({ "kind": "crack", "to": tc, "radius": tr.size.x * 0.35, "color": Color(PURPLE.lightened(0.4), 0.9), "life": 0.25, "delay": d + t.call(0.22) })
			e.sound("fx_wail", 1.25, d)
		"c_necro_dead_line":

			var line_bones: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(line_bones.size(), 5):
				var r:= e._rect_of(line_bones[i])
				e._add({ "kind": "ripple", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": r.size.x * 0.6, "color": BONE, "width": 2.5, "life": 0.3, "delay": d + t.call(0.05 * i) })
				e._burst("spark", Vector2(r.get_center().x, r.end.y - 10.0), BONE, 4, 30.0, 0.2, d + t.call(0.05 * i + 0.08))
			e.sound("fx_bone", 1.0, d)
		"c_necro_carve":

			for k in 3:
				e._slash(pc + Vector2(-14.0 + 14.0 * k, 0), PI * 0.4, pr.size.y * 0.35, Color(1.0, 0.8, 0.45), 3.0, 0.25, d + t.call(0.06 * k))
			e._burst("spark", pc, Color(1.0, 0.85, 0.5), 6, 30.0, 0.2, d + t.call(0.2))
			e.sound("fx_bone", 1.4, d)
		"c_necro_final_curse":

			if killed:
				skull(e, tc, 34.0, Color(PURPLE.lightened(0.4), 0.95), 0.45, d + t.call(0.05))
				for k in 3:
					e._add({ "kind": "puff", "to": tc + Vector2(-24.0 + 24.0 * k, 10.0), "radius": 16.0, "rise": 36.0, "color": DARK, "life": 0.4, "delay": d + t.call(0.1) })
			else:
				e._add({ "kind": "mark", "from": top + Vector2(0, -60), "to": top + Vector2(0, -10), "color": Color(PURPLE, 0.9), "life": 0.35, "delay": d })
			e._pop_ring(tc, PURPLE, 34.0, d, 0.3)
			e.sound("fx_wail", 0.9, d)
		"c_necro_undying":

			e._add({ "kind": "glow", "to": uc, "radius": u.size.x * 0.4, "color": Color(SOUL, 0.3), "life": 0.4, "delay": d })
			for k in 4:
				wisp(e, ufeet + Vector2(-24.0 + 16.0 * k, 0), uhead + Vector2(-24.0 + 16.0 * k, -30), SOUL, 0.35, d + t.call(0.04 * k), 6.0, 5.0)
			e._pop_ring(uc, SOUL, 40.0, d + t.call(0.1), 0.3)
			e.sound("fx_soul", 0.8, d)
		"c_necro_bone_order":

			var orderers: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(orderers.size(), 5):
				var r:= e._rect_of(orderers[i])
				e._flash_rect(r, Color(BONE, 0.3), 0.15, d + t.call(0.05 * i))
				bone(e, r.get_center(), tc + Vector2(0, -10.0 + 8.0 * i), 0.22, d + t.call(0.05 * i), 13.0, 2.0)
			e._burst("shard", tc, BONE, 6, 36.0, 0.2, d + t.call(0.3))
			e.sound("fx_bone", 1.1, d + t.call(0.2))
		"c_necro_rebuild":

			for k in 5:
				var way:= Vector2.RIGHT.rotated(TAU * k / 5.0)
				bone(e, pc + way * 70.0, pc + way * 12.0, 0.25, d + t.call(0.03 * k), 11.0, 1.0)
			e._add({ "kind": "shield", "to": pc, "radius": pr.size.y * 0.35, "color": BONE, "width": 4.0, "life": 0.3, "delay": d + t.call(0.2) })
			e.sound("fx_bone", 1.2, d)

		"c_necro_shave":

			for k in 3:
				e._slash(pc + Vector2(0, -20.0 + 20.0 * k), PI * 0.1, pr.size.x * 0.6, Color(BLOOD, 0.8), 3.0, 0.2, d + t.call(0.05 * k))
			for k in 4:
				bone(e, pc + Vector2(-10.0 + 7.0 * k, 0), Vector2(pc.x - 30.0 + 20.0 * k, pr.end.y - 6.0), 0.3, d + t.call(0.12 + 0.03 * k), 10.0, 1.5)
			e.sound("fx_bone", 0.9, d)
		"c_necro_corpse_gather":

			claw(e, ufeet + Vector2(side * 30.0, 0), u.size.y * 0.3, BONE, 0.4, d, 18.0)
			for k in 3:
				e._add({ "kind": "puff", "to": ufeet + Vector2(-20.0 + 20.0 * k, -8.0), "radius": 12.0, "rise": 30.0, "color": MIST, "life": 0.4, "delay": d + t.call(0.03 * k) })
			e.sound("fx_soul", 0.6, d)
		"c_necro_corpse_shield":

			e._add({ "kind": "wall", "to": Vector2(corpse.end.x + 10.0, corpse.end.y - 4.0), "width": 22.0, "height": corpse.size.y * 0.8, "color": Color(0.45, 0.5, 0.38, 0.85), "life": 0.45, "delay": d })
			e._add({ "kind": "shield", "to": ccx, "radius": corpse.size.y * 0.4, "color": Color(0.75, 0.85, 0.6), "width": 4.0, "life": 0.35, "delay": d + t.call(0.1) })
			e.sound("fx_bone", 0.6, d)
		"c_necro_corpse_puppet":

			for k in 3:
				e._add({ "kind": "line", "from": uhead + Vector2(side * 10.0, 0), "to": Vector2(corpse.position.x + corpse.size.x * (0.25 + 0.25 * k), corpse.position.y), "color": Color(PURPLE, 0.75), "width": 1.5, "life": 0.3, "delay": d })
			for k in mini(n, 4):
				e._add({ "kind": "streak", "from": ccx, "to": tc + Vector2(0, -12.0 + 8.0 * k), "color": Color(0.7, 0.8, 0.55, 0.8), "width": 4.0, "life": 0.22, "delay": d + t.call(0.15 + 0.05 * k) })
			e._burst("shard", tc, Color(0.75, 0.8, 0.62), 6, 36.0, 0.2, d + t.call(0.35))
			e.sound("fx_bone", 1.0, d + t.call(0.15))
		"c_necro_rot_wall":

			var keep_c:= necro_r.get_center()
			e._add({ "kind": "wall", "to": Vector2(necro_r.end.x + 8.0, necro_r.end.y - 4.0), "width": 22.0, "height": necro_r.size.y * 0.7, "color": Color(0.42, 0.45, 0.32, 0.85), "life": 0.45, "delay": d })
			for k in 3:
				e._add({ "kind": "puff", "to": keep_c + Vector2(necro_r.size.x * 0.5, 10.0 - 15.0 * k), "radius": 12.0, "rise": 16.0, "color": MIST, "life": 0.35, "delay": d + t.call(0.08) })
			e.sound("fx_bone", 0.6, d)
		"c_necro_corpse_chain":

			e._flash_rect(corpse, Color(0.7, 0.9, 0.5, 0.5), 0.2, d)
			e._burst("shard", ccx, Color(0.75, 0.8, 0.62), 10, 60.0, 0.3, d)
			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				e._add({ "kind": "line", "from": ccx, "to": r.get_center(), "color": Color(0.6, 0.85, 0.45, 0.85), "width": 3.0, "life": 0.25, "delay": d + t.call(0.12 + 0.03 * i) })
				e._add({ "kind": "puff", "to": r.get_center(), "radius": 16.0, "rise": 20.0, "color": MIST, "life": 0.25, "delay": d + t.call(0.25 + 0.02 * i) })
			e.sound("fx_bone", 0.6, d)
			e._shake_at(d + t.call(0.25), 4.0, 0.12)
		"c_necro_reap":

			e._slash(tc, PI * 0.75 * side, tr.size.y * 0.9, Color(0.6, 0.4, 0.85), 5.0, 0.25, d)
			e._burst("spark", tc, PURPLE, 5, 30.0, 0.2, d + t.call(0.1))
			if killed:
				for k in 3:
					wisp(e, tc + Vector2(-10.0 + 10.0 * k, 0), uc, SOUL, 0.25, d + t.call(0.15 + 0.04 * k), 40.0, 6.0)
				e.sound("fx_soul", 1.1, d + t.call(0.15))
		"c_necro_bone_spear":

			e._add({ "kind": "line", "from": cc, "to": tc + Vector2(side * tr.size.x * 0.4, 0), "color": BONE, "width": 6.0, "life": 0.25, "delay": d })
			e._add({ "kind": "glow", "to": tc, "radius": 14.0, "color": Color(1, 1, 0.9, 0.7), "life": 0.15, "delay": d + t.call(0.12) })
			e._burst("shard", tc, BONE, 6, 40.0, 0.22, d + t.call(0.15))
			e.sound("fx_bone", 0.9, d + t.call(0.12))
		"c_necro_bone_blast":

			e._pop_ring(cc, BONE, 60.0, d, 0.3)
			e._burst("shard", cc, BONE, 10, 70.0, 0.3, d)
			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				bone(e, cc, r.get_center(), 0.25, d + t.call(0.05 + 0.03 * i), 13.0, 2.5)
				e._burst("shard", r.get_center(), BONE, 5, 34.0, 0.2, d + t.call(0.28 + 0.02 * i))
			e.sound("fx_bone", 0.7, d)
			e._shake_at(d + t.call(0.3), 4.0, 0.12)
		"c_necro_dead_shield":

			e._burst("shard", cc, BONE, 8, 50.0, 0.25, d)
			for i in mini(allies.size(), 6):
				var r:= e._rect_of(allies[i])
				e._add({ "kind": "shield", "to": r.get_center(), "radius": r.size.y * 0.3, "color": BONE, "width": 3.5, "life": 0.3, "delay": d + t.call(0.1 + 0.03 * i) })
			e.sound("fx_bone", 1.1, d + t.call(0.1))
		"c_necro_blood_altar":

			e._add({ "kind": "glow", "to": cc, "radius": 20.0, "color": Color(BLOOD, 0.5), "life": 0.3, "delay": d })
			for k in 4:
				wisp(e, cc + Vector2(-12.0 + 8.0 * k, 0), uc, Color(BLOOD.lightened(0.2), 0.9), 0.3, d + t.call(0.06 + 0.04 * k), 40.0, 5.0)
			e._pop_ring(uc, BLOOD, 30.0, d + t.call(0.35), 0.15)
			e.sound("fx_bone", 0.9, d)
		"c_necro_brand":

			e._add({ "kind": "ring", "to": pc, "radius": pr.size.x * 0.4, "color": Color(0.9, 0.3, 0.6), "width": 3.0, "life": 0.35, "delay": d, "shrink": true })
			skull(e, pc, 16.0, Color(0.95, 0.45, 0.65, 0.95), 0.35, d + t.call(0.08))
			e._burst("spark", pc, Color(1.0, 0.5, 0.6), 6, 30.0, 0.2, d + t.call(0.15))
			e.sound("fx_wail", 1.35, d)
		"c_necro_soul_vessel":

			for k in 5:
				var way:= Vector2.RIGHT.rotated(TAU * k / 5.0 - PI / 2)
				wisp(e, uc + way * 80.0, uc, SOUL, 0.3, d + t.call(0.03 * k), 10.0, 6.0)
			e._pop_ring(uc, SOUL, 30.0, d + t.call(0.3), 0.15)
			e.sound("fx_soul", 1.2, d)
		"c_necro_doom":

			e._add({ "kind": "dim", "color": Color(0.04, 0.0, 0.08, 0.35), "life": 0.4, "delay": d })
			skull(e, tc + Vector2(0, -tr.size.y * 0.1), 40.0, Color(PURPLE.lightened(0.45), 0.95), 0.5, d + t.call(0.05))
			e._add({ "kind": "ring", "to": tc, "radius": tr.size.x * 0.8, "color": PURPLE, "width": 4.0, "life": 0.35, "delay": d + t.call(0.1), "shrink": true })
			e._flash_rect(tr, Color(0.9, 0.85, 1.0, 0.4), 0.2, d + t.call(0.3))
			e.sound("fx_bell", 1.0, d)
		"c_necro_soul_storm":

			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				for k in 3:
					wisp(e, uhead + Vector2(0, -10.0 * k), r.get_center() + Vector2(-10.0 + 10.0 * k, -10.0 + 10.0 * k), SOUL, 0.28, d + t.call(0.03 * i + 0.04 * k), 60.0 - 20.0 * k, 7.0)
				e._flash_rect(r, Color(SOUL, 0.35), 0.18, d + t.call(0.3 + 0.02 * i))
			e.sound("fx_wail", 0.8, d)
		"c_necro_hades_gate":

			e._add({ "kind": "dim", "color": Color(0.05, 0.0, 0.1, 0.3), "life": 0.45, "delay": d })
			var gate_at:= Vector2(uc.x - side * u.size.x * 0.8, ufeet.y)
			e._add({ "kind": "pit", "to": gate_at, "radius": u.size.x * 0.9, "color": Color(0.12, 0.02, 0.2, 0.85), "life": 0.5, "delay": d })
			e._add({ "kind": "ripple", "to": gate_at, "radius": u.size.x * 1.1, "color": PURPLE, "width": 2.5, "life": 0.4, "delay": d + t.call(0.05) })
			var risers: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(risers.size(), 5):
				wisp(e, gate_at, e._rect_of(risers[i]).get_center(), SOUL, 0.3, d + t.call(0.12 + 0.03 * i), 50.0, 7.0)
			e.sound("fx_wail", 0.6, d)
		"c_necro_soul_torrent":

			var hand_at:= Vector2(640, 660)
			for k in 6:
				wisp(e, uc + Vector2(Effects.rng.randf_range(-20, 20), Effects.rng.randf_range(-20, 20)), hand_at + Vector2(-90.0 + 36.0 * k, 0), SOUL, 0.3, d + t.call(0.025 * k), 50.0, 6.0)
			e._pop_ring(uc, SOUL, 34.0, d, 0.25)
			e.sound("fx_soul", 1.3, d)

		"c_necro_knight_shield":

			e._add({ "kind": "shield", "to": uc, "radius": u.size.y * 0.42, "color": Color(0.55, 0.5, 0.65), "width": 5.0, "life": 0.4, "delay": d })
			for i in mini(bones.size(), 5):
				var r:= e._rect_of(bones[i])
				if r.get_center().x < uc.x:
					e._add({ "kind": "shield", "to": r.get_center(), "radius": r.size.y * 0.25, "color": BONE, "width": 3.0, "life": 0.3, "delay": d + t.call(0.1 + 0.03 * i) })
			e.sound("fx_guard", 0.75, d)
		"c_necro_knight_charge":

			for k in 3:
				e._add({ "kind": "streak", "from": uc + Vector2(-side * 60.0, -16.0 + 16.0 * k), "to": tc + Vector2(-side * tr.size.x * 0.4, -16.0 + 16.0 * k), "color": Color(0.35, 0.25, 0.45, 0.8), "width": 4.0, "life": 0.25, "delay": d })
			e._burst("shard", tc, BONE, 6, 40.0, 0.25, d + t.call(0.2))
			e._burst("spark", tc, PURPLE, 6, 40.0, 0.2, d + t.call(0.2))
			e.sound("fx_bone", 0.8, d + t.call(0.2))
		"c_necro_knight_guard":

			var nc:= necro_r.get_center()
			e._add({ "kind": "line", "from": uc, "to": nc, "color": Color(0.6, 0.55, 0.75, 0.85), "width": 3.0, "life": 0.25, "delay": d })
			e._add({ "kind": "shield", "to": nc, "radius": necro_r.size.y * 0.35, "color": Color(0.6, 0.55, 0.75), "width": 4.0, "life": 0.35, "delay": d + t.call(0.12) })
			e.sound("fx_guard", 0.9, d)

		"c_necro_cling":

			claw(e, feet + Vector2(-14, 0), tr.size.y * 0.55, BONE, 0.45, d, 30.0)
			e._burst("shard", tc, BONE, 5, 30.0, 0.2, d + t.call(0.2))
			e.sound("fx_bone", 0.85, d + t.call(0.1))
		"c_necro_mad_bone":

			e._flash_rect(pr, Color(1.0, 0.3, 0.25, 0.45), 0.3, d)
			e._add({ "kind": "exclaim", "to": Vector2(pc.x, pr.position.y - 16.0), "size": 26.0, "color": Color(1.0, 0.35, 0.3), "life": 0.4, "delay": d })
			e._burst("shard", pc, BONE, 6, 36.0, 0.25, d + t.call(0.1))
			e.sound("fx_bone", 1.3, d)
		"c_necro_beckon":

			wisp(e, uhead, tc, Color(PURPLE, 0.9), 0.25, d, 40.0, 8.0)
			e._add({ "kind": "veil", "rect": tr.grow(4), "color": Color(DARK, 0.4), "life": 0.35, "delay": d + t.call(0.15) })
			claw(e, feet, tr.size.y * 0.5, BONE, 0.35, d + t.call(0.2), 26.0)
			e.sound("fx_wail", 0.9, d)
		"c_necro_veil":

			e._add({ "kind": "veil", "rect": u.grow(8), "color": Color(DARK, 0.5), "life": 0.45, "delay": d })
			for one in e._beside(views[0], bones):
				e._flash_rect(e._rect_of(one), Color(BONE, 0.3), 0.25, d + t.call(0.1))
			e.sound("fx_soul", 0.65, d)
		"c_necro_drain":

			for k in 4:
				wisp(e, tc + Vector2(Effects.rng.randf_range(-14, 14), Effects.rng.randf_range(-20, 14)), uc, Color(BLOOD.lightened(0.25), 0.9), 0.28, d + t.call(0.15 + 0.04 * k), 30.0, 5.0)
			e._add({ "kind": "glow", "to": uc, "radius": 18.0, "color": Color(0.5, 1.0, 0.6, 0.4), "life": 0.15, "delay": d + t.call(0.35) })
			e.sound("fx_soul", 0.9, d + t.call(0.15))
		"c_necro_bone_storm":

			var throwers: Array = bones if not bones.is_empty() else [views[0]]
			var k_all:= 0
			for i in mini(throwers.size(), 4):
				var from:= e._rect_of(throwers[i]).get_center()
				for j in mini(foes.size(), 3):
					bone(e, from, e._rect_of(foes[(i + j) % foes.size()]).get_center(), 0.25, d + t.call(0.02 * k_all), 12.0, 3.0)
					k_all += 1
			for i in mini(foes.size(), 5):
				e._burst("shard", e._rect_of(foes[i]).get_center(), BONE, 4, 30.0, 0.18, d + t.call(0.34))
			e.sound("fx_bone", 0.9, d)
		"c_necro_strangle":

			e._add({ "kind": "spiral", "to": tc, "width": tr.size.x * 0.8, "height": tr.size.y * 0.6, "color": BONE, "life": 0.35, "delay": d })
			e._burst("shard", tc, BONE, 4, 26.0, 0.18, d + t.call(0.2))
			e.sound("fx_bone", 0.7, d)

		"c_necro_last_cry":

			skull(e, Vector2(pc.x, pr.position.y - 14.0), 24.0, Color(BONE, 0.95), 0.4, d)
			for k in 3:
				e._pop_ring(Vector2(pc.x, pr.position.y + pr.size.y * 0.25), Color(0.95, 0.5, 0.6), 30.0 + 20.0 * k, d + t.call(0.06 * k), 0.3)
			e.sound("fx_wail", 1.2, d)
		"c_necro_bone_bullet":

			bone(e, cc, tc, 0.16, d, 12.0, 4.0)
			e._add({ "kind": "streak", "from": cc, "to": tc, "color": Color(BONE, 0.7), "width": 3.0, "life": 0.18, "delay": d })
			e._burst("shard", tc, BONE, 6, 34.0, 0.2, d + t.call(0.16))
			e.sound("fx_bone", 1.2, d + t.call(0.14))
		"c_necro_reaper_scythe":

			e._add({ "kind": "arc", "to": tc + Vector2(-side * 10.0, 0), "radius": tr.size.y * 0.5, "spin": side, "color": Color(0.55, 0.35, 0.75), "width": 7.0, "life": 0.3, "delay": d })
			if killed:
				for k in 3:
					wisp(e, tc + Vector2(-10.0 + 10.0 * k, 0), uc, SOUL, 0.25, d + t.call(0.2 + 0.04 * k), 40.0, 6.0)
				e.sound("fx_soul", 1.1, d + t.call(0.2))
			else:
				e._burst("spark", tc, PURPLE, 5, 30.0, 0.2, d + t.call(0.15))
		"c_necro_death_chain":

			var linked:= foes.duplicate()
			linked.sort_custom(func(a, b): return e._rect_of(a).position.x < e._rect_of(b).position.x)
			for i in mini(linked.size() - 1, 4):
				e._add({ "kind": "line", "from": e._rect_of(linked[i]).get_center(), "to": e._rect_of(linked[i + 1]).get_center(), "color": Color(PURPLE, 0.75), "width": 2.5, "life": 0.3, "delay": d + t.call(0.04 * i) })
			e._pop_ring(uc, PURPLE, 28.0, d, 0.3)
			e.sound("fx_soul", 0.7, d)
		"c_necro_hades_avatar":

			e._add({ "kind": "dim", "color": Color(0.02, 0.02, 0.1, 0.35), "life": 0.4, "delay": d })
			e._add({ "kind": "glow", "to": uc, "radius": u.size.x * 0.5, "color": Color(SOUL, 0.35), "life": 0.45, "delay": d })
			for k in 3:
				e._pop_ring(uc, SOUL, 40.0 + 25.0 * k, d + t.call(0.08 * k), 0.3)
			for k in 4:
				wisp(e, ufeet + Vector2(-30.0 + 20.0 * k, 0), uhead + Vector2(-30.0 + 20.0 * k, -40), SOUL, 0.35, d + t.call(0.05 * k), 8.0, 6.0)
			e.sound("fx_wail", 0.65, d)
			e._shake_at(d + t.call(0.1), 3.0, 0.12)
		"c_necro_bone_proxy":

			var proxy_to: Rect2 = e._rect_of(bones[0]) if not bones.is_empty() else crumbled
			e._add({ "kind": "line", "from": uc, "to": proxy_to.get_center(), "color": Color(BONE, 0.8), "width": 2.5, "life": 0.3, "delay": d })
			e._add({ "kind": "shield", "to": uc, "radius": u.size.y * 0.3, "color": BONE, "width": 3.0, "life": 0.3, "delay": d + t.call(0.12) })
			e.sound("fx_bone", 1.0, d)

		"c_necro_r_legion":

			var legion: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(legion.size(), 5):
				var r:= e._rect_of(legion[i])
				var lf:= Vector2(r.get_center().x, r.end.y - 6.0)
				e._add({ "kind": "ripple", "to": lf, "radius": r.size.x * 0.6, "color": SOUL, "width": 2.5, "life": 0.35, "delay": d + t.call(0.04 * i) })
				claw(e, lf + Vector2(r.size.x * 0.3, 0), r.size.y * 0.25, Color(BONE, 0.85), 0.3, d + t.call(0.1 + 0.04 * i), 16.0)
			e.sound("fx_wail", 0.7, d)
		"c_necro_r_fusion":

			var into:= _rect_opt(opts, "to_rect", e._rect_of(bones[0]) if not bones.is_empty() else u)
			var ic:= into.get_center()
			var from_rects: Array = opts.get("from_rects", [])
			for i in mini(from_rects.size(), 5):
				var fr: Rect2 = from_rects[i]
				for k in 2:
					bone(e, fr.get_center() + Vector2(0, -16.0 + 32.0 * k), ic, 0.25, d + t.call(0.04 * i), 14.0, 2.0)
				e._add({ "kind": "puff", "to": fr.get_center(), "radius": 18.0, "rise": 10.0, "color": DUST, "life": 0.3, "delay": d })
			e._pop_ring(ic, BONE, into.size.x * 0.9, d + t.call(0.25), 0.3)
			e._burst("shard", ic, BONE, 10, 70.0, 0.3, d + t.call(0.28))
			e.sound("fx_bone", 0.6, d)
			e.sound("fx_wail", 0.6, d + t.call(0.25))
			e._shake_at(d + t.call(0.28), 5.0, 0.15)
		"c_necro_r_march_song":

			var singers: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(singers.size(), 5):
				var r:= e._rect_of(singers[i])
				var head:= Vector2(r.get_center().x, r.position.y - 6.0)
				wisp(e, head + Vector2(-12, 0), head + Vector2(12, 0), Color(BONE, 0.95), 0.25, d + t.call(0.05 * i), 20.0, 5.0)
				e._add({ "kind": "dust", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": 12.0, "color": DUST, "life": 0.22, "delay": d + t.call(0.05 * i + 0.1) })
			e.sound("fx_rally", 0.6, d)
		"c_necro_r_copies":

			var tex: Texture2D = null
			if picked is CombatantView and is_instance_valid(picked) and picked.body != null:
				tex = picked.body.texture
			for k in 3:
				var shifted:= Rect2(pr.position + Vector2(pr.size.x * 0.55 * (k + 1), 0), pr.size)
				if tex != null:
					e._add({ "kind": "after", "rect": shifted, "texture": tex, "color": Color(SOUL, 0.55), "life": 0.4, "delay": d + t.call(0.05 * k) })
				else:
					e._add({ "kind": "glow", "to": shifted.get_center(), "radius": 20.0, "color": Color(SOUL, 0.4), "life": 0.4, "delay": d + t.call(0.05 * k) })
			e._pop_ring(pc, SOUL, 34.0, d, 0.25)
			e.sound("fx_wail", 1.1, d)
		"c_necro_r_rebirth":

			e._burst("shard", pc, BONE, 10, 60.0, 0.22, d)
			for k in 5:
				var way:= Vector2.RIGHT.rotated(TAU * k / 5.0 + 0.3)
				bone(e, pc + way * 60.0, pc, 0.2, d + t.call(0.2 + 0.02 * k), 11.0, -1.0)
			e._add({ "kind": "glow", "to": pc, "radius": pr.size.x * 0.35, "color": Color(1.0, 0.85, 0.4, 0.45), "life": 0.15, "delay": d + t.call(0.4) })
			e._add({ "kind": "star", "from": Vector2(pc.x, pr.position.y), "to": Vector2(pc.x, pr.position.y - 30.0), "size": 12.0, "color": Color(1.0, 0.85, 0.4), "life": 0.2, "delay": d + t.call(0.38) })
			e.sound("fx_bone", 0.8, d)
			e.sound("fx_soul", 1.4, d + t.call(0.3))

		"c_necro_r_doom_bell":

			var bell_at:= Vector2(640, 120)
			e._add({ "kind": "nf_bell", "to": bell_at, "size": 46.0, "color": Color(0.7, 0.62, 0.85), "life": 0.55, "delay": d })
			for k in 2:
				e._pop_ring(bell_at + Vector2(0, 40), Color(PURPLE, 0.7), 70.0 + 40.0 * k, d + t.call(0.1 + 0.12 * k), 0.3)
			var doomed:= foes.duplicate()
			doomed.append_array(bones)
			for i in mini(doomed.size(), 8):
				var r:= e._rect_of(doomed[i])
				skull(e, Vector2(r.get_center().x, r.position.y - 10.0), 14.0, Color(PURPLE.lightened(0.35), 0.9), 0.25, d + t.call(0.22 + 0.015 * i))
			e.sound("fx_bell", 1.0, d)
		"c_necro_r_soul_scale":

			var mid:= (uc + tc) * 0.5 + Vector2(0, -u.size.y * 0.3)
			e._add({ "kind": "nf_balance", "to": mid, "width": 90.0, "tilt": 0.35 * side, "color": Color(0.85, 0.8, 1.0), "life": 0.5, "delay": d })
			wisp(e, uc, tc, SOUL, 0.3, d + t.call(0.1), 50.0, 6.0)
			wisp(e, tc, uc, Color(BLOOD.lightened(0.3), 0.9), 0.3, d + t.call(0.15), 30.0, 6.0)
			e.sound("fx_soul", 1.0, d)
		"c_necro_r_possess":

			wisp(e, uc, uhead + Vector2(0, -50), Color(SOUL, 0.9), 0.4, d, 20.0, 10.0)
			e._pop_ring(uc, Color(PURPLE, 0.8), 34.0, d, 0.3)
			e.sound("fx_wail", 1.3, d)
		"c_necro_r_kingdom":

			e._add({ "kind": "dim", "color": Color(0.02, 0.08, 0.04, 0.35), "life": 0.45, "delay": d })
			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				claw(e, Vector2(r.get_center().x, r.end.y - 6.0), r.size.y * 0.35, BONE, 0.35, d + t.call(0.08 + 0.03 * i), 22.0)
				e._add({ "kind": "puff", "to": Vector2(r.get_center().x, r.end.y - 10.0), "radius": 14.0, "rise": 24.0, "color": MIST, "life": 0.35, "delay": d + t.call(0.08 + 0.03 * i) })
			e.sound("fx_wail", 0.7, d)
		"c_necro_r_death_dance":

			var dancers: Array = bones if not bones.is_empty() else [views[0]]
			for i in mini(dancers.size(), 5):
				var r:= e._rect_of(dancers[i])
				e._add({ "kind": "blades", "to": r.get_center(), "count": 3, "radius": r.size.x * 0.45, "color": BONE, "life": 0.45, "delay": d + t.call(0.03 * i) })
			e.sound("fx_bone", 1.2, d)

		"necro_crumble":
			crumble_at(e, u, d)
			e.sound("fx_bone", 0.85, d)
		"necro_corpse_rise":
			corpse_rise_at(e, u, d, n >= 2)
			e.sound("fx_bone", 0.6, d)
		"necro_soul_gain":

			for k in 3:
				wisp(e, Vector2(uc.x - 50.0 + 50.0 * k, u.end.y + 10.0), uc + Vector2(0, -10), SOUL, 0.32, d + t.call(0.05 * k), 24.0, 5.0)
			e._pop_ring(uc + Vector2(0, -10), SOUL, 22.0, d + t.call(0.3), 0.18)
			e.sound("fx_soul", 1.25, d)
		"necro_soul_spend":

			for k in 4:
				var way:= Vector2.UP.rotated(-0.9 + 0.6 * k)
				wisp(e, uc, uc + way * 70.0, Color(SOUL, 0.85), 0.35, d + t.call(0.02 * k), 8.0, 5.0)
			e._add({ "kind": "ring", "to": uc, "radius": 30.0, "color": SOUL, "width": 2.5, "life": 0.3, "delay": d, "shrink": true })
			e.sound("fx_soul", 0.8, d)
		"necro_rise":
			rise_at(e, u, d)
			e.sound("fx_bone", 1.1, d)
		"necro_altar":

			e._add({ "kind": "dim", "color": Color(0.08, 0.0, 0.08, 0.35), "life": 0.45, "delay": d })
			e._pop_ring(uc, Color(0.9, 0.35, 0.65), 50.0, d, 0.35)
			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				e._flash_rect(r, Color(0.85, 0.3, 0.6, 0.4), 0.25, d + t.call(0.15 + 0.03 * i))
			e.sound("fx_wail", 0.55, d)
			e.sound("fx_bone", 0.7, d + t.call(0.15))
			e._shake_at(d + t.call(0.15), 4.0, 0.15)
		"necro_brand_burst":

			for i in mini(foes.size(), 5):
				var r:= e._rect_of(foes[i])
				e._pop_ring(r.get_center(), Color(0.9, 0.3, 0.6), 36.0, d + t.call(0.03 * i), 0.3)
			e._pop_ring(uc, Color(0.9, 0.3, 0.6), 40.0, d, 0.3)
			e.sound("fx_bone", 0.75, d)
		"necro_bell_tick":

			e._add({ "kind": "nf_bell", "to": Vector2(640, 110), "size": 26.0, "color": Color(0.7, 0.62, 0.85, 0.85), "life": 0.4, "delay": d })
			for i in mini(foes.size(), 8):
				e._flash_rect(e._rect_of(foes[i]), Color(PURPLE, 0.25), 0.25, d + t.call(0.02 * i))
			e.sound("fx_bell", 1.5, d)
		"necro_bell_toll":

			e._add({ "kind": "dim", "color": Color(0.04, 0.0, 0.08, 0.45), "life": 0.5, "delay": d })
			var toll_at:= Vector2(640, 120)
			e._add({ "kind": "nf_bell", "to": toll_at, "size": 60.0, "color": Color(0.75, 0.68, 0.9), "life": 0.55, "delay": d })
			for k in 3:
				e._pop_ring(toll_at + Vector2(0, 50), Color(PURPLE, 0.8), 120.0 + 80.0 * k, d + t.call(0.08 * k), 0.35)
			for i in mini(foes.size(), 8):
				var r:= e._rect_of(foes[i])
				skull(e, Vector2(r.get_center().x, r.position.y + r.size.y * 0.2), 22.0, Color(PURPLE.lightened(0.4), 0.95), 0.3, d + t.call(0.12 + 0.01 * i))
			e.sound("fx_bell", 0.8, d)
			e._shake_at(d + t.call(0.1), 6.0, 0.2)
		"necro_undying_saved":

			e._add({ "kind": "glow", "to": uc, "radius": u.size.x * 0.45, "color": Color(SOUL, 0.4), "life": 0.4, "delay": d })
			for k in 3:
				wisp(e, ufeet + Vector2(-20.0 + 20.0 * k, 0), uhead + Vector2(-20.0 + 20.0 * k, -20), SOUL, 0.3, d + t.call(0.04 * k), 6.0, 5.0)
			e._pop_ring(uc, SOUL, 46.0, d + t.call(0.1), 0.3)
			e.sound("fx_wail", 1.2, d)
		"necro_cling_tick":

			e._add({ "kind": "spiral", "to": uc, "width": u.size.x * 0.7, "height": u.size.y * 0.5, "color": BONE, "life": 0.3, "delay": d })
			e._burst("shard", uc, BONE, 4, 24.0, 0.18, d + t.call(0.15))
			e.sound("fx_bone", 0.75, d)
		"necro_kingdom_rise":

			corpse_rise_at(e, u, d, false)
			e._pop_ring(uc, Color(0.6, 0.9, 0.5), 34.0, d + t.call(0.2), 0.25)
			e.sound("fx_wail", 0.8, d)




static func draw_shape(e: Effects, shape: Dictionary, p: float, color: Color) -> bool:
	match shape["kind"]:
		"nf_wisp":

			var q:= 1.0 - (1.0 - p) * (1.0 - p)
			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var lift: float = shape.get("lift", 30.0)
			var s: float = shape.get("size", 7.0)
			var at:= from.lerp(to, q) + Vector2(0, -lift * sin(PI * q))
			var q2:= maxf(q - 0.15, 0.0)
			var tail:= from.lerp(to, q2) + Vector2(0, -lift * sin(PI * q2))
			e.draw_line(tail, at, Color(color, color.a * 0.45), s * 0.9, true)
			e.draw_circle(at, s, Color(color, color.a * 0.55))
			e.draw_circle(at, s * 0.45, Color(1, 1, 1, color.a * 0.85))
		"nf_bone":

			var q:= 1.0 - (1.0 - p) * (1.0 - p)
			var at: Vector2 = (shape["from"] as Vector2).lerp(shape["to"], q)
			var s: float = shape.get("size", 14.0)
			var angle: float = float(shape.get("angle", 0.0)) + float(shape.get("spin", 1.0)) * p * TAU
			var way:= Vector2.RIGHT.rotated(angle) * s * 0.5
			var cross:= way.orthogonal().normalized() * s * 0.16
			var outline:= Color(0.25, 0.2, 0.15, color.a * 0.8)
			e.draw_line(at - way, at + way, outline, s * 0.34, true)
			e.draw_line(at - way, at + way, color, s * 0.22, true)
			for end in [at - way, at + way]:
				e.draw_circle(end + cross, s * 0.17, color)
				e.draw_circle(end - cross, s * 0.17, color)
		"nf_skull":

			var s: float = shape["size"] * (0.6 + 0.4 * minf(p * 5.0, 1.0))
			var at: Vector2 = shape["to"] - Vector2(0, 10.0 * p)
			var dark:= Color(EYE_DARK, color.a)
			e.draw_circle(at + Vector2(0, -s * 0.15), s * 0.5, color)
			e.draw_rect(Rect2(at + Vector2(-s * 0.3, s * 0.1), Vector2(s * 0.6, s * 0.32)), color)
			e.draw_circle(at + Vector2(-s * 0.19, -s * 0.12), s * 0.13, dark)
			e.draw_circle(at + Vector2(s * 0.19, -s * 0.12), s * 0.13, dark)
			e.draw_colored_polygon(PackedVector2Array([at + Vector2(0, s * 0.02), at + Vector2(-s * 0.06, s * 0.12), at + Vector2(s * 0.06, s * 0.12)]), dark)
			for k in 3:
				var x:= -s * 0.15 + s * 0.15 * k
				e.draw_line(at + Vector2(x, s * 0.22), at + Vector2(x, s * 0.42), dark, 1.5, true)
		"nf_claw":

			var base: Vector2 = shape["to"]
			var grow:= minf(p * 3.0, 1.0)
			var h: float = shape["height"] * grow
			var w: float = shape.get("width", 26.0)
			for k in 4:
				var x:= -w * 0.5 + w * k / 3.0
				var bend:= 1.0 if x < 0.0 else -1.0
				var pts:= PackedVector2Array([base + Vector2(x * 0.6, 0), base + Vector2(x, -h * 0.55), base + Vector2(x * 1.1, -h * 0.85),
					base + Vector2(x * 1.1 + bend * 7.0 * grow, -h)])
				e.draw_polyline(pts, Color(0.25, 0.2, 0.15, color.a * 0.8), 6.0, true)
				e.draw_polyline(pts, color, 3.5, true)
			e.draw_circle(base + Vector2(0, -2), w * 0.3 * grow, Color(color, color.a * 0.7))
		"nf_bell":

			var s: float = shape["size"]
			var swing:= sin(p * TAU * 1.5) * 0.35 * (1.0 - p)
			e.draw_set_transform(shape["to"], swing, Vector2.ONE)

			var right:= PackedVector2Array()
			for k in 7:
				var a:= PI * 1.5 + PI * 0.5 * k / 6.0
				right.append(Vector2(cos(a) * s * 0.3, s * 0.3 + sin(a) * s * 0.3))
			for k in range(1, 7):
				var y:= s * 0.3 + s * 0.62 * k / 6.0
				var q:= float(k) / 6.0
				right.append(Vector2(s * (0.3 + 0.06 * q + 0.26 * q * q * q * q), y))
			var body:= right.duplicate()
			for k in range(right.size() - 1, 0, -1):
				body.append(Vector2(-right[k].x, right[k].y))
			e.draw_colored_polygon(body, color)
			e.draw_polyline(body + PackedVector2Array([body[0]]), Color(0.15, 0.1, 0.2, color.a), 2.5, true)
			e.draw_circle(Vector2(0, s * 1.02), s * 0.12, Color(0.3, 0.25, 0.35, color.a))
			e.draw_line(Vector2(0, -s * 0.15), Vector2(0, 0), Color(0.3, 0.25, 0.35, color.a), 3.0, true)
			e.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"nf_balance":

			var at: Vector2 = shape["to"]
			var half: float = shape["width"] * 0.5
			var tilt: float = shape["tilt"] * minf(p * 2.5, 1.0)
			var way:= Vector2.RIGHT.rotated(tilt) * half
			e.draw_line(at, at + Vector2(0, 46), color, 3.0, true)
			e.draw_line(at - way, at + way, color, 4.0, true)
			for end in [at - way, at + way]:
				e.draw_line(end, end + Vector2(-12, 22), color, 1.5, true)
				e.draw_line(end, end + Vector2(12, 22), color, 1.5, true)
				e.draw_arc(end + Vector2(0, 20), 14.0, 0.0, PI, 10, color, 3.0, true)
		_:
			return false
	return true
