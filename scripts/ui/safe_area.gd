class_name SafeArea
extends RefCounted





static func apply(container: MarginContainer, base: Array[int]) -> void :
	var safe: = margins(container)
	var sides: Array[StringName] = [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]
	for i in 4:
		if container.get_theme_constant(sides[i]) != base[i] + safe[i]:
			container.add_theme_constant_override(sides[i], base[i] + safe[i])




static func keep(container: MarginContainer, base: Array[int]) -> void :
	var update: = func() -> void : apply(container, base)
	container.resized.connect(update)
	var timer: = Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.process_mode = Node.PROCESS_MODE_ALWAYS
	timer.timeout.connect(update)
	container.add_child(timer)
	update.call()


static func margins(control: Control) -> Array[int]:
	var result: Array[int] = [0, 0, 0, 0]
	if not control.is_inside_tree():
		return result
	var window: = control.get_window()
	var screen: = Vector2(window.size)
	var safe: = Rect2(DisplayServer.get_display_safe_area())
	if screen.x <= 0.0 or screen.y <= 0.0 or safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return result

	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		return result
	var view: = control.get_viewport_rect().size
	var k: = Vector2(view.x / screen.x, view.y / screen.y)
	result[0] = int(maxf(0.0, safe.position.x) * k.x)
	result[1] = int(maxf(0.0, safe.position.y) * k.y)
	result[2] = int(maxf(0.0, screen.x - safe.end.x) * k.x)
	result[3] = int(maxf(0.0, screen.y - safe.end.y) * k.y)
	return result
