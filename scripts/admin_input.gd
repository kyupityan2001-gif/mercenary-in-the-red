extends Node
# オートロード AdminInput。タイトル画面で半角の「test1115」を続けて打つと、管理者モードを切り替える。
# 状態そのものは Admin（admin.gd）が持つ。

var _typed:= ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if not Admin.on_title(get_tree()):
		_typed = ""
		return
	var key:= event as InputEventKey
	var ch:= String.chr(key.unicode) if key.unicode > 0 else ""
	if ch == "":
		return
	_typed = (_typed + ch).right(Admin.CODE.length())
	if _typed == Admin.CODE:
		_typed = ""
		Admin.switch_on_title(get_tree())
