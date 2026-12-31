extends Node2D




const TILE: = 16
const DARK: = Color(0.07, 0.07, 0.13)
const TRIM: = Color(0.3, 0.2, 0.13)
const STYLES: = {
	"hall": {"wall": Color(0.47, 0.42, 0.36), "stripe": Color(0.53, 0.48, 0.41), "panel": Color(0.36, 0.24, 0.15)}, 

	"bedroom": {"wall": Color(0.78, 0.72, 0.6), "stripe": Color(0.76, 0.7, 0.58), "panel": Color(0, 0, 0, 0), "tint": Color(0.66, 0.62, 0.74)}, 
	"bedroom_dawn": {"wall": Color(0.88, 0.74, 0.62), "stripe": Color(0.86, 0.72, 0.6), "panel": Color(0, 0, 0, 0), "tint": Color(1.0, 0.92, 0.86)}, 
	"plain": {"wall": Color(0.2, 0.22, 0.3), "stripe": Color(0.22, 0.24, 0.33), "panel": Color(0, 0, 0, 0)}, 
}


@export var rooms: Array = []

@export var decos: Array = []

var _solids: TileMapLayer
var _terrazzo: = false


func _ready() -> void :
	z_index = -10
	_solids = get_parent().get_node("Solids") as TileMapLayer
	queue_redraw()


func _draw() -> void :
	if _solids == null:
		return
	_terrazzo = false
	for room: Dictionary in rooms:
		_terrazzo = _terrazzo or String(room.get("style", "")).begins_with("bedroom")
	var used: = _solids.get_used_rect()
	var top: = float((used.position.y + 1) * TILE)
	var bottom: = float((used.end.y - 1) * TILE)
	for room: Dictionary in rooms:
		_draw_room(room, top, bottom)
	for deco: Dictionary in decos:
		_draw_deco(deco, top)
	var cells: = _solids.get_used_cells()
	for cell in cells:
		if not _is_floor(cell):
			_draw_solid(cell)
	for cell in cells:
		if _is_floor(cell):
			_draw_floor(cell)


func _atlas(cell: Vector2i) -> int:
	if _solids.get_cell_source_id(cell) == -1:
		return -1
	return _solids.get_cell_atlas_coords(cell).x


func _is_floor(cell: Vector2i) -> bool:
	var a: = _atlas(cell)
	return a >= 0 and a < 3 and _atlas(cell + Vector2i.UP) == -1


func _draw_room(room: Dictionary, top: float, bottom: float) -> void :
	var style: Dictionary = STYLES.get(room.get("style", "plain"), STYLES["plain"])
	var x0: = float(int(room["x0"]) * TILE)
	var x1: = float((int(room["x1"]) + 1) * TILE)
	if style.has("tint"):
		_draw_wall(x0, x1, top, style["tint"])
		return
	draw_rect(Rect2(x0, top, x1 - x0, bottom - top), style["wall"])
	var x: = x0 + 4.0
	while x < x1:
		draw_rect(Rect2(x, top, 4, bottom - top), style["stripe"])
		x += 12.0

	if _terrazzo:
		draw_rect(Rect2(x0, top, x1 - x0, 5), Color(0.3, 0.14, 0.1))
		draw_rect(Rect2(x0, top + 5, x1 - x0, 2), (style["wall"] as Color).lightened(0.2))
		draw_rect(Rect2(x0, top + 7, x1 - x0, 1), (style["wall"] as Color).darkened(0.2))
	else:
		draw_rect(Rect2(x0, top, x1 - x0, 7), (style["wall"] as Color).darkened(0.35))
		draw_rect(Rect2(x0, top + 7, x1 - x0, 2), TRIM)
	var panel: Color = style["panel"]
	var floor_y: = bottom - TILE
	if panel.a > 0.0:

		draw_rect(Rect2(x0, floor_y - 44, x1 - x0, 44), panel)
		draw_rect(Rect2(x0, floor_y - 46, x1 - x0, 3), panel.lightened(0.15))
		x = x0 + 6.0
		while x < x1:
			draw_rect(Rect2(x, floor_y - 42, 1, 40), panel.darkened(0.25))
			x += 10.0
	else:
		draw_rect(Rect2(x0, floor_y - 11, x1 - x0, 5), Color(0.3, 0.14, 0.1) if _terrazzo else (style["wall"] as Color).darkened(0.3))



func _draw_wall(x0: float, x1: float, top: float, tint: Color) -> void :
	var tex: = Art.background("wall")
	var tile: = tex.get_size() / 4.0
	var x: = x0
	var mirrored: = false
	while x < x1:
		var w: = minf(tile.x, x1 - x)
		var src_x: = tex.get_width() - w * 4.0 if mirrored else 0.0
		var src: = Rect2(src_x, 0, w * 4.0, tex.get_height())
		draw_texture_rect_region(tex, Rect2(x, top, - w if mirrored else w, tile.y), src, tint)
		x += w
		mirrored = not mirrored


func _draw_solid(cell: Vector2i) -> void :
	var p: = Vector2(cell * TILE)
	if _atlas(cell) == 4:
		draw_rect(Rect2(p.x, p.y, TILE, 4), Color(0.5, 0.33, 0.18))
		draw_rect(Rect2(p.x, p.y + 4, TILE, 1), Color(0.3, 0.2, 0.1))
		if cell.x % 2 == 0:
			draw_rect(Rect2(p.x + 6, p.y + 5, 2, 5), Color(0.3, 0.2, 0.1))
		return
	draw_rect(Rect2(p, Vector2(TILE, TILE)), DARK)
	if _atlas(cell + Vector2i.LEFT) == -1:
		draw_rect(Rect2(p.x, p.y, 2, TILE), TRIM)
	if _atlas(cell + Vector2i.RIGHT) == -1:
		draw_rect(Rect2(p.x + TILE - 2, p.y, 2, TILE), TRIM)
	if _atlas(cell + Vector2i.DOWN) == -1:
		draw_rect(Rect2(p.x, p.y + TILE - 2, TILE, 2), TRIM)
	if _atlas(cell + Vector2i.UP) == -1:
		draw_rect(Rect2(p.x, p.y, TILE, 2), TRIM)


func _draw_floor(cell: Vector2i) -> void :
	var x: = float(cell.x * TILE)
	var y: = float(cell.y * TILE)
	var wood: = Color(0.5, 0.33, 0.19)
	var line: = Color(0.33, 0.21, 0.12)

	draw_rect(Rect2(x, y - 6, TILE, 6), wood.darkened(0.18))
	draw_rect(Rect2(x, y, TILE, TILE), wood)
	draw_rect(Rect2(x, y - 6, TILE, 1), line)
	draw_rect(Rect2(x, y + 5, TILE, 1), line)
	draw_rect(Rect2(x, y + 11, TILE, 1), line)
	match posmod(cell.x, 3):
		0:
			draw_rect(Rect2(x + 3, y - 5, 1, 5), line)
		1:
			draw_rect(Rect2(x + 9, y, 1, 5), line)
		2:
			draw_rect(Rect2(x + 5, y + 6, 1, 5), line)
	draw_rect(Rect2(x, y + 14, TILE, 2), DARK)

	var a: = _atlas(cell)
	if a == 0 and _terrazzo:
		_draw_oriental_rug(cell, x, y)
	elif a == 0:
		var rug: = Color(0.28, 0.33, 0.6)
		var left: = 0.0 if _atlas(cell + Vector2i.LEFT) == 0 else 3.0
		var right: = 0.0 if _atlas(cell + Vector2i.RIGHT) == 0 else 3.0
		draw_rect(Rect2(x + left, y - 4, TILE - left - right, 14), rug)
		draw_rect(Rect2(x + left, y - 3, TILE - left - right, 1), rug.lightened(0.3))
		draw_rect(Rect2(x + left, y + 8, TILE - left - right, 1), rug.lightened(0.3))
		draw_rect(Rect2(x + 7, y + 2, 2, 2), rug.lightened(0.2))
		for i in 4:
			if left > 0.0:
				draw_rect(Rect2(x, y - 3 + i * 3.5, 3, 1), rug.lightened(0.4))
			if right > 0.0:
				draw_rect(Rect2(x + TILE - 3, y - 3 + i * 3.5, 3, 1), rug.lightened(0.4))
	elif a == 2:
		draw_rect(Rect2(x, y - 1, TILE, 4), DARK)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 1, y - 2), Vector2(x + 15, y - 4), Vector2(x + 15, y), Vector2(x + 1, y + 2)]), 
			Color(0.66, 0.47, 0.28))
		draw_rect(Rect2(x + 3, y - 1, 1, 1), DARK)
		draw_rect(Rect2(x + 12, y - 2, 1, 1), DARK)



func _draw_oriental_rug(cell: Vector2i, x: float, y: float) -> void :
	var red: = Color(0.5, 0.13, 0.14)
	var cream: = Color(0.88, 0.8, 0.62)
	var left: = 0.0 if _atlas(cell + Vector2i.LEFT) == 0 else 3.0
	var right: = 0.0 if _atlas(cell + Vector2i.RIGHT) == 0 else 3.0
	var w: = TILE - left - right
	draw_rect(Rect2(x + left, y - 4, w, 15), red)
	draw_rect(Rect2(x + left, y - 3, w, 1), cream)
	draw_rect(Rect2(x + left, y + 9, w, 1), cream)
	draw_rect(Rect2(x + left, y - 1, w, 1), Color(0.15, 0.15, 0.3))
	draw_rect(Rect2(x + left, y + 7, w, 1), Color(0.15, 0.15, 0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(x + 8, y), Vector2(x + 12, y + 3), Vector2(x + 8, y + 6), Vector2(x + 4, y + 3)]), cream)
	draw_rect(Rect2(x + 7, y + 2, 2, 2), red)
	draw_rect(Rect2(x + 1, y + 3, 1, 1), cream)
	draw_rect(Rect2(x + 14, y + 3, 1, 1), cream)
	for i in 5:
		if left > 0.0:
			draw_rect(Rect2(x, y - 3 + i * 3, 3, 1), cream)
		if right > 0.0:
			draw_rect(Rect2(x + TILE - 3, y - 3 + i * 3, 3, 1), cream)


func _draw_deco(deco: Dictionary, top: float) -> void :
	var cx: = float(deco["x"])
	var cy: = float(deco["y"])
	match String(deco["type"]):
		"window":
			var dawn: = false
			for room: Dictionary in rooms:
				dawn = dawn or String(room.get("style", "")).ends_with("dawn")
			Art.prop(self, "window_dawn" if dawn else "window_night", Vector2(cx, cy + 38))
		"picture":
			Art.prop(self, "picture", Vector2(cx, cy + 10))
		"lamp":
			draw_circle(Vector2(cx, top + 28), 48.0, Color(1.0, 0.9, 0.6, 0.05))
			draw_circle(Vector2(cx, top + 28), 28.0, Color(1.0, 0.9, 0.6, 0.07))
			Art.prop(self, "chandelier", Vector2(cx, top + 42))
		"frame":


			var gold: = Color(0.85, 0.7, 0.3)
			Art.prop(self, "frame_black", Vector2(cx, cy + 14))
			draw_arc(Vector2(cx - 5, cy + 1), 4.0, PI, TAU, 12, gold, 0.75)
			draw_arc(Vector2(cx + 5, cy), 4.0, 0.0, PI, 12, gold, 0.75)
			draw_line(Vector2(cx - 11, cy + 4), Vector2(cx + 11, cy + 4), gold, 0.75)
		"stool":
			Art.prop(self, "stool", Vector2(cx, cy + 8))
		"door":
			Art.prop(self, "door_closed", Vector2(cx, cy + 8))
		"stove":
			_draw_stove(cx, cy + 8.0, top)
		"boombox", "phone", "hookah":
			Art.prop(self, String(deco["type"]), Vector2(cx, cy + 8.0))
		"calendar":
			Art.prop(self, "calendar", Vector2(cx, cy + 12.0))
		"plant":
			Art.prop(self, "plant", Vector2(cx, cy + 8.0))



func _draw_stove(cx: float, f: float, top: float) -> void :
	var tex: = Art.prop_texture("stove")
	var size: = tex.get_size() / 4.0
	var pipe_top: = f - size.y
	draw_texture_rect_region(tex, Rect2(cx - size.x / 2.0, top + 2.0, size.x, pipe_top - top - 1.5), Rect2(0, 6, tex.get_width(), 10))
	Art.prop(self, "stove", Vector2(cx, f))
