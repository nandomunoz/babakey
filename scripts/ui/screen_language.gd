extends ScreenBase



func _build() -> void :
	add_title("LANG_TITLE", 32)
	for code in Loc.LOCALES:
		var button: = add_button(Loc.NAMES[code], _choose.bind(code))
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func _choose(code: String) -> void :
	Loc.set_locale(code)
	main().call(&"show_title")
