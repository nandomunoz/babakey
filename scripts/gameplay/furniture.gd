extends StaticBody2D




@export var kind: = "wardrobe"


func _ready() -> void :
	if kind == "bed":
		add_to_group(&"soft_spots")


func covers(world_pos: Vector2) -> bool:
	if kind != "bed":
		return false
	var d: = world_pos - global_position
	return absf(d.x) <= 38.0 and absf(d.y + 19.0) <= 8.0


func _draw() -> void :
	var sprite: String = {"bed": "bed_made", "nightstand": "nightstand_lit", "tv": "tv_off"}.get(kind, kind)
	Art.prop(self, sprite, Vector2(0, 8))
