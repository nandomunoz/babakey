extends Node2D







const STIR_WARN: = 0.8
const UNSETTLED_TIME: = 3.0
const GET_UP_TIME: = 0.8



const CHASE_SPEED: = 200.0
const CHASE_ARRIVE: = 3.0
const CHASE_TOP_SPEED: = 900.0
const CHASE_STEP: = 0.2
const CATCH_DISTANCE: = 15.0

const TRIP_REACH: = 14.0
const SMILE_TIME: = 1.5

const LOOK_REACH: = 280.0

const LOOK_COST: = 1.6
const EYES: = Vector2(-18, -34)
const BED_CORNER: = Vector2(-44, 8)

@export var hearing_radius: = 96.0
@export var snore_every: = 4.0
@export var snore_length: = 1.5

@export var stirs: = true
@export var stir_min: = 7.0
@export var stir_max: = 13.0

var stir_phase: = 0
var _t: = 0.0
var _snoring: = false
var _awake: = false
var _flash: = 0.0
var _unsettled: = 0.0
var _stir_in: = 0.0
var _stir_left: = 0.0
var _anim: = 0.0

var _chase: = 0
var _chase_t: = 0.0
var _dad_x: = 0.0
var _dad_dir: = -1.0
var _reaching: = false
var _step_in: = 0.0
var _smile: = 0.0

var looking: = false
var gaze_x: = 0.0
var _look_dir: = -1.0

var _trip_left: = 0.0


func _ready() -> void :
	add_to_group(&"sleepers")
	EventBus.father_disturbed.connect(_on_disturbed)
	EventBus.father_woke.connect(_on_woke)
	EventBus.father_soothed.connect(_on_soothed)
	EventBus.player_respawned.connect(_reset)
	EventBus.level_started.connect(_reset)
	_reset()



func _on_soothed() -> void :
	if _awake:
		return
	_unsettled = 0.0
	_smile = SMILE_TIME
	_set_stir(0)
	_schedule_stir()
	_t = _snore_every() - _snore_length() - 0.2


func _on_woke() -> void :
	_awake = true
	_set_looking(false)
	_chase = 1
	_chase_t = 0.0
	_trip_left = 0.0
	_dad_x = -10.0
	_step_in = 0.0

	z_index = 6
	_set_stir(0)
	queue_redraw()



func force_stir() -> void :
	if stirs and stir_phase == 0 and not _awake:
		_stir_in = 0.0


func _chase_player(delta: float) -> void :
	_anim += delta
	_chase_t += delta
	if _chase == 1 and _chase_t >= GET_UP_TIME:
		_chase = 2
	elif _chase == 2 and not GameManager.level_running:

		_reaching = false
	elif _chase == 2:
		var level: = get_parent().get_parent() if get_parent() else null
		var kid: = level.get(&"player") as Node2D if level else null
		if kid == null:
			return
		if _trip(delta):
			queue_redraw()
			return
		var target: = kid.global_position.x - global_position.x
		_dad_dir = 1.0 if target > _dad_x else -1.0
		var speed: = clampf(absf(target - _dad_x) / CHASE_ARRIVE, CHASE_SPEED, CHASE_TOP_SPEED)
		_dad_x = move_toward(_dad_x, target, speed * delta)
		_reaching = absf(target - _dad_x) < 45.0

		_step_in -= delta
		if _step_in <= 0.0:
			_step_in = CHASE_STEP
			AudioManager.play(&"step_wood", 3.0)
			Fx.dust(self, Vector2(_dad_x, 8), 4, 0.9)
		if absf(target - _dad_x) <= CATCH_DISTANCE:
			_chase = 3
			GameManager.player_caught()
	queue_redraw()




func _trip(delta: float) -> bool:
	if _trip_left > 0.0:
		_trip_left -= delta
		return true
	var plush: = Plush.nearest(get_tree(), Vector2(dad_world_x(), 0.0), TRIP_REACH)
	if plush == null:
		return false
	plush.active = false
	plush.queue_free()
	_trip_left = DifficultyRules.number(&"trip_time")
	_reaching = false
	AudioManager.play(&"land", 4.0)
	Fx.dust(self, Vector2(_dad_x, 8), 12, 1.5)
	return true


func is_tripped() -> bool:
	return _trip_left > 0.0



func dad_world_x() -> float:
	return global_position.x + (_dad_x if _awake else 0.0)


func _snore_every() -> float:
	return snore_every * DifficultyRules.number(&"snore_every")


func _snore_length() -> float:
	return snore_length * DifficultyRules.number(&"snore_length")


func _reset() -> void :
	_awake = false
	_trip_left = 0.0
	z_index = 0
	_chase = 0
	_t = 0.0
	_flash = 0.0
	_unsettled = 0.0
	_set_stir(0)
	_schedule_stir()
	queue_redraw()


func _kid() -> Player:
	var level: = get_parent().get_parent() if get_parent() else null
	return level.get(&"player") as Player if level else null


func _set_looking(active: bool) -> void :
	if active != looking:
		looking = active
		EventBus.father_looking.emit(active)




func _look(delta: float) -> void :
	var kid: = _kid()
	var look_time: = DifficultyRules.number(&"look_time")
	var look_width: = DifficultyRules.number(&"look_width")
	if _stir_left > look_time or _stir_left <= 0.0 or kid == null:
		_set_looking(false)
		return
	if not looking:
		_look_dir = -1.0 if kid.global_position.x < global_position.x else 1.0
		gaze_x = 0.0
		_set_looking(true)

	var plush: = Plush.nearest(get_tree(), global_position, LOOK_REACH)
	if plush:
		gaze_x = move_toward(gaze_x, plush.global_position.x - global_position.x, 600.0 * delta)
	else:
		gaze_x = _look_dir * LOOK_REACH * sin((1.0 - _stir_left / look_time) * PI)
	var seen: = absf(kid.global_position.x - global_position.x - gaze_x) <= look_width
	if seen and (absf(kid.velocity.x) > 5.0 or not kid.is_on_floor()):
		GameManager.disturb(LOOK_COST * delta, kid.global_position)



func force_look() -> void :
	_stir_left = DifficultyRules.number(&"look_time")
	_set_stir(2)


func _schedule_stir() -> void :

	_stir_in = randf_range(stir_min, stir_max) * DifficultyRules.number(&"stir_scale") * (1.0 - 0.5 * GameManager.alertness())


func _set_stir(phase: int) -> void :
	if phase != 2:
		_set_looking(false)
	if phase != stir_phase:
		stir_phase = phase
		EventBus.father_stir_changed.emit(phase)


func _on_disturbed(amount: float, _pos: Vector2) -> void :
	_flash = 0.4
	if amount >= 0.3:
		_unsettled = UNSETTLED_TIME


func _physics_process(delta: float) -> void :
	if _awake:
		_chase_player(delta)
		return
	_anim += delta
	_flash = maxf(0.0, _flash - delta)
	_unsettled = maxf(0.0, _unsettled - delta)
	_smile = maxf(0.0, _smile - delta)
	if stirs:
		match stir_phase:
			0:
				_stir_in -= delta
				if _stir_in <= 0.0:
					_stir_left = STIR_WARN
					_set_stir(1)
			1:
				_stir_left -= delta
				if _stir_left <= 0.0:
					_stir_left = DifficultyRules.number(&"stir_length")
					_set_stir(2)
			2:
				NoiseSystem.set_light_sleep(0.1)
				_stir_left -= delta
				_look(delta)
				if _stir_left <= 0.0:
					_set_stir(0)
					_schedule_stir()
	var calm: = stir_phase == 0 and _unsettled <= 0.0 and GameManager.alertness() < 0.67
	if calm:
		_t = fmod(_t + delta, _snore_every())
		var snoring: = _t >= _snore_every() - _snore_length()
		if snoring and not _snoring:
			AudioManager.snore()
		_snoring = snoring
	else:
		_t = 0.0
		_snoring = false
	if _snoring:
		NoiseSystem.mask(0.1)
	queue_redraw()


func _draw() -> void :

	var light: = stir_phase == 2
	var alert: = GameManager.alertness()
	if light and not _awake:

		for i in 3:
			var k: = fmod(_anim * 0.6 + i / 3.0, 1.0)
			draw_arc(Vector2(0, 8), hearing_radius * k, PI, TAU, 48, Color(1.0, 0.75, 0.2, 0.4 * (1.0 - k)), 1.5)
	if _awake:
		_draw_awake()
		return
	var tint: = Color(1.0, 0.75, 0.7) if _flash > 0.0 else Color.WHITE
	Art.frame(self, "father_bed", _bed_pose(light, alert), BED_CORNER, false, tint)
	if looking:

		var beam: = Color(1.0, 0.85, 0.35, 0.16)
		var wide: = DifficultyRules.number(&"look_width")
		draw_colored_polygon(PackedVector2Array([EYES, Vector2(gaze_x - wide, 8), Vector2(gaze_x + wide, 8)]), beam)
		draw_rect(Rect2(gaze_x - wide, 6, wide * 2.0, 3), Color(1.0, 0.85, 0.35, 0.5))
	var above: = Vector2(-14, -50)
	if stir_phase == 1:

		for i in 3:
			draw_rect(Rect2(above.x + i * 5, above.y, 2, 2), Color(1.0, 0.8, 0.3))
	elif light:
		_draw_eye(above + Vector2(6, -2), 0.7, Color(1.0, 0.75, 0.2))
	elif alert >= 0.67:
		_draw_eye(above + Vector2(6, -2), 0.45, Color(1.0, 0.4, 0.3))
	elif _unsettled <= 0.0:

		var scale_z: = 2.0 if _snoring else 1.0
		for i in 3:
			var s: = (2.0 + i) * scale_z * 0.5
			var o: = Vector2(-12 + i * 7 * scale_z * 0.7, -42 - i * 6 * scale_z * 0.7)
			var c: = Color(0.8, 0.9, 1.0, 0.9)
			draw_line(o, o + Vector2(s * 2, 0), c, 1.0)
			draw_line(o + Vector2(s * 2, 0), o + Vector2(0, s * 2), c, 1.0)
			draw_line(o + Vector2(0, s * 2), o + Vector2(s * 2, s * 2), c, 1.0)



func _bed_pose(light: bool, alert: float) -> int:
	if stir_phase == 1:
		return 4
	if light:
		if looking:
			return 7
		return 5 if _stir_left > DifficultyRules.number(&"stir_length") * 0.7 else 6
	if _smile > 0.0:
		return 8
	if alert >= 0.67:
		return 7
	if _flash > 0.0 or _unsettled > 0.0:
		return 4
	if _snoring:
		return 2 + int(_anim * 3.0) % 2
	return int(_anim * 0.8) % 2



func _draw_awake() -> void :
	if _chase == 1:
		var pose: = 9 + mini(2, int(_chase_t / GET_UP_TIME * 3.0))
		Art.frame(self, "father_bed", pose, BED_CORNER)
		draw_rect(Rect2(-6, -70, 2, 7), Color(1.0, 0.4, 0.3))
		draw_rect(Rect2(-6, -61, 2, 2), Color(1.0, 0.4, 0.3))
		return
	Art.prop(self, "bed_messy", Vector2(0, 8))
	var foot: = Vector2(_dad_x, 8)
	var flip: = _dad_dir < 0.0
	if _chase == 2 and _trip_left > 0.0:

		draw_set_transform(foot + Vector2(0, -12), (PI / 2.0 - 0.12) * _dad_dir, Vector2.ONE)
		Art.frame(self, "father_standing", 6, Vector2.ZERO, flip)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for i in 3:
			var a: = _anim * 5.0 + i * TAU / 3.0
			draw_circle(foot + Vector2(_dad_dir * 30.0 + cos(a) * 9.0, -20.0 + sin(a) * 3.0), 1.5, Color(1.0, 0.9, 0.4))
		return
	if _chase == 2:


		var stride: = int(_anim * 12.0) % 6
		var pose: = 6 if _reaching else stride
		if not GameManager.level_running:
			pose = 11
			stride = 0
		Art.frame(self, "father_standing", pose, foot + Vector2(0, -2.0 * (stride % 2)), flip)
		_draw_coming()
		return

	Art.frame(self, "father_standing", [8, 9, 10, 9][int(_anim * 7.0) % 4], foot, flip)
	var b: = Vector2(_dad_x - 14, -64)
	draw_rect(Rect2(b.x, b.y, 28, 16), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([b + Vector2(10, 16), b + Vector2(16, 16), b + Vector2(13, 21)]), Color.WHITE)
	for i in 3:
		var ex: = b.x + 6 + i * 7 + (1.0 if int(_anim * 10.0 + i) % 2 == 0 else 0.0)
		draw_rect(Rect2(ex, b.y + 3, 2, 6), Color(0.9, 0.2, 0.2))
		draw_rect(Rect2(ex, b.y + 11, 2, 2), Color(0.9, 0.2, 0.2))




func _draw_coming() -> void :
	var camera: = get_viewport().get_camera_2d()
	if camera == null:
		return
	var half: = get_viewport_rect().size.x / camera.zoom.x / 2.0
	var center: = camera.get_screen_center_position().x - global_position.x
	var away: = _dad_x - center
	if absf(away) <= half + 8.0:
		return
	var side: = signf(away)
	var beat: = 0.5 + 0.5 * sin(_anim * clampf(2400.0 / absf(away), 6.0, 24.0))
	var at: = Vector2(center + side * (half - 16.0), -30)
	var red: = Color(1.0, 0.25, 0.2, 0.75 + 0.25 * beat)
	draw_circle(at, 8.0 + beat * 1.5, Color(0.1, 0.05, 0.08, 0.7))
	draw_arc(at, 8.0 + beat * 1.5, 0.0, TAU, 24, red, 1.0)
	draw_rect(Rect2(at.x - 1, at.y - 5, 2, 6), red)
	draw_rect(Rect2(at.x - 1, at.y + 2.5, 2, 2), red)
	var tip: = at + Vector2(side * (13.0 + beat * 2.0), 0)
	draw_colored_polygon(PackedVector2Array([tip, tip + Vector2( - side * 4.0, -4), tip + Vector2( - side * 4.0, 4)]), red)


func _draw_eye(center: Vector2, open: float, color: Color) -> void :
	var h: = 5.0 * open
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-7, 0), center + Vector2(0, - h), center + Vector2(7, 0), center + Vector2(0, h)]), Color.WHITE)
	draw_circle(center, minf(2.5, h), color)
	draw_polyline(PackedVector2Array([
		center + Vector2(-7, 0), center + Vector2(0, - h), center + Vector2(7, 0), center + Vector2(0, h), center + Vector2(-7, 0)]), 
		Color(0.1, 0.1, 0.2), 1.0)
