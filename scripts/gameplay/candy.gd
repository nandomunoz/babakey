extends Area2D




var _t: = 0.0
var _flying: = false
var _from: = Vector2.ZERO
var _to: = Vector2.ZERO
var _k: = 0.0


func _ready() -> void :
	collision_layer = 0
	collision_mask = 2
	_t = position.x * 0.05
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void :
	_t += delta
	if _flying:

		_k = minf(1.0, _k + delta * 1.6)
		global_position = _from.lerp(_to, _k) + Vector2(0, -40.0 * sin(_k * PI))
		if _k >= 1.0:
			GameManager.count_sheep()
			queue_free()
	queue_redraw()


func _on_body_entered(body: Node2D) -> void :
	if body is Player and not _flying:
		_flying = true
		_from = global_position
		_to = global_position
		for sleeper in get_tree().get_nodes_in_group(&"sleepers"):
			if sleeper.has_method(&"force_stir"):
				_to = (sleeper as Node2D).global_position + Vector2(0, -24)
		set_deferred(&"monitoring", false)
		AudioManager.play(&"candy")
		Fx.sparkle(get_parent(), position)


func _draw() -> void :
	var bob: = 0.0 if _flying else sin(_t * 2.5) * 1.5
	Art.prop(self, "sheep_jump" if _flying else "sheep", Vector2(0, 6 + bob), _flying and _to.x < _from.x)
