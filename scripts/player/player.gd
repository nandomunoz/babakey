class_name Player
extends CharacterBody2D


enum State{IDLE, TIPTOE, WALK, RUN, JUMP, FALL, CROUCH, INTERACT, CAUGHT}

const TILE: = 16.0
const STEP_DISTANCE: = 18.0
const ANALOG_SNEAK: = 0.6
const SIZE: = Vector2(10, 22)

@export var movement: MovementParams

var stats: CharacterStats
var level: LevelBase
var state: State = State.IDLE
var facing: = 1
var current_interactable: Node = null

var ability: KidAbility

var _coyote: = 0.0
var _buffer: = 0.0
var _down_pressed_ago: = 99.0
var _peak_y: = 0.0
var _step_acc: = 0.0
var _caught: = false
var _won: = false
var _anim: = 0.0
var _stride: = 0.0
var _land_left: = 0.0
var _land_soft: = false
var _squash: = 0.0
var _cheer: = 0.0
var _shake: = 0.0


func _ready() -> void :
	add_to_group(&"player")
	stats = GameManager.character
	if movement == null:
		movement = load("res://data/movement/default.tres")
	_peak_y = global_position.y
	if stats.ability != CharacterStats.Ability.NONE:
		ability = KidAbility.new()
		ability.name = "Ability"
		ability.kid = self
		add_child(ability)

	EventBus.player_caught.connect(_on_father_woke)
	EventBus.player_respawned.connect(_on_respawned)

	EventBus.level_finished.connect( func(_r: Dictionary) -> void :
		_won = true
		Fx.sparkle(get_parent(), global_position + Vector2(0, -22)))
	EventBus.father_woke.connect( func() -> void : _shake = 0.5)
	EventBus.keys_state_changed.connect(_on_keys_changed)


func _physics_process(delta: float) -> void :
	_anim += delta
	_land_left -= delta
	_squash = move_toward(_squash, 0.0, delta * 2.5)
	_cheer -= delta
	_shake_camera(delta)
	_stride += absf(velocity.x) * delta
	if _caught:
		velocity = Vector2.ZERO
		_set_state(State.CAUGHT)
		return
	if _won:
		velocity = Vector2.ZERO
		_cheer = 1.0
		_land_left = 0.0
		_set_state(State.IDLE)
		return

	var on_floor: = is_on_floor()
	var axis: = Input.get_axis(&"move_left", &"move_right")
	var magnitude: = absf(axis)
	var crouching: = on_floor and Input.is_action_pressed(&"move_down")

	_down_pressed_ago += delta
	if Input.is_action_just_pressed(&"move_down"):
		_down_pressed_ago = 0.0


	var interacting: = false
	if current_interactable and on_floor and Input.is_action_pressed(&"interact"):
		interacting = current_interactable.call(&"hold", delta, self)
	elif current_interactable:
		current_interactable.call(&"cancel")

	var gait: = NoiseRules.Gait.WALK
	if crouching or Input.is_action_pressed(&"sneak") or magnitude < ANALOG_SNEAK:
		gait = NoiseRules.Gait.TIPTOE
	elif Input.is_action_pressed(&"run"):
		gait = NoiseRules.Gait.RUN

	var target: = 0.0
	if magnitude > 0.0 and not interacting:
		target = signf(axis) * _speed_for(gait)
		facing = int(signf(axis))
	var accel: = movement.ground_accel if on_floor else movement.air_accel
	velocity.x = move_toward(velocity.x, target, accel * delta)


	_coyote = movement.coyote_time if on_floor else _coyote - delta
	_buffer -= delta
	if Input.is_action_just_pressed(&"jump"):
		_buffer = movement.jump_buffer
	if _buffer > 0.0 and _coyote > 0.0 and not interacting:
		velocity.y = - movement.jump_velocity()
		_squash = -0.22
		Fx.dust(get_parent(), global_position, 4, 0.6)
		_buffer = 0.0
		_coyote = 0.0
	if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
		velocity.y *= movement.jump_cut

	var gravity: = movement.gravity_up()
	if velocity.y >= 0.0:
		gravity *= movement.fall_gravity_mult
	velocity.y = minf(velocity.y + gravity * delta, movement.max_fall_speed)

	move_and_slide()

	if is_on_floor():
		if not on_floor:
			_landed((global_position.y - _peak_y) / TILE)
		_peak_y = global_position.y
		_footsteps(delta, gait)
	else:
		_peak_y = minf(_peak_y, global_position.y)

	_update_state(gait, crouching, interacting)


func surface_below() -> NoiseRules.Surface:
	if level == null:
		return NoiseRules.Surface.NORMAL
	return level.get_surface_at(global_position + Vector2(0, 4))


func _speed_for(gait: NoiseRules.Gait) -> float:
	var speed: = movement.walk_speed
	match gait:
		NoiseRules.Gait.TIPTOE:
			speed = movement.tiptoe_speed
		NoiseRules.Gait.RUN:
			speed = movement.run_speed
			if stats.run_speed_override > 0.0:
				speed = stats.run_speed_override
	return speed * stats.speed_mult


func _footsteps(delta: float, gait: NoiseRules.Gait) -> void :
	if absf(velocity.x) < 5.0:
		_step_acc = 0.0
		return
	_step_acc += absf(velocity.x) * delta
	if _step_acc < STEP_DISTANCE:
		return
	_step_acc = 0.0
	if gait == NoiseRules.Gait.RUN:
		Fx.dust(get_parent(), global_position, 3, 0.5)
	var bonus: = stats.run_noise_bonus if gait == NoiseRules.Gait.RUN else 0
	var surface: = surface_below()
	AudioManager.play_step(surface, NoiseSystem.emit_noise(global_position, NoiseRules.step_level(gait, surface, bonus)))


func _landed(fall_tiles: float) -> void :
	if fall_tiles < 0.5:
		return
	var window: = movement.soft_land_window
	if InputSetup.mode == InputSetup.Mode.TOUCH:
		window = movement.soft_land_window_touch
	var soft: = _down_pressed_ago <= window
	if stats.auto_soft_landing and fall_tiles <= NoiseRules.FALL_LOW_TILES:
		soft = true
	_land_left = 0.16
	_squash = 0.12 if soft else 0.28
	Fx.dust(get_parent(), global_position, 3 if soft else 8, 0.6 if soft else 1.2)
	_land_soft = soft
	var surface: = surface_below()
	AudioManager.play_step(surface, NoiseSystem.emit_noise(global_position, NoiseRules.landing_level(fall_tiles, surface, soft)), true)


func _update_state(gait: NoiseRules.Gait, crouching: bool, interacting: bool) -> void :
	var next: = State.IDLE
	if interacting:
		next = State.INTERACT
	elif not is_on_floor():
		next = State.JUMP if velocity.y < 0.0 else State.FALL
	elif crouching:
		next = State.CROUCH
	elif absf(velocity.x) > 5.0:
		match gait:
			NoiseRules.Gait.TIPTOE:
				next = State.TIPTOE
			NoiseRules.Gait.RUN:
				next = State.RUN
			_:
				next = State.WALK
	_set_state(next)


func _set_state(next: State) -> void :
	if next != state:
		state = next
	queue_redraw()


func _on_father_woke() -> void :
	_caught = true
	if current_interactable:
		current_interactable.call(&"cancel")



func _on_keys_changed(key_state: int) -> void :
	if key_state == GameManager.KeysState.IN_PANTS or GameManager.level_time < 0.1:
		return
	_cheer = 0.9
	Fx.sparkle(get_parent(), global_position + Vector2(0, -22))



func _shake_camera(delta: float) -> void :
	var camera: = get_node_or_null(^"Camera") as Camera2D
	if camera == null:
		return
	_shake = maxf(0.0, _shake - delta)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 5.0 * _shake


func _on_respawned() -> void :
	_caught = false
	velocity = Vector2.ZERO
	global_position = GameManager.checkpoint_pos
	_peak_y = global_position.y
	_step_acc = 0.0



func _draw() -> void :
	var move: = -1
	var action: = -1
	match state:
		State.TIPTOE:
			move = 6 + int(_stride / 6.0) % 4
		State.WALK:
			move = 2 + int(_stride / 8.0) % 4
		State.RUN:
			move = 10 + int(_stride / 12.0) % 4
		State.JUMP:
			move = 14
		State.FALL:
			move = 15
		State.CROUCH:
			action = 1 if absf(velocity.x) > 5.0 else 2
		State.INTERACT:

			action = 4 + int(_anim * 2.5) % 2
			if GameManager.goal == GameManager.Goal.RETURN_KEYS:
				action = 7
		State.CAUGHT:
			action = 13
		_:
			move = 1 if fmod(_anim, 3.2) > 3.05 else 0
			if _land_left > 0.0:
				action = 1 if _land_soft else 0
			elif _cheer > 0.0:
				action = 14
			elif NoiseSystem.is_light_sleep():
				action = 3

	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0 + _squash, 1.0 - _squash))

	var crouch_sheet: = Art.kid_crouch_sheet(stats)
	var extra: = -1
	if crouch_sheet != "":
		if state == State.CROUCH:
			extra = int(_stride / 5.0) % 4 if absf(velocity.x) > 5.0 else 4
		elif ability and ability.posing() and state in [State.IDLE, State.TIPTOE, State.WALK]:
			extra = 6
	if extra >= 0:
		Art.frame(self, crouch_sheet, extra, Vector2.ZERO, facing < 0)
	elif action >= 0:
		Art.frame(self, Art.kid_sheet(stats, "actions"), action, Vector2.ZERO, facing < 0)
	else:
		Art.frame(self, Art.kid_sheet(stats, "move"), move, Vector2.ZERO, facing < 0)
