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
	"系統": "glossary.merc_line.text",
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




# ---- 用語を含む名前（「剣の道」「受け流しの心得」など）。名前の一部にだけ印が付かないよう、名前まるごとを1つの言葉として扱う
# 名前 → [種類, id]。説明の無い名前は、印を付けずに飛ばすためだけに持つ
static var _names:= {}
static var _name_order: Array = []
static var _names_lang:= ""
static var _name_texts:= {}

static func names() -> Dictionary:
	if _names_lang == L.lang:
		return _names
	_names_lang = L.lang
	_names = {}
	_name_texts = {}
	var terms:= all_terms()
	var inner: String = "|".join(terms.keys().map(func(word): return _escape(word)))
	if L.lang == "en":
		inner = "(?<![\\w])(?:%s)(?![\\w])" % inner
	var has_term:= RegEx.create_from_string(inner)
	var add:= func(name: String, kind: String, id: String) -> void:
		if name.length() > 1 and not name.contains("{") and not terms.has(name) and not _names.has(name) and has_term.search(name) != null:
			_names[name] = [kind, id]
	for id in Paths.PATHS:
		add.call(Paths.path_name(id), "path", id)
	# 「槍の系統」など。説明は、その系統の道の一覧
	for id in MercTypes.LINES:
		add.call(Remake.key_long_name(id), "line", id)
	for id in Perks.PERKS:
		add.call(Perks.perk_name(id), "perk", id)
	for id in Techniques.TECHNIQUES:
		add.call(Techniques.technique_name(id), "technique", id)
	for id in Traits.TRAITS:
		add.call(Traits.trait_name(id), "trait", id)
	for id in Backgrounds.BACKGROUNDS:
		add.call(Backgrounds.background_name(id), "background", id)
	for id in Equipment.ITEMS:
		add.call(Equipment.item_name(id), "item", id)
		add.call(Equipment.skill_name(id), "skill", id)
	for id in Supplies.SUPPLIES:
		add.call(Supplies.supply_name(id), "supply", id)
	for id in Fittings.FITTINGS:
		add.call(Fittings.fitting_name(id), "fitting", id)
	for id in Pouch.ITEMS:
		add.call(Pouch.item_name(id), "pouch", id)
	for id in Trade.GOODS:
		add.call(Trade.good_name(id), "good", id)
	for key: String in L.keys():
		if key.ends_with(".name") and not key.contains("glossary"):
			add.call(L.t(key), "card" if key.begins_with("card.") and key.count(".") == 2 else "other", key.get_slice(".", 1))
	_name_order = _names.keys()
	_name_order.sort_custom(func(a, b): return a.length() > b.length())
	return _names


static func _name_text(name: String) -> String:
	if not names().has(name):
		return ""
	if not _name_texts.has(name):
		var id: String = _names[name][1]
		var text:= ""
		match _names[name][0]:
			"path":
				text = Paths.path_text(id) + "\n" + L.t("glossary.path_kind")
			"line":
				var paths: Array = Paths.for_line(id).map(func(path_id): return Paths.path_name(path_id))
				text = L.t("glossary.line_paths", { "paths":L.t("remake.sep").join(paths) })
			"perk":
				text = Perks.perk_text(id)
			"technique":
				text = Techniques.technique_summary(id)
			"trait":
				text = Traits.trait_text(id)
			"background":
				text = Backgrounds.background_text(id)
			"item":
				text = L.t("icons.sep").join(Equipment.effects(id))
			"skill":
				text = Equipment.skill_text(id).trim_prefix(L.t("glossary.note_line", { "word": name, "text": "" }))
			"supply":
				text = Supplies.text_of(id)
			"fitting":
				text = Fittings.fitting_text(id)
			"pouch":
				text = Pouch.text(id)
			"good":
				text = Trade.text(id)
			"card":
				var path:= "res://cards/%s.tres" % id
				if ResourceLoader.exists(path):
					text = (load(path) as CardData).describe_for_tier(1)
		_name_texts[name] = text
	return _name_texts[name]


# 用語か、用語を含む名前の説明
static func meaning_of(word: String) -> String:
	var text:= text_of(word)
	return text if text != "" else _name_text(word)


static func is_path_name(word: String) -> bool:
	return names().get(word, [""])[0] == "path"


const KANJI:= "[一-鿿々]"

# 探す言葉の並び（名前も用語もまとめて、長い順）と、言葉ごとの形。言語か出自が変わるまで使い回す
static var _order: Array = []
static var _order_for: Array = []
static var _shapes:= {}

static func _search_order() -> Array:
	if _order_for != [L.lang, Run.origin]:
		_order_for = [L.lang, Run.origin]
		_shapes = {}
		names()
		var words: Array = all_terms().keys()
		_order = _name_order + words
		_order.sort_custom(func(a, b): return a.length() > b.length())
	return _order


static func _whole(word: String) -> RegEx:
	if not _shapes.has(word):
		_shapes[word] = _make_shape(word)
	return _shapes[word]


# その言葉だけに当たる形。別の言葉の一部（「道具」の「道」など）には当てない
static func _make_shape(word: String) -> RegEx:
	if L.lang == "en":
		return RegEx.create_from_string("(?<![\\w])%s(?![\\w])" % _escape(word))
	var shape:= _escape(word)
	if L.lang == L.SOURCE and (word.length() == 1 or _names.has(word)):
		var kanji:= RegEx.create_from_string(KANJI)
		if kanji.search(word.left(1)) != null:
			shape = "(?<!%s)%s" % [KANJI, shape]
		if kanji.search(word.right(1)) != null:
			shape += "(?!%s)" % KANJI
	return RegEx.create_from_string(shape)


# 文の中の用語と名前を、出てくる順に。説明の無い名前も入る
static func _find_whole(text: String) -> Array:
	var hits:= []
	var covered:= text
	for word: String in _search_order():
		if not covered.contains(word):
			continue
		var shape:= _whole(word)
		var found:= shape.search(covered)
		if found != null:
			hits.append([found.get_start(), word])
			covered = shape.sub(covered, "＿".repeat(word.length()), true)
	hits.sort_custom(func(a, b): return a[0] < b[0])
	return hits.map(func(hit): return hit[1])


# 説明に触れる言葉（用語と、説明のある名前）
static func find_linked(text: String) -> PackedStringArray:
	return PackedStringArray(_find_whole(text).filter(func(word): return not _names.has(word) or _name_text(word) != ""))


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



# 用語の一覧に載せる言葉。「槍の系統」「剣の道」は長い名前で載せ、中の「系統」「道」は載せない（名前の説明からたどれる）
static func find_listed(text: String, skip: String = "") -> Array:
	var covered:= text
	var hits:= []
	names()
	for name: String in _name_order:
		if name == skip or not _names[name][0] in ["path", "line"] or not covered.contains(name):
			continue
		var shape:= _whole(name)
		var found:= shape.search(covered)
		if found != null and _name_text(name) != "":
			hits.append([found.get_start(), name])
			covered = shape.sub(covered, "＿".repeat(name.length()), true)
	for word in find(covered):
		hits.append([covered.find(word), word])
	hits.sort_custom(func(a, b): return a[0] < b[0])
	return hits.map(func(hit): return hit[1])


static func _escape(word: String) -> String:
	var out:= ""
	for ch in word:
		out += "\\" + ch if ch in "\\.^$|?*+()[]{}" else ch
	return out



static func notes(text: String, limit: int = 4) -> String:
	var words:= find_listed(text)
	if words.is_empty():
		return ""
	var lines: PackedStringArray = [L.t("glossary.notes_head")]
	for word in words.slice(0, limit):
		lines.append(L.t("glossary.note_line", { "word": word, "text": meaning_of(word) }))
	return "\n".join(lines)



# style: ""＝色と下線だけ／HINT＝乗せると説明が出る（点線。色は変えない）／LINK＝HINT に加えて、色を付け、押しても分かる
# WORD＝固定した説明の中の用語（色と点線。どの用語かだけを持つ。tip_stack.gd が使う）。skip の言葉には印を付けない
const LINK:= "link"
const HINT:= "hint"
const WORD:= "word"
static func mark(text: String, style: String = "", skip: PackedStringArray = []) -> String:
	var result:= text.replace("[", "[lb]")
	var number:= 0
	var slots:= {}
	# 長い言葉から置く（「剣の道」を先に取り、中の「道」を残さない）
	var words:= _find_whole(text)
	words.sort_custom(func(a, b): return a.length() > b.length())
	for word: String in words:
		var key:= "\u0001%d\u0002" % number
		number += 1
		slots[key] = "[color=#ffd87a][u]%s[/u][/color]" % word
		var silent: bool = skip.has(word) or (_names.has(word) and _name_text(word) == "")
		if silent:
			slots[key] = word
		elif style == WORD:
			slots[key] = "[hint=%s][color=#ffd87a]%s[/color][/hint]" % [word, word]
		elif style != "":
			slots[key] = "[hint=%s]%s[/hint]" % [L.t("glossary.note_line", { "word": word, "text": meaning_of(word) }).replace("[", "［").replace("]", "］").replace("\"", "”").replace("'", "’"), word]
		if style == LINK and not silent:
			slots[key] = "[url=%s][color=#ffd87a]%s[/color][/url]" % [word, slots[key]]
		result = _whole(word).sub(result, key, true)
	# 射程の印は、カードの面と同じ色にする
	for look in [["●", Reach.HIT_COLOR, "●"], ["○", Reach.MISS_COLOR, "○"], [Reach.FAR_MARK, Reach.FAR_COLOR, "●"]]:
		result = result.replace(look[0], "[color=#%s]%s[/color]" % [(look[1] as Color).to_html(false), look[2]])
	for key in slots:
		result = result.replace(key, slots[key])
	return result



# 1語だけを、乗せると説明が出る形（mark の LINK と同じ見た目）にする。辞書に無い言葉は、渡された意味を出す
static func word_link(word: String, meaning: String) -> String:
	var clean:= func(part: String) -> String: return part.replace("[", "［").replace("]", "］").replace("\"", "”").replace("'", "’")
	var shown: String = "[hint=%s][color=#ffd87a]%s[/color][/hint]" % [clean.call(L.t("glossary.note_line", { "word": word, "text": meaning })), clean.call(word)]
	return "[url=%s]%s[/url]" % [word, shown] if meaning_of(word) != "" else shown


static func short_of(word: String) -> String:
	var text:= meaning_of(word)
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



# 乗せた瞬間に説明が出る言葉の印（点線の下線）。印の無い物は、カーソルが止まってから出る
static func underline(control: Control, color: Color = Color(1.0, 0.85, 0.48, 0.9)) -> void:
	control.set_meta(UI.TIP_UNDERLINED, true)
	control.draw.connect(func():
		var y: float = control.size.y - 2.0
		control.draw_dashed_line(Vector2(1, y), Vector2(control.size.x - 1, y), color, 1.5, 4.0))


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
