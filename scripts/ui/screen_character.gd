extends ScreenBase



func _build() -> void :
	add_title("CHAR_SELECT_TITLE", 32)
	var row: = add_grid(4, 2)
	for stats in GameManager.characters():
		var card: = VBoxContainer.new()
		card.custom_minimum_size = Vector2(140, 0)
		row.add_child(card)
		var portrait: = TextureRect.new()
		portrait.texture = Art.frame_texture(Art.kid_sheet(stats, "move"), 0)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(0, 110)
		card.add_child(portrait)
		portrait.mouse_filter = Control.MOUSE_FILTER_PASS
		var button: = add_button(stats.name_key, _choose.bind(stats), card)
		button.custom_minimum_size = Vector2(140, 36)
		var desc: = Label.new()
		desc.text = stats.desc_key if stats.available else "CHAR_COMING_SOON"
		if not stats.available:
			button.disabled = true
			button.focus_mode = Control.FOCUS_NONE
			portrait.self_modulate = Color(0.0, 0.0, 0.0, 0.6)
			desc.modulate = Color(1, 1, 1, 0.7)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.add_theme_font_size_override(&"font_size", 16)
		desc.custom_minimum_size = Vector2(140, 80)
		desc.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(desc)
		if stats.available:

			card.mouse_filter = Control.MOUSE_FILTER_STOP
			card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			card.gui_input.connect(_on_card_input.bind(button))
	add_button("MENU_BACK", func() -> void : main().call(&"show_title"))



func _on_card_input(event: InputEvent, button: Button) -> void :
	var click: = event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		button.pressed.emit()


func _choose(stats: CharacterStats) -> void :
	if not stats.available:
		return
	GameManager.character = stats
	main().call(&"show_difficulty_select")
