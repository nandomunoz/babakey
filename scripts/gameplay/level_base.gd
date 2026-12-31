class_name LevelBase
extends Node2D


const PLAYER_SCENE: = preload("res://scenes/actors/player.tscn")
const TILE: = 16


const MAX_ZOOM_IN: = 1.25

@export var goal: GameManager.Goal = GameManager.Goal.GET_KEYS

var player: Player

var _camera: Camera2D
var _base_zoom: = 1.0

@onready var solids: TileMapLayer = $Solids
@onready var spawn: Marker2D = $Spawn


func _ready() -> void :
	add_to_group(&"level")
	var rings: = NoiseRings.new()
	rings.name = "NoiseRings"
	rings.z_index = 10
	add_child(rings)

	GameManager.start_level(goal, spawn.global_position)

	player = PLAYER_SCENE.instantiate()
	player.level = self
	player.position = spawn.position
	add_child(player)
	_camera = player.get_node("Camera") as Camera2D
	_base_zoom = _camera.zoom.x
	_fit_camera()
	_camera.reset_smoothing()
	get_viewport().size_changed.connect(_fit_camera)

	var light: = NightLight.new()
	light.name = "NightLight"
	light.level = self
	add_child(light)

	var hints: = int(DifficultyRules.value(&"hints"))
	if goal == GameManager.Goal.GET_KEYS and (hints == 2 or (hints == 1 and Tutorial.pending())):
		var tutorial: = Tutorial.new()
		tutorial.name = "Tutorial"
		tutorial.level = self
		add_child(tutorial)
	if hints == 2:
		var glow: = HazardGlow.new()
		glow.name = "HazardGlow"
		glow.level = self
		add_child(glow)
	var chase_plush: = ChasePlush.new()
	chase_plush.name = "ChasePlush"
	chase_plush.level = self
	add_child(chase_plush)
	if goal == GameManager.Goal.RETURN_KEYS:
		var alarm: = DawnAlarm.new()
		alarm.name = "DawnAlarm"
		add_child(alarm)


func get_surface_at(world_pos: Vector2) -> NoiseRules.Surface:

	for spot in get_tree().get_nodes_in_group(&"soft_spots"):
		if is_ancestor_of(spot) and spot.call(&"covers", world_pos):
			return NoiseRules.Surface.SOFT
	var cell: = solids.local_to_map(solids.to_local(world_pos))
	var data: = solids.get_cell_tile_data(cell)
	if data == null:
		return NoiseRules.Surface.NORMAL
	return int(data.get_custom_data("surface")) as NoiseRules.Surface




func _fit_camera() -> void :
	if not is_inside_tree():
		return
	var used: = solids.get_used_rect()
	var room: = Rect2(used.position * TILE, used.size * TILE)
	var view: = get_viewport_rect().size
	var zoom: = clampf(view.y / room.size.y, _base_zoom, _base_zoom * MAX_ZOOM_IN)
	_camera.zoom = Vector2(zoom, zoom)
	var spare: = ((view / zoom - room.size) / 2.0).max(Vector2.ZERO)
	_camera.limit_left = floori(room.position.x - spare.x)
	_camera.limit_top = floori(room.position.y - spare.y)
	_camera.limit_right = ceili(room.end.x + spare.x)
	_camera.limit_bottom = ceili(room.end.y + spare.y)
