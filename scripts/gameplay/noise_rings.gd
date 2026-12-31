class_name NoiseRings
extends Node2D


const DURATION: = 0.45
const COLORS: = {
	NoiseRules.Level.LOW: Color(0.8, 0.9, 1.0), 
	NoiseRules.Level.MEDIUM: Color(1.0, 0.8, 0.3), 
	NoiseRules.Level.LOUD: Color(1.0, 0.35, 0.3), 
}

var _rings: Array[Dictionary] = []


func _ready() -> void :
	EventBus.noise_emitted.connect(_on_noise)


func _process(delta: float) -> void :
	if _rings.is_empty():
		return
	for ring in _rings:
		ring.t += delta
	_rings = _rings.filter( func(r: Dictionary) -> bool: return r.t < DURATION)
	queue_redraw()


func _on_noise(pos: Vector2, level: int, radius: float) -> void :
	_rings.append({"pos": to_local(pos), "level": level, "radius": radius, "t": 0.0})
	queue_redraw()


func _draw() -> void :
	for ring in _rings:
		var k: float = ring.t / DURATION
		var color: Color = COLORS[ring.level]
		color.a = 1.0 - k
		draw_arc(ring.pos, maxf(2.0, ring.radius * k), 0.0, TAU, 32, color, 1.0)
