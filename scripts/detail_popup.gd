extends RefCounted











const LAYER_NAME:= "DetailPopupLayer"
const PANEL_SIZE:= Vector2(1060, 680)
const TERM_COLOR:= Color(1.0, 0.85, 0.48)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const CARD_SCALE:= 1.55

const TERM_LIMIT:= 16

const MERC_CARD_RATIO:= 0.5





static func layer_of(tree: SceneTree) -> CanvasLayer:
	if tree == null:
		return null
	return _host(tree).get_node_or_null(LAYER_NAME) as CanvasLayer



static func _host(tree: SceneTree) -> Node:
	return tree.current_scene if tree.current_scene != null else tree.root


static func is_open(tree: SceneTree) -> bool:
	return layer_of(tree) != null



static func close(tree: SceneTree) -> bool:
	var layer:= layer_of(tree)
	if layer == null:
		return false
	layer.get_parent().remove_child(layer)
	layer.queue_free()
	Sfx.play("close")
	return true




static func find_target(viewport: Viewport, at: Vector2, start: Control = null) -> Control:


	var hovered: Control = start if start != null else viewport.gui_get_hovered_control()
	if hovered == null:
		return null
	# 賭け試合・友人戦の傭兵・敵は、細かい印を押し分けなくてよいよう、上側（予告）とそれ以外の2つに分ける
	var holder: Node = hovered
	while holder != null and not (holder is CombatantView):
		holder = holder.get_parent()
	if holder is CombatantView and (holder as CombatantView).stacked:
		return (holder as CombatantView).zone_detail(at)
	var best: Control = null
	var best_depth:= -1
	var stack: Array = [[hovered, 0]]
	while not stack.is_empty():
		var pair: Array = stack.pop_back()
		var node: Node = pair[0]
		if node is CanvasItem and not (node as CanvasItem).visible:
			continue
		if node is Control and (node.has_meta("detail") or node.has_meta("glossary_word")):
			if (node as Control).get_global_rect().has_point(at) and pair[1] >= best_depth:
				best = node
				best_depth = pair[1]
		for child in node.get_children():
			stack.append([child, pair[1] + 1])
	if best != null:
		return best if best.has_meta("detail") else null
	var up: Node = hovered.get_parent()
	while up is Control:
		if up.has_meta("detail"):
			return up
		if up.has_meta("glossary_word"):
			return null
		up = up.get_parent()
	return null


static func open(target: Control) -> Control:
	var tree:= target.get_tree()
	if tree == null:
		return null
	close(tree)
	var info: Dictionary = target.get_meta("detail")
	var layer:= CanvasLayer.new()
	layer.name = LAYER_NAME
	layer.layer = 100
	_host(tree).add_child(layer)
	var overlay:= ColorRect.new()
	overlay.name = "DetailPopup"
	overlay.color = Color(0, 0, 0, 0.72)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.theme = UI.make_theme()
	layer.add_child(overlay)
	var view_size: Vector2 = overlay.get_viewport_rect().size
	var panel:= PanelContainer.new()
	panel.name = "Panel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072, 0.98)
	style.border_color = Color(1.0, 0.82, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)

	var size:= Vector2(minf(PANEL_SIZE.x, view_size.x * 0.8), minf(PANEL_SIZE.y, view_size.y - 40.0))
	panel.custom_minimum_size = size
	panel.size = size
	panel.position = (view_size - size) / 2.0
	overlay.add_child(panel)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var body:= HBoxContainer.new()
	body.add_theme_constant_override("separation", 20)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var left:= CenterContainer.new()
	left.name = "Picture"
	left.custom_minimum_size.x = 280
	body.add_child(left)
	var scroll:= ScrollContainer.new()
	scroll.name = "TextScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var right:= VBoxContainer.new()
	right.name = "Text"
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	scroll.add_child(right)
	var text_width: float = size.x - 280.0 - 20.0 - 32.0 - 14.0
	var content:= _content(target, info)


	if info.get("kind", "") == "card":
		var picker:= []
		var view_refs:= [weakref(left), weakref(right), weakref(scroll)]
		picker.append(func(column: int) -> void:
			var view_left: Control = view_refs[0].get_ref()
			var view_right: Control = view_refs[1].get_ref()
			var view_scroll: ScrollContainer = view_refs[2].get_ref()
			if view_left == null or view_right == null or view_scroll == null:
				return
			var keep: int = view_scroll.scroll_vertical
			for holder in [view_left, view_right]:
				for child in holder.get_children():
					holder.remove_child(child)
					child.queue_free()
			var again:= _card_content(target if is_instance_valid(target) else null, info, column)
			again["on_pick"] = picker[0]
			if again["picture"] != null:
				view_left.add_child(again["picture"])
			_fill_text(view_right, again, text_width, target)
			Sfx.play("tab")
			var restore:= func() -> void:
				var later: ScrollContainer = view_refs[2].get_ref()
				if later != null:
					later.scroll_vertical = keep
			restore.call_deferred())
		content["on_pick"] = picker[0]
	if content.get("picture_for") is Callable:
		# 札だけを大きく出す（相手の団の予告など）：左の欄は使わず、幅いっぱいに札を並べる
		left.visible = false
		var wide: float = text_width + 280.0 + 20.0
		_fill_text(right, content, wide, target)
		var cards_row: Control = (content["picture_for"] as Callable).call(wide)
		if cards_row != null:
			var center:= CenterContainer.new()
			center.custom_minimum_size.x = wide
			center.add_child(cards_row)
			right.add_child(center)
	else:
		if content["picture"] != null:
			left.add_child(content["picture"])
		_fill_text(right, content, text_width, target)

	var bar:= HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_END
	bar.add_theme_constant_override("separation", 12)
	column.add_child(bar)

	var hint:= UI.make_label(Settings.guide_t("popup.close_hint"), 13)
	hint.add_theme_color_override("font_color", SUB_COLOR)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(hint)
	var terms: Array = content["terms"]
	var to_glossary:= Button.new()
	to_glossary.name = "ToGlossary"
	to_glossary.text = L.t("popup.to_glossary")
	to_glossary.focus_mode = Control.FOCUS_NONE
	# 「槍の系統」など長い名前は一覧の頁に無いので、中の「系統」の所を開く
	var first_word: String = terms[0][0] if not terms.is_empty() else ""
	if Glossary.text_of(first_word) == "":
		first_word = _glossary_word_in(first_word)
	var host: Node = _host(tree)
	to_glossary.pressed.connect(func():
		close(tree)
		Glossary.open_at(host, first_word))
	bar.add_child(to_glossary)
	to_glossary.visible = info.get("kind", "") != "deck"   # デッキの窓は、カードだけを見せる
	var close_button:= Button.new()
	close_button.name = "CloseButton"
	close_button.text = L.t("popup.close")
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(func(): close(tree))
	bar.add_child(close_button)



	var refs:= [weakref(panel), weakref(right), weakref(left), weakref(bar)]
	var fit:= func() -> void:
		var fit_panel: Control = refs[0].get_ref()
		var fit_right: Control = refs[1].get_ref()
		var fit_left: Control = refs[2].get_ref()
		var fit_bar: Control = refs[3].get_ref()
		if fit_panel == null or fit_right == null or fit_left == null or fit_bar == null:
			return
		var need: float = maxf(fit_right.get_combined_minimum_size().y, fit_left.get_combined_minimum_size().y)
		var height: float = clampf(need + fit_bar.get_combined_minimum_size().y + 10.0 + 32.0 + 6.0, 300.0, size.y)
		fit_panel.custom_minimum_size.y = height
		fit_panel.size.y = height
		fit_panel.position.y = (view_size.y - height) / 2.0
		fit_panel.modulate.a = 1.0

	panel.modulate.a = 0.0
	tree.process_frame.connect(func(): tree.process_frame.connect(fit, CONNECT_ONE_SHOT), CONNECT_ONE_SHOT)
	Sfx.play("open")
	return overlay





static func _content(target: Control, info: Dictionary) -> Dictionary:
	if info.get("content") is Callable:
		return (info["content"] as Callable).call()
	match info.get("kind", ""):
		"card":
			return _card_content(target, info)
		"combatant":
			return _combatant_content(target, info)
	return _info_content(target, info)




static func _card_content(target: Control, info: Dictionary, view_tier: int = -1) -> Dictionary:
	var first_card: CardData = info["card"]
	var card: CardData = first_card
	var tier: int = info.get("tier", 0)
	var owner_tier: int = int(info.get("now_tier", tier))
	var start_tier: int = owner_tier if owner_tier > 0 else tier
	var shown_damage: int = info.get("shown_damage", -1)
	var shown_block: Callable = info.get("shown_block", Callable())
	var shown_cost: int = info.get("shown_cost", -1)
	var technique_id:= _technique_id(first_card)
	var viewing_other: bool = view_tier >= 1 and view_tier != start_tier
	if viewing_other:
		if technique_id != "":
			card = load(Techniques.card_path(technique_id, view_tier)) as CardData
		shown_damage = -1
		shown_block = Callable()
		shown_cost = -1
	var draw_tier: int = view_tier if viewing_other else tier
	var holder:= Control.new()
	holder.custom_minimum_size = CardView.SIZE * CARD_SCALE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 手札から開いた時は、手札の面と同じ丸にする
	Reach.now = info.get("spots", [])
	Reach.now_far = info.get("spots_far", 0)
	CardData.plain_damage = -1 if viewing_other else int(info.get("plain_damage", -1))
	var face:= CardView.make(card, draw_tier, "", shown_damage, shown_block, shown_cost)
	face.name = "BigCard"
	face.set_meta("view_tier", draw_tier)
	face.scale = Vector2(CARD_SCALE, CARD_SCALE)

	if info.get("user", null) is Merc and not viewing_other:
		CardView.add_crown_mark(face, info["user"], card)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = CardView.SIZE
	_quiet(face)
	holder.add_child(face)
	var damage: int = shown_damage if shown_damage >= 0 else card.scaled(card.damage, draw_tier)
	var block:= shown_block if shown_block.is_valid() else func(base: int) -> int: return card.scaled(base, draw_tier)
	var text:= card.get_description(damage, block, draw_tier)
	Reach.now = []
	CardData.plain_damage = -1

	# 当てた時に付く状態は、元の説明文に出てこない。ダメージの次の行に足す
	if not card.cost_x:
		var added: PackedStringArray = []
		for id in card.hit_statuses:
			if not text.contains(Status.display_name(id)):
				added.append("%s %d" % [Status.display_name(id), card.st("hit_statuses", id, draw_tier)])
		if not added.is_empty():
			var all_lines:= Array(text.split("\n"))
			var hit_at:= 0
			while hit_at < all_lines.size() and not String(all_lines[hit_at]).contains(str(damage)):
				hit_at += 1
			all_lines.insert(mini(hit_at + 1, all_lines.size()), L.t("remake.sep").join(added))
			text = "\n".join(all_lines)

	if card.flavor_line() != "" and not text.contains(card.flavor_line()):
		text += "\n" + card.flavor_line()
	var sub: PackedStringArray = [L.t("popup.cost", { "v1": ("—" if card.unplayable else ("X" if card.cost_x else str(shown_cost if shown_cost >= 0 else card.cost))) }),
		{ CardView.ATTACK: L.t("popup.kind.attack"), CardView.DEFENSE: L.t("popup.kind.defense"), CardView.EFFECT: L.t("popup.kind.effect"), CardView.USELESS: L.t("popup.kind.useless") }[CardView.kind_of(card)]]
	if tier > 0:
		sub.append(L.t("popup.owner_tier", { "tier": tier }))
	if card.technique:
		sub.append(L.t("popup.technique"))
	var origin:= CardView.origin_text(card)
	if origin != "":
		sub.append(origin)

	var pickable: Array = range(Techniques.FIRST_TIER, Techniques.LAST_TIER + 1) if technique_id != "" else range(1, 6)
	var picture: Control = _with_fittings(holder, card)
	return { "picture": picture, "title": card.shown_name(), "sub": L.t("popup.sub_sep").join(sub), "text": text,
		"breakdown": PackedStringArray() if viewing_other or target == null else _breakdown(target, first_card, info), "terms": card_terms(card, draw_tier, text),
		"tier_table": tier_table(first_card), "tier": view_tier if viewing_other else start_tier,
		"owner_tier": owner_tier, "pickable": pickable,

		"partners": [] if viewing_other else Remake.partner_rows(first_card, info.get("user", null)) }







# 札の絵の下に、付いている仕込みの名前と説明を書く（仕込みが無ければ絵だけ）
static func _with_fittings(holder: Control, card: CardData) -> Control:
	var ids: Array = [card.fitting, card.fitting2].filter(func(id): return String(id) != "" and Fittings.FITTINGS.has(String(id)))
	if ids.is_empty():
		return holder
	var box:= VBoxContainer.new()
	box.name = "CardWithFittings"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 8)
	box.add_child(holder)
	var width: float = holder.custom_minimum_size.x
	for id in ids:
		var head:= UI.make_label(L.t("popup.fitting_head", { "name": Fittings.fitting_name(String(id)) }), 17)
		head.name = "FittingHead"
		head.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
		head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		head.custom_minimum_size.x = width
		box.add_child(head)
		var body:= UI.make_label(Fittings.text_on(card, String(id)), 15)
		body.name = "FittingText"
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size.x = width
		box.add_child(body)
	return box


static func tier_table(card: CardData) -> Dictionary:
	var forms:= {}
	var note:= ""
	var technique_id:= _technique_id(card)
	if technique_id != "":
		for tier in range(1, 6):
			if tier >= Techniques.FIRST_TIER and tier <= Techniques.LAST_TIER:
				forms[tier] = load(Techniques.card_path(technique_id, tier)) as CardData
	else:
		for tier in range(1, 6):
			forms[tier] = card

	var order: Array = []
	var values:= {}
	for tier in [0] + range(1, 6):
		var form: CardData = card if tier == 0 else forms.get(tier, null)
		if form == null:
			continue
		for entry in _numbers_of(form, maxi(tier, 1)):
			if not values.has(entry[0]):
				values[entry[0]] = {}
				order.append(entry[0])
			if tier > 0:
				values[entry[0]][tier] = entry[1]
	var rows: Array = []
	for label in order:
		var cells: Array = []
		var seen:= {}
		for tier in range(1, 6):
			var cell: String = values[label].get(tier, "—")
			cells.append(cell)
			if cell != "—":
				seen[cell] = true

		if seen.size() >= 2:
			var tidy:= _tidy_row(label, cells)
			if not tidy.is_empty():
				rows.append(tidy)
	return { "rows": rows, "note": note }







static func _tidy_row(label: String, cells: Array) -> Array:
	var sep:= L.t("battle.sep.dot")
	var pieces:= label.split("N")
	var count:= pieces.size() - 1
	if count <= 0:
		return [label, cells]
	var numbers: Array = []
	for cell in cells:
		if cell == "—":
			numbers.append(null)
			continue
		var parts:= String(cell).split(sep)
		if parts.size() != count:
			return [label, cells]
		numbers.append(Array(parts))

	var keep: Array = []
	for i in count:
		keep.append(true)
	var now_head:= L.t("r380.now").split("{")[0]
	var at:= label.find(now_head) if now_head != "" else -1
	if at >= 0:
		var close:= label.find("）", at)
		if close > at:
			var before:= label.left(at).count("N")
			var inside:= label.substr(at, close - at + 1).count("N")
			for i in range(before, before + inside):
				keep[i] = false
			label = label.left(at) + label.substr(close + 1)
			pieces = label.split("N")

	var kept_index:= 0
	var text:= String(pieces[0])
	var shown: Array = []
	for i in count:
		if not keep[i]:
			continue
		var values:= {}
		for row in numbers:
			if row != null:
				values[row[i]] = true
		if values.size() == 1:
			text += String(values.keys()[0])
		else:
			text += "N"
			shown.append(i)
		kept_index += 1
		text += String(pieces[kept_index])
	if shown.is_empty():
		return []
	var out_cells: Array = []
	for row in numbers:
		if row == null:
			out_cells.append("—")
			continue
		var bits: PackedStringArray = []
		for i in shown:
			bits.append(row[i])
		out_cells.append(sep.join(bits))
	return [text, out_cells]



static func _technique_id(card: CardData) -> String:
	if not card.technique:
		return ""
	var base:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if not base.begins_with("tech_"):
		return ""
	var id:= base.trim_prefix("tech_")
	id = id.left(id.rfind("_"))
	return id if Techniques.TECHNIQUES.has(id) else ""



static func _numbers_of(card: CardData, tier: int) -> Array:
	var out: Array = []
	if card.damage > 0:
		var damage:= card.scaled(card.damage, tier)
		out.append([L.t("popup.damage"), "%d" % damage if card.hits <= 1 else "%d×%d" % [damage, card.hits]])
	for entry in [[card.block, L.t("popup.block")], [card.block_self, L.t("popup.block_self")], [card.block_front, L.t("popup.block_front")], [card.block_all, L.t("popup.block_all")]]:
		if entry[0] > 0:
			out.append([entry[1], "%d" % card.scaled(entry[0], tier)])
	for part in card.status_parts(tier):
		out.append([("%s %s" % [part[0], Status.display_name(part[1])]).strip_edges(), "%d" % part[2]])

	if card.retain_tier > 0:
		out.append([L.t("popup.held_row"), L.t("popup.held_yes") if tier >= card.retain_tier else L.t("popup.held_no")])

	var digits:= RegEx.create_from_string("\\d+")


	var execute_line:= card.poison_execute_line() if card.poison_execute > 0 else ""
	if card.poison_execute > 0:
		out.append([L.t("popup.poison_execute_row"), "%d" % card.poison_execute])
	for line in card.rule_lines(tier) + (card.x_lines(tier, true) if card.cost_x else PackedStringArray()):
		if execute_line != "" and line == execute_line:
			continue
		var found:= digits.search_all(line)
		if found.is_empty():
			continue
		var numbers: PackedStringArray = []
		for hit in found:
			numbers.append(hit.get_string())
		out.append([digits.sub(line, "N", true), L.t("battle.sep.dot").join(numbers)])
	return out



static func card_terms(card: CardData, tier: int, text: String = "") -> Array:
	var terms: Array = []
	var seen:= {}
	var add:= func(word: String, meaning: String) -> void:
		word = word.strip_edges()


		var key:= term_key(word)
		meaning = meaning.replace("\n", " " if L.spaced() else "")
		if word == "" or meaning == "" or seen.has(word) or seen.has(key) or seen.has("意味:" + meaning):
			return
		seen[word] = true
		seen[key] = true
		seen["意味:" + meaning] = true
		terms.append([word, meaning])

	for part in card.keyword_parts():
		var word: String = part[2]


		add.call(word, Glossary.text_of(word) if Glossary.text_of(word) != "" else part[3])
		for inner in Glossary.find(word):
			if inner != word and (word.begins_with(inner) and word.trim_prefix(inner).is_valid_int()):
				seen[inner] = true

	for part in card.status_parts(tier):
		add.call(Status.display_name(part[1]), Status.text(part[1]))

	if card.cond != "":
		for word in card.cond_terms():
			add.call(L.t("glossary.cond_word", { "word": Glossary.shown_word(word) }) if Glossary.text_of(word) != "" and word in Glossary.COND_TERMS else Glossary.shown_word(word), Glossary.text_of(word))

	for part in card.get_keyword_tooltip().split("\n\n", false):
		var lines:= part.split("\n", false)
		# 「条件」は欄の名前で、用語ではない
		if lines.size() >= 2 and lines[0] != L.t("card.tip.cond"):
			add.call(lines[0], " ".join(lines.slice(1)))

	for word in Glossary.find_listed(text + " " + card.card_name):
		add.call(word, Glossary.meaning_of(word))
	return terms



static func term_key(word: String) -> String:
	var key:= word
	for mark in [" ", "　", "●", "○", Reach.FAR_MARK,"＋", "+", "−", "-", "×", "【", "】", "「", "」"]:
		key = key.replace(mark, "")
	return RegEx.create_from_string("[0-9０-９]").sub(key, "", true)



static func unique_terms(terms: Array, skip: Array = []) -> Array:
	var out: Array = []
	var seen:= {}
	for word in skip:
		seen[term_key(String(word))] = true
	for term in terms:
		var key:= term_key(String(term[0]))
		var meaning:= String(term[1]).replace("\n", " " if L.spaced() else "")
		if key == "" or meaning == "" or seen.has(key) or seen.has("意味:" + meaning):
			continue
		seen[key] = true
		seen["意味:" + meaning] = true
		out.append([term[0], meaning])
	return out



static func _glossary_word_in(word: String) -> String:
	var found:= Glossary.find(word)
	return found[0] if not found.is_empty() else ""



static func _owner_with(target: Node, method: String) -> Node:
	var node: Node = target
	while node != null:
		if node.has_method(method):
			return node
		node = node.get_parent()
	return null



static func _breakdown(target: Control, card: CardData, info: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var user = info.get("user", null)
	var scene: Node = _owner_with(target, "card_breakdown")
	if user == null or scene == null:
		return lines
	var parts: Dictionary = scene.card_breakdown(card, user)
	if scene.has_method("path_move_now_line"):
		if card.cost_x:
			lines.append(CardData.x_now_line(scene._x_card(card, user, scene.energy), user.card_tier()))
		var move_now: String = scene.path_move_now_line(card, user)
		if move_now != "":
			lines.append(move_now)
	var titles:= { "damage": L.t("popup.damage"), "block": L.t("popup.block"), "cost": L.t("popup.cost_word") }
	for kind in ["damage", "block", "cost"]:
		if not parts.has(kind):
			continue
		var row: PackedStringArray = []
		for step in parts[kind]["steps"]:
			if step["active"]:
				row.append("%s %s" % [step["label"], scene.step_value_text(step)])
		# 足し引きが無い時（基本の数だけ）は、面と同じ数なので出さない
		if row.size() <= 1:
			continue
		var total:= str(parts[kind]["total"])
		if parts[kind].get("hits", 1) > 1:
			total += L.t("popup.hits", { "parts": parts[kind]["hits"] })
		lines.append("%s: %s → %s" % [titles[kind], L.t("battle.sep.comma").join(row), total])
	return lines


static func _info_content(target: Control, info: Dictionary) -> Dictionary:
	var picture: Control = null
	if target is Icons.Chip:
		picture = _big_chip(target as Icons.Chip)
	elif info.get("texture") is Texture2D:
		picture = _big_picture(info["texture"])
	elif info.get("icon", "") != "" and Icons.texture(info["icon"]) != null:
		picture = Icons.chip(info["icon"], "", "", 110)
	else:
		for child in target.find_children("*", "Control", true, false):
			if child is Icons.Chip:
				picture = _big_chip(child)
				break
	if picture != null:
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.tooltip_text = ""
	var title: String = info.get("title", "")
	var text: String = info.get("text", "")
	var terms: Array = []
	for word in Glossary.find_listed(_term_source(title + "\n" + text), title):

		if Glossary.meaning_of(word).strip_edges() == text.strip_edges():
			continue
		terms.append([word, Glossary.meaning_of(word)])
	var made:= { "picture": picture, "title": title, "sub": info.get("sub", ""), "text": text, "breakdown": PackedStringArray(), "terms": unique_terms(terms) }
	# ★ごとに数字が変わるもの（道の特性・備品など）は、カードと同じ★ごとの表を出す
	if info.has("tier_table"):
		made["tier_table"] = info["tier_table"]
		made["owner_tier"] = int(info.get("owner_tier", 0))
		made["tier_note"] = String(info.get("tier_note", ""))
	return made


static func _big_chip(from: Icons.Chip) -> Control:
	var chip:= Icons.Chip.new()
	chip.picture = from.picture
	chip.letter = from.letter
	chip.shape = from.shape
	chip.color = from.color
	chip.custom_minimum_size = Vector2(110, 110)
	return chip


static func _big_picture(texture: Texture2D) -> Control:
	var rect:= TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(240, 300)
	return rect


static func _combatant_content(target: Control, info: Dictionary) -> Dictionary:
	var who: Combatant = info["who"]
	var lines: PackedStringArray = []

	var sections: Array = []
	var shown_words: Array = []
	var sub: PackedStringArray = [L.t("popup.hp", { "hp": who.hp, "max_hp": who.max_hp })]
	if who.armor > 0:
		sub.append(L.t("popup.armor", { "armor": who.armor }))
	if who.block > 0:
		sub.append(L.t("popup.block_n", { "block": who.block }))
	var title:= who.display_name
	var picture:= _big_picture(who.image)
	var card_list: Array = []
	var cards_tier:= 0
	if who is Enemy:
		var enemy:= who as Enemy
		var type: Dictionary = EnemyTypes.TYPES.get(enemy.type_id, {})
		if enemy.tier > 0:
			sub.insert(0, "★%d" % enemy.tier)
		if enemy.is_leader:
			sub.insert(0, L.t("popup.leader"))
		if enemy.is_elite():
			sub.insert(0, L.t("popup.elite"))
		picture.flip_h = enemy.mirrored or not enemy.revenant.is_empty()

		var acts: Array = []
		var scene: Node = _owner_with(target, "_action_of")
		# 相手の団（ゴースト）：行動・持ち物ではなく、写しの傭兵の装備と恒久的な強化を出す
		var shadow: Merc = null
		if scene != null and scene.get("ghost_deck") != null:
			shadow = scene.ghost_deck.shadows.get(enemy)
		if shadow != null:
			sub.erase("★%d" % enemy.tier)
			sub.insert(0, "%s ★%d" % [shadow.job_name, shadow.tier])
			_merc_sections(shadow, sections, shown_words)
			sections.append_array(_upgrade_section(shadow))
		elif scene != null and not enemy.is_dead():
			var now: Dictionary = scene._action_of(enemy)
			if not now.is_empty():
				acts.append({ "icon": _action_icon(now), "name": L.t("popup.next_action"), "text": L.t("battle.sep.comma").join(EnemyTypes.describe_action(now)), "color": TERM_COLOR })
		var reach_name: String = Reach.label(enemy.reach, true)
		for n in enemy.pattern.size():
			acts.append({ "icon": _action_icon(enemy.pattern[n]), "name": "", "text": "%d. %s" % [n + 1, L.t("battle.sep.comma").join(EnemyTypes.describe_action(enemy.pattern[n]))] })
		if shadow == null and not acts.is_empty():
			sections.append({ "title": L.t("popup.actions", { "reach_name": reach_name }), "rows": acts })

		var crown_rows: Array = []
		for crown in enemy.crowns:
			var crown_name: String = Crowns.crown_name(crown)
			crown_rows.append({ "icon": "crown_" + crown, "name": L.t("popup.crown", { "crown_name": crown_name }), "text": Crowns.describe(crown, enemy.tier),
				"color": Color(1.0, 0.82, 0.3), "shape": Icons.ROUND, "shape_color": Color(1.0, 0.82, 0.3) })
		if not crown_rows.is_empty():
			sections.append({ "title": L.t("popup.crowns"), "rows": crown_rows })

		if enemy.master_gear != "" and Equipment.ITEMS.has(enemy.master_gear):
			var master_icon:= TextureRect.new()
			master_icon.texture = Equipment.icon(enemy.master_gear)
			master_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			master_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var master_id: String = enemy.master_gear
			var master_row: Dictionary
			if enemy.master_tech.is_empty():
				master_row = { "icon": master_icon, "name": L.t("mf.popup_plain", { "item": Equipment.item_name(master_id) }), "text": MasterFoes.tip(master_id, 0), "color": MasterFoes.GOLD }
			else:
				master_row = { "icon": master_icon, "name": L.t("mf.popup_line", { "item": Equipment.item_name(master_id), "tech": MasterFoes.tech_name(master_id), "turn": MasterFoes.TECH_TURN }) + (L.t("mf.popup_used") if enemy.master_done else ""),
					"text": MasterFoes.tech_text(master_id, Run.act), "color": MasterFoes.GOLD }
			sections.append({ "title": L.t("mf.popup_title"), "rows": [master_row] })

		var trait_rows: Array = []
		for line in EnemyTypes.describe_traits(enemy.traits):
			trait_rows.append(_split_row(line, _trait_icon(line)))
		if not trait_rows.is_empty():
			sections.append({ "title": L.t("popup.traits"), "rows": trait_rows })

		if shadow != null:
			pass
		elif enemy.weapon != "":
			var held:= TextureRect.new()
			held.texture = Equipment.icon(enemy.weapon)
			held.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			held.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sections.append({ "title": L.t("popup.carrying"), "rows": [{ "icon": held, "name": Equipment.item_name(enemy.weapon),
				"text": L.t("battle.sep.comma").join(Equipment.effects(enemy.weapon)), "color": Grades.color(Grades.of_item(enemy.weapon)) }] })
		elif enemy.drop != "" and shadow == null:
			sections.append({ "title": L.t("popup.drops"), "rows": [{ "icon": "fitting", "name": "", "text": Fittings.drop_line(enemy.drop).trim_prefix(L.t("popup.drops_prefix")) }] })
		if shadow == null and not type.is_empty() and EnemyFlavor.text(enemy.type_id) != "":
			lines.append(L.t("popup.flavor", { "text": EnemyFlavor.text(enemy.type_id) }))
	elif who is Merc:
		var merc:= who as Merc
		title = merc.called()
		sub.insert(0, "%s ★%d" % [merc.job_name, merc.tier])

		picture.custom_minimum_size = Vector2(270, 340)
		picture.modulate = merc.portrait_tint()
		sub.append(load("res://scripts/merc_pick.gd").line_text(merc))
		_merc_sections(merc, sections, shown_words, false)
		var tech:= merc.technique_card()
		if tech != null:
			card_list.append([tech, 1])
		for path in merc.cards:
			var one:= load(path) as CardData
			if one != null:
				card_list.append([one, int(merc.cards[path])])
		cards_tier = merc.card_tier()
		if merc.about() != "":
			lines.append(merc.about())

		_merc_sections_tail(merc, sections, shown_words)
		sections.append_array(_upgrade_section(merc))

	var status_rows: Array = []
	for id in who.statuses:
		if int(who.statuses[id]) != 0 and Status.INFO.has(id):
			var full: String = Status.text_for(id, who is Enemy).replace("\n", " " if L.spaced() else "")
			status_rows.append({ "icon": id, "name": "%s %d" % [Status.display_name(id), who.statuses[id]], "text": full,
				"tip": "%s %d\n%s" % [Status.display_name(id), who.statuses[id], full], "color": TERM_COLOR })
			shown_words.append(Status.display_name(id))
	if not status_rows.is_empty():
		sections.append({ "title": L.t("popup.statuses"), "rows": status_rows })
	var text:= "\n".join(lines)
	var all_text:= text
	for section in sections:
		for row in section["rows"]:
			all_text += "\n" + String(row.get("text", ""))
	var words: Array = []
	for word in Glossary.find_listed(_term_source(all_text)):
		words.append([word, Glossary.meaning_of(word)])
	return { "picture": picture, "title": title, "sub": L.t("popup.sub_sep").join(sub), "text": text, "breakdown": PackedStringArray(),
		"sections": sections, "terms": unique_terms(words, shown_words), "cards": card_list, "cards_tier": cards_tier }



# 傭兵の特性・効果・種族・道・冠・装備（自分の傭兵と、相手の団の写しで同じものを出す）
static func _merc_sections(merc: Merc, sections: Array, shown_words: Array, tail: bool = true) -> void:
	var trait_rows: Array = []
	for id in merc.traits:
		if id != "" and Traits.TRAITS.has(id):
			trait_rows.append({ "icon": "", "name": Traits.trait_name(id), "text": Traits.trait_text(id),
				"color": Color(0.55, 0.9, 0.55) if Traits.TRAITS[id]["good"] else Color(1.0, 0.5, 0.45) })
	if not trait_rows.is_empty():
		sections.append({ "title": L.t("popup.merc_traits"), "rows": trait_rows })

	var bone_kind:= DeadBand.kind_of(merc)
	if bone_kind in DeadBand.KINDS or bone_kind == DeadBand.KIND_DEAD:
		sections.append({ "title": L.t("r491.popup.title"), "rows": [{ "icon": "", "name": L.t("r491.kind.%s.ability" % bone_kind),
			"text": L.t("r491.kind.%s.ability_text" % bone_kind), "color": Merc.BONE_TINT }] })
	var perk_rows: Array = []
	for id in merc.perks:
		perk_rows.append({ "icon": "", "name": Perks.perk_name(id), "text": Perks.perk_text(id, merc.tier), "color": TERM_COLOR })
	if not perk_rows.is_empty():
		sections.append({ "title": L.t("popup.merc_perks"), "rows": perk_rows })

	if tail:
		_merc_sections_tail(merc, sections, shown_words)


static func _merc_sections_tail(merc: Merc, sections: Array, shown_words: Array) -> void:
	if Merc.kin_line(merc.kin) != "":
		sections.append({ "title": L.t("popup.kin"), "rows": [{ "icon": "kin_" + merc.kin, "name": L.t("merc.kin." + merc.kin + ".name"),
			"text": L.t("merc.kin." + merc.kin + ".text"), "color": TERM_COLOR }] })

	if merc.path == "axe":
		sections.append({ "title": L.t("popup.path_innate"), "rows": [{ "icon": "", "name": L.t("glossary.splitter.name"),
			"text": L.t("battle.calc.splitter_note"), "color": TERM_COLOR }] })
		shown_words.append(L.t("glossary.splitter.name"))

	if merc.path == "rg_dagger":
		sections.append({ "title": L.t("popup.path_innate"), "rows": [{ "icon": "", "name": L.t("glossary.assassinate.name"),
			"text": L.t("path.innate.assassinate"), "color": TERM_COLOR }] })
		shown_words.append(L.t("glossary.assassinate.name"))

	if merc.crown != "":
		sections.append({ "title": L.t("popup.ally_crown"), "rows": [{ "icon": "crown_" + merc.crown, "name": L.t("crown.chip_title", { "name": Crowns.crown_name(merc.crown) }),
			"text": Crowns.ally_text(merc.crown, merc.tier), "color": Crowns.ALLY_COLOR }] })

	var gear_rows: Array = []
	for gear_id in merc.gear():
		var held:= TextureRect.new()
		held.texture = Equipment.icon(gear_id)
		held.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		held.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gear_rows.append({ "icon": held, "name": "%s: %s" % [Equipment.slot_name(Equipment.ITEMS[gear_id]["slot"]), Equipment.item_name(gear_id)],
			"text": Equipment.describe(gear_id), "color": Grades.color(Grades.of_item(gear_id)) })
	if not gear_rows.is_empty():
		sections.append({ "title": L.t("popup.gear"), "rows": gear_rows })



# 恒久的な強化（最大HP・攻撃・装甲の上乗せ、鍛錬など。特性・種族・冠は別の欄に出る）
static func _upgrade_section(merc: Merc) -> Array:
	var rows: Array = []
	for line in TeamData.upgrade_texts(TeamData.upgrades_of(merc)):
		rows.append({ "icon": "", "name": line, "text": "", "color": TERM_COLOR })
	if rows.is_empty():
		return []
	return [{ "title": L.t("popup.upgrades"), "rows": rows }]


static func _action_icon(action: Dictionary) -> String:
	for part in EnemyTypes.intent_parts(action):
		if part.has("icon"):
			return part["icon"]
	return ""



static func _split_row(line: String, icon: String) -> Dictionary:
	var at:= line.find(": ")
	if at < 0:
		return { "icon": icon, "name": "", "text": line }
	return { "icon": icon, "name": line.left(at), "text": line.substr(at + 2), "color": TERM_COLOR }



const TRAIT_ICONS:= { "毒抜き": "purge_at", "毒を吐き出す": "spit_poison", "堅牢": "sturdy", "群れ": "pack", "起き上がる": "rise", "再生": "regen", "手負いの怒り": "rage", "死に際": "death",
	"臆病": "coward", "吸血": "drain", "がらんどう": "hollow", "剥き出しの怒り": "bare_rage" }
static func _trait_icon(line: String) -> String:
	for word in TRAIT_ICONS:
		if line.begins_with(word) or line.begins_with(L.t("enemy.trait_name." + String(TRAIT_ICONS[word]))):
			return TRAIT_ICONS[word]
	return ""



static func _term_source(text: String) -> String:
	var lines: PackedStringArray = []
	for line in text.split("\n"):
		if not line.strip_edges().begins_with(L.t("popup.quote_open")):
			lines.append(line)
	return "\n".join(lines)



# 文の中で下線の付いていない言葉だけを、1行に並べる。意味は並べず、乗せた時の説明（入れ子）で出す
static func _add_terms(box: VBoxContainer, terms: Array, width: float, text: String = "") -> void:
	var linked:= {}
	for word in Glossary.find_linked(text):
		linked[term_key(word)] = true
	var words: PackedStringArray = []
	for term in terms:
		if words.size() < TERM_LIMIT and not linked.has(term_key(String(term[0]))):
			words.append(Glossary.word_link(String(term[0]), String(term[1])))
	if words.is_empty():
		return
	var row:= _rich("　 ".join(words), 15, width, "Words")
	_link_terms(row)
	box.add_child(row)


# 用語を、説明文に出てくる順に並べる。説明文に無い言葉は後ろへ
static func _by_appearance(terms: Array, text: String) -> Array:
	var keyed: Array = []
	for i in terms.size():
		var at:= text.find(String(terms[i][0]))
		if at < 0:
			at = text.find(term_key(String(terms[i][0])))
		keyed.append([at if at >= 0 else text.length() + 1, i, terms[i]])
	keyed.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	return keyed.map(func(one): return one[2])


# ---------------------------------------------------------------- 下線の言葉の説明
# 説明文の下線の言葉は、乗せると標準の説明（Glossary.LINK の hint）が出る。押せば待たずに固定して出る（指では押す）。

const TipStack:= preload("res://scripts/tip_stack.gd")
static func _link_terms(rich: RichTextLabel) -> void:
	rich.mouse_filter = Control.MOUSE_FILTER_PASS
	rich.meta_underlined = false
	rich.meta_clicked.connect(func(word: Variant) -> void: TipStack.one.open_clicked(String(word), UI.mouse_at))


# 下線の言葉から説明を開ける文
static func linked_text(text: String, font_size: int) -> RichTextLabel:
	var rich:= _rich(Glossary.mark(text, Glossary.LINK), font_size, 0.0, "RowText")
	_link_terms(rich)
	return rich


static func _fill_text(box: VBoxContainer, content: Dictionary, width: float, _target: Control) -> void:
	var title:= UI.make_label(content["title"], 26)
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = width
	box.add_child(title)
	if content["sub"] != "":
		var sub:= UI.make_label(content["sub"], 14)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.custom_minimum_size.x = width
		sub.add_theme_color_override("font_color", SUB_COLOR)
		box.add_child(sub)

	var parts:= UI.split_flavor(content["text"])
	if String(parts[0]) != "":
		var description:= _rich(Glossary.mark(parts[0], Glossary.LINK), 17, width, "Description")
		_link_terms(description)
		box.add_child(description)

	# カードは「何をするか → ほかの言葉 → 今の数字の内訳 → 組むカード → ★ごとの表」の順に並べる
	var is_card: bool = content.has("tier_table")
	if is_card:
		_add_terms(box, _by_appearance(content["terms"], String(parts[0])), width, String(parts[0]))

	var linked_all: String = String(parts[0])
	for section in content.get("sections", []):
		box.add_child(_heading(section["title"], width))
		var rows: Array = []
		for row: Dictionary in section["rows"]:
			var text: String = String(row.get("text", ""))
			# 金や敵の強さの印が入る行は、印を絵で出す形のまま
			if text != "" and not Icons.has_gold(text) and not text.contains(Icons.SKULL_MARK):
				row = row.duplicate()
				row["linked"] = true
				linked_all += "\n" + text
			rows.append(row)
		box.add_child(UI.icon_rows(rows, width, 16, 26))

	var shown_cards: Array = content.get("cards", [])
	if not shown_cards.is_empty():
		box.add_child(_heading(L.t("popup.merc_cards", { "n": shown_cards.reduce(func(sum, pair): return sum + int(pair[1]), 0) }), width))
		var flow:= HFlowContainer.new()
		flow.name = "MercCards"
		flow.custom_minimum_size.x = width
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		box.add_child(flow)
		for pair in shown_cards:
			var card: CardData = pair[0]
			var tier: int = int(content.get("cards_tier", 1))
			var small:= CardView.make_small(card, tier, MERC_CARD_RATIO)
			small.mouse_filter = Control.MOUSE_FILTER_STOP
			small.tooltip_text = "%s\n%s" \
		%[card.shown_name(), card.describe_for_tier(tier)]
			if int(pair[1]) > 1:
				var many:= UI.make_label("×%d" % int(pair[1]), 16)
				many.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
				many.add_theme_color_override("font_outline_color", Color.BLACK)
				many.add_theme_constant_override("outline_size", 6)
				many.position = Vector2(CardView.SIZE.x * MERC_CARD_RATIO - 30, 0)
				many.mouse_filter = Control.MOUSE_FILTER_IGNORE
				small.add_child(many)
			flow.add_child(small)
	var breakdown: PackedStringArray = content["breakdown"]
	if not breakdown.is_empty():
		box.add_child(_heading(L.t("popup.breakdown"), width))
		box.add_child(_rich("\n".join(breakdown).replace("[", "[lb]"), 15, width, "Breakdown"))

	var partner_rows: Array = content.get("partners", [])
	if not partner_rows.is_empty():
		box.add_child(_heading(L.t("remake.popup.partners"), width))
		var bits: PackedStringArray = []
		for row in partner_rows:
			bits.append("[color=#%s]%s[/color]" % ["ffffff" if row["here"] else "8a8f99", String(row["text"]).replace("[", "[lb]")])
		box.add_child(_rich(L.t("remake.sep").join(bits), 15, width, "Partners"))

	if is_card:
		_add_tier_table(box, content["tier_table"], content.get("tier", 0), width, content.get("owner_tier", 0),
			content.get("on_pick", Callable()), content.get("pickable", []), String(content.get("tier_note", "")))
	else:
		_add_terms(box, content["terms"], width, linked_all)
	var flavor:= UI.make_flavor_box(parts[1], 15, width)
	if flavor != null:
		box.add_child(flavor)



const TIER_CELL_WIDTH:= 78.0
const TIER_NOW_BG:= Color(1.0, 0.82, 0.35, 0.2)
const TIER_DIM:= Color(0.62, 0.66, 0.74)

const TIER_LABEL_WIDTH:= 150.0







static func _add_tier_table(box: VBoxContainer, table: Dictionary, tier: int, width: float, owner_tier: int = 0,
		on_pick: Callable = Callable(), pickable: Array = [], below: String = "") -> void:
	var rows: Array = table.get("rows", [])
	var note: String = table.get("note", "")
	box.add_child(_heading(L.t("popup.per_tier"), width))
	if rows.is_empty():
		var same:= UI.make_label(L.t("popup.no_tier_change"), 14)
		same.name = "TierTableEmpty"
		same.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		same.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		same.custom_minimum_size.x = width
		same.add_theme_color_override("font_color", TIER_DIM)
		box.add_child(same)
	else:
		var cell_width: float = maxf(floorf((width - TIER_LABEL_WIDTH - 4.0) / 5.0), TIER_CELL_WIDTH)
		var name_room: int = int((TIER_LABEL_WIDTH - 6.0) / float(UI.fs(14)))
		var grid:= VBoxContainer.new()
		grid.name = "TierTable"
		grid.add_theme_constant_override("separation", 2)
		box.add_child(grid)
		var head_row:= HBoxContainer.new()
		head_row.add_theme_constant_override("separation", 0)
		grid.add_child(head_row)
		var header:= UI.make_label("", 14)
		header.custom_minimum_size.x = TIER_LABEL_WIDTH
		head_row.add_child(header)
		for column in range(1, 6):
			var can_pick: bool = on_pick.is_valid() and column in pickable
			var head:= _tier_cell("" if can_pick else "★%d" % column, column, tier, true, cell_width)
			head.name = "TierHead%d" % column
			var head_label: Label = head.get_child(0)
			head_label.add_theme_color_override("font_color", UI.STAR_COLORS[column])
			if can_pick or column == owner_tier:

				head.remove_child(head_label)
				var stack:= VBoxContainer.new()
				stack.add_theme_constant_override("separation", 0)
				stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
				head.add_child(stack)
				if can_pick:
					head_label.free()
					stack.add_child(_tier_button(column, tier, on_pick, cell_width))
				else:
					stack.add_child(head_label)
				if column == owner_tier:
					var now_mark:= UI.make_label(L.t("popup.tier_now"), 12)
					now_mark.name = "TierNowMark"
					now_mark.add_theme_color_override("font_color", TERM_COLOR)
					now_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
					stack.add_child(now_mark)
			head_row.add_child(head)
		for row in rows:
			var row_name:= String(row[0])
			var long_name: bool = row_name.length() > name_room
			if long_name:
				var above:= UI.make_label(row_name, 14)
				above.name = "TierRowName"
				above.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				above.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				above.custom_minimum_size.x = width
				above.add_theme_color_override("font_color", SUB_COLOR)
				grid.add_child(above)
			var line:= HBoxContainer.new()
			line.name = "TierRow"
			line.add_theme_constant_override("separation", 0)
			grid.add_child(line)
			var name_label:= UI.make_label("" if long_name else row_name, 14)
			if not long_name:
				name_label.name = "TierRowName"
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_label.custom_minimum_size.x = TIER_LABEL_WIDTH
			line.add_child(name_label)
			for column in range(1, 6):
				var cell:= _tier_cell(String(row[1][column - 1]), column, tier, false, cell_width)
				if on_pick.is_valid() and column in pickable:
					cell.mouse_filter = Control.MOUSE_FILTER_STOP
					cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
					cell.gui_input.connect(func(event: InputEvent):
						if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
							cell.accept_event()
							on_pick.call(column))
				line.add_child(cell)
	var small:= UI.make_label(below if below != "" else Settings.guide_t("popup.card_only", {}, box), 12)
	small.name = "TierTableNote"
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	small.custom_minimum_size.x = width
	small.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(small)
	if note != "":
		box.add_child(_rich(note.replace("[", "[lb]"), 14, width, "TierFormNote"))



static func _tier_button(column: int, tier: int, on_pick: Callable, cell_width: float = TIER_CELL_WIDTH) -> Button:
	var button:= Button.new()
	button.name = "TierButton%d" % column
	button.text = "★%d" % column
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(minf(cell_width - 10.0, 96.0), 30)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", UI.fs(15))
	for state in ["normal", "hover", "pressed"]:
		var style:= StyleBoxFlat.new()
		var lit: bool = state != "normal" or column == tier
		style.bg_color = Color(0.333, 0.262, 0.204, 0.95) if state == "hover" else (Color(0.245, 0.193, 0.15, 0.9) if lit else Color(0.18, 0.141, 0.11, 0.9))
		style.border_color = UI.STAR_COLORS[column] if state == "hover" or column == tier else Color(0.4, 0.43, 0.52)
		style.set_border_width_all(2 if state == "hover" or column == tier else 1)
		style.set_corner_radius_all(6)
		style.set_content_margin_all(2)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_color_override("font_color", UI.STAR_COLORS[column])
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.pressed.connect(func(): on_pick.call(column))
	return button



static func _tier_cell(text: String, column: int, tier: int, head: bool, cell_width: float = TIER_CELL_WIDTH) -> PanelContainer:
	var cell:= PanelContainer.new()
	cell.name = "TierCell%d" % column
	cell.custom_minimum_size = Vector2(cell_width, 0)
	var style:= StyleBoxFlat.new()
	style.bg_color = TIER_NOW_BG if column == tier else Color.TRANSPARENT
	style.set_content_margin_all(2)
	cell.add_theme_stylebox_override("panel", style)
	cell.set_meta("now", column == tier)
	cell.set_meta("column", column)
	var label:= UI.make_label(text, 14 if head else 15)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = cell_width - 4.0
	if not head:
		label.add_theme_color_override("font_color", Color.WHITE if column == tier else TIER_DIM)
	cell.add_child(label)
	return cell


static func _heading(text: String, width: float) -> Label:
	var label:= UI.make_label("— %s —" % text, 15)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = width
	label.add_theme_color_override("font_color", TERM_COLOR)
	return label


static func _rich(bbcode: String, font_size: int, width: float, node_name: String) -> RichTextLabel:
	var rich:= RichTextLabel.new()
	rich.name = node_name
	rich.bbcode_enabled = true
	rich.fit_content = true
	rich.scroll_active = false
	rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rich.custom_minimum_size.x = width
	rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rich.add_theme_font_size_override("normal_font_size", UI.fs(font_size))
	rich.text = bbcode
	return rich



static func _quiet(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(node as Control).tooltip_text = ""
		if node.has_meta("detail"):
			node.remove_meta("detail")
		if node.has_meta("glossary_word"):
			node.remove_meta("glossary_word")
	for child in node.get_children():
		_quiet(child)





static func mark_merc(control: Control, merc: Merc) -> void:
	if control == null or merc == null or Settings.touch_mode():
		return
	control.set_meta("detail", { "kind": "combatant", "who": merc })
