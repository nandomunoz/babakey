extends Control




var _stir: = 0
var _t: = 0.0
var _hit: = 0.0
var _awake: = false


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	EventBus.father_stir_changed.connect( func(phase: int) -> void : _stir = phase)
	EventBus.father_disturbed.connect( func(amount: float, _p: Vector2) -> void : _hit = clampf(amount, 0.15, 0.6))
	EventBus.father_woke.connect( func() -> void : _awake = true)
	EventBus.player_respawned.connect(_reset)
	EventBus.level_started.connect(_reset)


func _reset() -> void :
	_stir = 0
	_hit = 0.0
	_awake = false


func _process(delta: float) -> void :
	_t += delta
	_hit = maxf(0.0, _hit - delta)
	queue_redraw()


func _draw() -> void :
	if not GameManager.level_running:
		return
	var alert: = GameManager.alertness()
	var amber: = Color(1.0, 0.75, 0.2)
	var red: = Color(1.0, 0.3, 0.25)
	var color: = red
	var strength: = 0.0
	if alert > 0.34:
		strength = (alert - 0.34) / 0.66 * 0.4 * (0.6 + 0.4 * sin(_t * (4.0 + alert * 8.0)))
	if _stir == 2:
		color = amber
		strength = maxf(strength, 0.32 * (0.65 + 0.35 * sin(_t * 12.0)))
	elif _stir == 1:
		color = amber
		strength = maxf(strength, 0.14)
	if _hit > 0.0:
		color = red
		strength = maxf(strength, _hit)
	if _awake:
		color = red
		strength = 0.6
	if strength > 0.0:
		for i in 4:
			var inset: = i * 5.0
			var c: = Color(color.r, color.g, color.b, strength * (1.0 - i / 4.0))
			draw_rect(Rect2(inset, inset, size.x - inset * 2, 5), c)
			draw_rect(Rect2(inset, size.y - inset - 5, size.x - inset * 2, 5), c)
			draw_rect(Rect2(inset, inset + 5, 5, size.y - inset * 2 - 10), c)
			draw_rect(Rect2(size.x - inset - 5, inset + 5, 5, size.y - inset * 2 - 10), c)



func eye_state() -> Array:
	var alert: = GameManager.alertness()
	if _awake:
		return [1.0, Color(1.0, 0.3, 0.25)]
	if _stir == 2:
		return [0.7, Color(1.0, 0.75, 0.2)]
	if _stir == 1:
		return [0.3, Color(1.0, 0.75, 0.2)]
	if alert >= 0.67:
		return [0.5, Color(1.0, 0.3, 0.25)]
	if alert > 0.34:
		return [0.2, Color(1.0, 0.75, 0.2)]
	return [0.0, Color(0.75, 0.85, 1.0)]
