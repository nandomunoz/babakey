extends ScreenBase





const ROWS: = [
	["CTRL_MOVE", "← →  ·  A D", "CTRL_PAD_MOVE", "CTRL_TOUCH_MOVE"], 
	["CTRL_SNEAK", "C", "B", "CTRL_TOUCH_SNEAK"], 
	["CTRL_RUN", "Shift  ·  X", "X", "CTRL_TOUCH_RUN"], 
	["CTRL_JUMP", "KEY_SPACE", "A", "CTRL_TOUCH_JUMP"], 
	["CTRL_CROUCH", "↓  ·  S", "CTRL_PAD_CROUCH", "CTRL_TOUCH_CROUCH"], 
	["CTRL_INTERACT", "E", "Y", "CTRL_TOUCH_INTERACT"], 
	["CTRL_ABILITY", "Q", "RB", "CTRL_TOUCH_ABILITY"], 
	["CTRL_PAUSE", "Esc", "Start", "CTRL_TOUCH_PAUSE"], 
]

var _values: Array[Label] = []


func _background_art() -> String:
	return "" if _in_game() else "art_title"


func _background_alpha() -> float:
	return 0.8


func _build() -> void :
	add_title("CTRL_TITLE", 32)
	var grid: = add_grid(2, 2)
	grid.add_theme_constant_override(&"h_separation", 20)
	grid.add_theme_constant_override(&"v_separation", 2)
	for row: Array in ROWS:
		var action: = Label.new()
		action.text = row[0]
		action.theme_type_variation = &"SubtitleLabel"
		action.add_theme_font_size_override(&"font_size", 20)
		grid.add_child(action)
		var value: = Label.new()
		value.theme_type_variation = &"SubtitleLabel"
		value.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		value.add_theme_font_size_override(&"font_size", 20)
		value.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.5))
		grid.add_child(value)
		_values.append(value)
	var tip: = add_text("CTRL_TIP")
	tip.add_theme_font_size_override(&"font_size", 16)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size.x = 300
	if not _in_game():
		var howto: = add_button("HOWTO_TITLE", func() -> void : main().call(&"show_howto", Callable(main(), &"show_controls")))
		howto.name = "HowTo"
		howto.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var back: = add_button("MENU_BACK", func() -> void : main().call(&"show_settings"))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	EventBus.input_mode_changed.connect( func(_m: int) -> void : _fill())
	_fill()


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED and not _values.is_empty():
		_fill()


func _fill() -> void :
	var column: = 1 + int(InputSetup.mode)
	for i in ROWS.size():
		var text: String = ROWS[i][column]
		_values[i].text = tr(text) if text.begins_with("CTRL_") or text.begins_with("KEY_") else text
