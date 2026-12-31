extends Area2D


var _lit: = false


func _ready() -> void :
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void :
	if body is Player:
		_lit = true
		GameManager.set_checkpoint(Vector2(global_position.x, body.global_position.y))
		queue_redraw()


func _draw() -> void :
	if _lit:
		draw_circle(Vector2(0, 0), 10.0, Color(1.0, 0.85, 0.4, 0.2))
	Art.prop(self, "nightlight_on" if _lit else "nightlight_off", Vector2(0, 8))
