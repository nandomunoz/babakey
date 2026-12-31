extends Control



var source: Node


func _init() -> void :
	custom_minimum_size = Vector2(32, 24)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _process(_delta: float) -> void :
	queue_redraw()


func _draw() -> void :
	if source == null:
		return
	var state: Array = source.call(&"eye_state")
	var open: float = state[0]
	var sprite: = "ui_eye_closed"
	if open >= 0.7:
		sprite = "ui_eye_open"
	elif open >= 0.2:
		sprite = "ui_eye_half"
	Art.prop(self, sprite, Vector2(16, 22), false, Color.WHITE, 2.0)
