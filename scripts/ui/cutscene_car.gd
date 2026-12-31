extends Control






signal finished

const PARTS: = [4.5, 5.0, 4.5]




const VIDEO: = "res://assets/video/coche.ogv"
const CAPTIONS: = ["CUT_CAR_1", "CUT_CAR_2", "CUT_CAR_3"]
const W: = 320.0
const H: = 180.0

const DOOR_X: = 233.0
const SIDEWALK_Y: = 136.0
const ROAD_Y: = 150.0

var _t: = 0.0
var _done: = false
var _caption: Label
var _video: VideoStreamPlayer
var _part: = -1

var _spare: = Vector2.ZERO


func _init() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_video = _make_video()
	var margin: = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	SafeArea.keep(margin, [12, 12, 12, 12])
	var column: = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	var top: = HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(top)
	var skip: = Button.new()
	skip.text = "CUT_SKIP"
	skip.pressed.connect(_finish)
	top.add_child(skip)
	var spacer: = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(spacer)
	_caption = Label.new()
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.add_theme_font_size_override(&"font_size", 26)
	_caption.add_theme_color_override(&"font_outline_color", Color(0, 0, 0))
	_caption.add_theme_constant_override(&"outline_size", 6)
	column.add_child(_caption)
	AudioManager.play(&"door")

	AudioManager.play_music(&"coche")
	if InputSetup.mode != InputSetup.Mode.TOUCH:
		skip.grab_focus.call_deferred()


func _process(delta: float) -> void :
	_t += delta
	var part: = _current_part()
	if part != _part and part < CAPTIONS.size():
		_part = part
		_caption.text = CAPTIONS[part]
		if _video:
			_video.visible = part == 1
			if part == 1:
				_video.play()
			else:
				_video.stop()
		if part == 1:
			AudioManager.play(&"keys")
			AudioManager.say_kid(&"car", -2.0)
		elif part == 2:
			AudioManager.play_music(&"vuelta")
	if _t >= PARTS[0] + PARTS[1] + PARTS[2]:
		_finish()
	queue_redraw()




func _make_video() -> VideoStreamPlayer:
	if not ResourceLoader.exists(VIDEO):
		return null
	var frame: = AspectRatioContainer.new()
	frame.ratio = 16.0 / 9.0
	frame.stretch_mode = AspectRatioContainer.STRETCH_COVER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var player: = VideoStreamPlayer.new()
	player.stream = load(VIDEO)
	player.expand = true
	player.visible = false
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame.add_child(player)
	return player


func _finish() -> void :
	if not _done:
		_done = true
		finished.emit()


func _current_part() -> int:
	if _t < PARTS[0]:
		return 0
	if _t < PARTS[0] + PARTS[1]:
		return 1
	return 2



func _k() -> float:
	var start: = 0.0
	var part: = _current_part()
	for i in part:
		start += PARTS[i]
	return clampf((_t - start) / PARTS[part], 0.0, 1.0)


func _draw() -> void :

	var part: = _current_part()
	var s: = maxf(size.x / W, size.y / H)
	_spare = ((size / s - Vector2(W, H)) / 2.0).max(Vector2.ZERO)
	draw_set_transform(Vector2((size.x - W * s) / 2.0, (size.y - H * s) / 2.0), 0.0, Vector2(s, s))
	var k: = _k()
	if part == 1 and _video:
		draw_rect(Rect2( - _spare, Vector2(W, H) + _spare * 2.0), Color.BLACK)
	elif part == 1:
		_drive(k)
	else:
		_street(part, k)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)





func _street(part: int, k: float) -> void :
	draw_texture_rect(Art.background("art_street_night" if part == 0 else "art_street_dawn"), Rect2(0, 0, W, H), false)
	var car_x: = 70.0
	var kid_x: = 0.0
	var kid_visible: = true
	if part == 0:
		kid_x = lerpf(DOOR_X, 104.0, clampf(k / 0.8, 0.0, 1.0))
		kid_visible = k < 0.8
	else:
		car_x = lerpf(-90.0 - _spare.x, 70.0, clampf(k / 0.45, 0.0, 1.0))
		kid_x = lerpf(104.0, DOOR_X, clampf((k - 0.5) / 0.45, 0.0, 1.0))
		kid_visible = k > 0.5 and k < 0.95
	if kid_visible:
		_kid(kid_x, SIDEWALK_Y, int(_t * 8.0) % 4, part == 0)
	_car(car_x, ROAD_Y, part == 0 and k > 0.85 or part == 2 and k < 0.45, not kid_visible and (part == 0 or k <= 0.5))



func _drive(k: float) -> void :
	var zoom: = 1.18
	var area: = Vector2(W, H) * zoom
	var room: = area - Vector2(W, H)
	var bounce: = sin(_t * 14.0) * 0.4
	var corner: = Vector2( - room.x * k, - room.y * 0.7 + bounce)
	draw_texture_rect(Art.background("art_car"), Rect2(corner, area), false, Color.WHITE.lerp(Color(1.0, 0.86, 0.8), k))


func _car(x: float, y: float, lights: bool, driver: bool) -> void :
	if lights:
		draw_colored_polygon(PackedVector2Array([Vector2(x + 84, y - 14), Vector2(x + 170, y - 24), Vector2(x + 170, y)]), Color(1.0, 0.95, 0.6, 0.25))
	var foot: = Vector2(x + 34, y + 6)
	Art.prop(self, "car", foot)
	if not driver:

		var pane: = PackedVector2Array()
		for p: Vector2 in [Vector2(785, 80), Vector2(930, 80), Vector2(985, 102), Vector2(1040, 185), Vector2(1045, 228), Vector2(795, 228)]:
			pane.append(foot + Vector2((p.x - 45.0) / 1538.0 - 0.5, (p.y - 588.0) / 1538.0) * 104.0)
		draw_colored_polygon(pane, Color(0.14, 0.16, 0.22))


func _kid(x: float, y: float, step: int, left: bool) -> void :
	var sheet: = Art.kid_sheet(GameManager.character, "move")
	Art.frame(self, sheet, 2 + step, Vector2(x, y + 2), left, Color.WHITE, 1.1)

	if int(_t * 6.0) % 2 == 0:
		draw_rect(Rect2(x + (-8 if left else 7), y - 12, 1, 1), Color(1, 1, 0.8))
