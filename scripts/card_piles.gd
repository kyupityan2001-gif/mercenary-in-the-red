class_name CardPiles
extends RefCounted
# 団の札の置き場（山札・手札・捨て札・廃棄）と、混ぜ直した回数・疲れ切り・エネルギー。
# 相手の団（ゴースト）が持つ。自分の団は戦闘（battle.gd）が同じ名前の変数で持っていて、
# 引く・混ぜ直す・疲労の処理（battle.gd の _draw_cards_inner など）は、どちらにも同じものを使う。

var draw_pile: Array[CardInstance] = []
var hand: Array[CardInstance] = []
var discard_pile: Array[CardInstance] = []
# 廃棄（【消える】札を使ったあと。山に戻らない）
var exhaust_pile: Array[CardInstance] = []
var reshuffles:= 0
var exhaust_start:= -1
var exhaust_pending:= 0
var energy:= 0
