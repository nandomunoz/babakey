class_name NightLight
extends Node2D






const NIGHT: = Color(0.46, 0.48, 0.7)
const DAWN: = Color(0.96, 0.84, 0.8)

const EARLY: = Color(0.6, 0.56, 0.72)
const AWAKE: = Color(1.0, 0.97, 0.9)
const WARM: = Color(1.0, 0.72, 0.35)
const MOON: = Color(0.45, 0.6, 1.0)

static var _glow: GradientTexture2D

var level: LevelBase
var _modulate: CanvasModulate
var _layer: CanvasLayer
var _kid: Sprite2D
var _ceiling: Array[Sprite2D] = []
var _nightlights: Array = []
var _fade: Tween
var _t: = 0.0


func _ready() -> void :
	_modulate = CanvasModulate.new()
	add_child(_modulate)

	_layer = CanvasLayer.new()
	_layer.layer = 1
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	var dawn: = level.goal == GameManager.Goal.RETURN_KEYS
	for child in level.get_node("Objects").get_children():
		var kind: = String(child.name).rstrip("0123456789")
		var at: Vector2 = (child as Node2D).position
		match kind:
			"Nightstand":
				_add(at + Vector2(0, -22), WARM, 1.5, 0.5)
			"Father":
				_add(at + Vector2(-20, -16), WARM, 1.1, 0.16)
			"Checkpoint":
				_nightlights.append([child, _add(at + Vector2(0, 2), WARM, 0.9, 0.0)])
	var backdrop: = level.get_node_or_null("Backdrop")
	if backdrop:
		for deco: Dictionary in backdrop.get(&"decos"):
			var at: = Vector2(deco["x"], deco["y"])
			if deco["type"] == "window":

				var beam: = _add(at + Vector2(14, 44), Color(1.0, 0.7, 0.5) if dawn else MOON, 1.7, 0.4 if dawn else 0.3)
				beam.scale = Vector2(1.1, 2.3)
				beam.rotation = -0.35
			elif deco["type"] == "lamp":
				_ceiling.append(_add(Vector2(at.x, 44), Color(1.0, 0.9, 0.7), 3.2, 0.0))
	_kid = _add(Vector2.ZERO, Color(0.7, 0.8, 1.0), 0.8, 0.12)
	EventBus.father_woke.connect(_on_woke)
	EventBus.alarm_progress.connect( func(k: float) -> void :
		if not GameManager.is_waking():
			_modulate.color = EARLY.lerp(DAWN, k))
	EventBus.player_respawned.connect(_reset)
	EventBus.level_started.connect(_reset)
	_reset()


func _process(delta: float) -> void :
	_t += delta
	if level.player:
		_kid.position = level.player.position + Vector2(0, -14)
	for pair: Array in _nightlights:
		var on: = bool((pair[0] as Node).get(&"_lit"))
		var glow: Sprite2D = pair[1]

		glow.modulate.a = move_toward(glow.modulate.a, (0.34 + sin(_t * 2.0) * 0.04) if on else 0.0, delta)


func _reset() -> void :
	if _fade:
		_fade.kill()
	_modulate.color = EARLY if level.goal == GameManager.Goal.RETURN_KEYS else NIGHT
	for lamp in _ceiling:
		lamp.modulate.a = 0.0



func _on_woke() -> void :
	if _fade:
		_fade.kill()
	_fade = create_tween().set_parallel()
	_fade.tween_property(_modulate, ^"color", AWAKE, 0.25).set_delay(0.3)
	for lamp in _ceiling:
		_fade.tween_property(lamp, ^"modulate:a", 0.22, 0.25).set_delay(0.3)


func _add(at: Vector2, color: Color, size: float, alpha: float) -> Sprite2D:
	if _glow == null:
		var gradient: = Gradient.new()
		gradient.set_color(0, Color.WHITE)
		gradient.set_color(1, Color(1, 1, 1, 0))
		gradient.add_point(0.45, Color(1, 1, 1, 0.35))
		_glow = GradientTexture2D.new()
		_glow.gradient = gradient
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 64
		_glow.height = 64
	var sprite: = Sprite2D.new()
	sprite.texture = _glow
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var additive: = CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = additive
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	sprite.modulate = Color(color, alpha)
	_layer.add_child(sprite)
	return sprite
