extends ScreenBase



var _buttons: Array[Button] = []


func _build() -> void :
	add_title("DIFFICULTY_TITLE", 32)
	var row: = add_grid(3, 1)
	for i in DifficultyRules.NAMES.size():
		var card: = VBoxContainer.new()
		card.custom_minimum_size = Vector2(196, 0)
		row.add_child(card)
		var hearts: = Label.new()
		hearts.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		hearts.text = "♥".repeat(DifficultyRules.TABLE[&"hearts"][i])
		hearts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hearts.add_theme_color_override(&"font_color", Color(0.95, 0.35, 0.35))
		hearts.add_theme_font_size_override(&"font_size", 26)
		card.add_child(hearts)
		var button: = add_button(DifficultyRules.NAMES[i], _choose.bind(i), card)
		button.name = "Level%d" % i
		button.custom_minimum_size = Vector2(196, 40)
		_buttons.append(button)
		var desc: = Label.new()
		desc.text = DifficultyRules.NAMES[i] + "_DESC"
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.add_theme_font_size_override(&"font_size", 16)
		desc.custom_minimum_size = Vector2(196, 0)
		card.add_child(desc)
	var back: = add_button("MENU_BACK", func() -> void : main().call(&"show_character_select"))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER




func focus_first() -> void :
	pass


func _input(event: InputEvent) -> void :
	if get_viewport().gui_get_focus_owner() != null:
		return
	for action: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down", &"ui_focus_next", &"ui_accept"]:
		if event.is_action_pressed(action):
			_buttons[0].grab_focus()
			get_viewport().set_input_as_handled()
			return


func _choose(level: int) -> void :
	GameManager.choose_difficulty(level)
	main().call(&"show_night_select")
