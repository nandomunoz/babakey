extends Area2D




const REARM_TIME: = 2.0

@export var kind: = "blocks"

var _armed: = true
var _rattle: = 0.0


func _ready() -> void :
	add_to_group(&"hazards")
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	set_physics_process(false)


func _physics_process(delta: float) -> void :
	_rattle = maxf(0.0, _rattle - delta)
	if _rattle == 0.0:
		set_physics_process(false)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void :
	if body is Player and _armed:
		_armed = false
		_rattle = 0.5
		set_physics_process(true)
		match kind:
			"slippers":
				NoiseSystem.emit_noise(global_position, NoiseRules.Level.MEDIUM)
				AudioManager.play(&"land")
			"tea":
				NoiseSystem.emit_noise(global_position, NoiseRules.Level.LOUD)
				AudioManager.play(&"keys", 4.0, 0.2)
				AudioManager.play(&"toy")
			_:
				NoiseSystem.emit_noise(global_position, NoiseRules.Level.LOUD)
				AudioManager.play(&"toy")
		queue_redraw()
		await get_tree().create_timer(REARM_TIME, false).timeout
		_armed = true
		queue_redraw()


func _draw() -> void :
	var tint: = Color(1, 1, 1, 1.0 if _armed else 0.45)
	var shake: = sin(_rattle * 70.0) * _rattle * 3.0
	match kind:
		"slippers":
			Art.prop(self, "slipper", Vector2(-5 - shake * 2.0, 8), false, tint, 0.8)
			Art.prop(self, "slipper", Vector2(6 + shake * 3.0, 8 - absf(shake)), true, tint, 0.8)
		"tea":
			Art.prop(self, "tea_tray", Vector2(shake * 0.6, 8 - absf(shake) * 0.4), false, tint)
		_:
			Art.prop(self, "blocks", Vector2(-5, 8), false, tint)
			Art.prop(self, "duck", Vector2(7, 8), true, tint)
