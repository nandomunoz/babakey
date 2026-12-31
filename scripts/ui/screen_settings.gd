extends ScreenBase



const VOLUMES: = [[&"Music", "SETTINGS_MUSIC"], [&"Sfx", "SETTINGS_SFX"], [&"Voices", "SETTINGS_VOICES"]]


var _fullscreen: Button
var _difficulty: Button


func _background_art() -> String:
	return "" if _in_game() else "art_title"


func _background_alpha() -> float:
	return 0.75


func _build() -> void :
	add_title("MENU_SETTINGS", 36)
	var grid: = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 16)
	grid.add_theme_constant_override(&"v_separation", 10)
	box.add_child(grid)
	for row: Array in VOLUMES:
		var bus: StringName = row[0]
		var label: = Label.new()
		label.text = row[1]
		label.theme_type_variation = &"SubtitleLabel"
		grid.add_child(label)
		var slider: = HSlider.new()
		slider.name = String(bus)
		slider.max_value = 1.0
		slider.step = 0.1
		slider.value = AudioManager.volume(bus)
		slider.custom_minimum_size = Vector2(240, 28)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_on_volume.bind(bus))

		slider.focus_entered.connect(label.add_theme_color_override.bind(&"font_color", Color(1.0, 0.86, 0.5)))
		slider.focus_exited.connect(label.remove_theme_color_override.bind(&"font_color"))
		grid.add_child(slider)
	var gap: = Control.new()
	gap.custom_minimum_size.y = 6
	box.add_child(gap)


	if not _in_game():
		_difficulty = add_button("", _next_difficulty)
		_difficulty.name = "Difficulty"
		_difficulty.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_difficulty.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if Fullscreen.supported():
		_fullscreen = add_button("", _toggle_fullscreen)
		_fullscreen.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_fullscreen.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# El cambio llega después del clic (o con Esc / atrás): se refresca al cambiar el tamaño.
	resized.connect(_fill)
	_fill()
	var controls: = add_button("CTRL_TITLE", func() -> void : main().call(&"show_controls"))
	controls.name = "Controls"
	controls.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var back: = add_button("MENU_BACK", func() -> void : main().call(&"close_settings"))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_fill()



func _on_volume(value: float, bus: StringName) -> void :
	AudioManager.set_volume(bus, value)
	if bus == &"Sfx":
		AudioManager.play(&"click")
	elif bus == &"Voices":
		AudioManager.say_dad(&"sheep", -7.0)


func _toggle_fullscreen() -> void :
	Fullscreen.set_enabled(not Fullscreen.is_on())
	_fill()


func _next_difficulty() -> void :
	GameManager.choose_difficulty((int(GameManager.difficulty) + 1) % DifficultyRules.NAMES.size())
	_fill()


func _fill() -> void :
	if _difficulty:
		var hearts: = int(DifficultyRules.value(&"hearts"))
		_difficulty.text = tr("SETTINGS_DIFFICULTY").format({"level": tr(DifficultyRules.NAMES[GameManager.difficulty]), "hearts": hearts})
	if _fullscreen:
		var state: = "SETTINGS_ON" if Fullscreen.is_on() else "SETTINGS_OFF"
		_fullscreen.text = tr("SETTINGS_FULLSCREEN").format({"state": tr(state)})
