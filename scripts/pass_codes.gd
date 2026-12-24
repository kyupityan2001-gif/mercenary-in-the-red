class_name PassCodes
extends RefCounted
# オプションの「コード」欄に入れるパスコード（ストリーマー向けに、条件をまとめて開放する）
# 1つのコードは、1つの記録につき1度だけ効く（もう一度入れても、金は増えない）

const BetData:= preload("res://scripts/ui2/bet_data.gd")

const CODES:= {
	"raizin": {
		"origins": true, "difficulty": 5, "tavern_gold": 1000, "tavern_lv": 2,
		"start": "named_band", "named": ["charles", "raijin", "takaya"],
	},
}


# 結果の文（言語キー）を返す
static func enter(text: String) -> String:
	var code:= text.strip_edges().to_lower()
	if not CODES.has(code):
		return "code.wrong"
	Records._ensure_loaded()
	var used: Array = Records.data.get("codes_used", [])
	var first: bool = code not in used
	apply(CODES[code], first)
	if first:
		used.append(code)
		Records.data["codes_used"] = used
	Records.save_records()
	return "code.done" if first else "code.again"


static func apply(info: Dictionary, first: bool) -> void:
	if info.get("origins", false):
		var bought: Array = Records.data.get("bought_origins", [])
		for id in Origins.ORIGINS:
			if not Origins.is_retired(id) and id not in bought:
				bought.append(id)
		Records.data["bought_origins"] = bought
	if info.has("difficulty"):
		Records.data["unlocked_difficulty"] = maxi(int(Records.data.get("unlocked_difficulty", 0)), int(info["difficulty"]))
	for id in info.get("named", []):
		Records.note_notable(String(id), "met")
	if info.has("start"):
		Records.data["last_origin"] = String(info["start"])
		Records.data["last_named_picks"] = Array(info.get("named", [])).duplicate()
	if first and int(info.get("tavern_gold", 0)) > 0:
		BetData.ensure()
		BetData.data["wallet"] = int(BetData.data.get("wallet", 0)) + int(info["tavern_gold"])
		BetData.save()
	if info.has("tavern_lv") and BetData.tavern_lv() < int(info["tavern_lv"]):
		BetData.set_tavern_lv(int(info["tavern_lv"]))
