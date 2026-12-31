class_name KidAbility
extends Node2D





const REACH: = 120.0

const BEAM_COST: = 0.5
const PLUSH_COOLDOWN: = 15.0
const HINT_TIME: = 7.0

var kid: Player

var on: = false

var cooldown: = 0.0

var marks: Array[Vector2] = []

var _beam: Node2D
var _t: = 0.0
var _hint_left: = 0.0

var _scan_from: = Vector2.INF
var _scan_facing: = 0


func _ready() -> void :
	if kid.stats.ability == CharacterStats.Ability.FLASHLIGHT:

		var layer: = CanvasLayer.new()
		layer.layer = 1
		layer.follow_viewport_enabled = true
		add_child(layer)
		_beam = Node2D.new()
		var additive: = CanvasItemMaterial.new()
		additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_beam.material = additive
		_beam.visible = false
		_beam.draw.connect(_draw_beam)
		layer.add_child(_beam)

	if not Tutorial.pending() and int(DifficultyRules.value(&"hints")) > 0:
		_hint_left = HINT_TIME
		var key: = "TUT_FLASHLIGHT" if kid.stats.ability == CharacterStats.Ability.FLASHLIGHT else "TUT_PLUSH"
		EventBus.hint_changed.emit.call_deferred(key)


func _exit_tree() -> void :
	if _hint_left > 0.0:
		EventBus.hint_changed.emit("")


func _physics_process(delta: float) -> void :
	_t += delta
	cooldown = maxf(0.0, cooldown - delta)
	if _hint_left > 0.0:
		_hint_left -= delta
		if _hint_left <= 0.0:
			EventBus.hint_changed.emit("")
	var free: = GameManager.level_running and not GameManager.is_waking()
	if _beam:
		on = free and Input.is_action_pressed(&"ability")
		_beam.visible = on
		if on:
			_light(delta)
			_beam.queue_redraw()
		elif not marks.is_empty():
			marks.clear()
			_scan_facing = 0
	elif free and Input.is_action_just_pressed(&"ability") and cooldown <= 0.0 and kid.is_on_floor():
		cooldown = PLUSH_COOLDOWN
		Plush.throw(kid.get_parent(), kid.global_position, kid.facing)



func posing() -> bool:
	return on or cooldown > PLUSH_COOLDOWN - 0.4


func _light(delta: float) -> void :
	var from: = kid.global_position
	if from != _scan_from or kid.facing != _scan_facing:
		_scan_from = from
		_scan_facing = kid.facing
		_find_marks(from)
	for node in get_tree().get_nodes_in_group(&"sleepers"):
		if not node.has_method(&"force_stir"):
			continue
		var bed: = node as Node2D
		var ahead: = (bed.global_position.x - from.x) * kid.facing
		if ahead > 0.0 and ahead <= REACH + 30.0:
			GameManager.disturb(BEAM_COST * delta, bed.global_position)



func _find_marks(from: Vector2) -> void :
	marks.clear()
	for node in get_tree().get_nodes_in_group(&"hazards"):
		var thing: = node as Node2D
		var ahead: = (thing.global_position.x - from.x) * kid.facing
		if ahead > 0.0 and ahead <= REACH and absf(thing.global_position.y - from.y) < 40.0:
			marks.append(Vector2(thing.global_position.x, from.y))
	if kid.level:
		var x: = 8.0
		while x <= REACH:
			var p: = from + Vector2(x * kid.facing, 4)
			if kid.level.get_surface_at(p) == NoiseRules.Surface.NOISY:
				marks.append(Vector2(p.x, from.y))
			x += 16.0


func _draw_beam() -> void :
	var f: = float(kid.facing)
	var o: = kid.global_position + Vector2(7.0 * f, -15.0)
	var flicker: = 0.95 + 0.05 * sin(_t * 31.0)
	_beam.draw_colored_polygon(PackedVector2Array([o, o + Vector2(REACH * f, -30), o + Vector2(REACH * f, 26)]), Color(1.0, 0.9, 0.6, 0.13 * flicker))
	_beam.draw_colored_polygon(PackedVector2Array([o, o + Vector2(REACH * 0.92 * f, -14), o + Vector2(REACH * 0.92 * f, 18)]), Color(1.0, 0.92, 0.7, 0.13 * flicker))
	_beam.draw_rect(Rect2(o.x - (4.0 if f > 0.0 else 0.0), o.y - 1.25, 4, 2.5), Color(0.5, 0.5, 0.55))
	_beam.draw_circle(o, 1.6, Color(1.0, 0.95, 0.8))
	for mark in marks:
		Fx.hazard_mark(_beam, mark + Vector2(0, 2), 8.0 + sin(_t * 8.0) * 1.5, Color(1.0, 0.75, 0.25, 0.9), 11.0)
