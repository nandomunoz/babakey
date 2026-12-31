extends Node2D



func _ready() -> void :
	add_to_group(&"soft_spots")


func covers(world_pos: Vector2) -> bool:
	var d: = world_pos - global_position
	return absf(d.x) <= 15.0 and absf(d.y - 8.0) <= 10.0


func _draw() -> void :

	draw_texture_rect(Art.prop_texture("cushion"), Rect2(-13, 0, 26, 8), false)
