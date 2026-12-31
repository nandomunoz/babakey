extends Control



var _zzz: ZzzMeter
var _objective: Label
var _status: Label
var _key_count: Label
var _warning: Control
var _keys: Control
var _candies: Label
var _prompt: Label
var _message: Label
var _prompt_shown: = false
var _hint: Label
var _hint_key: = ""


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var warning: Control = (load("res://scripts/ui/sleep_warning.gd") as GDScript).new()
	add_child(warning)
	_warning = warning

	var margin: = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	SafeArea.keep(margin, [8, 4, 8, 6])

	var column: = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)

	var bar: = HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_constant_override(&"separation", 10)
	column.add_child(bar)

	_zzz = ZzzMeter.new()
	bar.add_child(_zzz)
	_keys = (load("res://scripts/ui/key_icon.gd") as GDScript).new()
	bar.add_child(_keys)
	_key_count = Label.new()
	_key_count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	bar.add_child(_key_count)
	var eye: Control = (load("res://scripts/ui/sleep_eye.gd") as GDScript).new()
	eye.set(&"source", warning)
	bar.add_child(eye)

	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_status.add_theme_constant_override(&"outline_size", 4)
	bar.add_child(_status)
	var noise_label: = Label.new()
	noise_label.text = "HUD_NOISE"
	noise_label.add_theme_font_size_override(&"font_size", 16)
	bar.add_child(noise_label)
	bar.add_child((load("res://scripts/ui/noise_bar.gd") as GDScript).new())
	_objective = Label.new()
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective.add_theme_font_size_override(&"font_size", 18)
	_objective.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_objective.add_theme_constant_override(&"outline_size", 4)
	column.add_child(_objective)

	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override(&"font_size", 20)
	_hint.add_theme_color_override(&"font_color", Color(1.0, 0.92, 0.6))
	_hint.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_hint.add_theme_constant_override(&"outline_size", 6)
	_hint.visible = false
	column.add_child(_hint)
	EventBus.hint_changed.connect( func(key: String) -> void : _hint_key = key;_refresh())
	var sheep: = TextureRect.new()
	sheep.texture = Art.prop_texture("ui_sheep")
	sheep.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheep.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sheep.custom_minimum_size = Vector2(24, 24)
	bar.add_child(sheep)
	_candies = Label.new()
	_candies.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	bar.add_child(_candies)

	_message = Label.new()
	_message.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_message.add_theme_font_size_override(&"font_size", 36)
	_message.add_theme_color_override(&"font_color", Color(1.0, 0.5, 0.35))
	_message.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_message.add_theme_constant_override(&"outline_size", 8)
	_message.text = "HUD_FATHER_WAKES"
	_message.visible = false
	column.add_child(_message)

	_prompt = Label.new()
	_prompt.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override(&"outline_size", 5)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.visible = false
	column.add_child(_prompt)

	EventBus.sleep_changed.connect( func(sleep: float, maximum: int) -> void : _zzz.set_values(sleep, maximum))
	EventBus.keys_state_changed.connect( func(_s: int) -> void : _refresh())
	EventBus.candies_changed.connect( func(count: int) -> void : _candies.text = str(count))
	EventBus.interact_prompt_changed.connect(_on_prompt)
	EventBus.input_mode_changed.connect( func(_m: int) -> void : _refresh())
	EventBus.father_woke.connect( func() -> void : _message.text = "HUD_FATHER_WAKES";_message.visible = true;_refresh())
	EventBus.player_caught.connect( func() -> void : _message.text = "HUD_SCOLD")
	EventBus.game_over.connect( func() -> void : _message.visible = false)
	EventBus.player_respawned.connect( func() -> void : _message.visible = false)
	EventBus.level_started.connect( func() -> void : _message.visible = false;_on_prompt(false))
	_zzz.set_values(GameManager.sleep, GameManager.max_zzz)
	_candies.text = str(GameManager.candies)
	_refresh()


func _process(_delta: float) -> void :

	var state: Array = _warning.call(&"eye_state")
	var open: float = state[0]
	var key: = "HUD_FATHER_ASLEEP"
	if open >= 1.0:
		key = "HUD_FATHER_AWAKE"
	elif open >= 0.5:
		key = "HUD_FATHER_ALMOST"
	elif open >= 0.2:
		key = "HUD_FATHER_STIRRING"
	if _status.text != key:
		_status.text = key
	_status.add_theme_color_override(&"font_color", Color(0.45, 0.85, 0.45) if open < 0.2 else state[1])


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED and _objective:
		_refresh()


func _on_prompt(shown: bool) -> void :
	_prompt_shown = shown
	_refresh()


func _refresh() -> void :
	var has_keys: = GameManager.keys_state == GameManager.KeysState.IN_INVENTORY
	_keys.set(&"has_key", has_keys)

	var done: = 0
	if GameManager.goal == GameManager.Goal.GET_KEYS:
		done = 1 if has_keys else 0
	else:
		done = 2 if GameManager.keys_state == GameManager.KeysState.RETURNED else 1
	_key_count.text = "%d/2" % done
	if GameManager.goal_reached():
		_objective.text = "HUD_OBJECTIVE_EXIT"
	elif GameManager.goal == GameManager.Goal.GET_KEYS:
		_objective.text = "HUD_OBJECTIVE_GET_KEYS"
	else:
		_objective.text = "HUD_OBJECTIVE_RETURN_KEYS"
	_prompt.visible = _prompt_shown and not GameManager.is_waking()

	_hint.visible = _hint_key != "" and not _prompt.visible and ( not GameManager.is_waking() or _hint_key == "TUT_TRIP")
	if _hint_key != "":
		var touch: = InputSetup.mode == InputSetup.Mode.TOUCH
		var pad: = InputSetup.mode == InputSetup.Mode.GAMEPAD
		var key: = _hint_key + "_TOUCH" if touch and _hint_key != "TUT_FREEZE" else _hint_key
		_hint.text = tr(key).format({"sneak": "B" if pad else "C", "jump": "A" if pad else tr("KEY_SPACE"), "ability": "RB" if pad else "Q"})
	if InputSetup.mode == InputSetup.Mode.TOUCH:
		_prompt.text = tr("HUD_PROMPT_HOLD_TOUCH")
	else:
		_prompt.text = tr("HUD_PROMPT_HOLD").format({"input": InputSetup.interact_label()})
