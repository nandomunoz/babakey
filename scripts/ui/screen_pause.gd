extends ScreenBase


func _background_alpha() -> float:
	return 0.75


func _build() -> void :
	add_title("PAUSE_TITLE", 32)
	add_button("PAUSE_RESUME", func() -> void : main().call(&"toggle_pause"))
	add_button("PAUSE_RESTART", func() -> void : main().call(&"start_level"))
	add_button("MENU_SETTINGS", func() -> void : main().call(&"show_settings"))
	add_button("PAUSE_TO_TITLE", func() -> void : main().call(&"show_title"))
