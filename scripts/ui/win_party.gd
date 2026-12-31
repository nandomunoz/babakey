class_name WinParty
extends Control




const COLORS: Array[Color] = [
	Color(0.95, 0.3, 0.3), Color(1.0, 0.8, 0.25), Color(0.35, 0.65, 0.95), 
	Color(0.95, 0.55, 0.8), Color(1.0, 1.0, 0.95), Color(0.95, 0.55, 0.2), 
]
const CONFETTI: = 90
const KID_ENTER: = 1.3


var sheep: = 3
var stats: CharacterStats

var pieces: Array[Piece] = []
var sparks: Array[Spark] = []

var _t: = 0.0
var _rng: = RandomNumberGenerator.new()


func _ready() -> void :
	name = "WinParty"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	_rng.seed = 1990
	sheep = clampi(sheep, 1, 8)

	for i in CONFETTI:
		pieces.append(_piece(i % 2 == 0))


func _piece(left: bool) -> Piece:
	var angle: = _rng.randf_range(-1.35, -0.75)
	var piece: = Piece.new()
	piece.left = left
	piece.wait = _rng.randf_range(0.9, 1.5)
	piece.vel = Vector2(cos(angle) * (1.0 if left else -1.0), sin(angle)) * _rng.randf_range(260.0, 520.0)
	piece.rot = _rng.randf() * TAU
	piece.spin = _rng.randf_range(-7.0, 7.0)
	piece.color = COLORS[_rng.randi() % COLORS.size()]
	piece.size = _rng.randf_range(3.0, 6.0)
	return piece



func burst(global_pos: Vector2) -> void :
	var at: = get_global_transform().affine_inverse() * global_pos
	for i in 14:
		var angle: = TAU * i / 14.0 + _rng.randf() * 0.3
		var spark: = Spark.new()
		spark.pos = at
		spark.vel = Vector2(cos(angle), sin(angle)) * _rng.randf_range(50.0, 130.0)
		sparks.append(spark)
	queue_redraw()


func _process(delta: float) -> void :
	_t += delta
	for piece in pieces:
		if piece.wait > 0.0:
			piece.wait -= delta
			if piece.wait <= 0.0:
				piece.pos = Vector2(0.0 if piece.left else size.x, size.y)
			continue
		piece.vel.y = minf(piece.vel.y + 300.0 * delta, 55.0 + piece.size * 6.0)
		piece.vel.x = lerpf(piece.vel.x, sin(_t * 1.7 + piece.rot) * 22.0, delta * 1.5)
		piece.pos += piece.vel * delta
		piece.rot += piece.spin * delta
		if piece.pos.y > size.y + 10.0:
			piece.pos = Vector2(_rng.randf() * size.x, -10.0)
			piece.vel = Vector2(0.0, 20.0)
	if not sparks.is_empty():
		for spark in sparks:
			spark.life -= delta
			spark.pos += spark.vel * delta
			spark.vel *= 1.0 - 2.5 * delta
		sparks = sparks.filter( func(s: Spark) -> bool: return s.life > 0.0)
	queue_redraw()


func _draw() -> void :
	_draw_rays()
	_draw_keys()
	_draw_sheep()
	_draw_kid()
	for piece in pieces:
		if piece.wait > 0.0:
			continue

		var s: = piece.size
		draw_set_transform(piece.pos, piece.rot, Vector2(1.0, 0.35 + 0.65 * absf(sin(_t * 5.0 + piece.rot))))
		draw_rect(Rect2( - s, - s * 0.5, s * 2.0, s), piece.color)
	draw_set_transform(Vector2.ZERO)
	for spark in sparks:
		var a: = clampf(spark.life / 0.4, 0.0, 1.0)
		_twinkle(spark.pos, 4.0 * a + 1.0, Color(1.0, 0.92, 0.55, a))



func _draw_rays() -> void :
	var center: = Vector2(size.x * 0.5, size.y * 0.2)
	var reach: = size.length()
	var grow: = clampf(_t / 1.2, 0.0, 1.0)
	for i in 12:
		var a: = _t * 0.12 + TAU * i / 12.0
		var w: = 0.11
		draw_colored_polygon(PackedVector2Array([
			center, center + Vector2(cos(a - w), sin(a - w)) * reach * grow, center + Vector2(cos(a + w), sin(a + w)) * reach * grow, 
		]), Color(1.0, 0.85, 0.45, 0.09 * grow))



func _draw_keys() -> void :
	var drop: = clampf((_t - 0.3) / 0.6, 0.0, 1.0)
	drop = 1.0 - pow(1.0 - drop, 3.0)
	var swing: = sin(_t * 2.2) * 0.35 * (0.3 + 0.7 * exp( - _t * 0.25))
	var top: = Vector2(size.x * 0.9, -4.0)
	var length: = size.y * 0.2 * drop
	var end: = top + Vector2(sin(swing), cos(swing)) * length
	draw_line(top, end, Color(0.95, 0.9, 0.75, 0.9), 1.5)
	draw_set_transform(end, - swing, Vector2.ONE)
	Art.prop(self, "keys_jingle" if int(_t * 3.0) % 4 == 0 else "keys", Vector2(0, 30), false, Color.WHITE, 2.4)
	draw_set_transform(Vector2.ZERO)
	var blink: = fmod(_t, 1.6)
	if blink < 0.5 and drop >= 1.0:
		_twinkle(end + Vector2(8, 14), 7.0 * sin(blink / 0.5 * PI), Color(1, 1, 0.85))



func _draw_sheep() -> void :
	var lap: = 7.0
	var floor_y: = size.y * 0.66
	for i in sheep:
		var k: = fmod(_t - 1.6 - i * 0.55, lap) / 3.6
		if _t < 1.6 + i * 0.55 or k > 1.0:
			continue
		var x: = lerpf(size.x + 30.0, -30.0, k)
		var hop: = absf(sin(k * PI * 4.0))
		var y: = floor_y - hop * size.y * 0.11
		Art.prop(self, "sheep_jump" if hop > 0.35 else "sheep", Vector2(x, y), true, Color.WHITE, 2.2)



func _draw_kid() -> void :
	var foot: = Vector2(size.x * 0.1, size.y - 10.0)
	if _t < KID_ENTER:
		var k: = _t / KID_ENTER
		foot.x = lerpf(-40.0, foot.x, 1.0 - pow(1.0 - k, 2.0))
		Art.frame(self, Art.kid_sheet(stats, "move"), 10 + int(_t * 12.0) % 4, foot, false, Color.WHITE, 2.6)
		return
	var beat: = fmod(_t - KID_ENTER, 4.2)
	if beat > 3.1:

		Art.frame(self, Art.kid_sheet(stats, "actions"), 15, foot, false, Color.WHITE, 2.6)
		return
	var hop: = absf(sin(beat * PI / 0.62))
	foot.y -= hop * 16.0
	Art.frame(self, Art.kid_sheet(stats, "actions"), 14 if hop > 0.2 else 0, foot, false, Color.WHITE, 2.6)


func _twinkle(at: Vector2, r: float, color: Color) -> void :
	draw_line(at - Vector2(r, 0), at + Vector2(r, 0), color, 1.5)
	draw_line(at - Vector2(0, r), at + Vector2(0, r), color, 1.5)
	draw_circle(at, r * 0.3, color)



class Piece:
	var pos: = Vector2.ZERO
	var vel: = Vector2.ZERO
	var left: = false
	var wait: = 0.0
	var rot: = 0.0
	var spin: = 0.0
	var color: = Color.WHITE
	var size: = 4.0



class Spark:
	var pos: = Vector2.ZERO
	var vel: = Vector2.ZERO
	var life: = 0.7
