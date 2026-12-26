class_name Omens
extends RefCounted











const NEED:= 3

const JUNK_PRICE:= 200

const COLOR:= Color(0.55, 0.9, 0.82)

const ICON:= "omen"
const JUNK_ICON:= "omen_junk"

const LINES:= [
	"omen.lines.0",
	"omen.lines.1",
	"omen.lines.2",
	"omen.lines.3",
	"omen.lines.4",
]

const JUNK:= [
	"omen.junk.0",
	"omen.junk.1",
	"omen.junk.2",
	"omen.junk.3",
	"omen.junk.4",
	"omen.junk.5",
]

const STIR:= "omen.stir"

const HINT:= "omen.hint"

const QUIET:= "omen.quiet"



static func active() -> bool:
	return not Run.quick and not Daily.on() and Records.serpent_open() and not Run.serpent and Run.act < TrueCalamity.ACT



static func shown() -> bool:
	return Run.omens > 0 or Run.omen_extra > 0



static func can_pursue() -> bool:
	if Run.quick or Daily.on():
		return false
	return not Records.has_pursued() or Run.omens >= NEED



static func gain(source: String = "") -> String:
	var line: String = LINES[0]
	var fresh: Array = LINES.filter(func(text): return text not in Run.omen_lines)
	line = (fresh if not fresh.is_empty() else LINES).pick_random()
	Run.omen_lines.append(line)
	if Run.omens < NEED:
		Run.omens += 1
	else:
		Run.omen_extra += 1
	Run.omen_sources.append(source)
	if Run.omen_extra > 0 and Run.omens >= NEED:
		return L.t("omen.gain_full", { "line": L.t(line), "n": Run.omens, "need": NEED })
	return L.t("omen.gain", { "line": L.t(line), "n": Run.omens, "need": NEED })



static func quiet_lines() -> PackedStringArray:
	return PackedStringArray([L.t("omen.quiet_line", { "quiet": L.t(QUIET), "n": Run.omens, "need": NEED, "hint": L.t(HINT) })])





static func place(map: Dictionary) -> void:
	if not active() or int(map.get("act", 0)) >= TrueCalamity.ACT:
		return
	var elites:= []
	var chests:= []
	var towns:= []
	for nodes in map.get("rows", []):
		for node in nodes:
			match node.get("kind", ""):
				WorldMap.ELITE:
					if node.get("contract", {}).has("elite"):
						elites.append(node)
				WorldMap.CHEST:
					chests.append(node)
				WorldMap.TOWN:
					towns.append(node)
	if not elites.is_empty():
		var elite: Dictionary = elites.pick_random()
		elite["omen"] = true
		elite["contract"]["omen"] = true
	if not chests.is_empty():
		chests.pick_random()["omen"] = true

	if not towns.is_empty():
		towns.pick_random()["junk"] = randi() % JUNK.size()



static func glows(node: Dictionary) -> bool:
	if node.is_empty() or int(node.get("row", -1)) < int(Run.map_pos[0]):
		return false
	if node.get("kind", "") == WorldMap.TOWN:
		return has_junk(node)
	if int(node.get("row", -1)) == int(Run.map_pos[0]):
		return false
	return node.get("omen", false) and not node.get("used", false)



static func has_junk(node: Dictionary) -> bool:
	return node.has("junk") and not node.get("junk_sold", false)


static func junk_name(node: Dictionary) -> String:
	return L.t(JUNK[int(node.get("junk", 0)) % JUNK.size()])



static func stir() -> String:
	return L.t(STIR)





static func badge(size: int = 22) -> Control:
	var mark:= Icons.number(ICON, L.t("omen.title"), L.t("omen.badge", { "n": Run.omens, "need": NEED }), L.t(HINT), size, maxi(size - 6, 12), COLOR)
	mark.name = "OmenMark"
	return mark



static func chip(size: int = 22) -> Control:
	var mark:= Icons.chip(ICON, L.t(STIR), "", size)
	mark.name = "OmenChip"
	return mark



static func glow_panel() -> Panel:
	var glow:= Panel.new()
	glow.name = "OmenGlow"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(COLOR, 0.12)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(COLOR, 0.55)
	style.shadow_size = 14
	style.border_color = Color(COLOR, 0.7)
	style.set_border_width_all(2)
	glow.add_theme_stylebox_override("panel", style)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Effects.enabled:
		var tween:= glow.create_tween().set_loops()
		tween.tween_property(glow, "modulate:a", 0.45, 1.1).set_trans(Tween.TRANS_SINE)
		tween.tween_property(glow, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	return glow
