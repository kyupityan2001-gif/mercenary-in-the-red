class_name CardInstance
extends RefCounted



var data: CardData

var owner: Merc
# 相手の団（ゴースト）の札のとき、その札を使う敵
var foe: Object = null

var held:= false


func _init(p_data: CardData, p_owner: Merc = null) -> void:
	data = p_data
	owner = p_owner
