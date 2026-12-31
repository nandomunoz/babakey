class_name Tutorial
extends Node



var level: LevelBase
var _hint: = ""
var _first_hazard_x: = INF
var _father_x: = INF


static func pending() -> bool:
	return not bool(SaveManager.get_value("tutorial", "done", false))


func _ready() -> void :
	for child in level.get_node("Objects").get_children():
		var kind: = String(child.name).rstrip("0123456789")
		var x: float = (child as Node2D).position.x
		if child.is_in_group(&"hazards"):
			_first_hazard_x = minf(_first_hazard_x, x)
		elif kind == "Father":
			_father_x = x
	EventBus.keys_state_changed.connect(_on_keys)


func _process(_delta: float) -> void :
	if level.player == null:
		return
	var x: = level.player.position.x
	var hint: = "TUT_FREEZE"
	if x < _first_hazard_x - 110.0:
		hint = "TUT_SNEAK"
	elif x < _first_hazard_x + 60.0:
		hint = "TUT_JUMP"
	elif x > _father_x - 110.0:
		hint = ""
	_show(hint)


func _exit_tree() -> void :
	_show("")


func _on_keys(key_state: int) -> void :
	if key_state == GameManager.KeysState.IN_INVENTORY:
		SaveManager.set_value("tutorial", "done", true)
		_show("")
		queue_free()


func _show(hint: String) -> void :
	if hint != _hint:
		_hint = hint
		EventBus.hint_changed.emit(hint)
