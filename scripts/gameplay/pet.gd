extends Area2D



const REARM_TIME: = 2.0

@export var hearing_radius: = 40.0

var _armed: = true
var _t: = 0.0


func _ready() -> void :
	add_to_group(&"sleepers")
	add_to_group(&"hazards")
	hearing_radius *= DifficultyRules.number(&"dog_hearing")
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void :
	_t += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void :
	if body is Player and _armed and _plush() == null:
		_armed = false
		NoiseSystem.emit_noise(global_position, NoiseRules.Level.LOUD)
		AudioManager.play(&"bark")
		await get_tree().create_timer(REARM_TIME, false).timeout
		_armed = true



func _plush() -> Plush:
	return Plush.nearest(get_tree(), global_position, Plush.DOG_RADIUS)


func _draw() -> void :
	var plush: = _plush()
	if _armed and plush:
		Art.prop(self, "dog_alert", Vector2(0, 8), plush.global_position.x < global_position.x)
		return
	if not _armed:
		Art.prop(self, "dog_bark" if int(_t * 5.0) % 2 == 0 else "dog_alert", Vector2(0, 8))
		return
	Art.prop(self, "dog_sleep_a" if fmod(_t, 2.4) > 1.2 else "dog_sleep_b", Vector2(0, 8))
	var c: = Color(0.8, 0.9, 1.0, 0.8)
	for i in 2:
		var s: = 2.0 + i
		var o: = Vector2(12 + i * 5, -4 - i * 6)
		draw_line(o, o + Vector2(s, 0), c, 1.0)
		draw_line(o + Vector2(s, 0), o + Vector2(0, s), c, 1.0)
		draw_line(o + Vector2(0, s), o + Vector2(s, s), c, 1.0)
