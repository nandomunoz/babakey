extends "res://scripts/gameplay/furniture.gd"



const ON_TIME: = 2.6

var on_left: = 0.0


func _ready() -> void :
	super ()
	add_to_group(&"tvs")
	EventBus.player_respawned.connect(_switch_off)
	EventBus.level_started.connect(_switch_off)


func switch_on() -> void :
	if on_left > 0.0:
		return
	on_left = ON_TIME
	NoiseSystem.emit_noise(global_position + Vector2(0, -40), NoiseRules.Level.LOUD)
	AudioManager.play(&"tv_static", 0.0, 0.0)
	for sleeper in get_tree().get_nodes_in_group(&"sleepers"):
		if sleeper.has_method(&"force_stir"):
			sleeper.call(&"force_stir")
	queue_redraw()


func _switch_off() -> void :
	on_left = 0.0
	queue_redraw()


func _physics_process(delta: float) -> void :
	if on_left > 0.0:
		on_left = maxf(0.0, on_left - delta)
		queue_redraw()


func _draw() -> void :
	if on_left <= 0.0:
		super ()
		return
	var flicker: = 0.85 + 0.15 * sin(on_left * 47.0)
	draw_circle(Vector2(0, -34), 46.0, Color(0.75, 0.85, 1.0, 0.05 * flicker))
	draw_circle(Vector2(0, -34), 26.0, Color(0.75, 0.85, 1.0, 0.08 * flicker))

	Art.prop(self, "tv_static", Vector2(0, 8), false, Color(1.6, 1.6, 1.7) * flicker)
