class_name Reach
extends RefCounted



const RANGED:= 99



static func label(reach: int) -> String:
	if reach >= RANGED:
		return L.t("card.word.ranged")
	if reach > 1:
		return L.t("card.word.reach", { "n": reach })
	return ""



static func is_melee(reach: int) -> bool:
	return reach < RANGED
