extends Node



enum Mode{KEYBOARD, GAMEPAD, TOUCH}

const ANALOG_DEADZONE: = 0.15

var mode: Mode = Mode.KEYBOARD


func _enter_tree() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_actions()
	if _touch_first():
		mode = Mode.TOUCH


# En web, un portátil con pantalla táctil también dice tener táctil: manda el puntero principal.
func _touch_first() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches", true))
	return DisplayServer.is_touchscreen_available()


func _input(event: InputEvent) -> void :
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		set_mode(Mode.TOUCH)
	elif event is InputEventKey and event.pressed:
		set_mode(Mode.KEYBOARD)
	elif event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		if mode == Mode.TOUCH:
			set_mode(Mode.KEYBOARD)
	elif event is InputEventJoypadButton and event.pressed:
		set_mode(Mode.GAMEPAD)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		set_mode(Mode.GAMEPAD)



func set_mode(new_mode: Mode) -> void :
	if new_mode == mode:
		return
	mode = new_mode
	EventBus.input_mode_changed.emit(mode)



func interact_label() -> String:
	match mode:
		Mode.GAMEPAD:
			return "Y"
		_:
			return "E"


func _register_actions() -> void :
	_add(&"move_left", [_key(KEY_A), _key(KEY_LEFT), _pad(JOY_BUTTON_DPAD_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)], ANALOG_DEADZONE)
	_add(&"move_right", [_key(KEY_D), _key(KEY_RIGHT), _pad(JOY_BUTTON_DPAD_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)], ANALOG_DEADZONE)
	_add(&"move_up", [_key(KEY_W), _key(KEY_UP), _pad(JOY_BUTTON_DPAD_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)], 0.5)
	_add(&"move_down", [_key(KEY_S), _key(KEY_DOWN), _pad(JOY_BUTTON_DPAD_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)], 0.5)
	_add(&"jump", [_key(KEY_SPACE), _key(KEY_Z), _pad(JOY_BUTTON_A)])
	_add(&"run", [_key(KEY_SHIFT), _key(KEY_X), _pad(JOY_BUTTON_X)])
	_add(&"sneak", [_key(KEY_C), _pad(JOY_BUTTON_B)])
	_add(&"interact", [_key(KEY_E), _pad(JOY_BUTTON_Y)])
	_add(&"ability", [_key(KEY_Q), _pad(JOY_BUTTON_RIGHT_SHOULDER)])
	_add(&"pause", [_key(KEY_ESCAPE), _pad(JOY_BUTTON_START)])
	# Menús con mando: A acepta.
	if not InputMap.event_is_action(_pad(JOY_BUTTON_A), &"ui_accept"):
		InputMap.action_add_event(&"ui_accept", _pad(JOY_BUTTON_A))


func _add(action: StringName, events: Array, deadzone: float = 0.5) -> void :
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action, deadzone)
	for e: InputEvent in events:
		InputMap.action_add_event(action, e)


func _key(code: Key) -> InputEventKey:
	var e: = InputEventKey.new()
	e.physical_keycode = code
	return e


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var e: = InputEventJoypadButton.new()
	e.button_index = button
	return e


func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e: = InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e
