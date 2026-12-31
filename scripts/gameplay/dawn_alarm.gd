class_name DawnAlarm
extends Node






@export var time_limit: = 260.0

var progress: = 0.0
var _rung: = false
var _bar: Control


func _ready() -> void :
	var layer: = CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_bar = Control.new()
	_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)

	var detail: = maxf(1.0, get_viewport().get_visible_rect().size.y / 360.0)
	_bar.scale = Vector2.ONE * detail
	_bar.position.y = 96 * detail
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_draw_bar)
	layer.add_child(_bar)
	EventBus.player_respawned.connect( func() -> void : _rung = false)


func _process(_delta: float) -> void :

	var limit: = time_limit * DifficultyRules.number(&"alarm_scale")
	_bar.visible = GameManager.level_running and limit > 0.0
	if not GameManager.level_running or GameManager.is_waking() or limit <= 0.0:
		return
	var now: = clampf(GameManager.level_time / limit, 0.0, 1.0)
	if absf(now - progress) >= 0.002 or now >= 1.0:
		progress = now
		EventBus.alarm_progress.emit(progress)
		_bar.queue_redraw()
	if progress >= 1.0 and not _rung:
		_rung = true
		AudioManager.play(&"chime", 6.0, 0.0)
		GameManager.disturb(99.0, Vector2.ZERO)



func _draw_bar() -> void :
	var w: = 120.0
	var urgent: = progress > 0.75
	var blink: = urgent and int(Time.get_ticks_msec() / 250.0) % 2 == 0
	Art.prop(_bar, "ui_stopwatch", Vector2( - w / 2.0 - 12, 9), false, Color(1.0, 0.5, 0.4) if blink else Color.WHITE, 1.6)
	_bar.draw_rect(Rect2( - w / 2.0, -4, w, 8), Color(0, 0, 0, 0.55))
	var color: = Color(1.0, 0.8, 0.35).lerp(Color(1.0, 0.3, 0.25), clampf((progress - 0.5) * 2.0, 0.0, 1.0))
	_bar.draw_rect(Rect2( - w / 2.0, -4, w * progress, 8), color)
	_bar.draw_rect(Rect2( - w / 2.0, -4, w, 8), Color.WHITE, false, 1.0)
