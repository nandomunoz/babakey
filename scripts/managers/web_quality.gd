class_name WebQuality
extends Node

# Solo web: si el juego no llega a MIN_FPS durante dos mediciones seguidas, pasa a
# media resolución y lo recuerda.

const MIN_FPS: = 50.0
const WINDOW: = 2.5
const WARMUP: = 2.0

var low: = false
var _time: = 0.0
var _frames: = 0
var _slow: = 0
var _warmup: = WARMUP


func _ready() -> void:
	low = bool(SaveManager.get_value("settings", "web_low_res", false))
	_apply()


func skip() -> void:
	_warmup = WARMUP
	_time = 0.0
	_frames = 0
	_slow = 0


func measure(delta: float) -> void:
	if low:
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
		low = true
		SaveManager.set_value("settings", "web_low_res", low)
		_apply()


func _apply() -> void:
	JavaScriptBridge.eval("window.babakeyLowRes && babakeyLowRes(%s)" % ("true" if low else "false"), true)
