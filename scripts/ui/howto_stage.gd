class_name HowToStage
extends Control



const SIZE: = Vector2(420, 150)

const ZOOM: = 1.5
const FLOOR: = 122.0
const LOOP: = 4.0
const BED_X: = 222.0
const INK: = Color(0.05, 0.07, 0.13, 0.85)

var stats: CharacterStats
var step: = 0

var _t: = 0.0


func _ready() -> void :
	custom_minimum_size = SIZE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_step(value: int) -> void :
	step = value
	_t = 0.0
	queue_redraw()


func _process(delta: float) -> void :
	_t += delta
	queue_redraw()


func _draw() -> void :
	var t: = fmod(_t, LOOP)
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.2, 0.17, 0.27))
	draw_rect(Rect2(0, FLOOR, SIZE.x, SIZE.y - FLOOR), Color(0.24, 0.16, 0.12))
	draw_rect(Rect2(0, FLOOR, SIZE.x, 2), Color(0.36, 0.25, 0.18))
	draw_set_transform(Vector2(0, FLOOR), 0.0, Vector2.ONE * ZOOM)
	match step:
		0:
			_bed(2 + int(_t * 3.0) % 2)
			_kid_move(lerpf(20.0, 150.0, t / LOOP), 6 + int(_t * 5.0) % 4)
		1:
			_bed(2 + int(_t * 3.0) % 2)
			Art.prop(self, "blocks", Vector2(105, 0))
			Art.prop(self, "duck", Vector2(117, 0), true)
			var x: = lerpf(30.0, 185.0, t / LOOP)
			var hop: = clampf((x - 80.0) / 60.0, 0.0, 1.0)
			if hop > 0.0 and hop < 1.0:
				_kid_move(x, 14 if hop < 0.5 else 15, sin(hop * PI) * 34.0)
			else:
				_kid_move(x, 6 + int(_t * 5.0) % 4)
		2:

			var stirring: = t > 1.2 and t < 3.2
			_bed((5 + int(_t * 2.0) % 2) if stirring else 2 + int(_t * 3.0) % 2)
			var x: = 40.0 + minf(t, 1.2) * 30.0 + maxf(0.0, t - 3.2) * 30.0
			if stirring:
				Art.frame(self, Art.kid_sheet(stats, "actions"), 3, Vector2(x, 0))
				_alert(Vector2(BED_X - 22.0, -52.0))
			else:
				_kid_move(x, 6 + int(_t * 5.0) % 4)
		3:
			_bed(2 + int(_t * 3.0) % 2)

			var pulse: = fmod(t, 1.0) < 0.6
			Art.prop(self, "stand_sway_a" if pulse and int(_t * 8.0) % 2 == 0 else "stand_keys", Vector2(150, 0))
			Art.frame(self, Art.kid_sheet(stats, "actions"), 4 + (int(_t * 2.5) % 2 if pulse else 0), Vector2(136, 0))
			var center: = Vector2(150, -62)
			draw_arc(center, 6.0, 0.0, TAU, 24, Color(1, 1, 1, 0.25), 2.0)
			draw_arc(center, 6.0, - PI / 2.0, - PI / 2.0 + TAU * t / LOOP, 24, Color.WHITE, 2.0)
		_:
			_bed(int(_t * 0.8) % 2)
			Art.prop(self, "door_open", Vector2(22, 0))
			Art.prop(self, "stand_sway_a", Vector2(158, 0))

			var x: = lerpf(140.0, 28.0, t / LOOP)
			Art.frame(self, Art.kid_sheet(stats, "move"), 6 + int(_t * 5.0) % 4, Vector2(x, 0), true)
			Art.prop(self, "keys", Vector2(x - 9.0, -12.0 + sin(_t * 6.0)), false, Color.WHITE, 0.7)
	draw_set_transform(Vector2.ZERO)
	_draw_control(t)

	for i in 5:
		draw_circle(Vector2(SIZE.x / 2.0 + (i - 2) * 12.0, SIZE.y - 8.0), 3.0, Color(1.0, 0.85, 0.4) if i == step else Color(1, 1, 1, 0.3))


func _bed(pose: int) -> void :
	Art.frame(self, "father_bed", pose, Vector2(BED_X - 44.0, 0))


func _kid_move(x: float, pose: int, lift: float = 0.0) -> void :
	Art.frame(self, Art.kid_sheet(stats, "move"), pose, Vector2(x, - lift))


func _alert(at: Vector2) -> void :
	var color: = Color(1.0, 0.35, 0.3, 0.6 + 0.4 * sin(_t * 12.0))
	draw_rect(Rect2(at.x - 1.0, at.y - 9.0, 2, 7), color)
	draw_rect(Rect2(at.x - 1.0, at.y, 2, 2), color)



func _draw_control(t: float) -> void :
	var at: = Vector2(44, 34)
	var pressed: = fmod(t, 1.0) < 0.6
	if InputSetup.mode == InputSetup.Mode.TOUCH:
		match step:
			0, 2, 4:

				var push: float = [9.0, 0.0, 0.0, 0.0, -22.0][step]
				draw_line(at - Vector2(26, 0), at + Vector2(26, 0), Color(1, 1, 1, 0.3), 5.0)
				draw_circle(at + Vector2(push, 0), 11.0, Color(1, 1, 1, 0.75 if push != 0.0 else 0.4))
			1:
				_button(at, pressed)
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -8), at + Vector2(8, 6), at + Vector2(-8, 6)]), INK)
			3:
				_button(at, pressed)
				draw_circle(at, 5.0, INK)
		return
	var pad: = InputSetup.mode == InputSetup.Mode.GAMEPAD
	var label: String = [
		"B" if pad else "C", "A" if pad else tr("KEY_SPACE"), "", InputSetup.interact_label(), "←", 
	][step]
	if label == "":
		return
	var font: = get_theme_default_font()
	var width: = maxf(30.0, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 16.0)
	var cap: = Rect2(at.x - 22.0, at.y - 15.0 + (2.0 if pressed else 0.0), width, 30.0)
	draw_rect(Rect2(cap.position + Vector2(0, 3), cap.size), Color(0, 0, 0, 0.5))
	draw_rect(cap, Color(1.0, 0.95, 0.85) if pressed else Color(0.85, 0.8, 0.72))
	draw_string(font, cap.position + Vector2(0, 21), label, HORIZONTAL_ALIGNMENT_CENTER, width, 18, INK)


func _button(at: Vector2, pressed: bool) -> void :
	draw_circle(at, 17.0, Color(1, 1, 1, 0.75 if pressed else 0.35))
	draw_arc(at, 17.0, 0.0, TAU, 32, Color(1, 1, 1, 0.7), 1.5)
