extends Node








const RADIUS: = {
	NoiseRules.Level.LOW: 24.0, 
	NoiseRules.Level.MEDIUM: 56.0, 
	NoiseRules.Level.LOUD: 104.0, 
}
const LOUD_COST: = 1.0
const MEDIUM_COST: = 0.6
const LOW_COST: = 0.1

const FALLOFF: = 2.5

const GRACE_TIME: = 1.0

var _mask_left: = 0.0
var _grace_left: = 0.0
var _light_left: = 0.0


func _physics_process(delta: float) -> void :
	_mask_left = maxf(0.0, _mask_left - delta)
	_grace_left = maxf(0.0, _grace_left - delta)
	_light_left = maxf(0.0, _light_left - delta)


func reset() -> void :
	_mask_left = 0.0
	_grace_left = 0.0
	_light_left = 0.0



func mask(seconds: float) -> void :
	_mask_left = maxf(_mask_left, seconds)


func is_masked() -> bool:
	return _mask_left > 0.0



func set_light_sleep(seconds: float) -> void :
	_light_left = maxf(_light_left, seconds)


func is_light_sleep() -> bool:
	return _light_left > 0.0



func emit_noise(pos: Vector2, level: int) -> int:
	if is_masked():
		level -= 1
	if level <= NoiseRules.Level.NONE:
		return NoiseRules.Level.NONE
	EventBus.noise_emitted.emit(pos, level, RADIUS[level])
	var cost: = 0.0
	var light: = is_light_sleep()
	if level >= NoiseRules.Level.LOUD:
		if _grace_left <= 0.0:
			_grace_left = GRACE_TIME
			cost = LOUD_COST
	elif level == NoiseRules.Level.MEDIUM:
		var near: = nearness(pos)
		cost = MEDIUM_COST * 2.0 * maxf(near, 0.5) if light else MEDIUM_COST * near
	elif light or nearness(pos) >= 1.0:
		cost = LOW_COST
	if cost > 0.0:
		GameManager.disturb(cost, pos)
	return level



func nearness(pos: Vector2) -> float:
	var best: = 0.0
	for node in get_tree().get_nodes_in_group(&"sleepers"):
		var sleeper: = node as Node2D
		if sleeper == null:
			continue
		var radius: = float(sleeper.get(&"hearing_radius"))
		var distance: = sleeper.global_position.distance_to(pos)
		var value: = 1.0
		if distance > radius:
			value = clampf(1.0 - (distance - radius) / (radius * (FALLOFF - 1.0)), 0.0, 1.0)
		best = maxf(best, value)
	return best
