extends Area2D



func _ready() -> void :
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	EventBus.keys_state_changed.connect( func(_s: int) -> void : queue_redraw())


func _on_body_entered(body: Node2D) -> void :
	if body is Player:
		GameManager.finish_level()


func _draw() -> void :
	Art.prop(self, "door_open" if GameManager.goal_reached() else "door_closed", Vector2(0, 8))
