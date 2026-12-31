extends Node2D



@export var chime_every: = 12.0
@export var chime_length: = 2.0

var _t: = 0.0


func _physics_process(delta: float) -> void :
	var was: = _chiming()
	_t = fmod(_t + delta, chime_every)
	if _chiming() and not was:
		AudioManager.play(&"chime", 0.0, 0.0)
	if _chiming():
		NoiseSystem.mask(0.1)
	queue_redraw()


func _chiming() -> bool:
	return _t >= chime_every - chime_length


func _draw() -> void :
	Art.prop(self, "clock", Vector2(0, 8))
	if _chiming():
		var k: = (_t - (chime_every - chime_length)) / chime_length
		for i in 3:
			var r: = 14.0 + i * 8.0 + k * 10.0
			draw_arc(Vector2(0, -53), r, - PI * 0.85, - PI * 0.15, 12, Color(0.7, 1.0, 0.8, 0.8 - k * 0.6), 1.0)
