extends Control


var has_key: = false:
	set(value):
		has_key = value
		queue_redraw()


func _init() -> void :
	custom_minimum_size = Vector2(20, 24)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _draw() -> void :
	Art.prop(self, "ui_key", Vector2(10, 23), false, Color.WHITE if has_key else Color(0.25, 0.25, 0.3, 0.8), 1.85)
