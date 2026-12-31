extends ScreenBase




var result: Dictionary = {}
var party: WinParty
var _lines: Array[Label] = []
var _art: TextureRect
var _title: Label

var _count: = 0.0
var _t: = 0.0



static func stars(res: Dictionary) -> int:
	var lost: = int(res.get("zzz_lost", 0))
	if lost == 0 and int(res.get("candies", 0)) >= 3:
		return 3
	return 2 if lost <= 1 else 1


func _background_alpha() -> float:
	return 0.12


func _background_art() -> String:
	return "art_win"


func _build() -> void :
	_art = get_child(0) as TextureRect
	party = WinParty.new()
	party.sheep = int(result.get("candies", 0))
	party.stats = GameManager.character
	add_child(party)
	move_child(party, _margin.get_index())

	_title = add_title("RESULT_TITLE", 36)
	_drop_in(_title, 0.1)
	var earned: = stars(result)
	var star_row: = HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(star_row)
	for i in 3:
		var star: = TextureRect.new()
		star.texture = Art.prop_texture("ui_star")
		star.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.custom_minimum_size = Vector2(48, 48)
		star.pivot_offset = Vector2(24, 24)
		star_row.add_child(star)
		if i < earned:

			star.scale = Vector2.ZERO
			star.rotation = - PI
			var pop: = create_tween()
			pop.tween_interval(0.9 + i * 0.4)
			pop.tween_callback(_star_lands.bind(star, i))
			pop.tween_property(star, ^"scale", Vector2.ONE * 1.5, 0.16)
			pop.parallel().tween_property(star, ^"rotation", 0.0, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pop.tween_property(star, ^"scale", Vector2.ONE, 0.12)

			pop.tween_callback(_throb.bind(star, i))
		else:
			star.self_modulate = Color(0.1, 0.1, 0.15, 0.55)

	var rank: = add_text("RESULT_RANK_%d" % earned)
	rank.add_theme_color_override(&"font_color", Color(1.0, 0.85, 0.35))
	rank.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08))
	rank.add_theme_constant_override(&"outline_size", 6)
	rank.add_theme_font_size_override(&"font_size", 22)
	_drop_in(rank, 1.1 + earned * 0.4)

	var row: = add_bottom_row()

	for i in 3:
		var line: = add_text("")
		line.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08))
		line.add_theme_constant_override(&"outline_size", 6)
		box.move_child(line, row.get_index())
		line.modulate.a = 0.0
		create_tween().tween_property(line, ^"modulate:a", 1.0, 0.3).set_delay(1.4 + i * 0.25)
		_lines.append(line)
	if main() and main().call(&"has_next_night"):
		var next: = add_button("RESULT_NEXT_NIGHT", func() -> void : main().call(&"start_night", int(main().get(&"night")) + 1), row)
		next.theme_type_variation = &"PrimaryButton"
	add_button("RESULT_RETRY", func() -> void : main().call(&"start_night", int(main().get(&"night"))), row)
	add_button("PAUSE_TO_TITLE", func() -> void : main().call(&"show_title"), row)

	row.modulate.a = 0.0
	create_tween().tween_property(row, ^"modulate:a", 1.0, 0.5).set_delay(0.6)
	create_tween().tween_method(_count_to, 0.0, 1.0, 1.4).set_delay(1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_fill()


func _process(delta: float) -> void :
	_t += delta
	if _art:

		var settle: = 1.0 - clampf(_t / 2.5, 0.0, 1.0)
		_art.pivot_offset = _art.size * 0.5
		_art.scale = Vector2.ONE * (1.03 + 0.1 * settle * settle + 0.008 * sin(_t * 0.8))
	if _title:
		_title.pivot_offset = _title.size * 0.5
		_title.rotation = sin(_t * 2.0) * 0.02


func _count_to(value: float) -> void :
	_count = value
	_fill()



func _drop_in(control: Control, delay: float) -> void :
	control.modulate.a = 0.0
	control.scale = Vector2.ONE * 2.2
	var tween: = create_tween()
	tween.tween_interval(delay)
	tween.tween_callback( func() -> void : control.pivot_offset = control.size * 0.5)
	tween.tween_property(control, ^"modulate:a", 1.0, 0.12)
	tween.parallel().tween_property(control, ^"scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _star_lands(star: Control, index: int) -> void :
	AudioManager.play(&"chime", -2.0 + index * 2.0, 0.0)
	party.burst(star.get_global_rect().get_center())


func _throb(star: Control, index: int) -> void :
	var tween: = create_tween().set_loops()
	tween.tween_interval(index * 0.2)
	tween.tween_property(star, ^"scale", Vector2.ONE * 1.12, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_property(star, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.6 - index * 0.2)


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED and not _lines.is_empty():
		_fill()


func _fill() -> void :
	_lines[0].text = tr("RESULT_ZZZ_LOST").format({"count": roundi(float(result.get("zzz_lost", 0)) * _count)})
	_lines[1].text = tr("RESULT_TIME").format({"time": Loc.format_time(float(result.get("time", 0.0)) * _count)})
	_lines[2].text = tr("RESULT_CANDIES").format({"count": roundi(float(result.get("candies", 0)) * _count)})
