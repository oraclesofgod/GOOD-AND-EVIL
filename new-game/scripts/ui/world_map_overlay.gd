extends Control
## First-release regional map UI. Coordinates and POIs are authored in one
## data table; this is a navigation foundation, not a final illustrated atlas.

const LOCATIONS := [
	{"id":"central_district","name":"Central District","kind":"CURRENT AREA","position":Vector2(0.50,0.52),"description":"The first playable neighbourhood."},
	{"id":"market_square","name":"Market Square","kind":"COMMERCE","position":Vector2(0.68,0.43),"description":"A future trading and social hub."},
	{"id":"residential_quarter","name":"Residential Quarter","kind":"NEIGHBOURHOOD","position":Vector2(0.32,0.40),"description":"Homes, local services and community spaces."},
	{"id":"industrial_yard","name":"Industrial Yard","kind":"INDUSTRY","position":Vector2(0.78,0.70),"description":"Warehouses, workshops and logistics."},
	{"id":"coastal_road","name":"Coastal Road","kind":"TRAVEL ROUTE","position":Vector2(0.18,0.76),"description":"A route leading beyond the first district."},
	{"id":"greenbelt","name":"Greenbelt","kind":"OUTSKIRTS","position":Vector2(0.42,0.18),"description":"Open land and quieter roads beyond the urban edge."}
]

var selected_location := 0
var map_canvas: Control
var detail_title: Label
var detail_text: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()

func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.04, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var frame := PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 24
	frame.offset_top = 20
	frame.offset_right = -24
	frame.offset_bottom = -20
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#111a23")
	panel_style.border_color = Color("#b99c68")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	frame.add_theme_stylebox_override("panel", panel_style)
	add_child(frame)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	frame.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "WORLD MAP  /  REGION 01"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#e9e4d9"))
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title)
	var close := Button.new()
	close.text = "CLOSE  ×"
	close.pressed.connect(queue_free)
	header.add_child(close)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	column.add_child(content)

	map_canvas = Control.new()
	map_canvas.custom_minimum_size = Vector2(420, 280)
	map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_canvas.draw.connect(_draw_map)
	content.add_child(map_canvas)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(190, 0)
	content.add_child(side)
	var list_title := Label.new()
	list_title.text = "LOCATIONS"
	list_title.add_theme_color_override("font_color", Color("#b99c68"))
	side.add_child(list_title)
	for i in range(LOCATIONS.size()):
		var entry: Dictionary = LOCATIONS[i]
		var button := Button.new()
		button.text = str(entry["name"])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_select_location.bind(i))
		side.add_child(button)
	detail_title = Label.new()
	detail_title.add_theme_color_override("font_color", Color("#b99c68"))
	detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(detail_title)
	detail_text = Label.new()
	detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(detail_text)
	_select_location(0)

func _select_location(index: int) -> void:
	selected_location = clampi(index, 0, LOCATIONS.size() - 1)
	var entry: Dictionary = LOCATIONS[selected_location]
	detail_title.text = str(entry["name"]) + "  /  " + str(entry["kind"])
	detail_text.text = str(entry["description"])
	if is_instance_valid(map_canvas):
		map_canvas.queue_redraw()

func _draw_map() -> void:
	var rect := map_canvas.get_rect()
	var size := rect.size
	map_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("#17232a"))
	# Subtle land contours and a navigable street network.
	for i in range(1, 8):
		var y := size.y * float(i) / 8.0
		map_canvas.draw_line(Vector2(0, y), Vector2(size.x, y - 12.0), Color("#263b3c"), 1.0)
	for i in range(1, 7):
		var x := size.x * float(i) / 7.0
		map_canvas.draw_line(Vector2(x, 0), Vector2(x - 18.0, size.y), Color("#263b3c"), 1.0)
	var roads := [
		PackedVector2Array([Vector2(size.x*0.06,size.y*0.57),Vector2(size.x*0.30,size.y*0.52),Vector2(size.x*0.50,size.y*0.54),Vector2(size.x*0.73,size.y*0.45),Vector2(size.x*0.94,size.y*0.40)]),
		PackedVector2Array([Vector2(size.x*0.30,size.y*0.08),Vector2(size.x*0.36,size.y*0.31),Vector2(size.x*0.50,size.y*0.54),Vector2(size.x*0.59,size.y*0.77),Vector2(size.x*0.67,size.y*0.94)]),
		PackedVector2Array([Vector2(size.x*0.08,size.y*0.83),Vector2(size.x*0.29,size.y*0.73),Vector2(size.x*0.50,size.y*0.54),Vector2(size.x*0.79,size.y*0.70),Vector2(size.x*0.94,size.y*0.78)])
	]
	for road in roads:
		map_canvas.draw_polyline(road, Color("#718080"), 7.0, true)
		map_canvas.draw_polyline(road, Color("#d1bd86"), 1.2, true)
	for i in range(LOCATIONS.size()):
		var entry: Dictionary = LOCATIONS[i]
		var p: Vector2 = entry["position"]
		var point := Vector2(p.x * size.x, p.y * size.y)
		var selected := i == selected_location
		map_canvas.draw_circle(point, 9.0 if selected else 6.0, Color("#e4bd72") if selected else Color("#9fb8bd"))
		map_canvas.draw_string(ThemeDB.fallback_font, point + Vector2(12, 4), str(entry["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#f1eee7"))
	# Current player location marker.
	map_canvas.draw_circle(Vector2(size.x*0.50,size.y*0.52), 3.0, Color("#ffffff"))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		queue_free()
