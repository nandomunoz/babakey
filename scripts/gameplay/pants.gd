extends Interactable









const FILL_PER_SECOND: = 0.45
const JINGLE_UP: = 0.9
const JINGLE_DOWN: = 1.3
const SETBACK: = 0.15

const SNORE_COVER: = 0.25

var jingle: = 0.0
var _held: = false
var _shake: = 0.0
var _warned: = false


func _ready() -> void :
	super ()
	EventBus.keys_state_changed.connect( func(_s: int) -> void : _refresh_prompt())
	EventBus.player_respawned.connect(_reset)
	EventBus.level_started.connect(_reset)
	body_exited.connect( func(_b: Node2D) -> void : _reset())


func _reset() -> void :
	progress = 0.0
	jingle = 0.0
	_warned = false
	queue_redraw()


func can_interact() -> bool:
	if GameManager.is_waking():
		return false
	if GameManager.goal == GameManager.Goal.GET_KEYS:
		return GameManager.keys_state == GameManager.KeysState.IN_PANTS
	return GameManager.keys_state == GameManager.KeysState.IN_INVENTORY


func hold(delta: float, who: Player) -> bool:
	if not can_interact():
		return false
	_held = true
	progress += FILL_PER_SECOND * delta / who.stats.interact_time_mult
	jingle += JINGLE_UP * DifficultyRules.number(&"jingle") * (SNORE_COVER if NoiseSystem.is_masked() else 1.0) * delta
	if jingle >= 1.0:
		jingle = 0.3
		_shake = 0.5
		progress = maxf(0.0, progress - SETBACK)
		NoiseSystem.emit_noise(global_position, NoiseRules.Level.MEDIUM)
		AudioManager.play(&"keys")
	if not _warned and progress >= 0.5:
		_warned = true
		for sleeper in get_tree().get_nodes_in_group(&"sleepers"):
			if sleeper.has_method(&"force_stir"):
				sleeper.call(&"force_stir")
	queue_redraw()
	if progress >= 1.0:
		_reset()
		_completed(who)
		_refresh_prompt()
		return false
	return true



func cancel() -> void :
	pass


func _physics_process(delta: float) -> void :
	if not _held and jingle > 0.0:
		jingle = maxf(0.0, jingle - JINGLE_DOWN * delta)
		queue_redraw()
	_held = false
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		queue_redraw()


func _completed(_who: Player) -> void :
	var done: = false
	if GameManager.goal == GameManager.Goal.GET_KEYS:
		done = GameManager.take_keys()
	else:
		done = GameManager.return_keys()
	if done:
		NoiseSystem.emit_noise(global_position, NoiseRules.Level.LOW)


func _draw() -> void :

	var sprite: = "stand_sway_a" if GameManager.keys_state == GameManager.KeysState.IN_INVENTORY else "stand_keys"
	var sway: = sin(_shake * 40.0) * 1.5 if _shake > 0.0 else 0.0
	Art.prop(self, sprite, Vector2(sway, 8))
	if progress <= 0.0 and jingle <= 0.0:
		return

	var center: = Vector2(-4, -62)
	if NoiseSystem.is_masked():

		draw_circle(center, 11.0, Color(0.4, 0.9, 0.5, 0.28))
	draw_arc(center, 7.0, 0.0, TAU, 24, Color(1, 1, 1, 0.25), 2.0)
	draw_arc(center, 7.0, - PI / 2.0, - PI / 2.0 + TAU * progress, 24, Color.WHITE, 2.0)
	var bar: = Rect2(8, -72, 5, 20)
	draw_rect(bar, Color(0, 0, 0, 0.6))
	var color: = Color(0.4, 0.85, 0.4)
	if jingle > 0.75:
		color = Color(1.0, 0.3, 0.25)
	elif jingle > 0.45:
		color = Color(1.0, 0.75, 0.2)
	draw_rect(Rect2(bar.position.x, bar.end.y - bar.size.y * jingle, bar.size.x, bar.size.y * jingle), color)
	draw_rect(bar, Color.WHITE, false, 1.0)
	var kx: = 10.0 + (sin(jingle * 60.0) * jingle * 2.0)
	draw_circle(Vector2(kx, -77), 2.0, Color(1.0, 0.85, 0.2))
	draw_rect(Rect2(kx - 0.5, -76, 1, 3), Color(1.0, 0.85, 0.2))
