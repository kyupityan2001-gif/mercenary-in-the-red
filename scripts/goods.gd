class_name Goods
extends RefCounted










const GOODS:= {

	"wolf_fur": { "name": "goods.wolf_fur.name", "grade": Fittings.COMMON, "side": "beast", "text": "goods.wolf_fur.text" },
	"boar_tusk": { "name": "goods.boar_tusk.name", "grade": Fittings.GOOD, "side": "beast", "text": "goods.boar_tusk.text" },
	"elk_antler": { "name": "goods.elk_antler.name", "grade": Fittings.FINE, "side": "beast", "text": "goods.elk_antler.text" },
	"spider_reel": { "name": "goods.spider_reel.name", "grade": Fittings.FINE, "side": "beast", "text": "goods.spider_reel.text" },
	"wild_dog_hide": { "name": "goods.wild_dog_hide.name", "grade": Fittings.COMMON, "side": "beast", "text": "goods.wild_dog_hide.text" },
	"badger_fur": { "name": "goods.badger_fur.name", "grade": Fittings.COMMON, "side": "beast", "text": "goods.badger_fur.text" },
	"boar_hide": { "name": "goods.boar_hide.name", "grade": Fittings.FINE, "side": "beast", "text": "goods.boar_hide.text" },
	"white_wolf_fur": { "name": "goods.white_wolf_fur.name", "grade": Fittings.RARE, "side": "beast", "text": "goods.white_wolf_fur.text" },
	"old_wolf_fang": { "name": "goods.old_wolf_fang.name", "grade": Fittings.RARE, "side": "beast", "text": "goods.old_wolf_fang.text" },


	"foreign_cloth": { "name": "goods.foreign_cloth.name", "grade": Fittings.COMMON, "side": "human", "retired": true, "text": "goods.foreign_cloth.text" },
	"silver_armlet": { "name": "goods.silver_armlet.name", "grade": Fittings.GOOD, "side": "human", "text": "goods.silver_armlet.text" },
	"amber": { "name": "goods.amber.name", "grade": Fittings.FINE, "side": "human", "text": "goods.amber.text" },
	"fishing_net": { "name": "goods.fishing_net.name", "grade": Fittings.GOOD, "side": "human", "text": "goods.fishing_net.text" },

	"grave_ring": { "name": "goods.grave_ring.name", "grade": Fittings.GOOD, "side": "monster", "text": "goods.grave_ring.text" },
	"old_coin": { "name": "goods.old_coin.name", "grade": Fittings.RARE, "side": "monster", "text": "goods.old_coin.text" },
	"grave_ornament": { "name": "goods.grave_ornament.name", "grade": Fittings.COMMON, "side": "monster", "text": "goods.grave_ornament.text" },
	"rusty_key": { "name": "goods.rusty_key.name", "grade": Fittings.GOOD, "side": "monster", "text": "goods.rusty_key.text" },

	"polished_stone": { "name": "goods.polished_stone.name", "grade": Fittings.COMMON, "side": "monster", "text": "goods.polished_stone.text" },
	"human_trinket": { "name": "goods.human_trinket.name", "grade": Fittings.FINE, "side": "monster", "text": "goods.human_trinket.text" },

	"river_stone": { "name": "goods.river_stone.name", "grade": Fittings.COMMON, "side": "human", "price": 1, "text": "goods.river_stone.text" },
	"jerky": { "name": "goods.jerky.name", "grade": Fittings.COMMON, "side": "human", "text": "goods.jerky.text" },
	"sealed_letter": { "name": "goods.sealed_letter.name", "grade": Fittings.GOOD, "side": "human", "text": "goods.sealed_letter.text" },

	"studded_collar": { "name": "goods.studded_collar.name", "grade": Fittings.COMMON, "side": "human", "text": "goods.studded_collar.text" },
	"stolen_gem": { "name": "goods.stolen_gem.name", "grade": Fittings.RARE, "side": "human", "text": "goods.stolen_gem.text" },

	"silver_chalice": { "name": "goods.silver_chalice.name", "grade": Fittings.GOOD, "side": "human", "text": "goods.silver_chalice.text" },
}



static func is_good(id: String) -> bool:
	return GOODS.has(id)


static func good_name(id: String) -> String:
	return L.t(GOODS.get(id, {}).get("name", ""))


static func grade_of(id: String) -> String:
	return GOODS.get(id, {}).get("grade", Fittings.COMMON)


static func grade_name(id: String) -> String:
	return L.t(Fittings.GRADE_NAMES[grade_of(id)])


static func text(id: String) -> String:
	return L.t(GOODS.get(id, {}).get("text", ""))



static func town_price(id: String) -> int:
	return GOODS.get(id, {}).get("price", Grades.MATERIAL_SELL_PRICES[grade_of(id)])



static func stacks(ids: Array) -> Array:
	var counts:= {}
	for id in ids:
		counts[id] = counts.get(id, 0) + 1
	var keys: Array = counts.keys()
	keys.sort_custom(func(a, b):
		var ga: int = Fittings.GRADE_ORDER.find(grade_of(a))
		var gb: int = Fittings.GRADE_ORDER.find(grade_of(b))
		return ga < gb if ga != gb else L.text_in(L.SOURCE, GOODS.get(a, {}).get("name", "")) < L.text_in(L.SOURCE, GOODS.get(b, {}).get("name", "")))
	return keys.map(func(id): return [id, counts[id]])



static func chip(id: String, size: int = 20) -> Control:
	return Icons.chip(id, L.t("goods.chip_title", { "grade": grade_name(id), "name": good_name(id) }), L.t("goods.chip_text", { "price": town_price(id), "text": text(id) }), size,
		Grades.SHAPES[grade_of(id)], Grades.color(grade_of(id)))



static func droppers(id: String) -> PackedStringArray:
	var names: PackedStringArray = []
	for table in [Fittings.TYPE_MATERIALS, Fittings.EXTRA_GOODS]:
		for type_id in table:
			if id in table[type_id] and EnemyTypes.TYPES.has(type_id) and EnemyTypes.type_name(type_id) not in names:
				names.append(EnemyTypes.type_name(type_id))
	return names



static func sell(index: int) -> bool:
	if index < 0 or index >= Run.goods.size():
		return false
	var id: String = Run.goods[index]
	var price:= Market.sell_price(Market.GOODS, id)
	Run.goods.remove_at(index)
	Tally.note_sale(good_name(id), price)
	Run.earn("goods", price)
	Sfx.play("sell")
	return true



static func sell_all() -> int:
	var count:= Run.goods.size()
	var total:= 0
	for id in Run.goods:
		var price:= Market.sell_price(Market.GOODS, id)
		total += price
		Tally.note_sale(good_name(id), price)
	Run.goods = []
	if total > 0:
		Run.earn("goods", total)
		Sfx.play("sell")
	return count



static func worth() -> int:
	return Run.goods.reduce(func(sum, id): return sum + Market.sell_price(Market.GOODS, id), 0)
