extends Control





const DEADZONE: = 8.0
const FULL_DRAG: = 56.0
const DOWN_DRAG: = 28.0


const MIN_RADIUS_DP: = 24.0
const MAX_RADIUS_DP: = 34.0

var active: = false:
	set(value):
		active = value
		_update_visibility()


var _k: = 1.0
var _safe: Array[int] = [0, 0, 0, 0]
var _slider_index: = -1
var _slider_origin: = Vector2.ZERO
var _slider_pos: = Vector2.ZERO

var _buttons: Array[Dictionary] = [
	{"action": &"jump", "offset": Vector2(-52, -52), "radius": 30.0, "index": -1}, 
	{"action": &"run", "offset": Vector2(-124, -40), "radius": 22.0, "index": -1}, 
	{"action": &"interact", "offset": Vector2(-64, -124), "radius": 22.0, "index": -1}, 

	{"action": &"ability", "offset": Vector2(-136, -104), "radius": 20.0, "index": -1}, 
]

var _pause: = {"offset": Vector2(-26, 0), "radius": 16.0}


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.input_mode_changed.connect( func(_m: int) -> void : _update_visibility())
	resized.connect(_on_resized)

	var timer: = Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.timeout.connect(_fit)
	add_child(timer)
	_fit()
	_update_visibility()


func _on_resized() -> void :
	_fit()


func _fit() -> void :
	if size.y <= 0.0:
		return
	var density: = DisplayServer.screen_get_scale() if OS.has_feature("web") else DisplayServer.screen_get_dpi() / 160.0
	var k: = scale_for(get_window().size.y / size.y / maxf(density, 0.5), _buttons[1].radius)
	var safe: = SafeArea.margins(self)
	if not is_equal_approx(k, _k) or safe != _safe:
		_k = k
		_safe = safe
		queue_redraw()




static func scale_for(dp_per_unit: float, radius: float) -> float:
	var dp: = radius * dp_per_unit
	return clampf(clampf(dp, MIN_RADIUS_DP, MAX_RADIUS_DP) / dp, 0.6, 1.4)


func _update_visibility() -> void :
	visible = active and InputSetup.mode == InputSetup.Mode.TOUCH
	if not visible:
		_release_all()
	queue_redraw()


func _input(event: InputEvent) -> void :
	if not active:
		return
	if event is InputEventScreenTouch:
		var pos: = _to_local(event.position)
		if event.pressed:
			_touch_down(event.index, pos)
		else:
			_touch_up(event.index)
	elif event is InputEventScreenDrag and event.index == _slider_index:
		_slider_pos = _to_local(event.position)
		_apply_slider()


func _to_local(screen_pos: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_pos


func _touch_down(index: int, pos: Vector2) -> void :
	if get_tree().paused:
		return
	if pos.distance_to(_pause_center()) <= (_pause.radius + 8.0) * _k:
		var main: = get_tree().get_first_node_in_group(&"main")
		if main:
			main.call(&"toggle_pause")
		return
	for b in _buttons:
		if _shown(b) and b.index == -1 and pos.distance_to(_center(b)) <= (b.radius + 8.0) * _k:
			b.index = index
			Input.action_press(b.action)
			queue_redraw()
			return
	if _slider_index == -1 and pos.x < size.x * 0.5:
		_slider_index = index
		_slider_origin = pos
		_slider_pos = pos
		queue_redraw()


func _touch_up(index: int) -> void :
	if index == _slider_index:
		_slider_index = -1
		_release_move()
	for b in _buttons:
		if b.index == index:
			b.index = -1
			Input.action_release(b.action)
	queue_redraw()


func _apply_slider() -> void :
	var d: = (_slider_pos - _slider_origin) / _k
	var strength: = clampf((absf(d.x) - DEADZONE) / (FULL_DRAG - DEADZONE), 0.0, 1.0)
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	if strength > 0.0:

		Input.action_press(&"move_right" if d.x > 0.0 else &"move_left", maxf(strength, 0.2))
	if d.y > DOWN_DRAG:
		if not Input.is_action_pressed(&"move_down"):
			Input.action_press(&"move_down")
	else:
		Input.action_release(&"move_down")
	queue_redraw()


func _release_move() -> void :
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	Input.action_release(&"move_down")


func _release_all() -> void :
	_slider_index = -1
	_release_move()
	for b in _buttons:
		if b.index != -1:
			b.index = -1
			Input.action_release(b.action)


func _shown(b: Dictionary) -> bool:
	if b.action != &"ability":
		return true

	return GameManager.is_waking() or (GameManager.character != null and GameManager.character.ability != CharacterStats.Ability.NONE)


func _center(b: Dictionary) -> Vector2:
	return size + b.offset * _k - Vector2(_safe[2], _safe[3])


func _pause_center() -> Vector2:

	return Vector2(size.x - _safe[2] + _pause.offset.x * _k, _safe[1] + 38.0 + 16.0 * _k)


func _draw() -> void :
	var idle: = Color(1, 1, 1, 0.22)
	var held: = Color(1, 1, 1, 0.5)
	for b in _buttons:
		if not _shown(b):
			continue
		var c: = _center(b)
		draw_circle(c, b.radius * _k, held if b.index != -1 else idle)
		draw_arc(c, b.radius * _k, 0.0, TAU, 32, Color(1, 1, 1, 0.6), 1.5)
		_draw_glyph(b.action, c)
	var p: = _pause_center()
	draw_circle(p, _pause.radius * _k, idle)
	draw_rect(Rect2(p + Vector2(-6, -7) * _k, Vector2(4, 14) * _k), Color(1, 1, 1, 0.8))
	draw_rect(Rect2(p + Vector2(2, -7) * _k, Vector2(4, 14) * _k), Color(1, 1, 1, 0.8))


	var using: = _slider_index != -1
	var origin: = _slider_origin if using else Vector2(_safe[0] + 96.0 * _k, size.y - _safe[3] - 62.0 * _k)
	var reach: = FULL_DRAG * _k
	draw_line(origin - Vector2(reach, 0), origin + Vector2(reach, 0), idle, 6.0 * _k)
	for side: float in [-1.0, 1.0]:
		var tip: = origin + Vector2(side * (reach + 14.0 * _k), 0)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2( - side * 9.0, -7.0) * _k, tip + Vector2( - side * 9.0, 7.0) * _k]), Color(1, 1, 1, 0.45))
	var knob: = origin + Vector2(clampf(_slider_pos.x - origin.x, - reach, reach) if using else 0.0, 0)
	draw_circle(knob, 16.0 * _k, held if using else idle)
	draw_arc(knob, 16.0 * _k, 0.0, TAU, 32, Color(1, 1, 1, 0.6), 1.5)


func _draw_glyph(action: StringName, c: Vector2) -> void :
	var ink: = Color(0.05, 0.07, 0.13, 0.85)
	match action:
		&"jump":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -12), c + Vector2(11, 8), c + Vector2(-11, 8)]), ink)
		&"run":
			for dx: float in [-6.0, 2.0]:
				draw_polyline(PackedVector2Array([c + Vector2(dx, -8), c + Vector2(dx + 7, 0), c + Vector2(dx, 8)]), ink, 3.0)
		&"ability":
			var star: = PackedVector2Array()
			for i in 10:
				var a: = - PI / 2.0 + i * PI / 5.0
				star.append(c + Vector2(cos(a), sin(a)) * (10.0 if i % 2 == 0 else 4.5))
			draw_colored_polygon(star, ink)
		_:
			draw_circle(c, 7.0, ink)
