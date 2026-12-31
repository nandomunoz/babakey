class_name WebQuality
extends Node

# Solo web: si el juego no llega a MIN_FPS durante dos mediciones seguidas, baja un nivel de
# calidad y lo recuerda. 0 = completa, 1 = pantalla a media resolución, 2 = además, mundo x1.

const MIN_FPS: = 50.0
const WINDOW: = 2.5
const WARMUP: = 2.0
const MAX_LEVEL: = 2

signal changed

var level: = 0
var _time: = 0.0
var _frames: = 0
var _slow: = 0
var _warmup: = WARMUP


func _ready() -> void:
	level = clampi(int(SaveManager.get_value("settings", "web_quality", 0)), 0, MAX_LEVEL)
	_apply()


func world_detail() -> float:
	return 1.0 if level >= 2 else 2.0


func skip() -> void:
	_warmup = WARMUP
	_time = 0.0
	_frames = 0
	_slow = 0


func measure(delta: float) -> void:
	if level >= MAX_LEVEL:
		return
	if delta > 0.5:
		skip()
		return
	if _warmup > 0.0:
		_warmup -= delta
		return
	_time += delta
	_frames += 1
	if _time < WINDOW:
		return
	_slow = _slow + 1 if _frames / _time < MIN_FPS else 0
	_time = 0.0
	_frames = 0
	if _slow >= 2:
		level += 1
		SaveManager.set_value("settings", "web_quality", level)
		skip()
		_apply()


func _apply() -> void:
	JavaScriptBridge.eval("window.babakeyLowRes && babakeyLowRes(%s)" % ("true" if level >= 1 else "false"), true)
	changed.emit()
