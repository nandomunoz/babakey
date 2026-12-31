class_name ChasePlush
extends Node




var level: LevelBase

var left: = 0


func _ready() -> void :
	EventBus.father_woke.connect(_on_woke)
	EventBus.player_respawned.connect(_clear)
	EventBus.player_caught.connect(_clear)


func _exit_tree() -> void :
	_clear()


func _on_woke() -> void :
	left = 1
	if int(DifficultyRules.value(&"hints")) > 0:
		EventBus.hint_changed.emit("TUT_TRIP")


func _clear() -> void :
	if left > 0:
		left = 0
		EventBus.hint_changed.emit("")


func _physics_process(_delta: float) -> void :
	if left > 0 and Input.is_action_just_pressed(&"ability"):
		throw()



func throw() -> Plush:
	if left <= 0 or level == null or level.player == null or not GameManager.is_waking() or not GameManager.level_running:
		return null
	var kid: = level.player
	var dad_x: = kid.global_position.x
	for node in get_tree().get_nodes_in_group(&"sleepers"):
		if node.has_method(&"dad_world_x") and level.is_ancestor_of(node):
			dad_x = node.call(&"dad_world_x")
	var gap: = dad_x - kid.global_position.x
	_clear()
	var plush: = Plush.throw(level, kid.global_position, 1 if gap >= 0.0 else -1, clampf(absf(gap) * 0.5, 24.0, Plush.THROW_DISTANCE))
	plush.stay = true
	return plush
