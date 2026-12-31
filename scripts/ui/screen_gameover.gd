extends ScreenBase



func _background_alpha() -> float:
	return 0.1


func _background_art() -> String:
	return "art_lose"


func _build() -> void :
	var title: = add_title("GAMEOVER_TITLE", 44)
	title.add_theme_color_override(&"font_color", Color(1.0, 0.45, 0.35))
	add_text("GAMEOVER_TEXT")
	var row: = add_bottom_row()
	add_button("GAMEOVER_RETRY", func() -> void : main().call(&"retry_from_checkpoint"), row)
	add_button("GAMEOVER_RESTART", func() -> void : main().call(&"start_level"), row)
	add_button("PAUSE_TO_TITLE", func() -> void : main().call(&"show_title"), row)
