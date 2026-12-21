extends Control




const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)

const OPEN_TIME:= 0.9

var hover_sound: AudioStreamPlayer
var chest_icon: Control
var found_box: VBoxContainer
var continue_button: Button
var opened:= false


func _ready() -> void:
	Music.play(self, Music.for_map())
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()

	Guide.add_corner_help(self, "chest")
	Guide.watch_common.call_deferred(self)
	if Effects.enabled:

		chest_icon.pivot_offset = chest_icon.custom_minimum_size / 2
		var tween:= create_tween()
		for n in 3:
			tween.tween_property(chest_icon, "rotation", 0.12, OPEN_TIME / 6)
			tween.tween_property(chest_icon, "rotation", -0.12, OPEN_TIME / 6)
		tween.tween_property(chest_icon, "rotation", 0.0, 0.05)
		tween.tween_callback(open)
	else:
		open()


func _input(event: InputEvent) -> void:

	if event is InputEventMouseButton and event.pressed and not opened:
		open()



func open() -> void:
	if opened:
		return
	opened = true
	chest_icon.rotation = 0.0
	found_box.show()
	continue_button.show()

	if Pouch.is_item(Run.chest_pouch):
		var pouch_id: String = Run.chest_pouch
		Run.chest_pouch = ""
		Pouch.offer(self, pouch_id)

	var rarity: String = Supplies.SUPPLIES.get(Run.chest_found, {}).get("rarity", "")
	Sfx.play("chest")
	Sfx.play_later("supply_rare" if rarity in [Supplies.RARE, Supplies.EPIC] else "supply", 0.3)
	if Effects.enabled:
		found_box.modulate.a = 0.0
		create_tween().tween_property(found_box, "modulate:a", 1.0, 0.35)

	_fit.call_deferred()



func _fit() -> void:
	for n in 2:
		# すぐに次の画面へ移ったときは何もしない
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree():
		return
	var root: Control = continue_button.get_parent()
	var holder: Control = root.get_parent()
	var view: Vector2 = get_viewport_rect().size
	var top: float = root.get_global_rect().position.y
	var bottom: float = continue_button.get_global_rect().end.y
	var need: float = bottom - top
	var room: float = view.y - 48.0
	if need <= room or need <= 0.0:
		return
	var mid: float = (top + bottom) / 2.0
	holder.pivot_offset = Vector2(view.x / 2.0, mid)
	holder.scale = Vector2.ONE * (room / need)
	holder.position.y += view.y / 2.0 - mid


func leave() -> void:
	Run.chest_omen = ""
	Run.chest_consumable = ""
	Run.chest_pouch = ""
	Run.chest_way = ""
	Run.place = "map"
	SceneSwap.go(get_tree(), UI.MAP_SCENE)


func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("chest")))
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var root:= VBoxContainer.new()
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 18)
	center.add_child(root)
	root.add_child(UI.make_title(L.t("chest.title"), 44))
	var chest_holder:= CenterContainer.new()
	root.add_child(chest_holder)
	chest_icon = Icons.chip("map_chest", L.t("chest.title"), "", 120)
	chest_holder.add_child(chest_icon)

	found_box = VBoxContainer.new()
	found_box.alignment = BoxContainer.ALIGNMENT_CENTER
	found_box.add_theme_constant_override("separation", 8)
	found_box.custom_minimum_size = Vector2(620, 170)
	found_box.hide()
	root.add_child(found_box)
	var id: String = Run.chest_found
	if Supplies.SUPPLIES.has(id):
		var info: Dictionary = Supplies.SUPPLIES[id]
		var color: Color = Supplies.grade_color(id)
		var icon_holder:= CenterContainer.new()
		found_box.add_child(icon_holder)
		icon_holder.add_child(Supplies.chip(id, 64))
		var name_label:= UI.make_label(Supplies.supply_name(id), 30)
		name_label.add_theme_color_override("font_color", color)
		found_box.add_child(name_label)
		var rarity_label:= UI.make_label(L.t("chest.supply_grade", { "grade": Supplies.grade_label(id) }), 16)
		rarity_label.add_theme_color_override("font_color", color)
		found_box.add_child(rarity_label)
		var text_label:= UI.make_label(Supplies.text_of(id), 20)
		text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_label.custom_minimum_size.x = 760
		found_box.add_child(text_label)
		var note:= UI.make_label(L.t("chest.supply_note"), 14)
		note.add_theme_color_override("font_color", SUB_COLOR)
		found_box.add_child(note)
	elif Pouch.is_item(Run.chest_pouch):

		var pouch_id: String = Run.chest_pouch
		var pouch_holder:= CenterContainer.new()
		found_box.add_child(pouch_holder)
		pouch_holder.add_child(Pouch.chip(pouch_id, 64))
		var pouch_name:= UI.make_label(Pouch.item_name(pouch_id), 30)
		pouch_name.add_theme_color_override("font_color", Pouch.color(pouch_id))
		found_box.add_child(pouch_name)
		var pouch_text:= UI.make_label(Pouch.text(pouch_id), 20)
		pouch_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pouch_text.custom_minimum_size.x = 760
		found_box.add_child(pouch_text)
		var pouch_note:= UI.make_label(L.t("pouch.chest_note"), 14)
		pouch_note.add_theme_color_override("font_color", SUB_COLOR)
		found_box.add_child(pouch_note)
	else:


		var gold_label:= Icons.number("gold", L.t("chest.gold"), L.t("chest.gold_value", { "n": Supplies.CHEST_GOLD }), "", 34, 30, GOLD_COLOR)
		found_box.add_child(gold_label)
		found_box.add_child(UI.make_label(L.t("chest.empty"), 18))

	if Run.chest_omen != "":
		var omen_line:= Icons.line(Omens.chip(28), L.t("chest.plus", { "text": Run.chest_omen }), 18, Omens.COLOR)
		omen_line.name = "ChestOmen"
		omen_line.alignment = BoxContainer.ALIGNMENT_CENTER
		found_box.add_child(omen_line)

	if Consumables.is_item(Run.chest_consumable):
		var item_line:= Icons.line(Consumables.chip(Run.chest_consumable, 28), L.t("chest.consumable", { "name": Consumables.item_name(Run.chest_consumable) }), 18, Consumables.COLOR)
		item_line.name = "ChestItem"
		item_line.alignment = BoxContainer.ALIGNMENT_CENTER
		found_box.add_child(item_line)

	if Pouch.is_item(Run.chest_pouch) and Supplies.SUPPLIES.has(id):
		var pouch_line:= Icons.line(Pouch.chip(Run.chest_pouch, 28), L.t("chest.pouch", { "name": Pouch.item_name(Run.chest_pouch) }), 18, Pouch.color(Run.chest_pouch))
		pouch_line.name = "ChestPouch"
		pouch_line.alignment = BoxContainer.ALIGNMENT_CENTER
		found_box.add_child(pouch_line)

	if Run.chest_way != "":
		# アイコン＋「＋ 抜け道 ＋1」（ほかの行と同じ形）
		var way_line:= Icons.line(Icons.chip("shortcut", L.t("glossary.shortcut.name"), "", 28), L.t("chest.plus", { "text": Run.chest_way }), 18, Color(0.55, 0.9, 0.85))
		way_line.name = "ChestWay"
		way_line.alignment = BoxContainer.ALIGNMENT_CENTER
		found_box.add_child(way_line)

	continue_button = UI.make_button(L.t("chest.continue"), hover_sound)
	continue_button.custom_minimum_size = Vector2(240, 56)
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.pressed.connect(leave)
	continue_button.hide()
	root.add_child(continue_button)
