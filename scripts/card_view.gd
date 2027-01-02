class_name CardView
extends RefCounted











const SIZE:= Vector2(160, 220)
const ART_DIR:= "res://images/cards/"
const COST_BADGE_SIZE:= 36
const COST_BADGE_MARGIN:= 6

const OWNER_LEFT:= COST_BADGE_MARGIN + COST_BADGE_SIZE + 4

const ATTACK:= "attack"
const DEFENSE:= "defense"
const EFFECT:= "effect"
const USELESS:= "useless"

const BAND_COLORS:= {
	ATTACK: Color(0.66, 0.2, 0.18), DEFENSE: Color(0.2, 0.38, 0.68),
	EFFECT: Color(0.48, 0.28, 0.66), USELESS: Color(0.35, 0.36, 0.4),
}


const FRAMES:= {
	0: ["灰", Color(0.38, 0.4, 0.44), 2, Color(0.13, 0.13, 0.15)],
	1: ["ブロンズ", UI.STAR_COLORS[1], 3, Color(0.15, 0.13, 0.11)],
	2: ["シルバー", UI.STAR_COLORS[2], 3, Color(0.13, 0.14, 0.16)],
	3: ["ゴールド", UI.STAR_COLORS[3], 4, Color(0.18, 0.15, 0.09)],
	4: ["プラチナ", UI.STAR_COLORS[4], 4, Color(0.14, 0.17, 0.18)],
	5: ["ダイア", UI.STAR_COLORS[5], 5, Color(0.1, 0.14, 0.2)],
}

const TAUGHT_BG:= Color(0.1, 0.22, 0.17)
const TAUGHT_WEAVE:= Color(0.62, 0.85, 0.66, 0.14)






const LUXE_TIER:= 4
const MAX_TIER:= 5
const INNER_INSET:= 7.0
const MAX_GROUND_LIFT:= 0.07
const MAX_GLOW_COLOR:= Color(0.62, 0.92, 1.0)
const MAX_GLOW_SIZE:= 9
const MAX_WEAVE_COLOR:= Color(0.7, 0.92, 1.0, 0.09)
const GEM_COLOR:= Color(0.5, 0.9, 1.0)
const MINI_RATIO:= 0.5

const BODY_HEIGHT:= 72.0
const FITTED_MORE:= 26.0

const HINTS:= {
	"card_exhaust": "card.hint.card_exhaust",
	"card_pierce": "card.hint.card_pierce",
	"intent_armor_break": "card.hint.intent_armor_break",
	"card_ignore_block": "card.hint.card_ignore_block",
	"card_ranged": "card.hint.card_ranged",
	"card_reach2": "card.hint.card_reach2",
	"card_all": "card.hint.card_all",
	"card_any": "card.hint.card_any",
	"taunt": "card.hint.taunt",

	"cond_moved": "card.hint.cond_moved",
	"cond_flinched": "card.hint.cond_flinched",
	"cond_combo": "card.hint.cond_combo",
	"cond_wounded": "card.hint.cond_wounded",

	"cond_four": "card.hint.cond_four",
	"cond_five": "card.hint.cond_five",
	"cond_behind": "card.hint.cond_behind",

	"cond_fence": "card.hint.cond_fence",

	"cond_no_guard": "card.hint.cond_no_guard",
}

const KEYWORD_TERMS:= { "card_exhaust": "廃棄", "card_pierce": "貫通", "intent_armor_break": "鎧砕き", "card_ranged": "遠隔",
	"card_reach2": "射程", "card_all": "全体", "taunt": "引き受け" }

static var link_terms:= true

const COND_HINT_KEYS:= { "動かされた": "cond_moved", "怯んだ": "cond_flinched", "連携": "cond_combo", "HP半分以下": "cond_wounded", "4人以上": "cond_four", "5人以上": "cond_five", "背後": "cond_behind", "柵": "cond_fence", "守りなし": "cond_no_guard" }

# 手札では、乗せた時だけ出す言葉（ねらう時に、届かない相手が暗くなるので分かる）
const QUIET_WORDS:= ["card_ranged", "card_reach1", "card_reach2"]
const SPOT_WORDS:= ["card_ranged", "card_reach2", "card_any", "card_all", "card_front"]
const UP_COLOR:= Color(0.5, 0.95, 0.5)

const LASTING_TAG_COLOR:= Color(1.0, 0.72, 0.25)

const STOLEN_TAG_COLOR:= Color(0.78, 0.86, 0.95)
const DOWN_COLOR:= Color(1.0, 0.45, 0.4)

const X_COST_COLOR:= Color(1.0, 0.95, 0.55)



static func kind_of(card: CardData) -> String:
	if card.unplayable:
		return USELESS
	if card.damage > 0:
		return ATTACK
	if card.block + card.block_self + card.block_front + card.block_all > 0:
		return DEFENSE
	return EFFECT



static func art_path(card: CardData) -> String:

	var base:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if card.technique and base.begins_with("tech_"):
		base = base.left(base.rfind("_"))
	for extension in ["png", "svg"]:
		var path:= "%s%s.%s" % [ART_DIR, base, extension]
		if ResourceLoader.exists(path):
			return path
	return ""






static func make(card: CardData, tier: int, owner_name: String = "",
		shown_damage: int = -1, shown_block: Callable = Callable(), shown_cost: int = -1) -> Button:

	UI.raw_depth += 1
	var before: int = CardData.now_damage
	CardData.now_damage = shown_damage
	var made:= _make_face(card, tier, owner_name, shown_damage, shown_block, shown_cost)
	CardData.now_damage = before
	UI.raw_depth -= 1
	return made


static func _make_face(card: CardData, tier: int, owner_name: String = "",
		shown_damage: int = -1, shown_block: Callable = Callable(), shown_cost: int = -1) -> Button:
	var button:= Button.new()
	button.set_meta("ts_card", true)
	button.custom_minimum_size = SIZE

	button.set_meta("detail", { "kind": "card", "card": card, "tier": tier, "shown_damage": shown_damage, "shown_block": shown_block, "shown_cost": shown_cost, "plain_damage": CardData.plain_damage })

	button.set_meta(UI.CARD_FACE, true)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_contents = false
	var frame: Array = FRAMES[clampi(tier, 0, 5)]
	var taught: bool = origin(card).get("kind", "") == "taught"
	var ground: Color = TAUGHT_BG if taught else frame[3]

	if tier >= MAX_TIER:
		ground = ground.lightened(MAX_GROUND_LIFT * (0.5 if taught else 1.0))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style:= StyleBoxFlat.new()
		style.bg_color = ground.lightened(0.06) if state == "hover" else ground
		style.border_color = frame[1]
		style.set_border_width_all(frame[2])
		style.set_corner_radius_all(6)
		if tier >= MAX_TIER:

			style.shadow_color = Color(MAX_GLOW_COLOR, 0.5)
			style.shadow_size = MAX_GLOW_SIZE
		button.add_theme_stylebox_override(state, style)
	if tier >= LUXE_TIER:

		var inner:= Panel.new()
		inner.name = "InnerLine"
		var inner_style:= StyleBoxFlat.new()
		inner_style.bg_color = Color.TRANSPARENT
		inner_style.border_color = Color(0.88, 0.98, 1.0) if tier >= MAX_TIER else (frame[1] as Color).lightened(0.3)
		inner_style.set_border_width_all(1)
		inner_style.set_corner_radius_all(4)
		inner.add_theme_stylebox_override("panel", inner_style)
		inner.position = Vector2(INNER_INSET, INNER_INSET)
		inner.size = SIZE - Vector2(INNER_INSET, INNER_INSET) * 2.0
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(inner)

	if tier >= MAX_TIER and not taught:
		var lattice:= Lattice.new()
		lattice.name = "MaxWeave"
		lattice.color = MAX_WEAVE_COLOR
		lattice.position = Vector2(INNER_INSET + 1, INNER_INSET + 1)
		lattice.size = SIZE - Vector2(INNER_INSET + 1, INNER_INSET + 1) * 2.0
		lattice.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(lattice)

	if taught:
		var weave:= Weave.new()
		weave.name = "TaughtWeave"
		weave.color = TAUGHT_WEAVE
		weave.position = Vector2(4, 4)
		weave.size = SIZE - Vector2(8, 8)
		weave.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(weave)

	var kind:= kind_of(card)

	var art_rect:= Rect2(14, 24, 132, 80) if card.technique else Rect2(22, 32, 116, 68)
	# 届く位置の丸は、名前の帯のすぐ上。絵をその分だけ低くする
	var spots:= Reach.spots_of(card)
	if spots != null:
		art_rect.size.y = 106.0 - Reach.ROW_HEIGHT - 2.0 - art_rect.position.y
	var path:= art_path(card)

	var art_node: Control = null

	if card.face_image != null:
		var face_art:= TextureRect.new()
		art_node = face_art
		face_art.texture = card.face_image
		face_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face_art.position = art_rect.position
		face_art.size = art_rect.size
		face_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(face_art)
	elif path != "":
		var art:= TextureRect.new()
		art_node = art
		art.texture = load(path)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.position = art_rect.position
		art.size = art_rect.size
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(art)
	else:
		var mark:= Icon.new()
		art_node = mark
		mark.kind = { ATTACK: "sword", DEFENSE: "shield", EFFECT: "star", USELESS: "none" }[kind]
		mark.color = BAND_COLORS[kind].lightened(0.35)
		mark.position = art_rect.get_center() - Vector2(26, 26)
		mark.size = Vector2(52, 52)
		button.add_child(mark)

	if card.lasting:
		var lasting_tag:= UI.make_label(L.t("r379.face_tag"), 11)
		var tag_style:= StyleBoxFlat.new()
		tag_style.bg_color = LASTING_TAG_COLOR
		tag_style.set_corner_radius_all(4)
		tag_style.content_margin_left = 4
		tag_style.content_margin_right = 4
		lasting_tag.add_theme_stylebox_override("normal", tag_style)
		lasting_tag.add_theme_color_override("font_color", Color(0.1, 0.08, 0.02))
		lasting_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lasting_tag.name = "LastingTag"
		lasting_tag.position = Vector2(40, -4)
		art_node.add_child(lasting_tag)

	if card.stolen_mark != "":
		var stolen_tag:= UI.make_label(L.t("r493.face_tag." + card.stolen_mark), 11)
		var stolen_style:= StyleBoxFlat.new()
		stolen_style.bg_color = STOLEN_TAG_COLOR
		stolen_style.set_corner_radius_all(4)
		stolen_style.content_margin_left = 4
		stolen_style.content_margin_right = 4
		stolen_tag.add_theme_stylebox_override("normal", stolen_style)
		stolen_tag.add_theme_color_override("font_color", Color(0.06, 0.06, 0.08))
		stolen_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stolen_tag.name = "StolenTag"

		stolen_tag.position = Vector2(4, 44)
		button.add_child(stolen_tag)


	var band:= Panel.new()
	var band_style:= StyleBoxFlat.new()
	band_style.bg_color = BAND_COLORS[kind]
	band_style.set_corner_radius_all(3)
	band.add_theme_stylebox_override("panel", band_style)
	band.position = Vector2(7, 106)
	band.size = Vector2(SIZE.x - 14, 24)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(band)
	var name_label:= UI.make_label(card.shown_name(), 15)

	if L.lang != L.SOURCE:
		UI.fit_text(name_label, 15, 10)
	name_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(name_label)
	if spots != null:
		spots.position = Vector2((band.size.x - spots.size.x) / 2.0, -spots.size.y - 1.0)
		if link_terms:
			Glossary.link(spots, "射程")
		band.add_child(spots)




	var body:= VBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 0)
	body.position = Vector2(5, 131)
	body.size = Vector2(SIZE.x - 10, BODY_HEIGHT)
	body.clip_contents = true
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(body)
	var numbers:= HFlowContainer.new()
	numbers.name = "Numbers"
	numbers.alignment = FlowContainer.ALIGNMENT_CENTER
	numbers.add_theme_constant_override("h_separation", 8)
	numbers.add_theme_constant_override("v_separation", -3)
	numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(numbers)

	var both_numbers: bool = card.damage > 0 and block_of(card) > 0
	var number_size:= 19 if both_numbers else 22
	if both_numbers:
		numbers.add_theme_constant_override("v_separation", -5)
		# 横に並べると枠に触れるときは、早めに2段にする
		numbers.add_theme_constant_override("h_separation", 24)
	if card.damage > 0:
		var base_damage:= card.scaled(card.damage, tier)
		var damage:= shown_damage if shown_damage >= 0 else base_damage
		var text:= "%d" % damage if card.hits <= 1 else "%d ×%d" % [damage, card.hits]

		if card.cost_x:
			text = L.t("card.view.x_" + card.x_kind, { "n": damage }) if L.has("card.view.x_" + card.x_kind) else "%d" % damage

		# 剣の印だけで攻撃と分かるので、「攻撃」の字は出さない
		_add_number(numbers, "sword", text, damage, base_damage, "", number_size)
	var block_base:= block_of(card)
	if block_base > 0:
		var base_block:= card.scaled(block_base, tier)
		var block: int = shown_block.call(block_base) if shown_block.is_valid() else base_block

		_add_number(numbers, "shield", L.t("card.view.x_times", { "n": block }) if card.cost_x else "%d" % block, block, base_block, "" if block_receiver(card) == "ally" else L.t("card.view.block_to." + block_receiver(card)), number_size, block_receiver(card) == "self")





	var status_parts:= card.status_parts(tier)
	# 丸で分かる言葉（射程2・遠隔・前2体・全体）は、字では書かない
	var keyword_parts:= card.keyword_parts().filter(func(word): return spots == null or word[0] not in SPOT_WORDS)
	if not status_parts.is_empty() or not keyword_parts.is_empty():
		var status_row:= HFlowContainer.new()
		status_row.name = "Words"
		status_row.alignment = FlowContainer.ALIGNMENT_CENTER

		var wide:= L.lang != L.SOURCE
		var word_icon:= 13 if wide else 15
		var word_font:= 11 if wide else 12
		status_row.add_theme_constant_override("h_separation", 4 if wide else 7)
		status_row.add_theme_constant_override("v_separation", -2)
		status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(status_row)

		for word in keyword_parts:
			var mark:= Icons.number(word[0], word[2], word[2], "", word_icon, word_font, Color(0.86, 0.89, 0.95))
			mark.add_theme_constant_override("separation", 2)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark.tooltip_text = ""
			if word[0] in QUIET_WORDS:
				mark.name = "QuietWord_" + String(word[0])

			if link_terms and KEYWORD_TERMS.has(word[0]):
				Glossary.link(mark, KEYWORD_TERMS[word[0]])
			status_row.add_child(mark)

		for part in status_parts:
			var status:= Icons.number(part[1], Status.display_name(part[1]),
				"%s%s %d" % [part[0] + " " if part[0] != "" else "", Status.display_name(part[1]), part[2]], "", word_icon, word_font)
			status.add_theme_constant_override("separation", 2)
			status.mouse_filter = Control.MOUSE_FILTER_IGNORE
			status.tooltip_text = ""
			if link_terms:
				Glossary.link(status, Status.term(part[1]))
			status_row.add_child(status)

	var detail_lines: PackedStringArray = card.detail_lines(tier, shown_block, false)

	if not Settings.card_term_notes:
		var term_only:= term_only_lines()
		detail_lines = PackedStringArray(Array(detail_lines).filter(func(line): return line not in term_only))

	# 火薬は、説明の窓と同じ言い方にする
	if card.powder and L.lang == L.SOURCE:
		var at_powder:= detail_lines.find(L.t("pr.line.powder"))
		if at_powder >= 0:
			var hit:= Array(detail_lines).find_custom(func(line): return line.ends_with("ダメージ"))
			if hit >= 0:
				detail_lines[hit] += "、【鎧砕き】"
				detail_lines.remove_at(at_powder)
			else:
				detail_lines[at_powder] = L.t("pr.line.powder_short")

	var full_lines:= detail_lines.duplicate()


	var used: float = 2.0
	if card.damage > 0 or block_base > 0:
		used += 45.0 if both_numbers else 30.0

	var word_slots:= status_parts.size()
	for word in keyword_parts:
		word_slots += 2 if String(word[2]).length() >= 10 else 1
	used += 16.0 * ceili(word_slots / 2.0)



	var detail_size:= 11
	var body_height:= BODY_HEIGHT
	var rows:= wrap_lines(detail_lines, DETAIL_UNITS)
	if rows.size() * DETAIL_ROW > body_height - 5.0 - used:
		detail_size = 10
		rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)

	if rows.size() * DETAIL_ROW > body_height - 5.0 - used:
		detail_lines = tighten_lines(detail_lines)
		rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)

	if rows.size() * DETAIL_ROW > body_height - 5.0 - used:
		var long_cond:= card.cond_line(tier)
		var at:= detail_lines.find(long_cond) if long_cond != "" else -1
		if at >= 0:
			detail_lines[at] = card.cond_line(tier, true)
			rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)


	if rows.size() * DETAIL_ROW > body_height - 5.0 - used:
		var common:= common_lines()
		var plain:= PackedStringArray(Array(detail_lines).filter(func(line): return line not in common))


		for gain in [COMPACT_GAIN, COMPACT_MORE]:
			if wrap_lines(plain, DETAIL_UNITS_SMALL).size() * DETAIL_ROW <= body_height - 5.0 - used:
				break
			body_height += gain
			body.position.y -= gain
			body.size.y += gain
			band.position.y -= gain
			if art_node is TextureRect:
				art_node.size.y -= gain
			elif art_node != null:
				art_node.position.y -= gain / 2.0


	if rows.size() * DETAIL_ROW > body_height - 5.0 - used:
		var shorts:= card.face_shorts(tier)
		var common_list:= common_lines()
		for i in range(detail_lines.size() - 1, -1, -1):
			var plain_now:= PackedStringArray(Array(detail_lines).filter(func(line): return line not in common_list))
			if wrap_lines(plain_now, DETAIL_UNITS_SMALL).size() * DETAIL_ROW <= body_height - 5.0 - used:
				break
			if shorts.has(detail_lines[i]):
				detail_lines[i] = shorts[detail_lines[i]]

		var at:= 0
		while at < detail_lines.size() - 1:
			var plain_left:= PackedStringArray(Array(detail_lines).filter(func(line): return line not in common_list))
			if wrap_lines(plain_left, DETAIL_UNITS_SMALL).size() * DETAIL_ROW <= body_height - 5.0 - used:
				break
			var joined: String = detail_lines[at] + L.t("card.dot") + detail_lines[at + 1]
			if detail_lines[at] not in common_list and detail_lines[at + 1] not in common_list and wrap_lines(PackedStringArray([joined]), DETAIL_UNITS_SMALL).size() == 1:
				detail_lines[at] = joined
				detail_lines.remove_at(at + 1)
			else:
				at += 1
		rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)
	# 仕込みの文は最後に並ぶので、入りきらないと真っ先に消えていた。付けた効果が見えるように、絵を少し縮めて文の欄を広げる
	if card.fitting != "":
		var lacking:= ceilf(rows.size() * DETAIL_ROW - (body_height - 5.0 - used))
		if lacking > 0.0:
			var grow: float = minf(lacking, FITTED_MORE)
			body_height += grow
			body.position.y -= grow
			body.size.y += grow
			band.position.y -= grow
			if art_node is TextureRect:
				art_node.size.y -= grow
			elif art_node != null:
				art_node.position.y -= grow / 2.0
	while rows.size() * DETAIL_ROW > body_height - 5.0 - used and not detail_lines.is_empty():
		var drop:= detail_lines.size() - 1
		for i in range(detail_lines.size() - 1, -1, -1):
			if detail_lines[i] in common_lines():
				drop = i
				break


		var cond_short:= card.cond_line(tier, true)
		if cond_short != "" and detail_lines[drop] == cond_short and card.cond_name() != "":
			var word_only:= card.cond_word_only()
			if word_only != cond_short:
				detail_lines[drop] = word_only
				rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)
				continue
		detail_lines.remove_at(drop)
		rows = wrap_lines(detail_lines, DETAIL_UNITS_SMALL)


	var common_now:= common_lines()
	button.set_meta("face_cut", PackedStringArray(Array(full_lines).filter(func(line): return line not in detail_lines and line not in common_now)))
	button.set_meta("face_lines", detail_lines.duplicate())
	var source_lines:= detail_lines.duplicate()
	var used_above:= used
	var short_of:= card.face_shorts(tier)
	body.set_meta("short_lines", PackedStringArray(Array(source_lines).map(func(line): return short_of.get(line, line))))
	body.set_meta("grown", body_height - BODY_HEIGHT)
	body.set_meta("band", band)
	body.set_meta("art", art_node)
	detail_lines = rows
	used += DETAIL_ROW * detail_lines.size()
	var hints: PackedStringArray = []
	# 新しい見た目では、カードに用語の説明を付けない（詳しくはカーソルで）
	var term_notes: bool = Settings.card_term_notes and not Admin.new_ui()
	if not term_notes:
		status_parts = []
		keyword_parts = []
	for part in status_parts:
		if Status.short_text(part[1]) != "" and Status.short_text(part[1]) not in hints:
			hints.append(Status.short_text(part[1]))
	for word in keyword_parts:
		if HINTS.has(word[0]):
			hints.append(L.t(HINTS[word[0]]))
	for term in (card.cond_terms() if term_notes else []):
		if COND_HINT_KEYS.has(term) and L.t(HINTS[COND_HINT_KEYS[term]]) not in hints:
			hints.append(L.t(HINTS[COND_HINT_KEYS[term]]))
	for hint in hints:

		var hint_rows:= wrap_lines(PackedStringArray([hint]), DETAIL_UNITS if detail_size == 11 else DETAIL_UNITS_SMALL)
		if used + DETAIL_ROW * hint_rows.size() > body_height - 4.0:
			break
		source_lines.append(hint)
		detail_lines.append_array(hint_rows)
		used += DETAIL_ROW * hint_rows.size()
	var detail_text:= "\n".join(detail_lines)
	if true:
		var detail:= UI.make_label(detail_text, detail_size)
		detail.name = "Detail"
		detail.visible = detail_text != ""
		detail.clip_text = true
		detail.add_theme_color_override("font_color", Color(0.82, 0.85, 0.92))

		if Remake.pass_missing(card):
			detail.add_theme_color_override("font_color", PASS_MISSING_COLOR)
			detail.set_meta("pass_missing", true)
		detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		detail.add_theme_constant_override("line_spacing", -2)
		detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail.set_meta("source", source_lines)
		detail.set_meta("size", detail_size)
		detail.set_meta("height", maxf(body_height - 5.0 - used_above, detail_lines.size() * DETAIL_ROW))
		body.add_child(detail)
		detail.resized.connect(_fit_detail.bind(detail))


	if card.fitting != "":

		var fitted:= Fittings.chip(card.fitting, Fittings.CARD_ICON_SIZE)
		fitted.name = "FittingChip"

		fitted.position = Vector2(-6, SIZE.y - Fittings.CARD_ICON_SIZE + 8)
		fitted.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(fitted)

		if card.fitting2 != "":
			var second:= Fittings.chip(card.fitting2, Fittings.CARD_ICON_SIZE)
			second.name = "FittingChip2"
			second.position = Vector2(-6 + Fittings.CARD_ICON_SIZE - 4, SIZE.y - Fittings.CARD_ICON_SIZE + 8)
			second.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(second)

	if tier > 0:
		var stars:= UI.make_label("★".repeat(tier), 10)
		stars.add_theme_color_override("font_color", frame[1])
		stars.position = Vector2(0, 203)
		stars.size = Vector2(SIZE.x, 14)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(stars)


	if card.technique:
		var crest:= Icon.new()
		crest.kind = "crest"
		crest.color = frame[1]
		crest.position = Vector2(SIZE.x / 2 - 20, -15)
		crest.size = Vector2(40, 22)
		button.add_child(crest)

	_add_luxe(button, tier, card.technique)

	# 仕込みで減ったコストも、戦闘の外の絵に入れる（戦闘中は、減らしたあとの数が shown_cost で来る）
	var cost:= maxi(card.cost - card.cost_cut, 0) if shown_cost < 0 else shown_cost

	if shown_cost < 0 and card.max_tier_free and tier >= 5:
		cost = 0

	var cost_badge:= make_cost_badge("—" if card.unplayable else ("X" if card.cost_x else str(cost)))
	if card.cost_x:
		cost_badge.set_meta("cost_x", true)
		cost_badge.get_child(0).add_theme_color_override("font_color", X_COST_COLOR)
	elif cost < card.cost:
		cost_badge.get_child(0).add_theme_color_override("font_color", UP_COLOR)
	button.add_child(cost_badge)
	if card.risky():
		button.add_child(_risk_mark())

	_add_origin_mark(button, card, ORIGIN_MARK_SIZE)
	if owner_name != "":
		var owner_label:= UI.make_label(MercTypes.shown_name(owner_name), 13)
		owner_label.name = "OwnerName"
		owner_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
		owner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

		owner_label.position = Vector2(OWNER_LEFT, 7)
		owner_label.size = Vector2(SIZE.x - OWNER_LEFT - 4, 18)
		owner_label.clip_text = true
		owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_child(owner_label)
	# 字の幅は、画面に載ってからでないと正しく測れない
	button.ready.connect(fit_body.bind(button, SIZE.x), CONNECT_ONE_SHOT)
	return button



const DETAIL_UNITS:= 13.0
const DETAIL_UNITS_SMALL:= 14.5
const DETAIL_ROW:= 12.0

const COMPACT_GAIN:= 14.0

const COMPACT_MORE:= 12.0

static func common_lines() -> Array:
	return ["card.line.self_block", "card.line.front_block", "card.line.all_block"].map(func(key): return L.t(key))





static func face_missing(card: CardData, tier: int) -> PackedStringArray:
	var node:= make(card, tier)
	var cut: PackedStringArray = node.get_meta("face_cut", PackedStringArray())
	var shown: PackedStringArray = node.get_meta("face_lines", PackedStringArray())
	node.free()
	var missing: PackedStringArray = []
	var cond_full:= card.cond_line(tier)
	var shorts:= card.face_shorts(tier)
	for line in cut:

		var short_form: String = shorts.get(line, line)
		if Array(shown).any(func(row): return (String(row) + L.t("card.dot")).contains(short_form + L.t("card.dot")) or String(row).begins_with(line)):
			continue
		if line == L.t("remake.line.cond_only"):
			continue
		if line == cond_full and (card.cond_line(tier, true) in shown or card.cond_word_only() in shown):
			continue
		if line == appraise_line() and Array(shown).any(func(row): return String(row).contains(appraise_tight())):
			continue
		missing.append(line)
	return missing



static func term_only_lines() -> Array:
	return []

const NO_LINE_START:= "、。）」】％%＋+ー"

const COUNTER_LETTERS:= "枚回体人つ度本倍"




const APPRAISE_LINE:= "最後の1体として倒したら、落とす物＋1"


static func appraise_line() -> String:
	return CardData.text_of(APPRAISE_LINE)



static func appraise_tight() -> String:
	return L.t("card.view.appraise_tight")



static func tighten_lines(lines: PackedStringArray) -> PackedStringArray:
	var appraise:= lines.find(appraise_line())
	if appraise < 0:
		return lines
	var gold_head:= L.t("card.rule.kill_gold", { "n": "" })
	for i in lines.size():
		if lines[i].begins_with(gold_head):
			var result:= lines.duplicate()
			result[i] = "%s%s%s" % [lines[i], L.t("card.dot"), appraise_tight()]
			result.remove_at(appraise)
			return result
	return lines



static func wrap_lines(lines: PackedStringArray, units: float) -> PackedStringArray:
	var rows: PackedStringArray = []
	for line in lines:

		if not _has_wide_letter(line):
			rows.append_array(_wrap_words(line, units))
			continue
		var first_row:= rows.size()
		var row:= ""
		var width:= 0.0
		for i in line.length():
			var letter:= line[i]
			var step:= 0.56 if letter.unicode_at(0) < 8192 else 1.0
			if width + step > units and row != "":

				# 【貫通】の途中では割らない。「】」だけがはみ出す時も、【 から送る
				var in_mark: bool = row.rfind("【") > 0 and row.rfind("【") > row.rfind("】")
				if letter in NO_LINE_START and row.length() > 1 and not in_mark:
					# 送る字も行の頭に置けない字（「】＋8」の「】」）なら、その前の字から送る
					var take:= 1
					while take + 1 < row.length() and row[row.length() - take] in NO_LINE_START:
						take += 1
					# 「＋16、」の「、」で送る時も、数は途中で割らない
					var head:= _number_tail(row.left(row.length() - take + 1))
					if head > 1 and head < row.length() - take and row[head - 1] not in NO_LINE_START:
						take = row.length() - head + (1 if row[head] in NO_LINE_START else 0)
					rows.append(row.left(row.length() - take))
					row = row.right(take)
					width = _units_of(row)

				elif _open_paren_at(row) > 0:
					var cut:= _open_paren_at(row)
					rows.append(row.left(cut))
					row = row.substr(cut)
					width = _units_of(row)

				elif in_mark:
					var cut:= row.rfind("【")
					rows.append(row.left(cut))
					row = row.substr(cut)
					width = 0.0
					for j in row.length():
						width += 0.56 if row.unicode_at(j) < 8192 else 1.0

				elif _number_tail(row) > 0 and (_number_letter(letter) or letter in COUNTER_LETTERS or not _ascii_letter(row[_number_tail(row) - 1])):
					var cut:= _number_tail(row)
					rows.append(row.left(cut))
					row = row.substr(cut)
					width = 0.0
					for j in row.length():
						width += 0.56 if row.unicode_at(j) < 8192 else 1.0
				else:
					rows.append(row)
					row = ""
					width = 0.0
			row += letter
			width += step
		if row != "":
			rows.append(row)

			if rows.size() - first_row >= 2:
				_lift_orphan(rows, units)

			for k in range(first_row, rows.size() - 1):
				var open_at:= _open_paren_at(rows[k])
				if open_at > 0 and _units_of(rows[k].substr(open_at) + rows[k + 1]) <= units:
					rows[k + 1] = rows[k].substr(open_at) + rows[k + 1]
					rows[k] = rows[k].left(open_at)
			for k in range(first_row + 1, rows.size()):
				if rows[k] != "" and rows[k][0] in NO_LINE_START and rows[k - 1].length() > 2:
					var above:= rows[k - 1]
					var take:= 1
					while take + 1 < above.length() and above[above.length() - take] in NO_LINE_START:
						take += 1
					if _units_of(above.right(take) + rows[k]) <= units:
						rows[k] = above.right(take) + rows[k]
						rows[k - 1] = above.left(above.length() - take)
	return rows



# 手札で隣のカードに隠れる分を除いた幅（shown）に、数字と文を収める。収まらない札は元の形のまま
static func fit_body(button: Control, shown: float) -> bool:
	var body: Control = button.get_node_or_null("Body")
	if body == null:
		return true
	var detail: Label = body.get_node("Detail")
	if not detail.has_meta("full_text"):
		detail.set_meta("full_text", detail.text)
	var text: String = detail.get_meta("full_text")
	var font: int = detail.get_meta("size")
	for mark in body.get_meta("moved_marks", []):
		mark.visible = true
	var moved_marks:= []
	var moved_lines: PackedStringArray = []
	var left:= 5.0
	var wide:= SIZE.x - 10.0
	var more:= 0.0
	var pushed:= 0.0
	var fits:= true
	var over: bool = body.get_children().any(func(row): return row.name == "Words" and row.get_children().any(func(one): return one.visible and one.get_combined_minimum_size().x > wide))
	if shown < SIZE.x - 1.0 or over:
		var room:= minf(shown - 8.0, wide)
		for row in body.get_children():
			if row is FlowContainer:
				var before:= _flow_rows(row, wide)
				for one in row.get_children():
					if not one.visible or one.get_combined_minimum_size().x <= room:
						continue
					# 1つで幅を超える印は、折り返せるように文の欄へ移す
					if row.name == "Words" and one.get_child_count() > 1 and one.get_child(1) is Label:
						one.visible = false
						moved_marks.append(one)
						moved_lines.append(one.get_child(1).text)
					else:
						fits = false
				# 横に並べきれない印は、次の段へ回す
				pushed += 16.0 * (_flow_rows(row, room) - before)
		var spare: float = maxf(FITTED_MORE - float(body.get_meta("grown", 0.0)), 0.0)
		if fits:
			fits = false
			var long: PackedStringArray = moved_lines + detail.get_meta("source")
			var short: PackedStringArray = moved_lines + body.get_meta("short_lines")
			for try in [[11, 0.0, long], [10, 0.0, long], [10, spare, long], [10, spare, short], [10, spare + DETAIL_ROW, short]]:
				if try[0] > font:
					continue
				var rows:= wrap_lines(try[2], room / try[0])
				var need: float = maxf(rows.size() * DETAIL_ROW + pushed - float(detail.get_meta("height")), 0.0)
				if need <= try[1]:
					text = "\n".join(rows)
					font = try[0]
					more = need
					fits = true
					break
		if fits:
			left = 4.0
			wide = room
		else:
			for mark in moved_marks:
				mark.visible = true
			moved_marks = []
	body.set_meta("moved_marks", moved_marks)
	body.position.x = left
	body.size.x = wide
	detail.text = text
	detail.visible = text != ""
	detail.add_theme_font_size_override("font_size", font)
	# 名前と射程の丸も、見える幅の真ん中へ寄せる
	var band: Control = body.get_meta("band")
	var covered: float = maxf(SIZE.x - shown, 0.0)
	for part in band.get_children():
		if part is Label:
			part.offset_right = - covered
		elif part is Control:
			part.position.x = (band.size.x - covered - part.size.x) / 2.0
	# 右上の丸い印（相方の武器など）も、隣のカードに隠れない所へ寄せる
	var origin_mark: Control = button.get_node_or_null("OriginMark")
	if origin_mark != null:
		if not origin_mark.has_meta("home_x"):
			origin_mark.set_meta("home_x", origin_mark.position.x)
		origin_mark.position.x = float(origin_mark.get_meta("home_x")) - covered
	# 行が増えた分だけ、名前の帯を上げて絵を低くする（前に上げた分は戻してから）
	var moved: float = more - float(body.get_meta("raised", 0.0))
	if moved != 0.0:
		body.set_meta("raised", more)
		body.position.y -= moved
		body.size.y += moved
		var art: Control = body.get_meta("art")
		band.position.y -= moved
		if art is TextureRect:
			art.size.y -= moved
		else:
			art.position.y -= moved / 2.0
	return fits



static func _flow_rows(row: Control, room: float) -> int:
	var gap: float = row.get_theme_constant("h_separation")
	var count:= 0
	var at:= 0.0
	for one in row.get_children():
		if not one.visible:
			continue
		count = maxi(count, 1)
		var need: float = one.get_combined_minimum_size().x
		if at > 0.0 and at + gap + need > room:
			count += 1
			at = need
		else:
			at += need + (gap if at > 0.0 else 0.0)
	return count



static func _open_paren_at(row: String) -> int:
	var at:= maxi(row.rfind("("), row.rfind("（"))
	if at <= 0 or at < maxi(row.rfind(")"), row.rfind("）")) or row.length() - at > 6:
		return -1
	return at



static func _has_wide_letter(line: String) -> bool:
	for i in line.length():
		var code:= line.unicode_at(i)
		if (code >= 12352 and code <= 12543) or (code >= 19968 and code <= 40959) or (code >= 65281 and code <= 65374):
			return true
	return false



static func _units_of(text: String) -> float:
	var width:= 0.0
	for i in text.length():
		width += 0.56 if text.unicode_at(i) < 8192 else 1.0
	return width



static func _wrap_words(line: String, units: float) -> PackedStringArray:
	var words: PackedStringArray = []
	var depth:= 0
	var word:= ""
	for letter in line:
		if letter == " " and depth == 0:
			words.append(word)
			word = ""
			continue
		if letter == "[":
			depth += 1
		elif letter == "]":
			depth = maxi(depth - 1, 0)
		word += letter
	words.append(word)

	var fitted: PackedStringArray = []
	for one in words:
		if _units_of(one) > units and one.contains(" "):
			fitted.append_array(one.split(" "))
		else:
			fitted.append(one)
	words = fitted
	var rows: PackedStringArray = []
	var row:= ""
	for one in words:
		var next:= one if row == "" else row + " " + one
		if _units_of(next) <= units or row == "":
			row = next
		else:
			rows.append(row)
			row = one

		while _units_of(row) > units and row.length() > 1:
			var cut:= row.length() - 1
			while cut > 1 and _units_of(row.left(cut)) > units:
				cut -= 1
			rows.append(row.left(cut))
			row = row.substr(cut)
	if row != "":
		rows.append(row)
	return rows



static func _number_letter(letter: String) -> bool:
	return (letter >= "0" and letter <= "9") or (letter >= "０" and letter <= "９") or letter == "."



static func _number_start(row: String) -> int:
	var at:= row.length()
	while at > 0 and _number_letter(row[at - 1]):
		at -= 1
	if at == row.length():
		return -1
	if at > 0 and row[at - 1] in "＋−+-×":
		at -= 1
	return at



static func _number_tail(row: String) -> int:
	if row.length() > 1 and row[row.length() - 1] in "＋−+-×":
		return row.length() - 1
	return _number_start(row)



static func _ascii_letter(letter: String) -> bool:
	return (letter >= "A" and letter <= "Z") or (letter >= "a" and letter <= "z")


static func _lift_orphan(rows: PackedStringArray, units: float) -> void:
	if rows.size() < 2:
		return
	var last:= rows[rows.size() - 1]
	var count:= 0
	for letter in last:
		if not letter in "、。）」』】・…":
			count += 1
	if count > 2 or count == 0:
		return
	var before:= rows[rows.size() - 2]
	var take:= 3
	if before.length() <= take + 2:
		return
	var moved:= before.right(take)

	if moved.contains("【") or moved.contains("】") or _number_letter(before[before.length() - take - 1]) and _number_letter(moved[0]):
		return
	var width:= 0.0
	for letter in moved + last:
		width += 0.56 if letter.unicode_at(0) < 8192 else 1.0
	if width > units:
		return
	rows[rows.size() - 2] = before.left(before.length() - take)
	rows[rows.size() - 1] = moved + last




# 説明がカードの下で切れるときだけ、収まるまで字を小さくする
static func _fit_detail(detail: Label) -> void:
	var size:= detail.get_theme_font_size("font_size")
	while size > 8 and detail.size.y > 8.0 and detail.get_line_count() * (detail.get_line_height() + detail.get_theme_constant("line_spacing")) > detail.size.y + 1.0:
		size -= 1
		detail.add_theme_font_size_override("font_size", size)


static func make_small(card: CardData, tier: int, ratio: float,
		shown_damage: int = -1, shown_block: Callable = Callable()) -> Control:
	var holder:= Control.new()
	holder.custom_minimum_size = SIZE * ratio
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face:= make(card, tier, "", shown_damage, shown_block)
	face.scale = Vector2(ratio, ratio)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = SIZE
	holder.add_child(face)

	if ratio < MINI_RATIO:
		_strip_motion(face)


	var from:= origin(card)
	if not from.is_empty():
		holder.tooltip_text = from["text"]
		if ORIGIN_MARK_SIZE * ratio < ORIGIN_MARK_SCREEN:
			var old:= face.get_node_or_null("OriginMark")
			if old != null:
				face.remove_child(old)
				old.queue_free()
			_add_origin_mark(face, card, minf(ORIGIN_MARK_SCREEN / ratio, ORIGIN_MARK_MAX))
	return holder





static func _add_luxe(button: Control, tier: int, technique: bool) -> void:
	if tier < LUXE_TIER:
		return
	var frame: Array = FRAMES[clampi(tier, 0, 5)]
	var trims:= Trims.new()
	trims.name = "CornerTrims"
	trims.color = (frame[1] as Color).lightened(0.18 if tier >= MAX_TIER else 0.1)
	trims.rivet = GEM_COLOR if tier >= MAX_TIER else Color(0.95, 0.96, 1.0)
	trims.position = Vector2.ZERO
	trims.size = SIZE
	button.add_child(trims)
	if tier < MAX_TIER:
		return
	var gem:= Gem.new()
	gem.name = "TopGem"
	gem.color = GEM_COLOR

	var side:= 15.0 if technique else 18.0
	gem.size = Vector2(side, side)
	gem.position = Vector2(SIZE.x / 2.0 - side / 2.0, -12.0 if technique else -13.0)
	button.add_child(gem)
	var sheen:= Sheen.new()
	sheen.name = "FrameSheen"
	sheen.position = Vector2.ZERO
	sheen.size = SIZE
	button.add_child(sheen)



static func motion_on() -> bool:
	return Effects.enabled and not Settings.fast_effects and not Settings.very_fast and Settings.background_motion and not Settings.light_mode



static func _strip_motion(face: Control) -> void:
	var sheen:= face.get_node_or_null("FrameSheen")
	if sheen != null:
		face.remove_child(sheen)
		sheen.queue_free()
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style:= face.get_theme_stylebox(state) as StyleBoxFlat
		if style != null and style.shadow_size > 0:
			var plain:= style.duplicate() as StyleBoxFlat
			plain.shadow_size = 0
			face.add_theme_stylebox_override(state, plain)



const PASS_MISSING_COLOR:= Color(0.5, 0.5, 0.55)





const ORIGIN_MARK_SIZE:= 30.0
const ORIGIN_MARK_SCREEN:= 20.0
const ORIGIN_MARK_MAX:= 44.0

const LINE_ICONS:= MercTypes.LINE_ICONS





static func origin(card: CardData) -> Dictionary:
	if card == null or card.technique:
		return {}
	var id:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if id == "":
		return {}

	if Lessons.is_taught(id):
		return { "kind": "taught", "icon": Lessons.MARK_ICON, "grade": Lessons.grade_of(id),
			"text": L.t("card.origin.taught", { "grade": Grades.grade_name(Lessons.grade_of(id)) }) }
	if id in Events.LESSONS:
		var teacher:= "老いた剣の師"
		for event_id in Events.EVENTS:
			if Events.EVENTS[event_id].get("lessons", false):
				teacher = Events.event_name(event_id)
		return { "kind": "event", "icon": "card_event", "text": L.t("card.origin.event", { "event": teacher }) }
	if Merc.WOUND_CARD.get_file().get_basename() == id:
		return { "kind": "event", "icon": "card_event", "text": L.t("card.origin.wound") }

	if id in [Merc.BURDEN_CARD, Merc.DREAD_CARD, Merc.BOND_CARD].map(func(path): return path.get_file().get_basename()):
		return { "kind": "event", "icon": "card_event", "text": L.t("card.origin.event_cost") }

	if id in Ev313.JUNK_IDS:
		return { "kind": "event", "icon": "card_event", "text": L.t("card.origin.event_cost") }
	if id in [Ev313.BLOOD_SIP, Ev313.MIST_BODY]:
		return { "kind": "event", "icon": "card_event", "text": L.t("card.origin.event", { "event": Events.event_name("ev_blood_drinkers" if id == Ev313.BLOOD_SIP else "ev_ghost_council") }) }
	for notable_id in Notables.NOTABLES:
		if Notables.NOTABLES[notable_id].get("card", "") == id:
			var who: String = Notables.full_name(notable_id) if notable_id == "foundling" else MercTypes.shown_name(Notables.NOTABLES[notable_id]["name"])
			return { "kind": "notable", "icon": "notable", "text": L.t("card.origin.notable", { "name": who }) }
	for background_id in Backgrounds.BACKGROUNDS:
		if Backgrounds.BACKGROUNDS[background_id].get("card", "") == id:
			return { "kind": "background", "icon": "bg_" + background_id, "text": L.t("card.origin.background", { "name": Backgrounds.background_name(background_id) }) }
	var line:= Paths.common_line(id)

	if card.rare:
		return { "kind": "big", "icon": "card_big", "text": L.t("remake.origin.rare_line", { "line": MercTypes.line_name(line) }) if line != "" else L.t("remake.origin.rare") }
	if line != "":

		if Paths.every_line(id):
			return { "kind": "line", "icon": LINE_ICONS[line], "text": L.t("card.origin.every_line") }
		return { "kind": "line", "icon": LINE_ICONS[line], "text": L.t("card.origin.line", { "line": MercTypes.line_name(line) }) }
	return {}



static func origin_text(card: CardData) -> String:
	return origin(card).get("text", "")




static func add_origin_caption(face: Control, card: CardData) -> float:
	UI.raw_depth += 1
	var high:= _origin_caption_raw(face, card)
	UI.raw_depth -= 1
	return high


static func _origin_caption_raw(face: Control, card: CardData) -> float:
	var text:= origin_text(card)
	if text == "":
		return 0.0
	var caption:= UI.make_label(text, 13)
	caption.name = "OriginCaption"
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color", Color(0.95, 0.8, 0.35))
	caption.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	caption.add_theme_constant_override("outline_size", 4)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE

	caption.position = Vector2(-24, SIZE.y + 2)
	caption.size = Vector2(SIZE.x + 48, ORIGIN_CAPTION_HEIGHT)
	face.add_child(caption)
	return ORIGIN_CAPTION_HEIGHT + 2.0



const ORIGIN_CAPTION_HEIGHT:= 34.0



static func _add_origin_mark(face: Control, card: CardData, side: float) -> void:
	var from:= origin(card)
	if from.is_empty():
		return

	var mark:= Panel.new()
	mark.name = "OriginMark"
	var disc:= StyleBoxFlat.new()
	disc.bg_color = Color(0.08, 0.08, 0.1, 0.9)
	disc.border_color = Color(0.95, 0.8, 0.35, 0.9)
	disc.set_border_width_all(maxi(1, int(side / 18.0)))

	if from.has("grade"):
		disc.border_color = Grades.color(from["grade"])
		disc.set_border_width_all(maxi(2, int(side / 10.0)))
	disc.set_corner_radius_all(int(side / 2.0))
	mark.add_theme_stylebox_override("panel", disc)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center_x:= SIZE.x - COST_BADGE_MARGIN - COST_BADGE_SIZE / 2.0
	mark.position = Vector2(center_x - side / 2.0, COST_BADGE_MARGIN + COST_BADGE_SIZE + 2)
	mark.size = Vector2(side, side)
	face.add_child(mark)
	var inner:= side * 0.74
	var icon:= Icons.chip(from["icon"], from["text"], "", int(inner))
	icon.name = "OriginIcon"
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.tooltip_text = ""
	icon.position = Vector2((side - inner) / 2.0, (side - inner) / 2.0)
	icon.size = Vector2(inner, inner)
	mark.add_child(icon)



const NEW_BADGE:= "NEW"
const UP_BADGE:= "▲UP"
const BADGE_COLORS:= { NEW_BADGE: Color(0.95, 0.72, 0.15), UP_BADGE: Color(0.25, 0.75, 0.35) }



static func add_badge(card_node: Control, text: String) -> void:
	UI.raw_depth += 1
	_badge_raw(card_node, text)
	UI.raw_depth -= 1


static func _badge_raw(card_node: Control, text: String) -> void:
	var badge:= UI.make_label(text, 13)
	var style:= StyleBoxFlat.new()
	style.bg_color = BADGE_COLORS.get(text, Color(0.4, 0.4, 0.45))
	style.border_color = Color(0.08, 0.08, 0.1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 5
	style.content_margin_right = 5
	badge.add_theme_stylebox_override("normal", style)
	badge.add_theme_color_override("font_color", Color(0.08, 0.08, 0.1))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_left = 4
	badge.offset_right = 4
	badge.offset_top = -8
	badge.name = "Badge"
	card_node.add_child(badge)



static func add_crown_mark(card_node: Control, merc: Merc, card: CardData) -> void:
	if merc == null or not merc.crown_card(card):
		return
	var mark:= TextureRect.new()
	mark.name = "CrownMark"
	mark.texture = Icons.texture("crown_stunning")
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var side: float = clampf(card_node.size.x * 0.16 if card_node.size.x > 0 else 28.0, 18.0, 34.0)
	mark.custom_minimum_size = Vector2(side, side)
	mark.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mark.offset_left = -side - 2
	mark.offset_right = -2
	mark.offset_top = 2
	mark.offset_bottom = side + 2
	mark.mouse_filter = Control.MOUSE_FILTER_PASS
	mark.tooltip_text = L.t("crown.ally.stunning.mark")
	card_node.add_child(mark)



static func block_receiver(card: CardData) -> String:
	if card.block > 0:
		return "ally" if card.needs_ally_target() else "self"
	if card.block_self > 0:
		return "self"
	if card.block_front > 0:
		return "front"
	return "all"



static func block_of(card: CardData) -> int:
	for amount in [card.block, card.block_self, card.block_front, card.block_all]:
		if amount > 0:
			return amount
	return 0



static func _add_number(flow: Control, icon_kind: String, text: String, value: int, base: int, word: String = "", font_size: int = 22, loud_word:= false) -> void:
	var parent:= HBoxContainer.new()
	parent.add_theme_constant_override("separation", 3)
	parent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_child(parent)
	var icon:= Icon.new()
	icon.kind = icon_kind
	icon.color = Color(0.95, 0.6, 0.5) if icon_kind == "sword" else Color(0.6, 0.78, 1.0)
	icon.custom_minimum_size = Vector2(18, 22)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(icon)
	if word != "":
		var word_label:= UI.make_label(word, 13)
		word_label.add_theme_color_override("font_color", icon.color.lightened(0.35))
		# 「自分に」だけのブロックは、見落とさないよう金色で太く目立たせる
		if loud_word:
			word_label.add_theme_font_size_override("font_size", UI.fs(15))
			word_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.3))
			word_label.add_theme_color_override("font_outline_color", Color(0.3, 0.18, 0.0))
			word_label.add_theme_constant_override("outline_size", 4)
		word_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		word_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(word_label)
	var label:= UI.make_label(text, font_size)

	label.add_theme_constant_override("outline_size", 3)
	var color:= Color.WHITE
	if value > base:
		color = UP_COLOR
	elif value < base:
		color = DOWN_COLOR
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", color.darkened(0.55))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)

	if value != base and Settings.card_formula:
		var breakdown:= UI.make_label("%d%s%d" % [base, "+" if value > base else "-", absi(value - base)], 11)
		breakdown.add_theme_color_override("font_color", color)
		breakdown.size_flags_vertical = Control.SIZE_SHRINK_END
		breakdown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(breakdown)



static func make_cost_badge(text: String) -> Panel:
	UI.raw_depth += 1
	var made:= _cost_badge_raw(text)
	UI.raw_depth -= 1
	return made


# 二重条件のカードの印：コストの下に赤い菱形の「難」
const RISK_COLOR:= Color(0.86, 0.2, 0.16)

static func _risk_mark() -> Control:
	var mark:= Control.new()
	mark.name = "RiskMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side:= 30.0
	mark.size = Vector2(side, side)
	mark.position = Vector2(COST_BADGE_MARGIN + (COST_BADGE_SIZE - side) / 2, COST_BADGE_MARGIN + COST_BADGE_SIZE + 4)
	mark.draw.connect(func():
		var c:= Vector2(side / 2, side / 2)
		var r:= side / 2
		var pts:= PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		mark.draw_colored_polygon(pts, RISK_COLOR)
		pts.append(pts[0])
		mark.draw_polyline(pts, Color(1.0, 0.85, 0.6), 2.0, true))
	var label:= UI.make_label(L.t("card.risky.mark"), 15)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.3, 0, 0))
	label.add_theme_constant_override("outline_size", 3)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_child(label)
	return mark


static func _cost_badge_raw(text: String) -> Panel:
	var badge:= Panel.new()
	var circle:= StyleBoxFlat.new()
	circle.bg_color = Color(0.85, 0.5, 0.1)
	circle.border_color = Color(1.0, 0.92, 0.75)
	circle.set_border_width_all(2)
	circle.set_corner_radius_all(COST_BADGE_SIZE / 2)
	badge.add_theme_stylebox_override("panel", circle)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.name = "CostBadge"
	badge.set_anchors_preset(Control.PRESET_TOP_LEFT)
	badge.offset_left = COST_BADGE_MARGIN
	badge.offset_top = COST_BADGE_MARGIN
	badge.offset_right = COST_BADGE_SIZE + COST_BADGE_MARGIN
	badge.offset_bottom = COST_BADGE_SIZE + COST_BADGE_MARGIN
	var label:= UI.make_label(text, 20)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(label)
	return badge




class Weave extends Control:
	var color:= Color.WHITE
	const STEP:= 9.0

	func _draw() -> void:
		var span:= size.x + size.y
		var offset:= 0.0
		while offset < span:

			_line_in_box(Vector2(offset - size.y, size.y), Vector2(offset, 0))

			_line_in_box(Vector2(offset - size.y, 0), Vector2(offset, size.y))
			offset += STEP


	func _line_in_box(from: Vector2, to: Vector2) -> void:
		var direction:= to - from
		var start:= 0.0
		var finish:= 1.0
		if direction.x != 0.0:
			var t0:= (0.0 - from.x) / direction.x
			var t1:= (size.x - from.x) / direction.x
			start = maxf(start, minf(t0, t1))
			finish = minf(finish, maxf(t0, t1))
		if finish > start:
			draw_line(from + direction * start, from + direction * finish, color, 1.0, true)



class Lattice extends Control:
	var color:= Color.WHITE
	const STEP:= 14.0


	static var _segments:= {}

	func _draw() -> void:


		var key:= Vector2i(size)
		if not _segments.has(key):
			var points:= PackedVector2Array()
			var x:= 0.0
			while x <= size.x:
				var y:= 0.0
				while y <= size.y:
					var offset:= STEP / 2.0 if int(round(y / STEP)) % 2 == 1 else 0.0
					var center:= Vector2(x + offset, y)
					if center.x <= size.x:

						var r:= 3.0
						var corners:= [center + Vector2(0, -r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(-r, 0)]
						for i in 4:
							points.append(corners[i])
							points.append(corners[(i + 1) % 4])
					y += STEP
				x += STEP
			_segments[key] = points
		draw_multiline(_segments[key], color, -1.0)



class Trims extends Control:
	var color:= Color.WHITE
	var rivet:= Color.WHITE
	const ARM:= 22.0
	const THICK:= 6.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:

		for corner in [[Vector2(0, 0), Vector2(1, 1)], [Vector2(size.x, 0), Vector2(-1, 1)],
				[Vector2(0, size.y), Vector2(1, -1)], [Vector2(size.x, size.y), Vector2(-1, -1)]]:
			draw_set_transform(corner[0], 0.0, corner[1])
			var plate:= PackedVector2Array([Vector2(-1, -1), Vector2(ARM, -1), Vector2(ARM - 3, THICK), Vector2(THICK, THICK),
				Vector2(THICK, ARM - 3), Vector2(-1, ARM)])
			draw_colored_polygon(plate, color.darkened(0.15))
			var edge:= plate.duplicate()
			edge.append(plate[0])
			draw_polyline(edge, color.darkened(0.6), 1.0, true)

			draw_line(Vector2(1, 1), Vector2(ARM - 2, 1), color.lightened(0.45), 1.5, true)
			draw_line(Vector2(1, 1), Vector2(1, ARM - 2), color.lightened(0.45), 1.5, true)

			draw_circle(Vector2(THICK * 0.55 + 1, THICK * 0.55 + 1), 2.2, rivet)
			draw_circle(Vector2(THICK * 0.55 + 1, THICK * 0.55 + 1), 2.2, color.darkened(0.6), false, 0.8, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)



class Gem extends Control:
	var color:= Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w:= size.x
		var h:= size.y
		var c:= Vector2(w / 2.0, h / 2.0)

		draw_colored_polygon(PackedVector2Array([Vector2(c.x, -2), Vector2(w + 2, c.y), Vector2(c.x, h + 2), Vector2(-2, c.y)]),
			Color(0.93, 0.78, 0.36))
		draw_polyline(PackedVector2Array([Vector2(c.x, -2), Vector2(w + 2, c.y), Vector2(c.x, h + 2), Vector2(-2, c.y), Vector2(c.x, -2)]),
			Color(0.35, 0.25, 0.08), 1.0, true)

		var top:= Vector2(c.x, 1)
		var right:= Vector2(w - 1, c.y)
		var bottom:= Vector2(c.x, h - 1)
		var left:= Vector2(1, c.y)
		draw_colored_polygon(PackedVector2Array([top, c, left]), color.lightened(0.5))
		draw_colored_polygon(PackedVector2Array([top, right, c]), color.lightened(0.15))
		draw_colored_polygon(PackedVector2Array([left, c, bottom]), color.darkened(0.1))
		draw_colored_polygon(PackedVector2Array([c, right, bottom]), color.darkened(0.35))

		draw_circle(c + Vector2(-w * 0.16, -h * 0.16), maxf(w * 0.08, 1.0), Color(1, 1, 1, 0.9))



class Sheen extends Control:

	const PERIOD:= 6.5
	const TRAVEL:= 2.4

	const LENGTH:= 46.0
	const ALPHA:= 0.55
	const INSET:= 2.5
	var phase:= 0.0
	var was_on:= false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:

		phase = float(get_instance_id() % 997) / 997.0 * PERIOD
		set_process(true)

	func _progress() -> float:
		if not CardView.motion_on() or not is_visible_in_tree():
			return -1.0
		var t:= fmod(Time.get_ticks_msec() / 1000.0 + phase, PERIOD)
		return t / TRAVEL if t < TRAVEL else -1.0

	func _process(_delta: float) -> void:
		var on:= _progress() >= 0.0
		if on or was_on:
			queue_redraw()
		was_on = on


	func _point(d: float) -> Vector2:
		var w:= size.x - INSET * 2.0
		var h:= size.y - INSET * 2.0
		d = fposmod(d, (w + h) * 2.0)
		var origin:= Vector2(INSET, INSET)
		if d < w:
			return origin + Vector2(d, 0)
		d -= w
		if d < h:
			return origin + Vector2(w, d)
		d -= h
		if d < w:
			return origin + Vector2(w - d, h)
		d -= w
		return origin + Vector2(0, h - d)

	func _draw() -> void:
		var p:= _progress()
		if p < 0.0:
			return
		var perimeter:= (size.x + size.y - INSET * 4.0) * 2.0

		var fade:= sin(p * PI)
		var head:= p * perimeter
		var steps:= 12
		for i in steps:
			var a:= head - LENGTH * float(i) / steps
			var b:= head - LENGTH * float(i + 1) / steps
			var alpha:= ALPHA * fade * (1.0 - float(i) / steps)
			draw_line(_point(a), _point(b), Color(0.92, 0.99, 1.0, alpha), 3.0, true)


class Icon extends Control:
	var kind:= "sword"
	var color:= Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w:= size.x
		var h:= size.y
		match kind:
			"sword":

				draw_line(Vector2(w * 0.28, h * 0.72), Vector2(w * 0.86, h * 0.1), color, maxf(w * 0.16, 2.0), true)
				draw_line(Vector2(w * 0.16, h * 0.52), Vector2(w * 0.5, h * 0.86), color.darkened(0.25), maxf(w * 0.12, 2.0), true)
				draw_line(Vector2(w * 0.1, h * 0.92), Vector2(w * 0.3, h * 0.7), color.darkened(0.4), maxf(w * 0.14, 2.0), true)
			"shield":
				draw_colored_polygon(PackedVector2Array([
					Vector2(w * 0.1, h * 0.1), Vector2(w * 0.9, h * 0.1), Vector2(w * 0.9, h * 0.52),
					Vector2(w * 0.5, h * 0.95), Vector2(w * 0.1, h * 0.52)]), color)
				draw_line(Vector2(w * 0.5, h * 0.16), Vector2(w * 0.5, h * 0.84), color.darkened(0.35), maxf(w * 0.08, 1.0))
			"star":
				var points:= PackedVector2Array()
				for i in 8:
					var radius:= (w * 0.48) if i % 2 == 0 else (w * 0.2)
					points.append(Vector2(w / 2, h / 2) + Vector2.UP.rotated(TAU * i / 8.0) * radius)
				draw_colored_polygon(points, color)
			"crest":

				draw_colored_polygon(PackedVector2Array([
					Vector2(0, h * 0.25), Vector2(w, h * 0.25), Vector2(w * 0.86, h * 0.62), Vector2(w, h),
					Vector2(w * 0.5, h * 0.74), Vector2(0, h), Vector2(w * 0.14, h * 0.62)]), color.darkened(0.3))
				draw_colored_polygon(PackedVector2Array([
					Vector2(w * 0.5, 0), Vector2(w * 0.68, h * 0.42), Vector2(w * 0.5, h * 0.84), Vector2(w * 0.32, h * 0.42)]),
					color.lightened(0.25))
			_:
				draw_line(Vector2(w * 0.2, h * 0.5), Vector2(w * 0.8, h * 0.5), color, 4.0)
