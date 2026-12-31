extends Control


const SEGMENTS: = 10

var _value: = 0.0


func _init() -> void :
	custom_minimum_size = Vector2(SEGMENTS * 7 + 1, 14)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _ready() -> void :
	EventBus.noise_emitted.connect( func(_p: Vector2, level: int, _r: float) -> void :
		_value = maxf(_value, float(level) / float(NoiseRules.Level.LOUD)))
	EventBus.level_started.connect( func() -> void : _value = 0.0)


func _process(delta: float) -> void :
	if _value > 0.0:
		_value = maxf(0.0, _value - delta * 0.9)
	queue_redraw()


func _draw() -> void :
	var lit: = int(ceil(_value * SEGMENTS))
	for i in SEGMENTS:
		var slot: = (SEGMENTS - 1 - i) if is_layout_rtl() else i
		var color: = Color(1, 1, 1, 0.16)
		if i < lit:
			color = Color(0.35, 0.8, 0.35)
			if i >= 7:
				color = Color(1.0, 0.3, 0.25)
			elif i >= 4:
				color = Color(1.0, 0.75, 0.2)
		draw_rect(Rect2(slot * 7, 1, 6, 12), color)
