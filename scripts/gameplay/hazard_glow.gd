class_name HazardGlow
extends Node2D


const REACH: = 90.0

var level: LevelBase


func _ready() -> void :
	z_index = 5


func _process(_delta: float) -> void :
	queue_redraw()


func _draw() -> void :
	if level == null or level.player == null:
		return
	var t: = Time.get_ticks_msec() / 1000.0
	for node in get_tree().get_nodes_in_group(&"hazards"):
		var thing: = node as Node2D
		if thing == null or not level.is_ancestor_of(thing):
			continue
		var distance: = absf(thing.global_position.x - level.player.global_position.x)
		if distance > REACH:
			continue
		var color: = Color(1.0, 0.8, 0.3, 0.95 * (1.0 - distance / REACH))
		var at: = to_local(thing.global_position)
		Fx.hazard_mark(self, at + Vector2(0, 8), 9.0 + sin(t * 6.0) * 1.5, color, 14.0)
