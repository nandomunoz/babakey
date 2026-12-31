class_name ScreenBase
extends Control



const PORTRAIT_WIDTH: = 420.0

var box: VBoxContainer
var _margin: MarginContainer
var _rows: Array[BoxContainer] = []

var _grids: Array = []

var _fill_height: = false


func _init() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _background_art() != "":
		var art: = TextureRect.new()
		art.texture = Art.background(_background_art())
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(art)
	var bg: = ColorRect.new()
	bg.color = Color(0.05, 0.07, 0.13, _background_alpha())
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	if _background_art() != "":
		add_child(_shade())
	_margin = MarginContainer.new()
	add_child(_margin)
	SafeArea.keep(_margin, [0, 0, 0, 0])
	var center: = CenterContainer.new()
	_margin.add_child(center)
	box = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	center.add_child(box)
	_build()
	resized.connect(_fit)
	_fit()
	_fit.call_deferred()
	EventBus.input_mode_changed.connect( func(_m: int) -> void : focus_first())
	focus_first.call_deferred()


func _build() -> void :
	pass





func _fit() -> void :
	var portrait: = size.y > size.x * 1.15
	var k: = clampf(size.x / PORTRAIT_WIDTH, 1.0, 2.0) if portrait else 1.0
	for row in _rows:
		row.vertical = portrait
	for grid: Array in _grids:
		(grid[0] as GridContainer).columns = grid[2] if portrait else grid[1]


	# Si el contenido no cabe en alto, se reduce para que no se corte el último botón.
	if not _fill_height:
		k = minf(k, size.y / (box.get_combined_minimum_size().y + 12.0))
	var room: = size / k
	if _fill_height:
		var margins: = _margin.get_theme_constant(&"margin_top") + _margin.get_theme_constant(&"margin_bottom")
		box.custom_minimum_size.y = room.y - 24.0 - margins
	_margin.scale = Vector2.ONE * k
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.offset_left = 0.0
	_margin.offset_top = 0.0
	_margin.offset_right = room.x - size.x
	_margin.offset_bottom = room.y - size.y
	_margin.pivot_offset = Vector2(room.x, 0.0) if is_layout_rtl() else Vector2.ZERO



func add_row() -> BoxContainer:
	var row: = BoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 8)
	box.add_child(row)
	_rows.append(row)
	return row



func add_grid(columns_wide: int, columns_tall: int) -> GridContainer:
	var grid: = GridContainer.new()
	grid.columns = columns_wide
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 8)
	box.add_child(grid)
	_grids.append([grid, columns_wide, columns_tall])
	return grid


func _background_alpha() -> float:
	return 1.0



func _background_art() -> String:
	return ""




func add_bottom_row() -> BoxContainer:
	_fill_height = true
	var spacer: = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	return add_row()




func _shade() -> TextureRect:
	var night: = Color(0.03, 0.03, 0.08)
	var gradient: = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.4, 0.68, 1.0])
	gradient.colors = PackedColorArray([Color(night, 0.8), Color(night, 0.0), Color(night, 0.0), Color(night, 0.85)])
	var texture: = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0, 1)
	texture.width = 4
	texture.height = 128
	var shade: = TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return shade


func main() -> Node:
	return get_tree().get_first_node_in_group(&"main")



func _in_game() -> bool:
	var m: = main()
	return m != null and bool(m.get(&"in_game"))


func add_title(key: String, size_px: int = 44) -> Label:
	var label: = Label.new()
	label.text = key
	label.theme_type_variation = &"TitleLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", size_px)
	box.add_child(label)
	return label


func add_text(key: String) -> Label:
	var label: = Label.new()
	label.text = key
	label.theme_type_variation = &"SubtitleLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	return label


func add_button(key: String, on_pressed: Callable, parent: Control = null) -> Button:
	var button: = Button.new()
	button.text = key
	button.custom_minimum_size = Vector2(200, 40)
	button.pressed.connect( func() -> void : AudioManager.play(&"click"))
	button.pressed.connect(on_pressed)
	(parent if parent else box).add_child(button)
	return button



func focus_first() -> void :
	if not is_inside_tree() or InputSetup.mode == InputSetup.Mode.TOUCH:
		return
	var first: = _first_focusable(self)
	if first:
		first.grab_focus()


func _first_focusable(node: Node) -> Control:
	for child in node.get_children():
		if child is Slider or (child is Button and not child.disabled and child.visible):
			return child
		var found: = _first_focusable(child)
		if found:
			return found
	return null
