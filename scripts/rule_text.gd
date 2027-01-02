extends RefCounted

# 効果の文の書き方をそろえる（決まり＝research/card_text_rules_design.md）。
# 札の面・説明の窓・装備・技・備品が、L.t を通して同じ文をここから受け取る。
#   ・「毒を3付与」は「毒3」
#   ・条件に出る状態の名前だけを【】（英語は [ ]）で囲む
#   ・キーワードの名前は、文の中ならどこでも囲む（一語だけの行は、そのまま）

const HEADS:= ["card.", "pr.line", "remake.line", "remake.cond", "remake.x", "remake.rule", "remake.work", "r488.extra", "r490.line", "r492.rule", "r493.line", "r493.cond", "item.", "fitting", "perk.", "technique.", "notable.", "crown."]
const SKIP:= [".log.", ".calc.", ".flavor", ".summary", ".name", ".hint", "card.cond_name", "card.tip", "card.kw", "item.slot"]

const JA:= "毒(?!手)|出血|炎上|弱体|脆弱|脆化|昏倒|縛り|刃こぼれ|筋力|集中|狙い|回避|隠れ(?![てる])|気構え|受け流し|トゲ|気絶|狂化|助走"
const EN:= "Poisoned|Poison|Bleeding|Ablaze|Weak|Vulnerable|Frail|Groggy|Bound|Dulled|Stunned|Parry|Dodge|Hidden"
const ZH:= "中毒|(?<![中施])毒(?!手)|流血|灼烧|虚弱|易伤|脆化|昏倒|束缚|卷刃|招架|闪避|隐藏"
const KO:= "독|출혈|화상|약화|취약|쇠약|혼절|속박|이 빠짐|흘려내기|회피|은신"

const WORDS:= { "ja": "盾砕き|鎧砕き|貫通(?=の)", "en": "Shield Break|Armor Break", "zh": "碎盾|碎甲|贯穿(?=伤害)", "ko": "방패 분쇄|갑옷 분쇄|관통(?= 피해)" }
# 窓の文では前から省いていた注記
const STACK_NOTE:= "（ほかの倍と重なると、増える分を足し合わせる）"

static var _keys:= {}
static var _res:= {}


static func _re(pattern: String) -> RegEx:
	if not _res.has(pattern):
		_res[pattern] = RegEx.create_from_string(pattern)
	return _res[pattern]


static func is_rule(key: String) -> bool:
	if not _keys.has(key):
		_keys[key] = HEADS.any(func(head): return key.begins_with(head)) and not SKIP.any(func(part): return key.contains(part))
	return _keys[key]


static func say(text: String, lang: String) -> String:
	if text.length() < 4 or text.length() > 400:
		return text
	if WORDS.has(lang):
		var word:= _re("(?<![【\\[])(" + WORDS[lang] + ")(?![】\\]])")
		var hit:= word.search(text)
		if hit != null and hit.get_string().length() < text.length():
			text = word.sub(text, "[$1]" if lang == "en" else "【$1】", true)
	match lang:
		"ja": return _ja(text)
		"en": return _en(text)
		"zh":
			text = _re("(?<!【)(" + ZH + ")(?=(?:" + ZH + "|或|和|与|且|的|【|】)*敌人)").sub(text, "【$1】", true)
			return _after(text, "若", "，(?!或)|。|则|：", ZH) if text.contains("若") else text
		"ko":
			text = _re("(?<![【가-힣])(" + KO + ")(?= 중이거나|(?:이|가|를|을)? ?(?:가지고 )?있으면|하면 )").sub(text, "【$1】", true)
			return _re("(?<![【가-힣])(" + KO + ")(?=(?:" + KO + "|이나|나|과|와|·|이|가|에도|에|도|모두|둘 다| |【|】)*(?:걸(?!리)|있는 적))").sub(text, "【$1】", true)
	return text


static func _ja(text: String) -> String:
	text = text.replace(STACK_NOTE, "")
	if text.contains("付与"):
		text = _re("([^\\s、・/（）：]+?)を(\\d+)(?=、[^、]+?を\\d+付与)").sub(text, "$1$2", true)
		text = _re("([^\\s、・/（）：]+?)を(\\d+)付与").sub(text, "$1$2", true)
		text = _re("([^\\s、・/（）：に]+?)も(\\d+)付与").sub(text, "さらに$1$2", true)
		text = _re("を(（[^）]+）)付与").sub(text, "$1", true)
		text = _re("を(\\d+)ずつ(\\d+)回付与").sub(text, "$1を$2回", true)
		text = _re("(\\d)と([^、]+?\\d+)を付与").sub(text, "$1、$2", true)
	text = _re("(" + JA + "|ブロック) ?(\\d+) ?(?=を得る|を得て|も|と|$|[。、])").sub(text, "$1$2", true)
	text = _re("(" + JA + "|ブロック) (?=\\d)").sub(text, "$1", true)
	text = text.replace("の系統の人数×", "の数×").replace("の系統の味方", "の味方").replace("の系統の人数", "の数")
	# 言い方の揺れ（弱体の敵・毒を受けている敵・隠れていれば）を1つにする
	text = _re("(" + JA + ")(?:の|を受けている)(?:敵|相手)(?=に)").sub(text, "$1の付いた敵", true).replace("自分が隠れていれば", "自分に隠れがあれば")
	if text.contains("付い"):
		text = _re("(?<!【)(" + JA + ")(?=(?:" + JA + "|か|と|・|が|も|の|に|両方|すべて|【|】)*付い)").sub(text, "【$1】", true)
	if text.contains("敵") or text.contains("相手"):
		text = _re("(?<!【)(怯んだ|溜めている|気絶している)(?=敵|相手)").sub(text, "【$1】", true)
		text = _re("(?<!【)(" + JA + ")(?=のある敵)").sub(text, "【$1】", true)
	return _before(text, "なら(?![なず])|いれば|あれば", "。|/|\\n", JA)


static func _en(text: String) -> String:
	text = _re("(?<![\\[\\w])(" + EN + ")(?![\\]\\w])(?=(?: (?:and|or|a|" + EN + ")|\\]|\\[| \\[)* (?:foe|enem))").sub(text, "[$1]", true)
	if text.begins_with("If ") or text.begins_with("vs "):
		text = _re("(?<![\\[\\w])(" + EN + ")(?![\\]\\w])(?=[^:.,]*:)").sub(text, "[$1]", true)
	return text


# 条件の終わり（なら・いれば・あれば）より前にある状態の名前だけを囲む
static func _before(text: String, ends: String, breaks: String, names: String) -> String:
	if _re(ends).search(text) == null:
		return text
	var out:= ""
	var rest:= text
	while rest != "":
		var stop:= _re(breaks).search(rest)
		var part: String = rest if stop == null else rest.left(stop.get_end())
		rest = rest.substr(part.length())
		var marks:= _re(ends).search_all(part)
		if not marks.is_empty():
			var at: int = marks[-1].get_start()
			part = _re("(?<!【)(" + names + ")(?![】\\d＋])").sub(part.left(at), "【$1】", true) + part.substr(at)
		out += part
	return out


static func _after(text: String, start: String, stops: String, names: String) -> String:
	var at:= text.find(start)
	var tail:= text.substr(at)
	var stop:= _re(stops).search(tail)
	var cut: int = tail.length() if stop == null else stop.get_start()
	return text.left(at) + _re("(?<!【)(" + names + ")(?![】\\d])").sub(tail.left(cut), "【$1】", true) + tail.substr(cut)
