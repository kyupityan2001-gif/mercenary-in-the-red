class_name Guide
extends RefCounted
















const Battle:= preload("res://scripts/battle.gd")


static var enabled:= true

const PICTURE:= "res://images/guide_elder.png"

const FACE_REGION:= Rect2(56, 34, 180, 180)
const SPEAKER:= "guide.speaker"
const BUBBLE:= "GuideBubble"
const GLOW:= "GuideGlow"
const HINT:= "GuideHint"


const CLOSE_HINT:= "click_close"
const CLOSE_NOTE:= "CloseNote"

const SHADE:= "GuideShade"
const SHADE_COLOR:= Color(0, 0, 0, 0.28)

const SHADE_DARK:= Color(0, 0, 0, 0.62)

const GLOW_COLOR:= Color(1.0, 0.82, 0.25)
const GLOW_WIDTH:= 5
const GLOW_MIN:= 48.0

const ARROW_WIDTH:= 5.0

const CLICK_DELAY:= 0.8
static var click_delay:= CLICK_DELAY

static var use_slots:= false

const BIG_SPOT:= [600.0, 22, 76]
const BIG_SPOT_BATTLE:= [600.0, 21, 66]

const NOTE_SIZE:= 15
const NOTE_FAINT:= 0.3

# 最初の戦闘は「エナジー」「カードを使う」「敵の印」「ターン終了」の4つまで
const BATTLE_LIMIT:= 4
const BATTLE_LIMIT_LATER:= 2


const OUT_LIMIT:= 2

static var out_limit:= OUT_LIMIT
static var battle_limit_later:= BATTLE_LIMIT_LATER
static var setup_per_visit:= 2
const OUT_FREE:= ["setup_hello", "setup_origin", "setup_band", "setup_level", "setup_help", "setup_go", "wager",
	"fit_once", "gear_slots", "grades", "dojo", "tavern", "quests", "event", "debt", "collector",
	"town_street", "arms_room", "goods_room", "heal_room", "smith_room", "hire"]


const FLOAT_Z:= 25
const FLOAT_Z_OVER_RESULT:= 35
const COLOR:= Color(0.93, 0.8, 0.5)
const STRONG:= "ffd24a"
const SUB_COLOR:= Color(0.75, 0.8, 0.9)



const TIPS:= [
	{ "id": "energy_orb", "no": 85, "group": "battle", "title": "guide.tip.energy_orb.title", "until": ["card"],
		"text": "guide.tip.energy_orb.text" },
	{ "id": "play", "no": 1, "group": "battle", "title": "guide.tip.play.title", "until": ["card"], "tags": ["guide.tag.play_hand", "guide.tag.play_energy"],
		"text": "guide.tip.play.text" },
	{ "id": "intent", "no": 2, "group": "battle", "title": "guide.tip.intent.title", "until": [],
		"text": "guide.tip.intent.text" },
	{ "id": "end_turn", "no": 3, "group": "battle", "title": "guide.tip.end_turn.title", "until": ["end_turn"],
		"text": "guide.tip.end_turn.text" },
	{ "id": "block", "no": 4, "group": "battle", "title": "guide.tip.block.title", "until": ["block"],
		"text": "guide.tip.block.text" },
	{ "id": "reach", "no": 5, "group": "battle", "title": "guide.tip.reach.title", "until": [],
		"text": "guide.tip.reach.text" },
	{ "id": "swap", "no": 6, "group": "battle", "title": "guide.tip.swap.title", "until": ["swap"],
		"text": "guide.tip.swap.text" },
	{ "id": "hover", "no": 7, "group": "battle", "title": "guide.tip.hover.title", "until": [],
		"text": "guide.tip.hover.text" },
	{ "id": "loot_mark", "no": 8, "group": "battle", "title": "guide.tip.loot_mark.title", "until": [],
		"text": "guide.tip.loot_mark.text" },
	{ "id": "reshuffle", "no": 9, "group": "battle", "title": "guide.tip.reshuffle.title", "until": [],
		"text": "guide.tip.reshuffle.text" },
	{ "id": "fallen", "no": 10, "group": "battle", "title": "guide.tip.fallen.title", "until": [],
		"text": "guide.tip.fallen.text" },
	{ "id": "armor", "no": 11, "group": "battle", "title": "guide.tip.armor.title", "until": [],
		"text": "guide.tip.armor.text" },
	{ "id": "leader", "no": 12, "group": "battle", "title": "guide.tip.leader.title", "until": [],
		"text": "guide.tip.leader.text" },
	{ "id": "map", "no": 13, "group": "out", "title": "guide.tip.map.title", "until": ["go"],
		"text": "guide.tip.map.text" },
	{ "id": "merit", "no": 14, "group": "out", "title": "guide.tip.merit.title", "until": ["merit"],
		"text": "guide.tip.merit.text" },
	{ "id": "promote", "no": 15, "group": "out", "title": "guide.tip.promote.title", "until": ["promote"],
		"text": "guide.tip.promote.text" },
	{ "id": "hire", "no": 16, "group": "out", "title": "guide.tip.hire.title", "until": ["hire"],
		"text": "guide.tip.hire.text" },
	{ "id": "loot", "no": 17, "group": "out", "title": "guide.tip.loot.title", "until": ["gear"],
		"text": "guide.tip.loot.text" },
	{ "id": "town_street", "no": 87, "group": "out", "title": "guide.tip.town.title", "until": ["store"],
		"text": "guide.tip.town_street.text" },
	{ "id": "town", "no": 18, "group": "out", "title": "guide.tip.town.title", "until": ["store"],
		"text": "guide.tip.town.text" },
	{ "id": "rest", "no": 19, "group": "out", "title": "guide.tip.rest.title", "until": ["rest"],
		"text": "guide.tip.rest.text" },
	{ "id": "event", "no": 20, "group": "out", "title": "guide.tip.event.title", "until": ["choose"],
		"text": "guide.tip.event.text" },
	{ "id": "supply", "no": 21, "group": "out", "title": "guide.tip.supply.title", "until": [],
		"text": "guide.tip.supply.text" },
	{ "id": "wipe", "no": 22, "group": "out", "title": "guide.tip.wipe.title", "until": [],
		"text": "guide.tip.wipe.text" },
	{ "id": "borrow", "no": 23, "group": "out", "title": "guide.tip.borrow.title", "until": [],
		"text": "guide.tip.borrow.text" },
	{ "id": "debt", "no": 24, "group": "out", "title": "guide.tip.debt.title", "until": [],
		"text": "guide.tip.debt.text" },
	{ "id": "collector", "no": 25, "group": "out", "title": "guide.tip.collector.title", "until": [],
		"text": "guide.tip.collector.text" },

	{ "id": "heal", "no": 26, "group": "out", "title": "guide.tip.heal.title", "until": [],
		"text": "guide.tip.heal.text" },

	{ "id": "goods", "no": 27, "group": "out", "title": "guide.tip.goods.title", "until": [],
		"text": "guide.tip.goods.text" },

	{ "id": "grit", "no": 28, "group": "battle", "title": "guide.tip.grit.title", "until": [],
		"text": "guide.tip.grit.text" },

	{ "id": "formation", "no": 29, "group": "battle", "title": "guide.tip.formation.title", "until": [],
		"text": "guide.tip.formation.text" },

	{ "id": "help", "no": 30, "group": "out", "title": "guide.tip.help.title", "until": [],
		"text": "guide.tip.help.text" },

	{ "id": "gear_skill", "no": 31, "group": "battle", "title": "guide.tip.gear_skill.title", "until": [],
		"text": "guide.tip.gear_skill.text" },


	{ "id": "cond", "no": 32, "group": "battle", "title": "guide.tip.cond.title", "until": [],
		"text": "guide.tip.cond.text" },
	{ "id": "windup", "no": 33, "group": "battle", "title": "guide.tip.windup.title", "until": [],
		"text": "guide.tip.windup.text" },
	{ "id": "sturdy", "no": 34, "group": "battle", "title": "guide.tip.sturdy.title", "until": [],
		"text": "guide.tip.sturdy.text" },
	{ "id": "poison", "no": 35, "group": "battle", "title": "guide.tip.poison.title", "until": [],
		"text": "guide.tip.poison.text" },
	{ "id": "guard_break", "no": 36, "group": "battle", "title": "guide.tip.guard_break.title", "until": [],
		"text": "guide.tip.guard_break.text" },
	{ "id": "reach_back", "no": 37, "group": "battle", "title": "guide.tip.reach_back.title", "until": [],
		"text": "guide.tip.reach_back.text" },
	{ "id": "undo_swap", "no": 38, "group": "battle", "title": "guide.tip.undo_swap.title", "until": [],
		"text": "guide.tip.undo_swap.text" },
	{ "id": "rise", "no": 39, "group": "battle", "title": "guide.tip.rise.title", "until": [],
		"text": "guide.tip.rise.text" },
	{ "id": "elite", "no": 40, "group": "battle", "title": "guide.tip.elite.title", "until": [],
		"text": "guide.tip.elite.text" },
	{ "id": "flee", "no": 41, "group": "battle", "title": "guide.tip.flee.title", "until": [],
		"text": "guide.tip.flee.text" },
	{ "id": "fence", "no": 42, "group": "battle", "title": "guide.tip.fence.title", "until": [],
		"text": "guide.tip.fence.text" },
	{ "id": "trap_keg", "no": 43, "group": "battle", "title": "guide.tip.trap_keg.title", "until": [],
		"text": "guide.tip.trap_keg.text" },
	{ "id": "drill", "no": 44, "group": "out", "title": "guide.tip.drill.title", "until": [],
		"text": "guide.tip.drill.text" },
	{ "id": "tavern", "no": 45, "group": "out", "title": "guide.tip.tavern.title", "until": [],
		"text": "guide.tip.tavern.text" },
	{ "id": "rumor", "no": 46, "group": "out", "title": "guide.tip.rumor.title", "until": [],
		"text": "guide.tip.rumor.text" },

	{ "id": "retreat", "no": 47, "group": "battle", "title": "guide.tip.retreat.title", "until": [],
		"text": "guide.tip.retreat.text" },

	{ "id": "trade", "no": 48, "group": "out", "title": "guide.tip.trade.title", "until": [],
		"text": "guide.tip.trade.text" },

	{ "id": "surrender", "no": 49, "group": "battle", "title": "guide.tip.surrender.title", "until": [],
		"text": "guide.tip.surrender.text" },

	{ "id": "items", "no": 50, "group": "out", "title": "guide.tip.items.title", "until": [],
		"text": "guide.tip.items.text" },

	{ "id": "daze", "no": 51, "group": "battle", "title": "guide.tip.daze.title", "until": [],
		"text": "guide.tip.daze.text" },

	{ "id": "boss_cap", "no": 52, "group": "battle", "title": "guide.tip.boss_cap.title", "until": [],
		"text": "guide.tip.boss_cap.text" },

	{ "id": "repair", "no": 53, "group": "out", "title": "guide.tip.repair.title", "until": ["repair"],
		"text": "guide.tip.repair.text" },

	{ "id": "quests", "no": 54, "group": "out", "title": "guide.tip.quests.title", "until": [],
		"text": "guide.tip.quests.text" },

	{ "id": "setup_origin", "no": 55, "group": "out", "title": "guide.tip.setup_origin.title", "until": [],
		"text": "guide.tip.setup_origin.text" },
	{ "id": "setup_band", "no": 56, "group": "out", "title": "guide.tip.setup_band.title", "until": [],
		"text": "guide.tip.setup_band.text" },
	{ "id": "setup_level", "no": 57, "group": "out", "title": "guide.tip.setup_level.title", "until": [],
		"text": "guide.tip.setup_level.text" },
	{ "id": "setup_help", "no": 58, "group": "out", "title": "guide.tip.setup_help.title", "until": [],
		"text": "guide.tip.setup_help.text" },
	{ "id": "setup_go", "no": 59, "group": "out", "title": "guide.tip.setup_go.title", "until": [],
		"text": "guide.tip.setup_go.text" },


	{ "id": "grades", "no": 60, "group": "out", "title": "guide.tip.grades.title", "until": [],
		"text": "guide.tip.grades.text" },

	{ "id": "gear_slots", "no": 61, "group": "out", "title": "guide.tip.gear_slots.title", "until": [],
		"text": "guide.tip.gear_slots.text" },

	{ "id": "relic", "no": 62, "group": "out", "title": "guide.tip.relic.title", "until": [],
		"text": "guide.tip.relic.text" },

	{ "id": "duel", "no": 63, "group": "battle", "title": "guide.tip.duel.title", "until": [],
		"text": "guide.tip.duel.text" },

	{ "id": "setup_hello", "no": 64, "group": "out", "title": "guide.tip.setup_hello.title", "until": [],
		"text": "guide.tip.setup_hello.text" },

	{ "id": "fit_once", "no": 65, "group": "out", "title": "guide.tip.fit_once.title", "until": [], "tags": ["guide.tag.fit_row", "guide.tag.fit_sell"],
		"text": "guide.tip.fit_once.text" },

	{ "id": "siege", "no": 66, "group": "battle", "title": "guide.tip.siege.title", "until": [], "tags": ["guide.tag.siege_fire", "guide.tag.siege_engine"],
		"text": "guide.tip.siege.text" },

	{ "id": "cost_x", "no": 67, "group": "battle", "title": "guide.tip.cost_x.title", "until": [],
		"text": "guide.tip.cost_x.text" },

	{ "id": "shortcut", "no": 68, "group": "out", "title": "guide.tip.shortcut.title", "until": [],
		"text": "guide.tip.shortcut.text" },

	{ "id": "pouch", "no": 69, "group": "battle", "title": "guide.tip.pouch.title", "until": [],
		"text": "guide.tip.pouch.text" },


	{ "id": "ailment", "no": 70, "group": "battle", "title": "guide.tip.ailment.title", "until": [],
		"text": "guide.tip.ailment.text" },

	{ "id": "innate", "no": 71, "group": "battle", "title": "guide.tip.innate.title", "until": [],
		"text": "guide.tip.innate.text" },

	{ "id": "advance", "no": 72, "group": "battle", "title": "guide.tip.advance.title", "until": [],
		"text": "guide.tip.advance.text" },

	{ "id": "dojo", "no": 73, "group": "out", "title": "guide.tip.dojo.title", "until": [],
		"text": "guide.tip.dojo.text" },


	{ "id": "lasting", "no": 74, "group": "battle", "title": "guide.tip.lasting.title", "until": [],
		"text": "guide.tip.lasting.text" },

	{ "id": "egg_thief", "no": 75, "group": "battle", "title": "guide.tip.egg_thief.title", "until": [], "secret": true,
		"text": "guide.tip.egg_thief.text" },

	{ "id": "cursed_blade", "no": 76, "group": "battle", "title": "guide.tip.cursed_blade.title", "until": [], "secret": true,
		"text": "guide.tip.cursed_blade.text" },


	{ "id": "heal_room", "no": 88, "group": "out", "title": "guide.tip.heal.title", "until": [],
		"text": "guide.tip.heal_room.text" },

	{ "id": "arms_room", "no": 89, "group": "out", "title": "guide.tip.arms_room.title", "until": [],
		"text": "guide.tip.arms_room.text" },

	{ "id": "goods_room", "no": 86, "group": "out", "title": "guide.tip.goods_room.title", "until": [],
		"text": "guide.tip.goods_room.text" },

	{ "id": "smith_room", "no": 84, "group": "out", "title": "guide.tip.smith_room.title", "until": [],
		"text": "guide.tip.smith_room.text" },

	{ "id": "smithy", "no": 77, "group": "out", "title": "guide.tip.smithy.title", "until": [],
		"text": "guide.tip.smithy.text" },

	{ "id": "boss_trick", "no": 78, "group": "battle", "title": "guide.tip.boss_trick.title", "until": [],
		"text": "guide.tip.boss_trick.text" },

	{ "id": "card_cap", "no": 79, "group": "out", "title": "guide.tip.card_cap.title", "until": [],
		"text": "guide.tip.card_cap.text" },

	{ "id": "wager", "no": 80, "group": "out", "title": "guide.tip.wager.title", "until": [],
		"text": "guide.tip.wager.text" },

	{ "id": "exhausted", "no": 81, "group": "battle", "title": "guide.tip.exhausted.title", "until": [],
		"text": "guide.tip.exhausted.text" },

	{ "id": "fit_got", "no": 82, "group": "out", "title": "guide.tip.fit_got.title", "until": [],
		"text": "guide.tip.fit_got.text" },

	{ "id": "heir", "no": 83, "group": "out", "title": "guide.tip.heir.title", "until": [],
		"text": "guide.tip.heir.text" },
]


const SETUP_TIPS:= ["setup_hello", "setup_origin", "setup_band", "setup_level", "setup_help", "setup_go"]


const COLLECTOR_NEAR:= 20


static var battle_shown:= 0
static var battle_cards:= 0

static var out_shown:= 0
static var out_host:= 0

static var queue: Array = []
static var queue_host:= 0
static var waiting:= false

static var last: Array = []
static var shown: Array = []

static var quiet_spots:= {}





static func data() -> Dictionary:
	Records._ensure_loaded()
	if not (Records.data.get("guide") is Dictionary):
		Records.data["guide"] = {}
	var notes: Dictionary = Records.data["guide"]
	if not (notes.get("seen") is Array):
		notes["seen"] = []
	if not (notes.get("hints") is Array):
		notes["hints"] = []
	return notes


static func tip(id: String) -> Dictionary:
	for one in TIPS:
		if one["id"] == id:
			return one
	return {}


static func seen(id: String) -> bool:
	return id in data()["seen"]



static func active() -> bool:
	return enabled and Settings.show_guide



static func wanted(id: String) -> bool:
	return active() and not tip(id).is_empty() and not seen(id)



static func reset() -> void:
	var notes:= data()
	notes["seen"] = []
	notes["hints"] = []
	# デイリーの記録に残る「見た」で、元に戻らないように（daily.gd の _share_guide）
	notes["resets"] = int(notes.get("resets", 0)) + 1
	Records.save_records()
	# ロッテの案内・酒場へ入る語りも、もう一度出す
	RecruitData.reset_guides()
	queue = []
	quiet_spots = {}



static func rich(text: String) -> String:
	var parts:= text.replace("[", "[lb]").split("**")
	var result:= ""
	for i in parts.size():
		result += "[color=#%s]%s[/color]" % [STRONG, parts[i]] if i % 2 == 1 else parts[i]
	return result



static func plain(text: String) -> String:
	return text.replace("**", "")



static func text_of(id: String, args: Dictionary = {}) -> String:
	var key: String = tip(id).get("text", "")
	return L.t(key, args) if key != "" else ""



static func title_of(one: Dictionary) -> String:
	return L.t(one["title"]) if one.has("title") else ""



static func shelf_title(one: Dictionary) -> String:
	if one.get("secret", false) and not seen(one["id"]):
		return L.t("guide.secret_title")
	return title_of(one)



static func shelf_text(id: String) -> String:
	return text_of(id, { "name": L.t("guide.shelf.name"), "goods": L.t("guide.shelf.goods"), "town": L.t("guide.shelf.town"), "count": str(Trade.CARGO_LIMIT), "oath": L.t("guide.oath_part") })





static func current(host: Node) -> Control:
	for holder in _holders(host):
		for child in holder.get_children():
			if String(child.name).begins_with(BUBBLE) and not child.is_queued_for_deletion():
				return child
	return null



static func _holders(host: Node) -> Array:
	if host == null or not is_instance_valid(host):
		return []
	var holders:= [host]
	for key in ["guide_slot", "store_guide_slot"]:
		var slot = host.get(key)
		if slot is Control and is_instance_valid(slot):
			holders.append(slot)
	return holders



static func _slot_of(host: Node) -> Control:

	if not use_slots:
		return null
	var store = host.get("store_overlay")
	if store != null and is_instance_valid(store) and (store as Control).visible:
		var store_slot = host.get("store_guide_slot")
		return store_slot if store_slot is Control and is_instance_valid(store_slot) else null
	var slot = host.get("guide_slot")
	if slot is Control and is_instance_valid(slot) and (slot as Control).is_visible_in_tree():
		return slot
	return null



static func relocate(host: Control) -> void:
	var bubble:= current(host)
	if bubble == null:
		return
	var slot:= _slot_of(host)
	var holder: Node = slot if slot != null else host
	if bubble.get_parent() != holder:
		bubble.get_parent().remove_child(bubble)
		holder.add_child(bubble)
	_fit(host, bubble, slot != null)



# 指す所（target）の上に、別の画面や小窓が重なっているか。重なっているあいだは、案内も光も出さない。
# target の親をたどりながら、手前に描かれる大きな物（クリックを受け取る物）が、target の真ん中を覆っていないかを見る
const COVER_AREA:= 0.12


static func covered(target: Control) -> bool:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return false
	var view:= target.get_viewport_rect().size
	var least:= view.x * view.y * COVER_AREA
	var at:= target.get_global_rect().get_center()
	var z:= _z_of(target)
	# CanvasLayer の中の物は、外の物とは層で前後が決まる（層の外へ出たら、層の無い物とは比べない）
	var layer:= 0
	var up: Node = target
	while up != null:
		if up is CanvasLayer:
			layer = (up as CanvasLayer).layer
			break
		up = up.get_parent()
	var apart:= false
	var node: Node = target
	while node != null and node.get_parent() != null:
		var parent:= node.get_parent()
		apart = apart or node is CanvasLayer
		for child in parent.get_children():
			if child == node:
				continue
			if _covers(child, at, least, z, child.get_index() > node.get_index(), layer, apart, 0):
				return true
		node = parent
	return false


static func _covers(node: Node, at: Vector2, least: float, z: int, later: bool, layer: int, apart: bool, depth: int) -> bool:
	if node.is_queued_for_deletion() or _own(node):
		return false
	if node is CanvasLayer:
		if not (node as CanvasLayer).visible or (node as CanvasLayer).layer <= layer:
			return false
		for child in node.get_children():
			if _covers(child, at, least, -100000, true, layer, false, depth + 1):
				return true
		return false
	if not node is Control:
		return false
	var box:= node as Control
	if not box.visible or box.modulate.a < 0.05 or apart:
		return false
	if box.mouse_filter == Control.MOUSE_FILTER_STOP:
		var rect:= box.get_global_rect()
		if rect.get_area() >= least and rect.has_point(at):
			var own:= _z_of(box)
			if own > z or (own == z and later):
				return true
	if depth < 2:
		for child in node.get_children():
			if _covers(child, at, least, z, later, layer, false, depth + 1):
				return true
	return false


static func _own(node: Node) -> bool:
	var title:= String(node.name)
	return title.begins_with(BUBBLE) or title.begins_with(GLOW) or title.begins_with(SHADE) or title.begins_with("LotteGuidePoint")


static func _z_of(item: CanvasItem) -> int:
	var sum:= 0
	var node: Node = item
	while node is CanvasItem:
		sum += (node as CanvasItem).z_index
		if not (node as CanvasItem).z_as_relative or (node as CanvasItem).top_level:
			break
		node = node.get_parent()
	return sum


# 指す所の無い案内：出したあとで開いた、画面いっぱいの窓があるか（before は、出したときにもうあった窓）
static func windows_over(host: Control) -> Array:
	var view:= host.get_viewport_rect().size
	var found: Array = []
	var above: Array = host.get_children()
	above.append_array(host.get_tree().get_nodes_in_group(UI.MODAL_GROUP))
	for node in above:
		var inside: Array = node.get_children() if node is CanvasLayer and (node as CanvasLayer).visible else [node]
		for one in inside:
			if one is Control and not one.is_queued_for_deletion() and not _own(one) and (one as Control).is_visible_in_tree() \
					and (one as Control).mouse_filter == Control.MOUSE_FILTER_STOP and (one as Control).get_global_rect().get_area() >= view.x * view.y * 0.6:
				found.append(one.get_instance_id())
	return found


static func blocked(host: Node) -> bool:
	for child in host.get_children():
		if String(child.name).begins_with("Narration") and not child.is_queued_for_deletion():
			return true
	return host.get("setup_pending") == true





static func notice(host: Control, id: String, args: Dictionary = {}, target: Control = null, more: Array = []) -> bool:
	if not wanted(id) or host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return false
	if over_limit(host, id):
		return false
	if current(host) != null or blocked(host) or covered(target):
		_enqueue(host, id, args, target, more)
		return false
	_show(host, id, args, target, more)
	return true



static func over_limit(host: Control, id: String) -> bool:
	if tip(id)["group"] == "battle":
		return battle_shown >= battle_limit()
	if id in OUT_FREE or out_host != host.get_instance_id():
		return false
	return out_shown >= out_limit



static func battle_limit() -> int:
	return BATTLE_LIMIT if Run.first_run and Battle.stage == 0 else battle_limit_later


static func _enqueue(host: Control, id: String, args: Dictionary, target: Control, more: Array = []) -> void:
	if queue_host != host.get_instance_id():
		queue = []
		queue_host = host.get_instance_id()
	if queue.any(func(entry): return entry["id"] == id):
		return
	queue.append({ "id": id, "args": args, "target": target, "more": more })
	if current(host) == null:
		_wait(host)



static func _wait(host: Control) -> void:
	if waiting or not host.is_inside_tree():
		return
	waiting = true

	host.get_tree().create_timer(0.4).timeout.connect(func():
		waiting = false
		var still:= instance_from_id(queue_host) as Control if queue_host != 0 else null
		if still != null and is_instance_valid(still):
			pump(still))



static func pump(host: Control) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or queue_host != host.get_instance_id():
		return
	if current(host) != null:
		return
	if blocked(host):
		if not queue.is_empty():
			_wait(host)
		return
	while not queue.is_empty():
		var entry: Dictionary = queue.pop_front()
		var id: String = entry["id"]
		if not wanted(id) or over_limit(host, id):
			continue
		# 上に別の画面が開いているあいだは待つ
		if entry["target"] != null and is_instance_valid(entry["target"]) and covered(entry["target"]):
			queue.push_front(entry)
			_wait(host)
			return

		if tip(id)["group"] == "battle" and id != "fallen" and host.get("battle_over") == true:
			continue
		var target = entry["target"]
		_show(host, id, entry["args"], target if target != null and is_instance_valid(target) else null, entry.get("more", []))
		return








static func spot_of(host: Control) -> Array:
	match screen_of(host):
		"battle":

			if host.get("run_over") == true:
				return [Control.PRESET_BOTTOM_RIGHT, Vector2(22, 76), 470.0, 16, 54]
			if host.get("battle_over") == true:
				return [Control.PRESET_BOTTOM_RIGHT, Vector2(14, 72), 470.0, 16, 54]
			return [Control.PRESET_BOTTOM_RIGHT, Vector2(14, 249), 560.0, 15, 34]
	return [Control.PRESET_BOTTOM_RIGHT, Vector2(14, 14), 470.0, 16, 54]



static func screen_of(host: Node) -> String:
	if host == null or host.get_script() == null:
		return ""
	var file:= String(host.get_script().resource_path).get_file().get_basename()
	return { "map_screen": "map", "records_screen": "records", "base_screen": "base" }.get(file, file)


static func face_texture(host: Node = null) -> Texture2D:
	var face:= AtlasTexture.new()
	if lotte_guides(host):
		face.atlas = load(LOTTE_PICTURE)
		face.region = LOTTE_FACE_REGION
		return face
	face.atlas = load(PICTURE)
	face.region = FACE_REGION
	return face


# 酒場の中から出発まで（新しい酒場の画面：scripts/ui2/）は、ロッテが案内する。戦闘・遠征の中は古株
const LOTTE_PICTURE:= "res://images/ui2/lotte/lotte_smile.png"
const LOTTE_FACE_REGION:= Rect2(240, 90, 320, 320)
const TAVERN_SCRIPTS:= ["tavern_screen.gd", "origin_screen.gd", "bet_screen.gd", "bet_fight.gd", "friend_screen.gd", "recruit_ui.gd", "poster_view.gd"]


static func lotte_guides(host: Node) -> bool:
	if host == null or host.get_script() == null or not Admin.new_ui():
		return false
	# ロッテが案内するのは酒場の中だけ。遠征の中（出来事・領主・町・野営など）は古株
	return String(host.get_script().resource_path).get_file() in TAVERN_SCRIPTS


static func speaker_name(host: Node = null) -> String:
	return L.t("ui2.speaker.receptionist") if lotte_guides(host) else L.t(SPEAKER)


static func _show(host: Control, id: String, args: Dictionary, target: Control, more: Array = []) -> void:
	var notes:= data()
	notes["seen"].append(id)
	Records.save_records()
	if tip(id)["group"] == "battle":
		battle_shown += 1
	elif not id in OUT_FREE:
		if out_host != host.get_instance_id():
			out_host = host.get_instance_id()
			out_shown = 0
		out_shown += 1
	var text:= text_of(id, args)
	last = [id, plain(text)]
	shown.append(id)
	var spot:= spot_of(host)

	var big: Array = BIG_SPOT_BATTLE if screen_of(host) == "battle" else BIG_SPOT
	spot = [spot[0], spot[1], big[0], big[1], big[2]]

	if _slot_of(host) != null:
		spot = [spot[0], spot[1], 0.0, 14, 40]
	var panel:= PanelContainer.new()
	panel.name = BUBBLE
	panel.set_meta("tip", id)
	panel.set_meta("shown_at", Time.get_ticks_msec())
	panel.set_meta("target", target)
	panel.set_meta("before", windows_over(host))
	panel.z_index = FLOAT_Z
	# 新しい画面：指す所を、酒場の案内と同じ金の枠で光らせる（案内を閉じると消える）
	if Admin.new_ui() and target != null and is_instance_valid(target) and target is Control:
		var glow_target: Control = target
		var hook:= func():
			if not is_instance_valid(panel) or not is_instance_valid(glow_target) or not glow_target.is_visible_in_tree():
				return
			var mark:= LotteGuide.point_at(host, glow_target, "" if glow_target is BaseButton else "-")
			# 押してほしいボタンは、案内を閉じても押されるまで光らせておく（ボタンでない所は案内と一緒に消す）
			if not glow_target is BaseButton:
				panel.tree_exiting.connect(func():
					if is_instance_valid(mark):
						mark.queue_free())
		hook.call_deferred()

	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.085, 0.07, 0.97)
	style.border_color = COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 8
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 6
	panel.add_theme_stylebox_override("panel", style)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	var who:= VBoxContainer.new()
	who.add_theme_constant_override("separation", 0)
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(who)
	var face:= TextureRect.new()
	face.name = "Face"
	face.texture = face_texture(host)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(spot[4], spot[4])
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	who.add_child(face)
	var name_label:= UI.make_label(speaker_name(host), 15)
	name_label.name = "Speaker"
	name_label.add_theme_color_override("font_color", COLOR)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	who.add_child(name_label)

	var column:= VBoxContainer.new()
	column.name = "Column"
	column.add_theme_constant_override("separation", 0)
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(column)
	var body:= RichTextLabel.new()
	body.name = "Text"
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false

	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = spot[2]
	body.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_font_size_override("normal_font_size", UI.fs(spot[3]))
	body.add_theme_constant_override("line_separation", 1)
	body.text = rich(text)
	column.add_child(body)

	var note:= UI.make_label(L.t("guide.click_close"), NOTE_SIZE)
	note.name = CLOSE_NOTE
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.size_flags_vertical = Control.SIZE_SHRINK_END
	note.add_theme_color_override("font_color", SUB_COLOR)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.modulate.a = NOTE_FAINT if click_delay > 0.0 else 1.0
	column.add_child(note)

	if host.theme == null:
		panel.theme = UI.make_theme()
	var slot:= _slot_of(host)
	panel.set_meta("in_slot", slot != null)
	if slot != null:
		slot.add_child(panel)
	else:

		var shade:= GuideShade.new()
		shade.name = SHADE
		shade.host = host
		shade.panel = panel
		host.add_child(shade)
		host.add_child(panel)
	_fit(host, panel, slot != null)
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			panel.accept_event()
			try_close(host))

	for lit in [target] + more:
		if lit != null and is_instance_valid(lit) and lit is Control:
			var above: Node = (lit as Control).get_parent()
			while above != null and above != host:
				if above is ScrollContainer:
					(above as ScrollContainer).ensure_control_visible(lit)
					break
				above = above.get_parent()

	var tags: Array = tip(id).get("tags", [])
	var glow_number:= 0
	for lit in [target] + more:
		if lit != null and is_instance_valid(lit) and lit is Control:
			var glow:= GlowBox.new()
			glow.name = GLOW if glow_number == 0 else "%s_%d" % [GLOW, glow_number]
			glow.target = lit
			if glow_number < tags.size():
				glow.tag = L.t(tags[glow_number])
			host.add_child(glow)
			glow_number += 1

	panel.modulate.a = 0.0
	var tween:= panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25)




static func _fit(host: Control, panel: Control, in_slot: bool) -> void:
	var spot:= spot_of(host)
	var body:= panel.find_child("Text", true, false) as Control
	var column:= panel.find_child("Column", true, false) as Control
	var note:= panel.find_child(CLOSE_NOTE, true, false) as Control

	panel.z_index = 0 if in_slot else _float_z(host)
	if in_slot:
		panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var slot:= panel.get_parent()
		body.custom_minimum_size.x = slot.get_meta("text_width", 0.0) if slot != null else 0.0
		if note != null and note.get_parent() != column:
			note.get_parent().remove_child(note)
			column.add_child(note)
		return

	body.custom_minimum_size.x = (BIG_SPOT_BATTLE if screen_of(host) == "battle" else BIG_SPOT)[0]
	var shade:= host.get_node_or_null(SHADE) as Control
	if shade != null:
		shade.z_index = panel.z_index - 2
	arrange(host, panel)




static func arrange(host: Control, panel: Control) -> void:
	if host == null or panel == null or not is_instance_valid(panel) or bool(panel.get_meta("in_slot", false)):
		return
	var view: Vector2 = host.size if host.size.x > 0 else Vector2(1280, 720)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var size:= panel.get_combined_minimum_size()
	panel.size = size
	var margin:= 10.0
	var gap:= 44.0
	var pos:= (view - size) / 2.0
	var target = panel.get_meta("target") if panel.has_meta("target") else null
	if target != null and is_instance_valid(target) and target is Control and (target as Control).is_visible_in_tree():
		var rect: Rect2 = (target as Control).get_global_rect()
		rect.position -= host.get_global_rect().position
		var tries:= [
			Vector2(rect.end.x + gap, rect.get_center().y - size.y / 2.0),
			Vector2(rect.position.x - gap - size.x, rect.get_center().y - size.y / 2.0),
			Vector2(rect.get_center().x - size.x / 2.0, rect.end.y + gap),
			Vector2(rect.get_center().x - size.x / 2.0, rect.position.y - gap - size.y),
		]
		var best:= -INF
		for one: Vector2 in tries:
			var clamped:= Vector2(clampf(one.x, margin, maxf(view.x - size.x - margin, margin)), clampf(one.y, margin, maxf(view.y - size.y - margin, margin)))

			var overlap:= Rect2(clamped, size).intersection(rect.grow(16.0)).get_area()
			var score:= -overlap - clamped.distance_to(one) * 0.01
			if score > best:
				best = score
				pos = clamped
	pos = Vector2(clampf(pos.x, margin, maxf(view.x - size.x - margin, margin)), clampf(pos.y, margin, maxf(view.y - size.y - margin, margin)))
	panel.position = pos.round()



static func _float_z(host: Node) -> int:
	return FLOAT_Z_OVER_RESULT if screen_of(host) == "battle" and host.get("battle_over") == true else FLOAT_Z



static func _place(panel: Control, corner: int, margin: Vector2) -> void:
	panel.set_anchors_preset(corner)
	var right: bool = corner in [Control.PRESET_BOTTOM_RIGHT, Control.PRESET_TOP_RIGHT]
	var bottom: bool = corner in [Control.PRESET_BOTTOM_RIGHT, Control.PRESET_BOTTOM_LEFT, Control.PRESET_CENTER_BOTTOM]
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END
	if corner == Control.PRESET_CENTER_BOTTOM:
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN if bottom else Control.GROW_DIRECTION_END
	var x: float = 0.0 if corner == Control.PRESET_CENTER_BOTTOM else (-margin.x if right else margin.x)
	var y: float = -margin.y if bottom else margin.y
	panel.offset_left = x
	panel.offset_right = x
	panel.offset_top = y
	panel.offset_bottom = y



static func ready_to_close(host: Control) -> bool:
	var bubble:= current(host)
	if bubble == null:
		return false
	return Time.get_ticks_msec() - int(bubble.get_meta("shown_at", 0)) >= int(click_delay * 1000.0)



static func try_close(host: Control) -> bool:
	if not ready_to_close(host):
		return false
	click_close(host)
	return true



static func click_close(host: Control) -> void:
	var notes:= data()
	if not CLOSE_HINT in notes["hints"]:
		notes["hints"].append(CLOSE_HINT)
		Records.save_records()
	close(host)



static func close(host: Control, then_next: bool = true) -> void:
	if host == null or not is_instance_valid(host):
		return
	var found:= false
	for holder in _holders(host):
		for child in holder.get_children():
			if (String(child.name).begins_with(BUBBLE) or String(child.name).begins_with(GLOW) or String(child.name).begins_with(SHADE)) and not child.is_queued_for_deletion():
				found = found or String(child.name).begins_with(BUBBLE)
				holder.remove_child(child)
				child.queue_free()
	if found and then_next:
		pump(host)




static func end_battle(host: Control) -> void:
	close_hint(host)
	var bubble:= current(host)
	if bubble == null:
		return
	var id:= String(bubble.get_meta("tip", ""))
	if id == "" or tip(id).get("group", "") != "battle" or id == "fallen":

		_fit(host, bubble, bool(bubble.get_meta("in_slot", false)))
		return

	close(host, true)




static func did(host: Control, what: String) -> void:
	if not enabled:
		return
	if what == "card":
		battle_cards += 1

	if what == "go":
		queue = []
	if what in ["card", "block"]:
		close_hint(host)






class GuideShade extends ColorRect:
	var host: Control
	var panel: Control
	var age:= 0.0


	var holes: Array = []
	var arrow: Array = []
	var next_look:= 0.0
	var away:= false

	func _ready() -> void:

		color = Color(0, 0, 0, 0)
		# クリックを止めるのは _input で行う（膜そのものは受け取らない。手前に開いた窓や、光らせたボタンへ届くように）
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		offset_left = 0
		offset_top = 0
		offset_right = 0
		offset_bottom = 0
		z_index = FLOAT_Z - 2

	func _process(delta: float) -> void:
		age += delta
		if panel == null or not is_instance_valid(panel):
			return
		# 上に別の画面が開いているあいだは、案内ごと隠す。閉じれば、また出る
		if age >= next_look:
			next_look = age + 0.1
			var aim = panel.get_meta("target") if panel.has_meta("target") else null
			var under: bool = false
			if aim != null and is_instance_valid(aim) and (aim as Control).is_visible_in_tree():
				under = Guide.covered(aim)
			elif is_instance_valid(host) and host.is_inside_tree():
				var before: Array = panel.get_meta("before", [])
				under = Guide.windows_over(host).any(func(id): return id not in before)
			panel.visible = not under
			self_modulate.a = 0.0 if under else 1.0
			away = under
		if away:
			return
		Guide.arrange(host, panel)
		var note:= panel.find_child(CLOSE_NOTE, true, false) as Control
		if note != null:
			note.modulate.a = 1.0 if Guide.ready_to_close(host) else NOTE_FAINT
		_find_holes()


	func _find_holes() -> void:
		var new_holes: Array = []
		var main: Rect2 = Rect2()
		var holder:= get_parent()
		if holder != null:
			for child in holder.get_children():
				if child is GlowBox and (child as Control).visible and not child.is_queued_for_deletion():
					var rect:= (child as Control).get_global_rect()
					rect.position -= get_global_rect().position
					new_holes.append(rect)
					if String(child.name) == GLOW:
						main = rect
		var new_arrow: Array = []
		if main.has_area():
			var box: Rect2 = panel.get_global_rect()
			box.position -= get_global_rect().position
			if not box.grow(6.0).intersects(main):
				var center:= main.get_center()
				var start:= Vector2(clampf(center.x, box.position.x, box.end.x), clampf(center.y, box.position.y, box.end.y))
				var end:= Vector2(clampf(start.x, main.position.x, main.end.x), clampf(start.y, main.position.y, main.end.y))
				if start.distance_to(end) >= 16.0:
					new_arrow = [start, end]
		if new_holes != holes or new_arrow != arrow:
			holes = new_holes
			arrow = new_arrow
			queue_redraw()

	func _draw() -> void:
		var view:= size
		if holes.is_empty():
			draw_rect(Rect2(Vector2.ZERO, view), SHADE_COLOR)
		else:

			var edges:= [0.0, view.y]
			for hole: Rect2 in holes:
				edges.append(clampf(hole.position.y, 0.0, view.y))
				edges.append(clampf(hole.end.y, 0.0, view.y))
			edges.sort()
			for i in edges.size() - 1:
				var top: float = edges[i]
				var bottom: float = edges[i + 1]
				if bottom - top < 0.5:
					continue
				var middle:= (top + bottom) / 2.0
				var spans: Array = []
				for hole: Rect2 in holes:
					if hole.position.y <= middle and middle < hole.end.y:
						spans.append(Vector2(clampf(hole.position.x, 0.0, view.x), clampf(hole.end.x, 0.0, view.x)))
				spans.sort_custom(func(a: Vector2, b: Vector2): return a.x < b.x)
				var x:= 0.0
				for span: Vector2 in spans:
					if span.x > x:
						draw_rect(Rect2(x, top, span.x - x, bottom - top), SHADE_DARK)
					x = maxf(x, span.y)
				if x < view.x:
					draw_rect(Rect2(x, top, view.x - x, bottom - top), SHADE_DARK)

		if arrow.size() == 2:
			var start: Vector2 = arrow[0]
			var end: Vector2 = arrow[1]
			var way:= (end - start).normalized()
			var side:= Vector2(-way.y, way.x)
			var neck:= end - way * 18.0
			var head:= PackedVector2Array([end, neck + side * 12.0, neck - side * 12.0])
			draw_line(start, neck, Color(0, 0, 0, 0.7), ARROW_WIDTH + 4.0, true)
			draw_colored_polygon(PackedVector2Array([end + way * 2.0, neck + side * 15.0 - way * 2.0, neck - side * 15.0 - way * 2.0]), Color(0, 0, 0, 0.7))
			draw_line(start, neck, GLOW_COLOR, ARROW_WIDTH, true)
			draw_colored_polygon(head, GLOW_COLOR)


	func _input(event: InputEvent) -> void:
		if away or not is_visible_in_tree() or host == null or not is_instance_valid(host):
			return
		if event is InputEventMouseButton and event.pressed:
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
				return
			if _over_upper_window(event.position):
				return
			# 光らせた所（押してほしいボタン）を押したときは、案内を閉じて、そのクリックをボタンにも届ける
			var local: Vector2 = event.position - get_global_rect().position
			if Guide.ready_to_close(host) and holes.any(func(rect): return (rect as Rect2).has_point(local)):
				Guide.try_close(host)
				return
			get_viewport().set_input_as_handled()
			Guide.try_close(host)
		elif event is InputEventMouseButton and not event.pressed and not _over_upper_window(event.position):

			if event.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
				get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			Guide.try_close(host)


	func _over_upper_window(at: Vector2) -> bool:
		var holder:= get_parent()
		if holder == null:
			return false
		for i in holder.get_child_count():
			var child:= holder.get_child(i)

			if child == self or child == panel or String(child.name).begins_with(GLOW) or not (child is ColorRect) or not (child as Control).visible:
				continue

			if i < get_index() and (child as CanvasItem).z_index <= z_index:
				continue
			if (child as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE and (child as Control).get_global_rect().has_point(at):
				return true
		# 案内より手前に開いた窓（報奨金の知らせなど。別の所に置かれていても）を押したときは、その窓へ
		for node in get_tree().get_nodes_in_group(UI.MODAL_GROUP):
			if node is Control and node != self and (node as Control).is_visible_in_tree() and not node.is_ancestor_of(self) \
					and (node as CanvasItem).z_index > z_index and (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE \
					and (node as Control).get_global_rect().has_point(at):
				return true
		return false



class GlowBox extends Panel:
	var target: Control

	var tag:= ""
	var badge: PanelContainer
	var time:= 0.0
	var next_look:= 0.0
	var under:= false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = FLOAT_Z - 1

		var style:= StyleBoxFlat.new()
		style.draw_center = false
		style.border_color = GLOW_COLOR
		style.set_border_width_all(GLOW_WIDTH)
		style.set_corner_radius_all(10)
		add_theme_stylebox_override("panel", style)
		if tag != "":
			_make_badge()
		_follow()

	func _make_badge() -> void:
		badge = PanelContainer.new()
		badge.name = "GlowTag"
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box:= StyleBoxFlat.new()
		box.bg_color = GLOW_COLOR
		box.set_corner_radius_all(6)
		box.content_margin_left = 8
		box.content_margin_right = 8
		box.content_margin_top = 1
		box.content_margin_bottom = 2
		badge.add_theme_stylebox_override("panel", box)
		var label:= UI.make_label(tag, 16)
		label.name = "Text"
		label.add_theme_color_override("font_color", Color(0.1, 0.08, 0.04))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(label)
		add_child(badge)

	func _process(delta: float) -> void:
		time += delta

		modulate.a = 0.75 + 0.25 * sin(time * 2.6)
		_follow()

	func _follow() -> void:
		if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
			hide()
			return
		var rect:= target.get_global_rect()

		var above:= target.get_parent()
		while above != null:
			if above is ScrollContainer:
				rect = rect.intersection((above as Control).get_global_rect())
			above = above.get_parent()
		if time >= next_look:
			next_look = time + 0.1
			under = Guide.covered(target)
		if rect.size.x < 8.0 or rect.size.y < 8.0 or under or _covered(rect):
			hide()
			return
		show()

		rect = rect.grow(8.0)
		if rect.size.x < GLOW_MIN:
			rect = rect.grow_individual((GLOW_MIN - rect.size.x) / 2.0, 0, (GLOW_MIN - rect.size.x) / 2.0, 0)
		if rect.size.y < GLOW_MIN:
			rect = rect.grow_individual(0, (GLOW_MIN - rect.size.y) / 2.0, 0, (GLOW_MIN - rect.size.y) / 2.0)
		global_position = rect.position
		size = rect.size
		if badge != null:
			var tag_size:= badge.get_combined_minimum_size()
			badge.size = tag_size

			badge.position = Vector2(0, -tag_size.y + 2) if rect.position.y - tag_size.y >= 0 else Vector2(GLOW_WIDTH, GLOW_WIDTH)



	func _covered(rect: Rect2) -> bool:
		var holder:= get_parent()
		var node: Node = target
		while node != null and node.get_parent() != holder:
			node = node.get_parent()
		if node == null:
			return false
		for i in range(node.get_index() + 1, holder.get_child_count()):
			var cover:= holder.get_child(i)

			if String(cover.name).begins_with(SHADE):
				continue
			if cover is ColorRect and (cover as ColorRect).visible and (cover as ColorRect).get_global_rect().encloses(rect):
				return true
		return false





static func begin_battle() -> void:
	battle_shown = 0
	battle_cards = 0
	queue = []



static func watch_battle(b) -> void:
	if not active() or data()["seen"].size() >= TIPS.size():
		return

	if not b.fallen.is_empty():
		notice(b, "fallen", { "name": MercTypes.shown_name(b.fallen[-1].display_name) })
	if b.battle_over:
		return
	var stage: int = Battle.stage
	var foes: Array = b.enemies.filter(func(enemy): return not enemy.is_dead())
	var band: Array = b.mercs.filter(func(merc): return not merc.is_dead())
	if not b.input_locked:


		# 初めての戦闘：先に「エナジーはここ」、読み終えたら「ここからカードを使う」
		# 2つは続けて出す（「エナジー」を閉じたら、すぐ「ここからカードを使う」）
		if wanted("energy_orb") and b.energy_orb != null:
			notice(b, "energy_orb", {}, b.energy_orb)
		notice(b, "play", {}, b.hand_box)

		if b.contract.get("boss", "") == "van":
			var heads: Array = foes.filter(func(enemy): return enemy.is_leader)
			notice(b, "leader", {}, _view(b, heads[0]) if not heads.is_empty() else null)

		if wanted("boss_trick"):
			for foe in foes:
				if foe.trick != "" and not foe.trick_off and _view(b, foe) != null:
					var trick_mark: Control = _view(b, foe).find_child("TrickMark", true, false)
					notice(b, "boss_trick", {}, trick_mark if trick_mark != null else _view(b, foe))
					break

		if wanted("exhausted") and b.exhaust_label != null and b.exhaust_label.visible:
			notice(b, "exhausted", {}, b.exhaust_label)

		if stage >= 1 and foes.size() >= 2 and b.turn_number == 1:
			notice(b, "reach")

		var carriers: Array = foes.filter(func(enemy): return enemy.weapon != "" or enemy.drop != "")
		if stage >= 2 and not carriers.is_empty():

			var marks: Array = []
			for enemy in carriers:
				var view = _view(b, enemy)
				if view != null and is_instance_valid(view.weapon_tag):
					marks.append(view.weapon_tag)
			if marks.is_empty():
				notice(b, "loot_mark", {}, _view(b, carriers[0]))
			else:
				notice(b, "loot_mark", {}, marks[0], marks.slice(1))

		var armored: Array = foes.filter(func(enemy): return enemy.armor > 0 and (EnemyTypes.kinds_of(enemy.type_id).has("heavy") or EnemyTypes.kinds_of(enemy.type_id).has("shield")))
		if not armored.is_empty():
			notice(b, "armor", {}, _view(b, armored[0]))

		if b.turn_number == 1 and wanted("gear_skill"):

			for merc in band:
				var view = _view(b, merc)
				if view == null or not b.can_use_skill(merc):
					continue
				var buttons: Array = [view.skill_button, view.armor_skill_button].filter(func(button): return button != null and is_instance_valid(button))
				if not buttons.is_empty():
					notice(b, "gear_skill", { "name": MercTypes.shown_name(merc.display_name) }, buttons[0], buttons.slice(1))
					break

		if wanted("siege") and not b.engines.is_empty() and not b.siege_buttons.is_empty() and b.siege_buttons[0] != null:
			notice(b, "siege", {}, b.siege_buttons[0], [b.siege_views[0]] if not b.siege_views.is_empty() else [])

		if wanted("pouch") and not Run.pouch.is_empty() and not b.pouch_buttons.is_empty():
			notice(b, "pouch", {}, b.pouch_buttons[0])

		if wanted("cost_x"):
			for i in b.hand.size():
				if b.hand[i].data.cost_x and i < b.hand_buttons.size():
					notice(b, "cost_x", {}, b.hand_buttons[i])
					break

		if b.turn_number == 1 and wanted("duel") and b.is_duel() and not band.is_empty():
			notice(b, "duel", { "name": MercTypes.shown_name(band[0].display_name) }, _view(b, band[0]))

		if wanted("egg_thief"):
			for enemy in foes:
				if DragonEgg.is_thief(enemy):
					notice(b, "egg_thief", {}, _view(b, enemy))
					break

		if seen("play") and battle_cards >= 1:
			# 敵の頭の上の印（次の攻撃）を光らせる
			var foe_view: Control = _view(b, foes[0]) if not foes.is_empty() else null
			var intent_mark: Control = foe_view.get("intent_box") if foe_view != null else null
			notice(b, "intent", {}, intent_mark if intent_mark != null and intent_mark.is_visible_in_tree() else foe_view)

		if seen("play") and b.moves_left()[0] == 0:
			notice(b, "end_turn", {}, b.end_turn_button)

		if (stage >= 1 or seen("end_turn")) and wanted("block"):
			var attacked: bool = foes.any(func(enemy): return b._action_of(enemy).get("damage", 0) > 0 or b._action_of(enemy).get("damage_all", 0) > 0)
			for i in b.hand.size():
				if attacked and b.hand[i].data.needs_ally_target() and b.hand[i].data.block > 0:
					notice(b, "block", {}, b.hand_buttons[i] if i < b.hand_buttons.size() else null)
					break

	if band.size() >= 2 and band[0].hp * 2 < band[0].max_hp:
		notice(b, "swap", {}, b.swap_row)

	# 「右クリックで詳しく」は、戦闘の基本（ターン終了まで）を見たあとに出す
	if wanted("hover") and seen("end_turn"):
		for who in band + foes:
			if not who.statuses.is_empty():
				notice(b, "hover", {}, _view(b, who))
				break

	if not b.input_locked and wanted("daze"):
		for merc in band:
			if merc.get_status("daze") > 0:
				notice(b, "daze", { "name": MercTypes.shown_name(merc.display_name) }, _view(b, merc))
				break

	if not b.input_locked and b.cap_reached and wanted("boss_cap"):
		for foe in foes:
			if foe.capped:
				notice(b, "boss_cap", {}, _view(b, foe))
				break

	if b.reshuffles >= 1:
		notice(b, "reshuffle", {}, b.draw_label)

	if not b.input_locked and _basics_done():
		_watch_later(b, foes, band)



const BASICS:= ["play", "intent", "end_turn", "block", "reach"]


static func _basics_done() -> bool:
	return Battle.stage >= FIRST_FIGHTS.size() or BASICS.all(func(id): return seen(id))



static func _watch_later(b, foes: Array, band: Array) -> void:


	if b.formation_count >= 4 and wanted("formation") and b.formation_table != null and is_instance_valid(b.formation_table):
		notice(b, "formation", {}, b.formation_table)

	if wanted("lasting") and not b.lasting_cards.is_empty():
		var lasting_mark:= _lasting_mark(b, b.lasting_cards[-1])
		if lasting_mark != null:
			notice(b, "lasting", {}, lasting_mark)

	if wanted("cursed_blade") and CursedBlade.active():
		for merc in band:
			if CursedBlade.holds(merc):
				notice(b, "cursed_blade", { "name": MercTypes.shown_name(merc.display_name) }, _view(b, merc))
				break

	if b.undo_swap_button != null and b.undo_swap_button.visible:
		notice(b, "undo_swap", {}, b.undo_swap_button)

	var hp_now: int = band.reduce(func(sum, one): return sum + maxi(one.hp, 0), 0)
	var hp_max: int = band.reduce(func(sum, one): return sum + one.max_hp, 0)
	if b.retreat_button != null and b.retreat_button.visible and not b.retreat_button.disabled and hp_now * 2 < hp_max:
		notice(b, "retreat", {}, b.retreat_button)

	if wanted("flee"):
		for merc in band:
			var view = _view(b, merc)
			if view != null and view.flee_button != null and view.flee_button.visible:
				notice(b, "flee", { "name": MercTypes.shown_name(merc.display_name) }, view.flee_button)
				break

	if not b.fences.is_empty() and b.fence_row != null:
		notice(b, "fence", {}, b.fence_row)

	if wanted("trap_keg"):
		var rigged: Array = foes.filter(func(enemy): return not enemy.traps.is_empty() or not enemy.barrel.is_empty())
		var trapped_tile:= false
		for spot in b.trap_tiles:
			if not (spot as Array).is_empty():
				trapped_tile = true
				break
		if trapped_tile and rigged.is_empty():
			var line: Array = b._line_enemies() if b.has_method("_line_enemies") else foes
			for i in mini(line.size(), b.trap_tiles.size()):
				if not (b.trap_tiles[i] as Array).is_empty():
					rigged.append(line[i])
					break
		if not rigged.is_empty() or trapped_tile:
			notice(b, "trap_keg", {}, _view(b, rigged[0]) if not rigged.is_empty() else null)

	if wanted("ailment"):
		for enemy in foes:
			if ["bleed", "dull", "bind", "knock"].any(func(id): return enemy.statuses.get(id, 0) > 0):
				notice(b, "ailment", {}, _view(b, enemy))
				break

	if wanted("innate"):
		for merc in band:
			if merc.line() == "ならず者" or merc.path == "axe":
				notice(b, "innate", { "name": MercTypes.shown_name(merc.display_name) }, _view(b, merc))
				break

	if wanted("advance"):
		for i in mini(b.hand.size(), b.hand_buttons.size()):
			if b.hand[i].data.forward_steps > 0 or b.hand[i].data.back_steps > 0:
				notice(b, "advance", {}, b.hand_buttons[i])
				break

	if wanted("cond"):
		for button in b.hand_buttons:
			if is_instance_valid(button) and button.get_node_or_null("CondGlow") != null:
				notice(b, "cond", {}, button)
				break

	for enemy in b.enemies:
		if enemy.will_rise:
			notice(b, "rise", {}, _view(b, enemy))
			break

	var elites: Array = foes.filter(func(enemy): return enemy.is_elite() and not enemy.is_leader)
	if not elites.is_empty():
		notice(b, "elite", { "name": elites[0].display_name }, _view(b, elites[0]))

	for enemy in foes:
		var action: Dictionary = b._action_of(enemy)
		if enemy.winding():
			notice(b, "windup", {}, _view(b, enemy))
		if action.has("damage") and EnemyTypes.GUARD_BREAKS.keys().any(func(key): return action.get(key, false)):
			notice(b, "guard_break", {}, _view(b, enemy))
		if action.get("target_back", false) or action.has("damage_all"):
			notice(b, "reach_back", {}, _view(b, enemy))

	var sturdy: Array = foes.filter(func(enemy): return enemy.sturdy() > 0)
	if not sturdy.is_empty():
		notice(b, "sturdy", {}, _view(b, sturdy[0]))

	if wanted("poison"):
		for who in band + foes:
			if who.statuses.get("poison", 0) > 0:
				notice(b, "poison", {}, _view(b, who))
				break



static func _lasting_mark(b, entry: Dictionary) -> Control:
	var view = _view(b, entry.get("owner"))
	if view == null:
		return null
	for chip in view.find_children("*", "Control", true, false):
		if chip.has_meta("lasting_card") and chip.get_meta("lasting_card") == entry.get("card") and (chip as Control).is_visible_in_tree():
			return chip
	return null



static func _view(b, who) -> Control:
	if who is Merc:
		return b.merc_views.get(who)
	var index: int = b.enemies.find(who)
	return b.enemy_views[index] if index >= 0 and index < b.enemy_views.size() else null



static func _part(host: Control, part: String) -> Control:
	var store = host.get("store_overlay")
	if store != null and is_instance_valid(store) and (store as Control).visible:
		return null
	# 新しい画面の野営は、ボタンの代わりにタブ（装備・仕込み）がある
	if Admin.new_ui() and NEW_UI_PARTS.has(part):
		var tab:= host.find_child(NEW_UI_PARTS[part], true, false) as Control
		if tab != null and tab.is_visible_in_tree():
			return tab
	return host.get(part) as Control


const NEW_UI_PARTS:= { "fit_button": "Tab_fit", "gear_button": "Tab_gear", "cargo_tab": "Tab_cargo", "party_row": "BandMerit", "supply_row": "CampSupplies", "repair_button": "BandRepair", "item_row": "Tab_cargo" }


# 新しい画面：昇進できる傭兵の「昇進」ボタン（無ければ null）
static func _promote_button(host: Control) -> Control:
	for node in host.find_children("PromoteButton_*", "BaseButton", true, false):
		if (node as Control).is_visible_in_tree() and not (node as BaseButton).disabled:
			return node
	return null



static func watch_common(host: Control) -> void:
	watch_money(host)
	if not active():
		return
	# 町の店（酒場・鍛冶屋など）を開いているあいだは、その店と関係のない案内を出さない
	var store = host.get("store_overlay")
	if store != null and is_instance_valid(store) and (store as Control).visible:
		return

	if not Run.supplies.is_empty():
		notice(host, "supply", {}, _part(host, "supply_row"))

	if not Run.fittings.is_empty() and wanted("fit_got") and _part(host, "fit_button") != null:
		notice(host, "fit_got", {}, _part(host, "fit_button"))

	# 光らせる先が無い画面（地図など）では出さない。次に野営を見たときに出す
	if not Run.stash.is_empty() and _part(host, "gear_button") != null:
		notice(host, "loot", {}, _part(host, "gear_button"))

	if not Run.goods.is_empty():
		# 売るだけの品は「荷物」に入る（新しい画面は荷物のタブ、古い画面は荷物のある仕込みのボタン）
		var cargo: Control = _part(host, "cargo_tab") if Admin.new_ui() else null
		var goods_at: Control = cargo if cargo != null else _part(host, "fit_button")
		if goods_at != null:
			notice(host, "goods", {}, goods_at)


	if Run.consumables.any(func(id): return Consumables.circulates(id)) and _part(host, "item_row") != null:
		notice(host, "items", {}, _part(host, "item_row"))

	if wanted("relic"):
		var relic_note = host.get("relic_overlay")
		if (relic_note == null or not is_instance_valid(relic_note)) and host.get("relic_note_pending") != true:
			if Run.supplies.any(func(id): return Supplies.is_relic(id)):
				notice(host, "relic", {}, _part(host, "supply_row"))
			elif _relic_gear_held():
				notice(host, "relic", {}, _part(host, "gear_button"))



static func _relic_gear_held() -> bool:
	if Run.stash.any(func(id): return Supplies.is_relic(id)):
		return true
	return Battle.party.any(func(merc): return Supplies.is_relic(merc.slot_item(Equipment.WEAPON)) or Supplies.is_relic(merc.slot_item(Equipment.ARMOR)))




static func watch_money(host: Control) -> void:
	if Run.gold >= 0:
		return
	Run.lender_met = true
	if not active():
		return
	notice(host, "debt", {}, _part(host, "gold_label"))

	if Run.collector_off != Run.act and Run.credit_left() <= COLLECTOR_NEAR:
		notice(host, "collector")




static func short_of_gold(host: Control, price: int, place: String = "camp") -> void:
	if not wanted("borrow") or price <= 0 or Run.gold - price >= 0 or not Run.debt_enabled:
		return
	if Run.first_run:
		if not quiet_spots.has(place):
			quiet_spots[place] = Run.map_pos.duplicate()
		if quiet_spots[place] == Run.map_pos:
			return
	notice(host, "borrow")



# 新しい画面：よろず屋に入ったら、この町の交易品の案内（交易品の棚を光らせる）
static func trade_in_shop(camp: Control) -> void:
	var here: Dictionary = Market.town()
	if Trade.local_good(here) == "" or not wanted("trade"):
		return
	var buyers:= Trade.buyer_towns(Trade.local_good(here))
	var shelf: Control = camp.find_child("Shelf_trade", true, false)
	notice(camp, "trade", { "goods": Trade.good_name(Trade.local_good(here)), "town": buyers[0] if not buyers.is_empty() else L.t("guide.other_town"), "count": str(Trade.capacity()) }, shelf if shelf != null and shelf.is_visible_in_tree() else null)


static func watch_camp(camp) -> void:

	if not is_instance_valid(camp) or not camp.is_inside_tree() or camp.left_for_map:
		return
	if not active():
		watch_common(camp)
		return
	# 遠征のいちばん最初の案内は「どくろが多いほど強い」（地図の案内）。それまでは野営のほかの案内を出さない
	if wanted("map") and Run.squares == 0:
		notice(camp, "map", {}, null)
		return
	match camp.site_kind():
		WorldMap.TOWN:
			# 新しい画面（町の通り）では、それぞれの建物を光らせる
			var street:= func(place: String) -> Control:
				var spot: Control = camp.find_child("Place_" + place, true, false) if Admin.new_ui() else null
				return spot if spot != null and spot.is_visible_in_tree() else camp.merchant_button

			notice(camp, "town_street" if Admin.new_ui() else "town", {}, street.call("tavern"))
			# 新しい画面：初めての町では「ここは町だ」だけ。ほかの案内は、次に野営を見たとき（店から戻ったときなど）に回す
			if Admin.new_ui() and (wanted("town_street") or (current(camp) != null and String(current(camp).get_meta("tip", "")) == "town_street")):
				return

			if Battle.party.any(func(merc): return not merc.undead and merc.hp < merc.max_hp):
				notice(camp, "heal", {}, street.call("heal"))

			var here: Dictionary = Market.town()
			if Trade.local_good(here) != "" and not Admin.new_ui():
				var buyers:= Trade.buyer_towns(Trade.local_good(here))
				notice(camp, "trade", { "goods": Trade.good_name(Trade.local_good(here)), "town": buyers[0] if not buyers.is_empty() else L.t("guide.other_town"), "count": str(Trade.capacity()) }, street.call("goods"))
		WorldMap.REST:

			# 新しい画面：休息地の札（いちばん左の「休む」）を光らせる
			var rest_card: Control = camp.find_child("Rest_*", true, false) if Admin.new_ui() else null
			notice(camp, "rest", {}, rest_card if rest_card != null and rest_card.is_visible_in_tree() else null)
		_:

			if Battle.stage >= 1 and not Run.first_camp:
				notice(camp, "merit", {}, _part(camp, "party_row"))

	# 新しい画面では、野営で雇えない（雇うのは町の酒場）。雇う案内は酒場を開いたときに出す
	if not Admin.new_ui() and not Run.first_camp and camp.recruits.any(func(merc): return merc != null):
		var hire_target: Control = camp.recruit_row
		if camp.get("recruit_tab") != null and not camp.recruit_row.is_visible_in_tree():
			hire_target = camp.recruit_tab
		notice(camp, "hire", {}, hire_target)

	var ready: PackedStringArray = camp.promotable_names()
	if not ready.is_empty():
		notice(camp, "promote", { "name": ready[0] }, _promote_button(camp) if Admin.new_ui() else null)

	if wanted("drill"):
		for button in camp.find_children("DrillButton", "Button", true, false):
			var merc = button.get_meta("merc") if button.has_meta("merc") else null
			if merc != null and merc.can_drill() and button.is_visible_in_tree():
				notice(camp, "drill", { "name": MercTypes.shown_name(merc.display_name) }, button)
				break

	if camp.site_kind() != WorldMap.TOWN and camp.site_kind() != WorldMap.REST:
		if Battle.party.any(func(merc): return merc.lost_armor() > 0) or int(Run.camp_state.get(Repair.AUTO_KEY, 0)) > 0:
			notice(camp, "repair", {}, _part(camp, "repair_button"))

	if wanted("card_cap"):
		for merc in Battle.party:
			if merc.card_count() >= Merc.CARD_LIMIT - 1:
				notice(camp, "card_cap", { "name": MercTypes.shown_name(merc.display_name), "limit": str(Merc.CARD_LIMIT) }, camp.party_row)
				break

	if wanted("smithy") and Smithy.open_here() and Smithy.sets() >= 1:
		notice(camp, "smithy", {}, camp.merchant_button)

	watch_common(camp)



static func watch_map(map) -> void:

	notice(map, "map", {}, first_skirmish_button(map))
	# 最初のマスを選ぶまでは、ほかの案内を出さない（光っているマスから目をそらさないように）
	if first_skirmish_button(map) != null:
		return

	if seen("map") and wanted("rumor"):
		for mark in map.rumor_marks:
			if is_instance_valid(mark) and mark.is_inside_tree():
				notice(map, "rumor", {}, mark)
				break

	if seen("map") and Run.shortcuts > 0 and wanted("shortcut"):
		var way_mark: Control = map.find_child("ShortcutMark", true, false)
		if way_mark != null:
			notice(map, "shortcut", {}, way_mark)
	watch_common(map)



static func first_skirmish_button(map) -> Control:
	if Run.map.is_empty() or int(Run.map_pos[0]) >= 0:
		return null
	# 古株の話（ドクロの少ない戦いから）と同じマス：今すぐ進めるマスのうち、ドクロのいちばん少ないマス
	if map.has_method("_easiest_node_button"):
		var easy: Control = map._easiest_node_button()
		if easy != null:
			return easy
	var buttons: Dictionary = map.get("node_buttons") if map.get("node_buttons") != null else {}
	for node in buttons:
		if int(node.get("row", -1)) == 0 and node.get("kind", "") == WorldMap.SKIRMISH and is_instance_valid(buttons[node]):
			return buttons[node]
	return null










static func watch_setup(setup) -> void:
	if not active() or not is_instance_valid(setup) or not setup.is_inside_tree():
		return
	var vows_button: Control = setup.get("vows_button")
	var help_args:= { "oath": L.t("guide.oath_part") if vows_button != null else "", "oath_more": L.t("guide.oath_more") if vows_button != null else "" }
	var spots:= {
		"setup_hello": [null, []],
		"setup_origin": [setup.get("origin_column"), []],
		"setup_band": [setup.get("middle_column"), []],
		"setup_level": [setup.get("difficulty_column"), []],
		"setup_help": [setup.get("helps_button"), [vows_button] if vows_button != null else []],
		"setup_go": [setup.get("depart_button"), []],
		"wager": [setup.get("bet_button"), []],
	}
	var ids: Array = []
	if not seen("play") and not seen("map"):
		ids = ["setup_hello", "setup_go"]
	else:
		if Origins.ORIGINS.keys().filter(func(one): return Origins.is_unlocked(one)).size() >= 2:
			ids += ["setup_origin", "setup_band"]
		if Records.selectable_difficulty() >= 1:
			ids.append("setup_level")
		if Wager.shown() and setup.get("bet_button") != null:
			ids.append("wager")
		ids.append("setup_help")
	var count:= 0
	for id in ids:
		if count >= setup_per_visit:
			break
		if wanted(id):
			notice(setup, id, help_args if id == "setup_help" else {}, spots[id][0], spots[id][1])
			count += 1
	if seen("setup_help") or "setup_help" in queue.map(func(entry): return entry["id"]):
		if not seen("help"):
			data()["seen"].append("help")
			Records.save_records()






const FIRST_FIGHTS:= [
	{ "name": "guide.first_fight.village", "encounter": ["watchman", "watchman"], "armed": -1 },
	{ "name": "guide.first_fight.border", "encounter": ["peasant", "hunter"], "armed": -1 },
	{ "name": "guide.first_fight.road", "encounter": ["thug", "thug", "brigand"], "armed": 2 },
]



static func first_time() -> bool:
	if not enabled:
		return false
	Records._ensure_loaded()
	return int(Records.data.get("runs", 0)) == 0 and Records.data.get("history", []).is_empty()






static func script_first_map(map: Dictionary) -> void:
	var rows: Array = map["rows"]

	var open:= {}
	for row in rows.size():
		var next_open:= {}
		for node in rows[row]:
			var third: bool = row >= 2 and open.has(node["col"]) and node["kind"] in [WorldMap.FIGHT, WorldMap.SKIRMISH]

			if row == 1 or (row >= 2 and open.has(node["col"]) and node["kind"] not in WorldMap.COMBAT):
				for col in node["next"]:
					next_open[col] = true
			if not node.has("contract") or (row >= 2 and not third):
				continue
			var plan: Dictionary = FIRST_FIGHTS[mini(row, 2)]
			var old: Dictionary = node["contract"]

			var foes:= first_foes(row, int(old["skulls"]))
			var armed: int = plan["armed"] + foes.size() - plan["encounter"].size() if plan["armed"] >= 0 else -1
			var made:= Contracts.make_at(plan["name"], foes, old["skulls"], 1, WorldMap.depth_at(map["act"], row), false)
			made["weapons"] = {}
			if armed >= 0:
				made["weapons"][armed] = Equipment.roll_graded(Equipment.enemy_grade(foes[armed]), Equipment.WEAPON, "", "bandit")
			made["drops"] = Contracts.roll_drops(made["encounter"], made["weapons"])
			if row >= 2:
				node["normal"] = old
			node["contract"] = made
		open = next_open




const FIRST_EXTRA:= [["peasant", "hunter"], ["watchman"], ["lackey"]]
static func first_foes(row: int, skulls: int) -> Array:
	var foes: Array = FIRST_FIGHTS[mini(row, 2)]["encounter"].duplicate()
	if skulls < 2:
		return foes
	var extra: String = VisualRng.pick(FIRST_EXTRA[mini(row, 2)])
	match mini(row, 2):
		0:

			if EnemyTypes.slot_of(extra) == "front":
				foes.insert(0, extra)
			else:
				foes.append(extra)
		1:
			foes.insert(0, extra)
		_:
			foes.insert(foes.size() - 1, extra)
	return foes



static func settle_fights(node: Dictionary) -> void:
	if not node.has("normal") or Run.map.is_empty():
		return
	for row in Run.map["rows"]:
		for other in row:
			if other.has("normal") and not is_same(other, node):
				other["contract"] = other["normal"]
			other.erase("normal")





static func codex_entries() -> Array:
	var made:= []
	for one in TIPS:
		var known:= seen(one["id"])
		made.append({
			"group": "手ほどき", "name": shelf_title(one), "tier": 0, "max_hp": 0, "image": PICTURE, "size": Vector2(150, 180), "pattern": [],
			"known": true, "guide": one["id"], "dim": not known,
			"summary": L.t("guide.codex_summary", { "no": one["no"] }),
			"plain": L.t("guide.codex_quote", { "plain": plain(shelf_text(one["id"])) }) if known else L.t("guide.codex_unmet"),
		})
	return made



static func open_list(host: Control, hover_sound: AudioStreamPlayer = null) -> ColorRect:
	Sfx.play("open")
	var parts:= _make_sheet(host, "GuideList", L.t("guide.list_title"), hover_sound)
	var list: VBoxContainer = parts[1]
	var note:= UI.make_label(L.t("guide.list_note"), 15)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", SUB_COLOR)
	list.add_child(note)
	var group:= ""

	var ordered: Array = TIPS.filter(func(one): return one["group"] == "battle") + TIPS.filter(func(one): return one["group"] != "battle")
	for one in ordered:
		if one["group"] != group:
			group = one["group"]
			var head:= UI.make_label(L.t("guide.list_battle") if group == "battle" else L.t("guide.list_outside"), 18)
			head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			head.add_theme_color_override("font_color", COLOR)
			list.add_child(head)
		list.add_child(_tip_row(one))
	return parts[0]




static func _tip_row(one: Dictionary) -> PanelContainer:
	var known:= seen(one["id"])
	var row:= PanelContainer.new()
	row.name = "Tip_%s" % one["id"]
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.137, 0.108, 0.084, 0.85) if known else Color(0.1, 0.1, 0.12, 0.5)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	row.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	row.add_child(line)
	var badge:= PanelContainer.new()
	var badge_style:= StyleBoxFlat.new()
	badge_style.bg_color = Color(COLOR, 0.22) if known else Color(0.4, 0.42, 0.48, 0.2)
	badge_style.border_color = COLOR if known else Color(0.45, 0.47, 0.52)
	badge_style.set_border_width_all(1)
	badge_style.set_corner_radius_all(14)
	badge.add_theme_stylebox_override("panel", badge_style)
	badge.custom_minimum_size = Vector2(38, 28)
	badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var number:= UI.make_label(str(one["no"]), 14)
	number.add_theme_color_override("font_color", Color("#" + STRONG) if known else Color(0.6, 0.62, 0.68))
	badge.add_child(number)
	line.add_child(badge)
	var text:= RichTextLabel.new()
	text.name = "TipText"
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("normal_font_size", UI.fs(15))
	text.add_theme_font_size_override("bold_font_size", UI.fs(17))
	text.text = ("[font_size=%d][color=#%s]%s[/color][/font_size]\n%s" % [UI.fs(17), STRONG, title_of(one), rich(shelf_text(one["id"]))]) if known \
		else L.t("guide.unmet_row", { "title": shelf_title(one) })
	line.add_child(text)
	return row



static func _make_sheet(host: Control, sheet_name: String, title: String, hover_sound: AudioStreamPlayer) -> Array:
	var old:= host.get_node_or_null(sheet_name)
	if old != null:
		host.remove_child(old)
		old.queue_free()
	var overlay:= ColorRect.new()
	overlay.name = sheet_name
	overlay.color = Color(0.02, 0.02, 0.03, 0.94)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 75
	if host.theme == null:
		overlay.theme = UI.make_theme()
	host.add_child(overlay)
	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		overlay.add_child(hover_sound)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 170)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	overlay.add_child(margin)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	box.add_child(head)
	var heading:= UI.make_label(title, 26)
	heading.name = "Heading"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	var close_button:= UI.make_button(L.t("guide.close"), hover_sound)
	close_button.name = "Close"
	close_button.custom_minimum_size.x = 120
	close_button.pressed.connect(overlay.queue_free)
	head.add_child(close_button)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.name = "List"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)
	return [overlay, list]





const KEYS:= [
	["guide.keys.0.0", "guide.keys.0.1", "guide.keys.0.2"],
	["F1", "guide.keys.1.1", "guide.keys.1.2"],
	["L", "guide.keys.2.1", "guide.keys.2.2"],
	["Tab", "guide.keys.3.1", "guide.keys.3.2"],
	["guide.keys.4.0", "guide.keys.4.1", "guide.keys.4.2"],
	["guide.keys.5.0", "guide.keys.5.1", "guide.keys.5.2"],
	["guide.keys.6.0", "guide.keys.6.1", "guide.keys.6.2"],
	["guide.keys.7.0", "guide.keys.7.1", "guide.keys.7.2"],
	["guide.keys.8.0", "guide.keys.8.1", "guide.keys.8.2"],
	["guide.keys.9.0", "guide.keys.9.1", "guide.keys.9.2"],
	["guide.keys.7.0", "guide.keys.10.1", "guide.keys.10.2"],
]


const HELP:= {
	"title": ["guide.help.title.0", [
		"guide.help.title.1.0",
		"guide.help.title.1.1",
		"guide.help.title.1.2",
	]],

	"base": ["guide.help.base.0", [
		"guide.help.base.1.0",
		"guide.help.base.1.1",
		"guide.help.base.1.2",
		"guide.help.base.1.3",
		"guide.help.base.1.4",
	]],
	"setup": ["guide.help.setup.0", [
		"guide.help.setup.1.0",
		"guide.help.setup.1.1",
		"guide.help.setup.1.2",
		"guide.help.setup.1.3",
	]],
	"map": ["guide.help.map.0", [
		"guide.help.map.1.0",
		"guide.help.map.1.1",
		"guide.help.map.1.2",
		"guide.help.map.1.3",
		"guide.help.map.1.4",
		"guide.help.map.1.5",
		"guide.help.map.1.6",
	]],
	"camp": ["guide.help.camp.0", [
		"guide.help.camp.1.0",
		"guide.help.camp.1.1",
		"guide.help.camp.1.2",
		"guide.help.camp.1.3",
		"guide.help.camp.1.4",
		"guide.help.camp.1.5",
		"guide.help.camp.1.6",
		"guide.help.camp.1.7",
		"guide.help.camp.1.10",
		"guide.help.camp.1.11",
		"guide.help.camp.1.8",
		"guide.help.camp.1.9",
	]],
	"battle": ["guide.help.battle.0", [
		"guide.help.battle.1.0",
		"guide.help.battle.1.1",
		"guide.help.battle.1.2",
		"guide.help.battle.1.3",
		"guide.help.battle.1.4",

		"guide.help.battle.1.11",
		"guide.help.battle.1.5",

		"guide.help.battle.1.12",

		"guide.help.battle.1.13",
		"guide.help.battle.1.14",
		"guide.help.battle.1.6",
		"guide.help.battle.1.7",
		"guide.help.battle.1.8",
		"guide.help.battle.1.9",
	]],
	"event": ["guide.help.event.0", [
		"guide.help.event.1.0",
		"guide.help.event.1.1",
		"guide.help.event.1.2",
	]],
	"chest": ["guide.help.chest.0", [
		"guide.help.chest.1.0",
		"guide.help.chest.1.1",
	]],
	"codex": ["guide.help.codex.0", [
		"guide.help.codex.1.0",
		"guide.help.codex.1.1",
		"guide.help.codex.1.2",
		"guide.help.codex.1.3",
	]],
	"records": ["guide.help.records.0", [
		"guide.help.records.1.0",
		"guide.help.records.1.1",
		"guide.help.records.1.2",
	]],
}



static func help_button(host: Control, screen: String = "") -> Button:
	var button:= Button.new()
	button.name = "HelpButton"
	button.text = L.t("guide.help_button")
	button.tooltip_text = L.t("guide.help_tip")
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", UI.fs(14))
	button.custom_minimum_size = Vector2(30, 30)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func(): open_help(host, screen))
	return button



static func add_corner_help(host: Control, screen: String = "", margin: Vector2 = Vector2(OptionsMenu.OPEN_ROOM, 12)) -> Button:
	var button:= help_button(host, screen)
	button.custom_minimum_size = Vector2(34, 34)
	host.add_child(button)
	_place(button, Control.PRESET_TOP_RIGHT, margin)
	return button



# ヘルプ（操作）と用語集の上に出すタブ。押すと、もう一方を開き直す
static func add_help_tabs(overlay: Control, host: Control, current: String, screen: String = "") -> void:
	var bar:= HBoxContainer.new()
	bar.name = "HelpTabs"
	bar.add_theme_constant_override("separation", 6)
	bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.offset_top = 8
	bar.z_index = 5
	for key in ["help", "glossary"]:
		var tab:= Button.new()
		tab.name = "Tab_" + key
		tab.text = L.t("guide.tab_" + key)
		tab.focus_mode = Control.FOCUS_NONE
		tab.toggle_mode = true
		tab.button_pressed = key == current
		tab.custom_minimum_size = Vector2(150, 38)
		tab.add_theme_font_size_override("font_size", UI.fs(17))
		if key == current:
			tab.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
			tab.add_theme_color_override("font_pressed_color", Color(1.0, 0.82, 0.3))
		tab.pressed.connect(func():
			if key == current:
				tab.button_pressed = true
				return
			if is_instance_valid(overlay):
				overlay.get_parent().remove_child(overlay)
				overlay.queue_free()
			if key == "help":
				open_help(host, screen)
			else:
				Glossary.open(host, null))
		bar.add_child(tab)
	overlay.add_child(bar)
	# 中身はタブの下から
	for child in overlay.get_children():
		if child is MarginContainer:
			(child as MarginContainer).add_theme_constant_override("margin_top", 56)


static func open_help(host: Control, screen: String = "") -> ColorRect:
	Sfx.play("open")
	if screen == "":
		screen = screen_of(host)
	var old:= host.get_node_or_null("Help")
	if old != null:
		host.remove_child(old)
		old.queue_free()
		return null
	var entry: Array = HELP.get(screen, ["guide.help_default", []])
	var parts:= _make_sheet(host, "Help", L.t("guide.help_title", { "screen": L.t(entry[0]) }), null)
	var list: VBoxContainer = parts[1]
	add_help_tabs(parts[0], host, "help", screen)

	if host.has_method("help_extra"):
		var extra = host.help_extra()
		if extra is Control:
			list.add_child(extra)
			list.add_child(_make_line("", 8, Color.WHITE))

	for i in entry[1].size():
		list.add_child(_help_row(L.t(entry[1][i]), i))
	list.add_child(_make_line("", 8, Color.WHITE))
	list.add_child(_make_line(L.t("guide.help_common"), 17, COLOR))
	var common: Array = [L.t("guide.help_common.hover")]
	if not OS.has_feature("web"):
		common.append(L.t("guide.help_common.window"))
	if screen in ["battle", "camp", "map", "event"]:
		common.append(L.t("guide.help_common.options"))
	for i in common.size():
		list.add_child(_help_row(common[i], i))
	return parts[0]



const HELP_NAME_WIDTH:= 190
static func _help_row(text: String, index: int) -> PanelContainer:
	var row:= PanelContainer.new()
	row.name = "HelpRow"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.045) if index % 2 == 0 else Color(0, 0, 0, 0)
	style.set_corner_radius_all(4)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	row.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	row.add_child(line)
	var at:= text.find(": ")
	var head:= ""
	var body:= text
	if at > 0 and at <= (32 if L.lang == "en" else 24 if L.lang == "ko" else 20) and not text.left(at).contains("。") and not text.left(at).contains(". "):
		head = text.left(at)
		body = text.substr(at + 2)
	var mark:= _make_line("▸", 16, COLOR)
	mark.size_flags_horizontal = Control.SIZE_FILL
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mark.custom_minimum_size.x = 12
	line.add_child(mark)
	if head != "":
		var name_label:= _make_line(head, 16, Color("#" + STRONG))
		name_label.size_flags_horizontal = Control.SIZE_FILL
		name_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		name_label.custom_minimum_size.x = HELP_NAME_WIDTH
		line.add_child(name_label)
	line.add_child(_make_line(body, 16, Color.WHITE))
	return row



static func open_keys(host: Control, hover_sound: AudioStreamPlayer = null) -> ColorRect:
	Sfx.play("open")
	var parts:= _make_sheet(host, "Keys", L.t("guide.keys_title"), hover_sound)
	var list: VBoxContainer = parts[1]
	for key in KEYS:

		if key[0] == "guide.keys.0.0" and OS.has_feature("web"):
			continue
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		list.add_child(row)
		var name_label:= _make_line(L.t(key[0]) if L.has(key[0]) else key[0], 17, Color("#" + STRONG))
		name_label.custom_minimum_size.x = 230
		name_label.size_flags_horizontal = Control.SIZE_FILL
		name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(name_label)
		var what:= _make_line(L.t(key[1]), 17, Color.WHITE)
		row.add_child(what)
		var where:= _make_line(L.t(key[2]), 14, SUB_COLOR)
		where.custom_minimum_size.x = 230
		where.size_flags_horizontal = Control.SIZE_FILL
		row.add_child(where)
	list.add_child(_make_line("", 8, Color.WHITE))
	list.add_child(_make_line(L.t("guide.keys_mouse"), 16, SUB_COLOR))
	list.add_child(_make_line(L.t("guide.keys_screens"), 16, SUB_COLOR))
	return parts[0]


static func _make_line(text: String, font_size: int, color: Color) -> Label:
	var label:= UI.make_label(text, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color)
	return label



static func hint_right_click(host: Control) -> bool:
	if not active() or "right_click" in data()["hints"] or host == null or not host.is_inside_tree():
		return false
	data()["hints"].append("right_click")
	Records.save_records()
	close_hint(host)
	var panel:= PanelContainer.new()
	panel.name = HINT
	panel.z_index = FLOAT_Z + 1
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.055, 0.08, 0.95)
	style.border_color = COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", style)
	var label:= UI.make_label(L.t("guide.right_click_hint"), 15)
	label.name = "Text"
	label.add_theme_color_override("font_color", COLOR)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	host.add_child(panel)
	_place(panel, Control.PRESET_CENTER_BOTTOM, Vector2(0, 4))
	var tween:= panel.create_tween()
	tween.tween_interval(8.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.4)
	tween.tween_callback(panel.queue_free)
	return true



static func close_hint(host: Control) -> void:
	if host == null or not is_instance_valid(host):
		return
	var old:= host.get_node_or_null(HINT)
	if old != null:
		host.remove_child(old)
		old.queue_free()
