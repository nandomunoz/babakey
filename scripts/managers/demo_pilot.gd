class_name DemoPilot
extends Node




const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_down", &"jump", &"run", &"sneak", &"interact"]


const FAR_FROM_BED: = 340.0

var _holding: = false


func release_all() -> void :
	_holding = false
	for action in ACTIONS:
		Input.action_release(action)


func _press(action: StringName, pressed: bool) -> void :
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)



func drive(level: LevelBase) -> void :
	var player: = level.player
	if player == null or not GameManager.level_running or GameManager.is_waking():
		release_all()
		return
	var pants: Node2D
	var door: Node2D
	var father: Node
	var hazards: Array[Node2D] = []
	for child in level.get_node("Objects").get_children():
		if child.is_in_group(&"hazards"):
			hazards.append(child)
			continue
		var kind: = String(child.name).rstrip("0123456789")
		match kind:
			"Pants":
				pants = child
			"ExitDoor":
				door = child
			"Father":
				father = child
	if pants == null or door == null:
		release_all()
		return
	var stirring: = father != null and int(father.get(&"stir_phase")) > 0
	var target: = door if GameManager.goal_reached() else pants
	var dx: = target.global_position.x - player.global_position.x

	if target == pants and absf(dx) <= 6.0:

		_press(&"move_left", false)
		_press(&"move_right", false)
		_press(&"jump", false)
		var jingle: = float(pants.get(&"jingle"))
		if stirring or jingle > 0.6:
			_holding = false
		elif jingle < 0.15:
			_holding = true
		_press(&"interact", _holding)
		return
	_holding = false
	_press(&"interact", false)

	var dir: = 1.0 if dx > 0.0 else -1.0
	var near: = false
	var jump: = false
	for hazard in hazards:
		var gap: = (hazard.global_position.x - player.global_position.x) * dir
		if gap > -30.0 and gap < 70.0:
			near = true
		if gap > 0.0 and gap < 24.0:
			jump = true

	if father != null and bool(father.get(&"looking")) and player.is_on_floor():
		var gaze: = (father as Node2D).global_position.x + float(father.get(&"gaze_x"))
		if absf(gaze - player.global_position.x) < 70.0:
			_press(&"move_left", false)
			_press(&"move_right", false)
			_press(&"jump", false)
			return
	if stirring and player.is_on_floor():

		_press(&"move_left", false)
		_press(&"move_right", false)
		_press(&"jump", false)
		return
	_press(&"move_right", dir > 0.0)
	_press(&"move_left", dir < 0.0)


	var far: = father == null or absf((father as Node2D).global_position.x - player.global_position.x) > FAR_FROM_BED
	_press(&"sneak", not near and not far)
	if jump and player.is_on_floor():
		_press(&"jump", true)
	elif not jump:
		_press(&"jump", false)
