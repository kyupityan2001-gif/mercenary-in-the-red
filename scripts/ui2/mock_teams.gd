class_name MockTeams
extends RefCounted
# 仮の対戦相手（指示文 5-4。サーバーができるまで）。data/ui2/mock_teams/team_*.json を読み、団の写しと同じ形の団にする。
# - 札は id で書いてある。今の版で id が変わった札は置き換え、replaced に残す（報告用）
# - 遺物（3つ）の欄は備品として扱う（遺物は強すぎるので持たせない）。★4／★5で選んだ効果・仕込みは空なので、団の系統に合うものを入れる
# - 装備のない団（自動で作った団）には、★に見合う装備を入れる（団の名前を種にした乱数なので、いつも同じ）
# - 傭兵の札は、JSON の札の並びとまったく同じになるよう、覚えた札（learned）と抜いた札（pruned）で合わせる

const DIR:= "res://data/ui2/mock_teams/"
const STRENGTH:= { "よわい": "weak", "ふつう": "even", "すこしつよい": "slightly_strong", "つよい": "strong", "とてもつよい": "strong" }
# 系統ごとに持たせる遺物（備品）の候補
const LINE_RELICS:= {
	"盾": ["shield_rack", "layered_shield", "unbeaten_shield", "iron_discipline"],
	"槍": ["spear_rack", "pike_bundle", "war_drum", "first_spear_flag"],
	"弓": ["quiver_bundle", "piercing_head", "second_arrow"],
	"工兵": ["spare_timber", "spare_powder", "trap_parts", "powder_cart", "abatis"],
	"ならず者": ["poison_pot", "lockpick_ring", "black_cloak", "venom_bracelet"],
	"斧": ["whetstone_box", "maul_head", "veteran_oath"],
	"剣": ["whetstone_box", "master_blade", "drill_manual"],
}

static var _cache: Array = []
static var replaced: Array = []


static func all() -> Array:
	if _cache.is_empty():
		replaced = []
		var files: Array = Array(DirAccess.get_files_at(DIR)).filter(func(file): return String(file).ends_with(".json") or String(file).ends_with(".json.remap"))
		files = files.map(func(file): return String(file).trim_suffix(".remap"))
		files.sort()
		for file in files:
			var view:= _load(DIR + String(file))
			if not view.is_empty():
				_cache.append(view)
	return _cache


static func find(id: String) -> Dictionary:
	for view in all():
		if String(view["id"]) == id:
			return view
	return {}


# 王者の盾（ランキング1位の仮想の相手）
static func champion() -> Dictionary:
	for view in all():
		if view.get("champion", false):
			return view
	return {}


static func _load(path: String) -> Dictionary:
	var text:= FileAccess.get_file_as_string(path)
	var raw: Variant = JSON.parse_string(text)
	if not raw is Dictionary:
		push_error("仮の対戦相手を読めない: " + path)
		return {}
	var id:= "m" + path.get_file().get_basename().trim_prefix("team_")
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash(id)
	var members: Array = []
	var lines: Array = []
	for one in raw.get("members", []):
		var merc:= _merc(one, rng, String(raw.get("team_name", "")))
		if merc == null:
			continue
		# 画像の写しがある団は、札の並びと仕込みを画像の通りに
		ImageTeams.apply(id, merc)
		# 仮の対戦相手は、全員★5・装備も仕込みもそろえた本気の団にする（bet.mock_full_power）
		if bool(BetData.cfg("mock_full_power", true)):
			empower(merc, rng)
		lines.append(merc.line())
		var member:= { "name": merc.called(), "type_id": merc.type_id, "tier": merc.tier, "pack": SaveGame.pack_merc(merc) }
		if ImageTeams.has_team(id) or _fixed(one):
			member["fit_fixed"] = true
		members.append(member)
	# 本気の団は5人そろえる（足りない分は、団にいる系統から★5の傭兵を足す）
	if bool(BetData.cfg("mock_full_power", true)) and not members.is_empty():
		var taken: Array = members.map(func(m): return String(m.get("name", "")))
		var tries:= 0
		while members.size() < 5 and tries < 20:
			tries += 1
			var extra:= MercTypes.make_recruit(taken)
			if extra == null:
				continue
			taken.append(extra.display_name)
			empower(extra, rng)
			lines.append(extra.line())
			members.append({ "name": extra.called(), "type_id": extra.type_id, "tier": extra.tier, "pack": SaveGame.pack_merc(extra) })
	var strength_text:= String(raw.get("strength", "ふつう"))
	var strength:= "even"
	for key in STRENGTH:
		if strength_text.begins_with(key):
			strength = STRENGTH[key]
	# 画面から写した団は、持っていた備品をすべて持つ（試合に出すときはこの中から3つ）
	var supplies: Array = Array(raw.get("supplies", [])).filter(func(one): return Supplies.SUPPLIES.has(String(one)))
	var origin:= String(raw.get("origin", "")) if raw.get("origin") != null else ""
	if not Origins.ORIGINS.has(origin):
		origin = "survivors"
	return {
		"id": id, "name": String(raw.get("team_name", id)), "owner": String(raw.get("owner", "")), "hitokoto": String(raw.get("line", "")),
		"origin": origin, "difficulty": int(raw.get("difficulty", 0)) if raw.get("difficulty") != null else 0,
		"strength": "strong" if bool(BetData.cfg("mock_full_power", true)) else strength, "champion": strength_text.contains("とてもつよい"),
		# 稼いだ額（賭け試合の相手の格は、これと自分の稼ぎで決まる）。書いてなければ、強さから決まった額
		"earned": int(raw.get("earned", { "weak": 300, "slightly_weak": 750, "even": 1500, "slightly_strong": 2600, "strong": 4000 }.get(strength, 1500) + absi(hash(id)) % 450)),
		"members": members, "relics": BetData.pick_relics(id, supplies) if not supplies.is_empty() else _relics(id, lines, rng),
		"supplies": supplies, "emblem": 0, "stats": {}, "game": String(raw.get("game_version", "")),
		"mock": true,
		# 歴戦の猛者：むずかしさ 10〜20 を越えた団と同じ上乗せ（団ごとに決まった乱数）
		"veteran": veteran_level(id),
	}


static func veteran_level(id: String) -> int:
	var low:= int(BetData.cfg("veteran_min", 10))
	var high:= int(BetData.cfg("veteran_max", 20))
	return low + absi(hash(["veteran", id])) % maxi(high - low + 1, 1)


static func _merc(one: Dictionary, rng: RandomNumberGenerator, team: String) -> Merc:
	# 遠征の記録の「団のデータ」から書き出した団：pack に傭兵の中身がすべてあるので、そのまま戻す
	if one.get("pack") is Dictionary and Dictionary(one["pack"]).has("type_id"):
		var packed:= SaveGame.unpack_merc(Dictionary(one["pack"]).duplicate(true))
		if packed != null:
			packed.hp = packed.max_hp
			return packed
	var type_id:= String(one.get("job", ""))
	if not MercTypes.TYPES.has(type_id):
		replaced.append("%s: 職 %s が無い" % [team, type_id])
		return null
	var merc:= Merc.new(type_id, String(one.get("name", "")))
	var epithet_text:= String(one.get("epithet", ""))
	if epithet_text != "":
		for epithet_id in Epithets.EPITHETS:
			if Epithets.epithet_name(epithet_id) == epithet_text:
				merc.epithet = epithet_id
				break
	var path_id:= String(one.get("path", ""))
	if path_id != "" and Paths.PATHS.has(path_id):
		merc.path = path_id
	var technique:= String(one.get("technique", ""))
	if technique != "" and Techniques.TECHNIQUES.has(technique):
		merc.technique = technique
	elif technique != "":
		replaced.append("%s: 技 %s が無い" % [team, technique])
	# ★4・★5で選んだ効果（空なら、道の効果から★に見合う数）
	var perks: Array = one.get("perks", [])
	if perks.is_empty() and merc.path != "":
		var offer: Array = Paths.info(merc.path).get("perks", [])
		perks = offer.slice(0, mini(Paths.perks_due(merc.tier), offer.size()))
	merc.perks = perks.duplicate()
	# 装備（無ければ★に見合うもの）
	var weapon:= String(one.get("weapon", "")) if one.get("weapon") != null else ""
	var armor:= String(one.get("armor", "")) if one.get("armor") != null else ""
	var auto_gear:= weapon == "" and armor == ""
	if auto_gear:
		seed(rng.randi())
		weapon = Equipment.roll_weapon(merc.line(), merc.tier)
		armor = Equipment.roll_slot(Equipment.ARMOR, merc.tier)
	for gear_id in [weapon, armor]:
		if gear_id != "" and Equipment.ITEMS.has(gear_id):
			merc.equip(gear_id)
		elif gear_id != "":
			replaced.append("%s: 装備 %s が無い" % [team, gear_id])
	merc.refresh_cards()
	# 札が書いてない団（ダミーの団など）：道の札を★に見合う数だけ乱数で選び、技が無ければ系統の技から乱数で1つ
	if Array(one.get("cards", [])).is_empty():
		_random_cards(merc, rng)
		return merc
	# 札を JSON の並びに合わせる
	var want: Array = []
	for card in one.get("cards", []):
		var card_id:= String(card.get("id", ""))
		var now_id:= Remake.current_id(card_id)
		if now_id != card_id:
			replaced.append("%s: 札 %s（%s）→ %s" % [team, card_id, card.get("name", ""), now_id])
		if not ResourceLoader.exists(Paths.card_path(now_id)):
			replaced.append("%s: 札 %s（%s）が無いので外した" % [team, card_id, card.get("name", "")])
			continue
		want.append(Paths.card_path(now_id))
	var have: Dictionary = merc.cards.duplicate()
	for card_path in want:
		if int(have.get(card_path, 0)) > 0:
			have[card_path] -= 1
		else:
			merc.learned.append(String(card_path).get_file().get_basename())
	for card_path in have:
		for n in int(have[card_path]):
			merc.pruned.append(card_path)
	merc.refresh_cards()
	# 恒久的な強化（HP・攻撃・装甲の上乗せ、鍛錬など）
	var upgrades: Variant = one.get("upgrades", {})
	if upgrades is Dictionary:
		for key in upgrades:
			if String(key) in TeamData.UPGRADE_KEYS and key in merc:
				merc.set(key, upgrades[key])
	# 札ごとの仕込み（cards の fit）
	for card in one.get("cards", []):
		var fits: Array = Array(card.get("fit", [])) if card is Dictionary else []
		if fits.is_empty():
			continue
		var path:= Paths.card_path(Remake.current_id(String(card.get("id", ""))))
		if not merc.cards.has(path):
			continue
		var key:= Fittings.key_of(path)
		for i in mini(fits.size(), 2):
			if Fittings.FITTINGS.has(String(fits[i])):
				merc.fittings[key + ("" if i == 0 else Merc.SECOND_FITTING)] = String(fits[i])
	merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
	merc.hp = merc.max_hp
	return merc


static func _random_cards(merc: Merc, rng: RandomNumberGenerator) -> void:
	var path_id:= merc.effective_path()
	if path_id != "" and Paths.PATHS.has(path_id):
		var offer: Array = Paths.ordered_cards(path_id).filter(func(id): return ResourceLoader.exists(Paths.card_path(id)))
		var due:= mini(Paths.cards_due(merc.tier), offer.size())
		merc.picked_cards = []
		# 全体攻撃の札があれば先に取る
		for one in offer.duplicate():
			var aoe: CardData = load(Paths.card_path(one)) as CardData
			if merc.picked_cards.size() < due and aoe != null and aoe.damage > 0 and aoe.target_all:
				merc.picked_cards.append(one)
				offer.erase(one)
		while merc.picked_cards.size() < due and not offer.is_empty():
			merc.picked_cards.append(offer.pop_at(rng.randi_range(0, offer.size() - 1)))
		if merc.perks.is_empty():
			var perk_offer: Array = Array(Paths.info(path_id).get("perks", [])).duplicate()
			while merc.perks.size() < mini(Paths.perks_due(merc.tier), perk_offer.size()) and not perk_offer.is_empty():
				merc.perks.append(perk_offer.pop_at(rng.randi_range(0, perk_offer.size() - 1)))
	if merc.technique == "" and merc.tier >= Techniques.FIRST_TIER:
		var techs: Array = Techniques.for_line(merc.line())
		if not techs.is_empty():
			merc.technique = techs[rng.randi_range(0, techs.size() - 1)]
	merc.refresh_cards()
	merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
	merc.hp = merc.max_hp


# 仮の対戦相手を、遠征を最後まで戦い抜いた団と同じくらいにする：
# ★5まで上げ、★に見合う札・効果・技をそろえ、空いた装備を名品で埋め、全部の札に上質以上の仕込みを付ける
static func empower(merc: Merc, rng: RandomNumberGenerator) -> void:
	if merc.path == "":
		merc.path = merc.effective_path()
	var guard:= 0
	while merc.next_type() != "" and guard < 6:
		merc._apply_type(merc.next_type())
		guard += 1
	merc.refresh_cards()
	var path_id:= merc.effective_path()
	if Paths.PATHS.has(path_id):
		# ★に見合う数の札（足りない分だけ足す）
		var offer: Array = Paths.ordered_cards(path_id).filter(func(one): return ResourceLoader.exists(Paths.card_path(one)) and one not in merc.picked_cards)
		var due:= Paths.cards_due(merc.tier)
		# 全体攻撃の札があれば先に取る
		for one in offer.duplicate():
			var aoe: CardData = load(Paths.card_path(one)) as CardData
			if merc.picked_cards.size() < due and aoe != null and aoe.damage > 0 and aoe.target_all:
				merc.picked_cards.append(one)
				offer.erase(one)
		while merc.picked_cards.size() < due and not offer.is_empty():
			merc.picked_cards.append(offer.pop_at(rng.randi_range(0, offer.size() - 1)))
		# ★に見合う数の道の効果
		var perk_offer: Array = Array(Paths.info(path_id).get("perks", [])).filter(func(one): return one not in merc.perks)
		while merc.perks.size() < Paths.perks_due(merc.tier) and not perk_offer.is_empty():
			merc.perks.append(perk_offer.pop_at(rng.randi_range(0, perk_offer.size() - 1)))
	if merc.technique == "" and merc.tier >= Techniques.FIRST_TIER:
		var techs: Array = Techniques.for_line(merc.line())
		if not techs.is_empty():
			merc.technique = techs[rng.randi_range(0, techs.size() - 1)]
	# 空いた装備は名品で埋める（持てる物だけ）
	for slot in [Equipment.WEAPON, Equipment.ARMOR]:
		if merc.slot_item(slot) != "":
			continue
		for attempt in 12:
			seed(rng.randi())
			var gear_id:= Equipment.roll_graded(Grades.RARE, slot, merc.line() if slot == Equipment.WEAPON else "")
			if gear_id != "" and Equipment.ITEMS.has(gear_id) and merc.can_wear(gear_id):
				merc.equip(gear_id)
				break
	merc.refresh_cards()
	# 攻撃の札：いちばん大きい攻撃 2枚は火薬袋で全体攻撃に。ほかの攻撃（もとから全体攻撃の札も）は、攻撃を強くする仕込み
	var attacks: Array = []
	for card_path in merc.cards:
		var card: CardData = load(card_path) as CardData
		if card != null and card.damage > 0 and not merc.fittings.has(Fittings.key_of(card_path)):
			attacks.append(card_path)
	attacks.sort_custom(func(a, b): return _hit_size(load(a)) > _hit_size(load(b)))
	var wide_left:= 2
	for card_path in attacks:
		var card: CardData = load(card_path) as CardData
		var key:= Fittings.key_of(card_path)
		if wide_left > 0 and Fittings.blocked_reason("powder_pouch", card, []) == "" and Fittings.merc_blocked_reason("powder_pouch", merc) == "":
			merc.fittings[key] = "powder_pouch"
			wide_left -= 1
			continue
		for one in ATTACK_FITS:
			if Fittings.blocked_reason(one, card, []) == "" and Fittings.merc_blocked_reason(one, merc) == "":
				merc.fittings[key] = one
				break
	# のこりの札に、上質以上の仕込み（付けられる物から乱数で）
	var pool: Array = Fittings.FITTINGS.keys().filter(func(one): return Fittings.grade_of(one) in [Fittings.FINE, Fittings.RARE, Fittings.MASTER] and not Fittings.is_junk(one))
	for card_path in merc.cards:
		var key:= Fittings.key_of(card_path)
		if merc.fittings.has(key):
			continue
		var card: CardData = load(card_path) as CardData
		if card == null:
			continue
		var fits: Array = pool.filter(func(one): return Fittings.blocked_reason(one, card, []) == "" and Fittings.merc_blocked_reason(one, merc) == "")
		if not fits.is_empty():
			merc.fittings[key] = fits[rng.randi_range(0, fits.size() - 1)]
	merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
	merc.hp = merc.max_hp
	merc.armor = merc.max_armor()


# 攻撃の札に付ける仕込み（先にあるほど優先）：1.5倍・回数＋1・ダメージ＋4・回数＋1・ダメージ＋3・もう1発
const ATTACK_FITS:= ["orc_warpaint", "eagle_feather", "iron_core", "fang", "rough_grit", "twin_head"]


static func _hit_size(card: CardData) -> int:
	return 0 if card == null else card.damage * maxi(card.hits, 1) * (2 if card.target_all else 1)


# 仕込みがデータで決まっている傭兵（自動の仕込みを付けない）
static func _fixed(one: Dictionary) -> bool:
	if one.get("pack") is Dictionary:
		return true
	for card in one.get("cards", []):
		if card is Dictionary and card.has("fit"):
			return true
	return false


static func _relics(id: String, lines: Array, rng: RandomNumberGenerator) -> Array:
	var pool: Array = []
	for line in lines:
		for relic in LINE_RELICS.get(line, []):
			if BetData.is_match_supply(relic) and relic not in pool:
				pool.append(relic)
	# 系統の候補から3つ（団の名前を種にした乱数）。足りなければ備品全体から
	var picked: Array = []
	while picked.size() < 3 and not pool.is_empty():
		picked.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	if picked.size() < 3:
		for one in BetData.pick_relics(id, []):
			if picked.size() < 3 and one not in picked:
				picked.append(one)
	return picked


# この団の札の並び（確かめ用）：傭兵ごとの札のパス
static func deck_of(view: Dictionary) -> Array:
	var list: Array = []
	for member in view.get("members", []):
		var merc:= BetData.merc_of(member)
		var cards: Array = []
		for card_path in merc.cards:
			for n in int(merc.cards[card_path]):
				cards.append(card_path)
		list.append(cards)
	return list
