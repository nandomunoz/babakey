class_name Fx




static func dust(parent: Node, at: Vector2, amount: int = 6, strength: float = 1.0) -> void :
	var p: = _burst(parent, at, amount, 0.45)
	p.direction = Vector2.UP
	p.spread = 80.0
	p.gravity = Vector2(0, -8)
	p.initial_velocity_min = 8.0 * strength
	p.initial_velocity_max = 22.0 * strength
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2
	p.color = Color(0.85, 0.8, 0.72, 0.55)
	p.emitting = true



static func sparkle(parent: Node, at: Vector2, color: Color = Color(1.0, 0.92, 0.55), amount: int = 10) -> void :
	var p: = _burst(parent, at, amount, 0.7)
	p.spread = 180.0
	p.gravity = Vector2(0, 30)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 48.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.6
	p.color = color
	p.emitting = true


static func _burst(parent: Node, at: Vector2, amount: int, lifetime: float) -> CPUParticles2D:
	var p: = CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = lifetime
	p.position = at
	p.z_index = 5
	var fade: = Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	return p




static func hazard_mark(ci: CanvasItem, base: Vector2, r: float, color: Color, gap: float) -> void :
	ci.draw_arc(base, r, PI, TAU, 16, color, 1.0)
	ci.draw_rect(Rect2(base.x - 0.75, base.y - r - gap, 1.5, 5), color)
	ci.draw_rect(Rect2(base.x - 0.75, base.y - r - gap + 6.0, 1.5, 1.5), color)
