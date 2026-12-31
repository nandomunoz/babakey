extends ScreenBase





const STEP_TIME: = 5.5

const STEPS: = [
	["TUT_SNEAK", true], ["TUT_JUMP", true], ["TUT_FREEZE", false], ["HUD_PROMPT_HOLD", true], ["HOWTO_GOAL", false], 
]


var on_done: Callable
var step: = 0

var _stage: HowToStage
var _caption: Label
var _next: Button
var _left: = STEP_TIME



static func hidden() -> bool:
	return bool(SaveManager.get_value("tutorial", "howto_hidden", false))


func _build() -> void :
	add_title("HOWTO_TITLE", 30)
	_stage = HowToStage.new()
	_stage.stats = GameManager.character
	_stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_stage)
	_caption = add_text("")
	_caption.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.custom_minimum_size = Vector2(400, 52)
	_caption.add_theme_font_size_override(&"font_size", 18)
	var row: = add_row()
	_next = add_button("HOWTO_NEXT", _advance, row)
	var play: = add_button("HOWTO_PLAY", _finish, row)
	play.theme_type_variation = &"PrimaryButton"
	var hide_box: = CheckBox.new()
	hide_box.name = "Hide"
	hide_box.text = "HOWTO_HIDE"
	hide_box.button_pressed = hidden()
	hide_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hide_box.toggled.connect( func(on: bool) -> void : SaveManager.set_value("tutorial", "howto_hidden", on))
	box.add_child(hide_box)
	EventBus.input_mode_changed.connect( func(_m: int) -> void : _show_step())
	_show_step()


func _process(delta: float) -> void :

	_left -= delta
	if _left <= 0.0 and step < STEPS.size() - 1:
		_advance()


func _notification(what: int) -> void :
	if what == NOTIFICATION_TRANSLATION_CHANGED and _caption:
		_show_step()


func _advance() -> void :
	step = mini(step + 1, STEPS.size() - 1)
	_show_step()


func _show_step() -> void :
	_left = STEP_TIME
	_stage.set_step(step)
	_next.visible = step < STEPS.size() - 1
	var touch: = InputSetup.mode == InputSetup.Mode.TOUCH
	var pad: = InputSetup.mode == InputSetup.Mode.GAMEPAD
	var key: String = STEPS[step][0]
	if touch and STEPS[step][1]:
		key += "_TOUCH"
	_caption.text = tr(key).format({
		"sneak": "B" if pad else "C", "jump": "A" if pad else tr("KEY_SPACE"), "input": InputSetup.interact_label(), 
	})


func _finish() -> void :
	if on_done.is_valid():
		on_done.call()
