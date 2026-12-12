class_name CardInstance
extends RefCounted



var data: CardData

var owner: Merc

var held:= false


func _init(p_data: CardData, p_owner: Merc = null) -> void:
	data = p_data
	owner = p_owner
