class_name VisualRng
extends RefCounted

# 見た目と音だけに使う乱数（効果音の選び方・破片・ちり など）。
# 戦闘の乱数（Godot 全体の乱数）とは分けておく。戦闘を記録どおりに打ち直すとき、
# 演出の数や時間の違いで戦闘の結果がずれないようにするため。

static var rng:= _make()


static func _make() -> RandomNumberGenerator:
	var made:= RandomNumberGenerator.new()
	made.randomize()
	return made


static func pick(items: Array):
	return items[rng.randi() % items.size()] if not items.is_empty() else null
