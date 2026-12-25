class_name Glossary
extends RefCounted






const TERMS:= {
	"エナジー": "glossary.energy.text",
	"コスト": "glossary.cost.text",

	"コスト X": "glossary.cost_x.text",
	"射程": "glossary.reach.text",
	"遠隔": "glossary.ranged.text",
	"全体": "glossary.all_enemies.text",
	"先頭": "glossary.front.text",
	"後ろ狙い": "glossary.targets_rear.text",
	"全体攻撃": "glossary.attack_all.text",
	"並び替え": "glossary.reposition.text",
	"ブロック": "glossary.block.text",
	"装甲": "glossary.armor.text",
	"修理": "glossary.repair.text",
	"堅牢": "glossary.sturdy.text",
	"貫通": "glossary.pierce.text",
	"鎧砕き": "glossary.armor_break.text",

	"倍率の重なり": "glossary.stacking.text",

	"割る腕": "glossary.splitter.text",

	"身のこなし": "glossary.nimble.text",

	"暗殺": "glossary.assassinate.text",

	"カードの上限": "glossary.card_limit.text",

	"進めたら": "glossary.advance_full.text",
	# 押す・引く：端の敵をさらに押す・引くと、ぶつかってダメージ
	"相手を1つ押し出す": "glossary.push_one_slam.text",
	"相手をいちばん後ろへ押し出す": "glossary.push_back_slam.text",
	"相手を1つ引っ張る": "glossary.pull_one_slam.text",
	"相手を先頭へ引っ張る": "glossary.pull_front_slam.text",
	"マス押し出す": "glossary.push_x_slam.text",
	"相手を2つ押し出す": "glossary.push_2_slam.text",
	"相手を2つ引っ張る": "glossary.pull_2_slam.text",
	"下がれたら": "glossary.retreat_full.text",
	"鎧の重さ": "glossary.armor_weight.text",
	"武器の系統": "glossary.weapon_line.text",
	"転職": "glossary.job_change.text",

	"敵の型": "glossary.enemy_kind.text",

	"盾砕き": "glossary.shield_break.text",
	"すり抜け": "glossary.slip_through.text",
	"装甲を削る": "glossary.shred_armor.text",
	"単発": "glossary.single_hit.text",
	"初撃": "glossary.first_hit.text",
	"溜め": "glossary.windup.text",
	"怯み": "glossary.stagger.text",

	"★で増減": "glossary.scales_with_star.text",

	"2回行動": "glossary.acts_twice.text",
	"古参の意地": "glossary.veterans_grit.text",

	"隊列": "glossary.formation.text",

	"手札の上限": "glossary.hand_limit.text",
	"疲労": "glossary.fatigue.text",
	"廃棄": "glossary.exhaust.text",

	"保留": "glossary.held.text",

	"天賦": "glossary.innate.text",
	"消えやすい": "glossary.fleeting.text",

	"持続": "glossary.lasting.text",
	"矢": "glossary.arrow.text",
	"捨てると": "glossary.sly.text",
	"組むカード": "glossary.partner_card.text",
	"希少のカード": "glossary.rare.text",
	"引く": "glossary.draw.text",
	"山札": "glossary.draw_pile.text",
	"頭目": "glossary.leader.text",
	"精鋭": "glossary.elite.text",
	"冠": "glossary.crown.text",
	"沈黙": "glossary.silenced.text",
	"戦功": "glossary.merit.text",
	"昇進": "glossary.promotion.text",
	"鍛錬": "glossary.drill.text",
	"道": "glossary.path.text",
	"技": "glossary.technique.text",

	"装備の技": "glossary.gear_technique.text",
	"特性": "glossary.perk.text",
	"素質": "glossary.trait.text",
	"経歴": "glossary.background.text",
	"酒場": "glossary.tavern.text",
	"腕利き": "glossary.veteran_for_hire.text",
	"昔の仲間": "glossary.old_friend.text",
	"名のある傭兵": "glossary.named_mercenary.text",
	"二つ名": "glossary.epithet.text",

	"性格": "glossary.personality.text",
	"日当": "glossary.wage.text",
	"装備": "glossary.gear.text",
	"仕込み": "glossary.fitting.text",
	"売るだけの品": "glossary.loot.text",
	"勢力の得意": "glossary.faction_strength.text",
	"勝ったときの得": "glossary.victory_spoils.text",
	"塚の品": "glossary.barrow_goods.text",
	"交易品": "glossary.trade_goods.text",
	"依頼": "glossary.job.text",
	"逃げる": "glossary.retreat.text",
	"降参": "glossary.surrender.text",

	"抜け道": "glossary.shortcut.text",
	"備品": "glossary.supply.text",
	"使い切りの品": "glossary.consumable.text",

	"道具袋": "glossary.pouch.text",
	"格": "glossary.grade.text",

	"遺物": "glossary.relic.text",
	"一騎打ち": "glossary.duel.text",
	"借金": "glossary.debt.text",
	"利子": "glossary.interest.text",
	"信用": "glossary.credit.text",
	"治療": "glossary.treatment.text",
	"取り立て": "glossary.collection.text",
	"契約金": "glossary.pay.text",
	"名声": "glossary.renown.text",
	"災い": "glossary.calamity.text",

	"蝕み": "glossary.wasting.text",

	"条件": "glossary.condition.text",
	"動かされた": "glossary.moved.text",
	"怯んだ": "glossary.staggered.text",


	"守りなし": "glossary.no_guard.text",
	"連携": "glossary.combo.text",

	"HP半分以下": "glossary.hp_half.text",

	"4人以上": "glossary.four_plus.text",
	"5人以上": "glossary.five_plus.text",

	"背後": "glossary.behind.text",
	"逃げ足": "glossary.fleet_of_foot.text",


	"盗品": "glossary.steal.text",
	"写し": "glossary.stolen_card.text",
	"宝の手がかり": "glossary.treasure_clue.text",

	"設置物": "glossary.works.text",
	"柵": "glossary.fence.text",
	"罠": "glossary.trap.text",
	"火薬樽": "glossary.powder_keg.text",

	"火薬樽（くわしく）": "glossary.powder_keg_more.text",
	"柵の段": "glossary.fence_level.text",
	"守りなしの回数": "glossary.bare_hits.text",
	"減らない毒": "glossary.deep_poison.text",

	"反撃": "glossary.counter.text",
	"止め": "glossary.finish_off.text",
	"時限": "glossary.timed.text",

	"仕掛け": "glossary.trick.text",

	"耐える（ボス）": "glossary.endure_boss.text",

	"誓い": "glossary.oath.text",
	"助け": "glossary.aid.text",

	"教わる技": "glossary.taught_card.text",
	"修練場": "glossary.training_yard.text",
	"系統の共通カード": "glossary.line_card.text",

	"群れ": "glossary.swarm.text",
	"子守歌": "glossary.lullaby.text",
	"追っ手": "glossary.pursuers.text",
	"返済": "glossary.repayment.text",
	"休息地": "glossary.rest_site.text",

	"死者を起こす": "dead452.glossary.raise.text",
	"ネクロマンサー": "dead452.glossary.necro.text",

	"魂": "dead470.glossary.soul.text",

	"呪いの刃": "blade.glossary.text",

	"竜の卵": "egg.glossary.egg.text",
	"卵狙い": "egg.glossary.thief.text",
	"子竜": "egg.glossary.dragon.text",

	"手癖": "glossary.light_fingers.text",
	"指名手配": "glossary.wanted.text",
	"段取り": "glossary.groundwork.text",

	"攻城兵器": "glossary.siege_engine.text",
	"弾切れ": "glossary.empty_engine.text",

	"手当て": "glossary.tend.text",
	"毒抜き": "glossary.purge.text",
	"毒を吐き出す": "glossary.spit_poison.text",

	"果てなき連戦": "glossary.endless.text",
	"鍛冶屋": "glossary.smithy.text",

	"余ったダメージ": "r492.glossary.overflow.text",
}

const COND_TERMS:= ["動かされた", "怯んだ", "連携", "HP半分以下", "背後", "守りなし", "組むカード", "進めたら", "下がれたら"]



const ORIGIN_TERMS:= { "群れ": "greenskin", "子守歌": "heretics", "追っ手": "deserters", "返済": "debtors", "死者を起こす": "dead_band", "ネクロマンサー": "dead_band", "魂": "dead_band", "呪いの刃": "cursed_blade", "竜の卵": "egg_bearers", "卵狙い": "egg_bearers", "子竜": "egg_bearers",
	"手癖": "thieves", "指名手配": "thieves", "段取り": "miners" }


static func all_terms() -> Dictionary:
	var terms:= {}
	for word in TERMS:
		if ORIGIN_TERMS.has(word) and ORIGIN_TERMS[word] != Run.origin:
			continue
		terms[shown_word(word)] = L.t(TERMS[word])

		if word == "降参" and not Run.map.is_empty():
			terms[shown_word(word)] += " " + Surrender.left_line()

		if word == "鍛冶屋":
			terms[shown_word(word)] = L.t(TERMS[word], { "r0": Smithy.REFORGE_PRICES[Grades.COMMON], "r1": Smithy.REFORGE_PRICES[Grades.GOOD], "r2": Smithy.REFORGE_PRICES[Grades.FINE], "r3": Smithy.REFORGE_PRICES[Grades.RARE], "percent": Smithy.COMBINE_PERCENT, "min": Smithy.COMBINE_MIN })
	for id in Status.INFO:
		var word: String = Status.display_name(id)
		if not terms.has(word):
			terms[word] = Status.text(id).replace("\n", " ")
	return terms



static func shown_word(word: String) -> String:
	if TERMS.has(word):
		return L.t(String(TERMS[word]).trim_suffix(".text") + ".name")
	for id in Status.INFO:
		if Status.term(id) == word:
			return Status.display_name(id)
	return word



static func text_of(word: String) -> String:
	var terms:= all_terms()
	if terms.has(word):
		return terms[word]
	return terms.get(shown_word(word), "")




static func find(text: String) -> PackedStringArray:
	var terms:= all_terms()
	var words: Array = terms.keys()
	words.sort_custom(func(a, b): return a.length() > b.length())
	var hits:= []
	var covered:= text
	for word in words:
		if L.lang == "en":
			var pattern:= RegEx.create_from_string("(?<![\\w])%s(?![\\w])" % _escape(word))
			var found:= pattern.search(covered)
			if found != null:
				hits.append([found.get_start(), word])
				covered = pattern.sub(covered, "＿".repeat(word.length()), true)
			continue
		var at:= covered.find(word)
		if at >= 0:
			hits.append([text.find(word), word])
			covered = covered.replace(word, "＿".repeat(word.length()))
	hits.sort_custom(func(a, b): return a[0] < b[0])
	var found_words: PackedStringArray = []
	for hit in hits:
		found_words.append(hit[1])
	return found_words



static func _escape(word: String) -> String:
	var out:= ""
	for ch in word:
		out += "\\" + ch if ch in "\\.^$|?*+()[]{}" else ch
	return out



static func notes(text: String, limit: int = 4) -> String:
	var words:= find(text)
	if words.is_empty():
		return ""
	var lines: PackedStringArray = [L.t("glossary.notes_head")]
	for word in Array(words).slice(0, limit):
		lines.append(L.t("glossary.note_line", { "word": word, "text": text_of(word) }))
	return "\n".join(lines)



static func mark(text: String) -> String:
	var result:= text.replace("[", "[lb]")
	var number:= 0
	var slots:= {}
	for word in find(text):
		var key:= "\u0001%d\u0002" % number
		number += 1
		slots[key] = "[color=#ffd87a][u]%s[/u][/color]" % word
		if L.lang == "en":
			result = RegEx.create_from_string("(?<![\\w])%s(?![\\w])" % _escape(word)).sub(result, key, true)
		else:
			result = result.replace(word, key)
	for key in slots:
		result = result.replace(key, slots[key])
	return result



static func short_of(word: String) -> String:
	var text:= text_of(word)
	var end:= text.find(L.t("glossary.sentence_end"))
	return text.substr(0, end + 1) if end >= 0 else text





static func link(control: Control, word: String, keep_tooltip: bool = false) -> void:
	if text_of(word) == "":
		return
	if control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	if not keep_tooltip or control.tooltip_text == "":
		control.tooltip_text = L.t("glossary.note_line", { "word": shown_word(word), "text": short_of(word) })

	control.set_meta("glossary_word", word)
	control.tooltip_text += "\n" + (L.t("glossary.link_detail") if control.has_meta("detail") else L.t("glossary.link_list"))
	control.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			control.accept_event()
			open_at(control, word))



static func open_at(from: Node, word: String) -> void:
	if from == null or not from.is_inside_tree():
		return
	var host:= from.get_tree().current_scene as Control
	if host == null:
		return
	var old:= host.get_node_or_null("Glossary")
	if old != null:
		host.remove_child(old)
		old.queue_free()
	open(host, null, shown_word(word))



static func open(host: Control, hover_sound: AudioStreamPlayer, focus: String = "") -> ColorRect:
	Sfx.play("open")
	var old:= host.get_node_or_null("Glossary")
	if old != null:
		old.queue_free()
		return null
	var overlay:= ColorRect.new()
	overlay.name = "Glossary"

	overlay.color = Color(0, 0, 0, 0.94)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	host.add_child(overlay)
	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		overlay.add_child(hover_sound)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 180)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	overlay.add_child(margin)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	box.add_child(head)
	head.add_child(UI.make_label(L.t("glossary.title"), 28))
	var search:= LineEdit.new()
	search.name = "Search"
	search.placeholder_text = L.t("glossary.search")
	search.custom_minimum_size.x = 320
	head.add_child(search)
	var close:= UI.make_button(L.t("glossary.close"), hover_sound)
	close.pressed.connect(overlay.queue_free)
	head.add_child(close)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.name = "List"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var fill:= func(query: String) -> void:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
		var terms:= all_terms()
		for word in terms:
			if query != "" and not word.containsn(query) and not String(terms[word]).containsn(query):
				continue
			var line:= RichTextLabel.new()
			line.bbcode_enabled = true
			line.fit_content = true
			line.scroll_active = false
			line.add_theme_font_size_override("normal_font_size", UI.fs(16))
			line.text = L.t("glossary.list_line", { "word": word, "text": String(terms[word]).replace("[", "[lb]") })
			list.add_child(line)
	search.text = focus
	fill.call(focus)
	search.text_changed.connect(fill)
	Guide.add_help_tabs(overlay, host, "glossary")
	return overlay
