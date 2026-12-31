extends ScreenBase


func _background_art() -> String:
	return "art_title"


func _background_alpha() -> float:
	return 0.1


func _build() -> void :
	add_title("GAME_TITLE", 60)
	add_text("GAME_SUBTITLE")
	var row: = add_bottom_row()
	var play: = add_button("MENU_PLAY", func() -> void : main().call(&"show_character_select"), row)
	play.theme_type_variation = &"PrimaryButton"
	play.custom_minimum_size.x = 170
	var rest: Array[Button] = [
		add_button("MENU_SETTINGS", func() -> void : main().call(&"show_settings"), row), 
		add_button("MENU_LANGUAGE", func() -> void : main().call(&"show_language"), row), 
	]
	if not OS.has_feature("web") and not OS.has_feature("mobile"):
		rest.append(add_button("MENU_QUIT", func() -> void : get_tree().quit(), row))
	for button in rest:
		button.custom_minimum_size.x = 140
