extends Area2D


const REARM_TIME: = 4.0

var _armed: = true
var _t: = 0.0


func _ready() -> void :
	add_to_group(&"hazards")
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)



func _process(delta: float) -> void :
	_t += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void :
	if not (body is Player) or not _armed:
		return
	_armed = false
	queue_redraw()
	AudioManager.play(&"click", 6.0)
	var nearest: Node2D
	for tv: Node2D in get_tree().get_nodes_in_group(&"tvs"):
		if nearest == null or absf(tv.global_position.x - global_position.x) < absf(nearest.global_position.x - global_position.x):
			nearest = tv
	if nearest:
		nearest.call(&"switch_on")
	else:
		NoiseSystem.emit_noise(global_position, NoiseRules.Level.MEDIUM)
	await get_tree().create_timer(REARM_TIME, false).timeout
	_armed = true
	queue_redraw()


func _draw() -> void :
	Art.prop(self, "remote", Vector2(0, 8), false, Color(1, 1, 1, 1.0 if _armed else 0.5))
	var led: = Vector2(-4.9, 6.3)
	if not _armed:
		draw_circle(led, 1.2, Color(1.0, 0.3, 0.3))
	elif fmod(_t, 1.4) < 0.25:
		draw_circle(led, 2.0, Color(1.0, 0.2, 0.2, 0.35))
		draw_circle(led, 0.9, Color(1.0, 0.5, 0.4))
