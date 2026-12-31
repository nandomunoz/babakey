class_name ZzzMeter
extends Control




const CELL: = 28.0

var _sleep: = 3.0
var _maximum: = 3


func set_values(current: float, maximum: int) -> void :
	_sleep = current
	_maximum = maximum
	custom_minimum_size = Vector2(CELL * maximum, 24)
	queue_redraw()


func _draw() -> void :
	for i in _maximum:

		var slot: = (_maximum - 1 - i) if is_layout_rtl() else i
		var c: = Vector2(slot * CELL + 13, 12)
		var fill: = clampf(_sleep - i, 0.0, 1.0)
		_heart("ui_heart_empty", c, 1.0, Color(1, 1, 1, 0.55))
		if fill > 0.0:

			_heart("ui_heart", c, 0.35 + 0.65 * fill, Color.WHITE)


func _heart(sprite: String, c: Vector2, k: float, tint: Color) -> void :
	Art.prop(self, sprite, c + Vector2(0, 11) * k, false, tint, 1.85 * k)
