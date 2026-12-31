class_name Art



const DIR: = "res://assets/sprites/"

static var _atlas: Dictionary = {}
static var _textures: Dictionary = {}


static func texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]


static func prop_texture(prop_name: String) -> Texture2D:
	return texture(DIR + "props/%s.png" % prop_name)


static func background(art_name: String) -> Texture2D:
	return texture("res://assets/backgrounds/%s.png" % art_name)



static func prop(ci: CanvasItem, prop_name: String, foot: Vector2, flip: = false, tint: = Color.WHITE, size: = 1.0) -> void :
	var info: Array = _data()["props"][prop_name]
	var rect: = _placed(foot, Vector2(info[0], info[1]), Vector2(info[2], info[1]), flip, size)
	ci.draw_texture_rect(prop_texture(prop_name), rect, false, tint)



static func frame(ci: CanvasItem, sheet: String, index: int, foot: Vector2, flip: = false, tint: = Color.WHITE, size: = 1.0) -> void :
	var info: Dictionary = _data()["sheets"][sheet]
	var rect: = _placed(foot, Vector2(info["cw"], info["ch"]), Vector2(info["ax"], info["ay"]), flip, size)
	ci.draw_texture_rect_region(texture(DIR + sheet + ".png"), rect, _region(info, index), tint)



static func _placed(foot: Vector2, pixels: Vector2, anchor: Vector2, flip: bool, size: float) -> Rect2:
	var k: = size / _ppu()
	if flip:
		anchor.x = pixels.x - anchor.x
	return Rect2(foot - anchor * k, Vector2( - pixels.x if flip else pixels.x, pixels.y) * k)



static func frame_texture(sheet: String, index: int) -> AtlasTexture:
	var tex: = AtlasTexture.new()
	tex.atlas = texture(DIR + sheet + ".png")
	tex.region = _region(_data()["sheets"][sheet], index)
	return tex



static func kid_crouch_sheet(stats: CharacterStats) -> String:
	var sheet: = "kid_%s_crouch" % (stats.id if stats else &"osama")
	return sheet if _data()["sheets"].has(sheet) else ""



static func kid_sheet(stats: CharacterStats, kind: String) -> String:
	var sheet: = "kid_%s_%s" % [stats.id if stats else &"osama", kind]
	return sheet if _data()["sheets"].has(sheet) else "kid_osama_" + kind


static func _region(info: Dictionary, index: int) -> Rect2:
	var cell: = Vector2(info["cw"], info["ch"])
	var cols: = int(info["cols"])
	return Rect2(Vector2(index % cols, floori(float(index) / cols)) * cell, cell)


static func _ppu() -> float:
	return float(_data()["ppu"])


static func _data() -> Dictionary:
	if _atlas.is_empty():
		_atlas = (load(DIR + "atlas.json") as JSON).data
	return _atlas
