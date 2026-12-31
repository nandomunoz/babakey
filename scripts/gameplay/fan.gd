extends Node2D



const HUM: = "res://assets/audio/sfx/fan.ogg"

const HUM_REACH: = 220.0
const HUM_DB: = -14.0


@export var cover: = 56.0

var covering: = false
var _t: = 0.0
var _hum: AudioStreamPlayer


func _ready() -> void :
	var stream: = load(HUM) as AudioStreamOggVorbis
	stream.loop = true
	_hum = AudioStreamPlayer.new()
	_hum.stream = stream
	_hum.bus = &"Sfx"
	_hum.volume_db = -80.0
	add_child(_hum)
	_hum.play(randf() * 4.0)


func _physics_process(delta: float) -> void :
	_t += delta
	var level: = get_parent().get_parent() if get_parent() else null
	var kid: = level.get(&"player") as Node2D if level else null
	covering = kid != null and absf(kid.global_position.x - global_position.x) <= cover\
	and not GameManager.is_waking()
	if covering:
		NoiseSystem.mask(0.1)
	var near: = 0.0
	if kid and GameManager.level_running:
		near = clampf(1.0 - absf(kid.global_position.x - global_position.x) / HUM_REACH, 0.0, 1.0)
	_hum.volume_db = lerpf(_hum.volume_db, HUM_DB + linear_to_db(maxf(near * near, 0.0001)), minf(1.0, delta * 6.0))

	_hum.stream_paused = near <= 0.0 and _hum.volume_db < -60.0
	queue_redraw()


func _draw() -> void :

	Art.prop(self, "fan_on", Vector2(0, 8), int(_t * 14.0) % 2 == 0)

	var color: = Color(0.5, 0.95, 0.65, 0.7) if covering else Color(0.8, 0.9, 1.0, 0.3)
	for i in 3:
		var k: = fmod(_t * 0.9 + i / 3.0, 1.0)
		var reach: = (cover if covering else 26.0) * k
		for side: float in [-1.0, 1.0]:
			var x: = side * (12.0 + reach)
			draw_line(Vector2(x, -38 + i * 4), Vector2(x + side * 6.0, -38 + i * 4), Color(color, color.a * (1.0 - k)), 0.75)
