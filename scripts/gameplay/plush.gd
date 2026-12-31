class_name Plush
extends Node2D




const FLY_TIME: = 0.45
const THROW_DISTANCE: = 90.0
const DISTRACT_TIME: = 5.0

const DOG_RADIUS: = 70.0


var active: = false

var stay: = false

var _from: = Vector2.ZERO
var _to: = Vector2.ZERO
var _k: = 0.0
var _left: = DISTRACT_TIME



static func throw(parent: Node, from: Vector2, facing: int, distance: float = THROW_DISTANCE) -> Plush:
	var plush: = Plush.new()
	plush.name = "Plush"
	plush._from = from + Vector2(6.0 * facing, -16.0)
	plush._to = from + Vector2(distance * facing, 0.0)
	parent.add_child(plush)
	plush.global_position = plush._from
	return plush



static func nearest(tree: SceneTree, pos: Vector2, radius: float) -> Plush:
	var best: Plush = null
	for node in tree.get_nodes_in_group(&"distractions"):
		var plush: = node as Plush
		if plush == null or not plush.active:
			continue
		var d: = absf(plush.global_position.x - pos.x)
		if d <= radius and (best == null or d < absf(best.global_position.x - pos.x)):
			best = plush
	return best


func _ready() -> void :
	add_to_group(&"distractions")
	z_index = 4
	EventBus.player_respawned.connect(queue_free)


func _physics_process(delta: float) -> void :
	if not active:
		_k = minf(1.0, _k + delta / FLY_TIME)
		global_position = _from.lerp(_to, _k) + Vector2(0, -26.0 * sin(_k * PI))
		rotation = _k * TAU * (1.0 if _to.x > _from.x else -1.0)
		if _k >= 1.0:
			active = true
			rotation = 0.0
			AudioManager.play(&"land_soft", -8.0)
	else:
		if not stay:
			_left -= delta
		if _left <= 0.0:
			queue_free()
	queue_redraw()


func _draw() -> void :
	Art.prop(self, "plush" if active else "plush_fly", Vector2.ZERO, _to.x < _from.x, Color(1, 1, 1, clampf(_left / 0.5, 0.0, 1.0)))
