extends Node




const STAGES: Array[String] = [
	"res://scenes/levels/dormitorio_01.tscn", 
	"cutscene:car", 
	"res://scenes/levels/dormitorio_02.tscn", 
]


const NIGHTS: Array = [
	STAGES, 
	["res://scenes/levels/dormitorio_03.tscn", "cutscene:car", "res://scenes/levels/dormitorio_03.tscn#dawn"], 
	["res://scenes/levels/dormitorio_04.tscn", "cutscene:car", "res://scenes/levels/dormitorio_04.tscn#dawn"], 
	["res://scenes/levels/dormitorio_05.tscn", "cutscene:car", "res://scenes/levels/dormitorio_05.tscn#dawn"], 
	["res://scenes/levels/dormitorio_06.tscn", "cutscene:car", "res://scenes/levels/dormitorio_06.tscn#dawn"], 
]
const SCREEN_NIGHTS: = preload("res://scripts/ui/screen_nights.gd")
const SCREEN_HOWTO: = preload("res://scripts/ui/screen_howto.gd")
const TEST_LEVEL: = "res://scenes/levels/dormitorio_01.tscn"

const DEMO_IDLE_TIME: = 90.0

const WIN_PAUSE: = 1.1
const CUTSCENE_CAR: = preload("res://scripts/ui/cutscene_car.gd")
const SCREEN_LANGUAGE: = preload("res://scripts/ui/screen_language.gd")
const SCREEN_TITLE: = preload("res://scripts/ui/screen_title.gd")
const SCREEN_CHARACTER: = preload("res://scripts/ui/screen_character.gd")
const SCREEN_PAUSE: = preload("res://scripts/ui/screen_pause.gd")
const SCREEN_SETTINGS: = preload("res://scripts/ui/screen_settings.gd")
const SCREEN_DIFFICULTY: = preload("res://scripts/ui/screen_difficulty.gd")
const SCREEN_CONTROLS: = preload("res://scripts/ui/screen_controls.gd")
const SCREEN_RESULTS: = preload("res://scripts/ui/screen_results.gd")
const SCREEN_GAMEOVER: = preload("res://scripts/ui/screen_gameover.gd")
const HUD: = preload("res://scripts/ui/hud.gd")
const TOUCH: = preload("res://scripts/ui/touch_controls.gd")

const WORLD_DETAIL: = 2.0

var world: SubViewport
var _quality: WebQuality
var in_game: = false

var demo: = false

var _world_container: SubViewportContainer
var _ui: Control
var _hud: Control
var _touch: Control
var _screen: Control
var _level: Node

var night: = 0
var _stages: Array = STAGES
var _night_label: Label

var _howto_shown: = false
var _level_path: = TEST_LEVEL
var _stage: = 0
var _idle: = 0.0
var _on_title: = false
var _pilot: DemoPilot
var _demo_label: Label
var _fade: ColorRect
var _fade_tween: Tween



func _fit_world() -> void :
	var detail: = _quality.world_detail() if _quality else WORLD_DETAIL
	_world_container.scale = Vector2.ONE / detail
	world.size = Vector2i((get_viewport().get_visible_rect().size * detail).ceil())


func _ready() -> void :
	add_to_group(&"main")
	process_mode = Node.PROCESS_MODE_ALWAYS

	if OS.has_feature("web"):
		_quality = WebQuality.new()
		add_child(_quality)
		_quality.changed.connect(_fit_world)

	_world_container = SubViewportContainer.new()
	_world_container.name = "WorldContainer"
	_world_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	_world_container.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_world_container.layout_direction = Control.LAYOUT_DIRECTION_LTR
	_world_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world_container)

	world = SubViewport.new()
	world.name = "World"
	world.handle_input_locally = false
	world.snap_2d_transforms_to_pixel = true
	world.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_world_container.add_child(world)
	_fit_world()
	get_viewport().size_changed.connect(_fit_world)

	var layer: = CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	_ui = Control.new()
	_ui.name = "Root"
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_hud = HUD.new()
	_hud.name = "HUD"
	_hud.visible = false
	_ui.add_child(_hud)
	_touch = TOUCH.new()
	_touch.name = "Touch"
	_ui.add_child(_touch)
	_demo_label = Label.new()
	_demo_label.text = "DEMO_LABEL"
	_demo_label.visible = false
	_demo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_demo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_demo_label.add_theme_font_size_override(&"font_size", 28)
	_demo_label.add_theme_color_override(&"font_color", Color(1.0, 0.9, 0.4))
	_demo_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_demo_label.add_theme_constant_override(&"outline_size", 6)
	_ui.add_child(_demo_label)
	_night_label = Label.new()
	_night_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_night_label.theme_type_variation = &"TitleLabel"
	_night_label.visible = false
	_night_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_night_label.add_theme_font_size_override(&"font_size", 30)
	_ui.add_child(_night_label)
	_night_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_night_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_night_label.offset_top = -70
	_fade = ColorRect.new()
	_fade.color = Color(0.03, 0.03, 0.07, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_demo_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_demo_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_demo_label.offset_top = -60
	_demo_label.offset_bottom = -24
	_pilot = DemoPilot.new()
	_pilot.name = "DemoPilot"
	add_child(_pilot)

	EventBus.level_finished.connect(_on_level_finished)
	EventBus.game_over.connect(_on_game_over)
	_apply_saved_difficulty()
	Fullscreen.restore()
	if "--demo" in OS.get_cmdline_user_args():
		start_demo()
	else:


		show_title()


func _process(delta: float) -> void :
	if _quality:
		if (in_game or demo) and not get_tree().paused:
			_quality.measure(delta)
		else:
			_quality.skip()
	if demo:
		_demo_label.modulate.a = 1.0 if int(Time.get_ticks_msec() / 600.0) % 2 == 0 else 0.35
	elif _on_title:
		_idle += delta
		if _idle >= DEMO_IDLE_TIME:
			start_demo()


func _physics_process(_delta: float) -> void :
	if demo and _level and is_instance_valid(_level) and not get_tree().paused:
		_pilot.drive(_level as LevelBase)


func _input(event: InputEvent) -> void :
	var pressed: = event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton\
	or event is InputEventScreenTouch or event is InputEventJoypadButton)
	if not pressed:
		return
	_idle = 0.0
	if demo:

		get_viewport().set_input_as_handled()
		stop_demo()



func _apply_saved_difficulty() -> void :
	var saved: = int(SaveManager.get_value("settings", "difficulty", GameManager.Difficulty.NORMAL))
	GameManager.difficulty = clampi(saved, 0, GameManager.Difficulty.size() - 1) as GameManager.Difficulty


func start_demo() -> void :
	demo = true
	GameManager.difficulty = GameManager.Difficulty.NORMAL
	_idle = 0.0
	GameManager.character = GameManager.playable_characters().pick_random()
	start_night(0)
	_demo_label.visible = true


func stop_demo() -> void :
	if not demo:
		return
	demo = false
	_apply_saved_difficulty()
	_demo_label.visible = false
	_pilot.release_all()
	show_title()



func show_night_select() -> void :
	_show_menu(SCREEN_NIGHTS.new())



func start_night(index: int) -> void :
	night = clampi(index, 0, NIGHTS.size() - 1)
	if not demo and not _howto_shown and not SCREEN_HOWTO.hidden():
		show_howto(start_night.bind(night))
		return
	_stages = NIGHTS[night]
	_stage = 0
	_run_stage()
	_announce_night()



func show_howto(on_done: Callable) -> void :
	_howto_shown = true
	var screen: = SCREEN_HOWTO.new()
	screen.on_done = on_done
	_show_menu(screen)


func has_next_night() -> bool:
	return night < NIGHTS.size() - 1



func night_title(index: int) -> String:
	return "%s: %s" % [tr("NIGHT_LABEL").format({"n": index + 1}), tr("NIGHT_%d_NAME" % (index + 1))]



func _announce_night() -> void :
	if demo:
		return
	_night_label.text = night_title(night)
	_night_label.visible = true
	_night_label.modulate.a = 0.0
	var tween: = create_tween()
	tween.tween_property(_night_label, ^"modulate:a", 1.0, 0.4).set_delay(0.3)
	tween.tween_interval(2.4)
	tween.tween_property(_night_label, ^"modulate:a", 0.0, 0.6)
	tween.tween_callback(_night_label.hide)


func _run_stage() -> void :
	var stage: String = _stages[_stage]
	if stage == "cutscene:car":
		_leave_game()
		var scene: = CUTSCENE_CAR.new()
		scene.finished.connect(_next_stage, CONNECT_DEFERRED)
		_set_screen(scene)
	else:
		start_level(stage)


func _next_stage() -> void :
	_stage += 1
	if _stage < _stages.size():
		_run_stage()
	elif demo:
		stop_demo()


func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed(&"pause") and in_game:
		toggle_pause()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void :

	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if in_game and not get_tree().paused and DisplayServer.get_name() != "headless":
			toggle_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:

		if demo:
			stop_demo()
		elif in_game:
			toggle_pause()
		elif _on_title:
			get_tree().quit()
		else:
			show_title()



func _show_menu(screen: Control) -> void :
	_leave_game()
	AudioManager.play_music(&"portada")
	_set_screen(screen)


func show_language() -> void :
	_show_menu(SCREEN_LANGUAGE.new())


func show_title() -> void :
	_show_menu(SCREEN_TITLE.new())



func show_settings() -> void :
	if not in_game:
		_leave_game()
		AudioManager.play_music(&"portada")
	_set_screen(SCREEN_SETTINGS.new())



func show_controls() -> void :
	_set_screen(SCREEN_CONTROLS.new())


func close_settings() -> void :
	if in_game:
		_set_screen(SCREEN_PAUSE.new())
	else:
		show_title()


func show_character_select() -> void :
	_show_menu(SCREEN_CHARACTER.new())


func show_difficulty_select() -> void :
	_show_menu(SCREEN_DIFFICULTY.new())


func start_level(path: String = "") -> void :
	if path != "":
		_level_path = path
	_unload_level()
	_set_screen(null)
	get_tree().paused = false
	var parts: = _level_path.split("#")
	_level = (load(parts[0]) as PackedScene).instantiate()
	if parts.size() > 1 and parts[1] == "dawn":
		_at_dawn(_level)
	world.add_child(_level)
	in_game = true
	_hud.visible = true
	_touch.set(&"active", not demo)



static func _at_dawn(level: Node) -> void :
	level.set(&"goal", GameManager.Goal.RETURN_KEYS)
	var backdrop: = level.get_node("Backdrop")
	var rooms: Array = []
	for room: Dictionary in backdrop.get(&"rooms"):
		var copy: = room.duplicate()
		if copy.get("style", "") == "bedroom":
			copy["style"] = "bedroom_dawn"
		rooms.append(copy)
	backdrop.set(&"rooms", rooms)


func toggle_pause() -> void :
	if not in_game:
		return
	var pause: = not get_tree().paused
	get_tree().paused = pause
	_touch.set(&"active", not pause)
	_set_screen(SCREEN_PAUSE.new() if pause else null)


func _on_level_finished(result: Dictionary) -> void :
	if demo:
		_pilot.release_all()
	var level: = _level
	await get_tree().create_timer(WIN_PAUSE, true).timeout
	if level == null or _level != level:
		return

	var is_stage: bool = _stage < _stages.size() and _stages[_stage] == _level_path
	if is_stage and (_stage < _stages.size() - 1 or demo):
		_next_stage.call_deferred()
		return
	in_game = false
	get_tree().paused = true
	_touch.set(&"active", false)
	if is_stage:
		var done: = int(SaveManager.get_value("progress", "nights_done", 0))
		SaveManager.set_value("progress", "nights_done", done | (1 << night))
	var screen: = SCREEN_RESULTS.new()
	screen.result = result
	_set_screen(screen)


func _on_game_over() -> void :
	if _level == null:
		return
	if demo:
		stop_demo()
		return
	in_game = false
	get_tree().paused = true
	_touch.set(&"active", false)
	_set_screen(SCREEN_GAMEOVER.new())



func retry_from_checkpoint() -> void :
	_set_screen(null)
	get_tree().paused = false
	in_game = true
	_touch.set(&"active", true)
	GameManager.retry_from_checkpoint()


func _leave_game() -> void :
	in_game = false
	GameManager.level_running = false
	get_tree().paused = false
	AudioManager.stop_voices()
	_unload_level()
	_hud.visible = false
	_touch.set(&"active", false)


func _unload_level() -> void :
	if _level and is_instance_valid(_level):
		world.remove_child(_level)
		_level.queue_free()
	_level = null


func _set_screen(screen: Control) -> void :
	if _screen and is_instance_valid(_screen):
		_ui.remove_child(_screen)
		_screen.queue_free()
	_screen = screen
	_on_title = screen != null and screen.get_script() == SCREEN_TITLE
	_idle = 0.0
	if screen:
		_ui.add_child(screen)
		_ui.move_child(_touch, -1)
	_ui.move_child(_demo_label, -1)
	if screen:
		_night_label.visible = false
	_fade_in()



func _fade_in(time: float = 0.35) -> void :
	_ui.move_child(_fade, -1)
	if _fade_tween:
		_fade_tween.kill()
	_fade.color.a = 1.0
	_fade_tween = create_tween()
	_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_fade_tween.tween_property(_fade, ^"color:a", 0.0, time)
