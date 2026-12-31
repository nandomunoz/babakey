extends ScreenBase



var _buttons: Array[Button] = []


func _build() -> void :
	add_title("NIGHTS_TITLE", 32)
	var grid: = add_grid(2, 1)
	var done: = int(SaveManager.get_value("progress", "nights_done", 0))
	for i in (main().get_script() as GDScript).get_script_constant_map()["NIGHTS"].size():
		var button: = add_button("", func() -> void : main().call(&"start_night", i), grid)
		button.name = "Night%d" % i
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.custom_minimum_size = Vector2(280, 40)
		button.add_theme_font_size_override(&"font_size", 20)
		if done & (1 << i):
			button.icon = Art.prop_texture("ui_star")
			button.expand_icon = true
		_buttons.append(button)
	_fill()
	var back: = add_button("MENU_BACK", func() -> void : main().call(&"show_difficulty_select"))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED and not _buttons.is_empty():
		_fill()


func _fill() -> void :
	for i in _buttons.size():
		_buttons[i].text = main().call(&"night_title", i)
