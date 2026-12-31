class_name Interactable
extends Area2D



@export var hold_time: = 1.5

var progress: = 0.0
var _player: Player


func _ready() -> void :
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)




func hold(delta: float, who: Player) -> bool:
	if not can_interact():
		return false
	progress += delta / (hold_time * who.stats.interact_time_mult)
	queue_redraw()
	if progress >= 1.0:
		progress = 0.0
		_completed(who)
		_refresh_prompt()
		return false
	return true


func cancel() -> void :
	if progress != 0.0:
		progress = 0.0
		queue_redraw()


func can_interact() -> bool:
	return true


func _completed(_who: Player) -> void :
	pass


func _refresh_prompt() -> void :
	EventBus.interact_prompt_changed.emit(_player != null and can_interact())
	queue_redraw()


func _on_body_entered(body: Node2D) -> void :
	if body is Player:
		_player = body
		_player.current_interactable = self
		_refresh_prompt()


func _on_body_exited(body: Node2D) -> void :
	if body == _player:
		cancel()
		if _player.current_interactable == self:
			_player.current_interactable = null
		_player = null
		_refresh_prompt()


func _draw_progress(center: Vector2) -> void :
	if progress > 0.0:
		draw_arc(center, 7.0, - PI / 2.0, - PI / 2.0 + TAU * progress, 24, Color.WHITE, 2.0)
