extends Control
class_name GoodAndEvilWorldMapCanvas

## Player-centred local navigation view. Landmark positions are supplied by
## live world nodes; this canvas never invents map geometry.
const WORLD_RANGE := 110.0
const GRID_STEP := 20.0
var player_position := Vector3.ZERO
var church_position := Vector3.ZERO
var has_church_landmark := false

func set_player_position(value: Vector3) -> void:
	player_position = value
	queue_redraw()

func set_church_landmark(value: Vector3, available: bool = true) -> void:
	church_position = value
	has_church_landmark = available
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2(12, 12), size - Vector2(24, 24))
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		return
	draw_rect(bounds, Color("#101923"), true)
	draw_rect(bounds, Color("#42505a"), false, 1.0)
	var center := bounds.get_center()
	var scale := minf(bounds.size.x, bounds.size.y) / (WORLD_RANGE * 2.0)
	var grid_offset_x := fposmod(-player_position.x, GRID_STEP) * scale
	var grid_offset_z := fposmod(-player_position.z, GRID_STEP) * scale
	var grid_count := int(ceil(WORLD_RANGE / GRID_STEP)) + 2
	for index in range(-grid_count, grid_count + 1):
		var x := center.x + grid_offset_x + float(index) * GRID_STEP * scale
		var y := center.y + grid_offset_z + float(index) * GRID_STEP * scale
		if x >= bounds.position.x and x <= bounds.end.x:
			draw_line(Vector2(x, bounds.position.y), Vector2(x, bounds.end.y), Color(0.45, 0.53, 0.59, 0.12), 1.0)
		if y >= bounds.position.y and y <= bounds.end.y:
			draw_line(Vector2(bounds.position.x, y), Vector2(bounds.end.x, y), Color(0.45, 0.53, 0.59, 0.12), 1.0)
	_draw_coordinate_label(center, scale, Vector3.ZERO, "WORLD ORIGIN", Color("#a9b5bf"))
	if has_church_landmark:
		_draw_coordinate_label(center, scale, church_position, "CHURCH LANDMARK", Color("#e0b66d"))
	_draw_coordinate_label(center, scale, player_position, "YOU", Color("#6ed3c0"))
	draw_string(ThemeDB.fallback_font, Vector2(bounds.position.x + 8, bounds.position.y + 18), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#d7e0e5"))
	draw_line(Vector2(bounds.position.x + 14, bounds.position.y + 25), Vector2(bounds.position.x + 14, bounds.position.y + 43), Color("#d7e0e5"), 2.0)

func _world_to_map(center: Vector2, scale: float, world: Vector3) -> Vector2:
	var relative := world - player_position
	return center + Vector2(relative.x, relative.z) * scale

func _draw_coordinate_label(center: Vector2, scale: float, world: Vector3, label: String, color: Color) -> void:
	var point := _world_to_map(center, scale, world)
	var visible_rect := Rect2(Vector2(12, 12), size - Vector2(24, 24))
	if not visible_rect.grow(10).has_point(point):
		return
	if label == "YOU":
		draw_circle(point, 9.0, Color(0.10, 0.22, 0.24, 0.9))
		draw_circle(point, 5.0, color)
		draw_arc(point, 11.0, 0.0, TAU, 32, color, 1.5)
	elif label == "CHURCH LANDMARK":
		draw_circle(point, 6.0, color)
		draw_circle(point, 10.0, Color(color.r, color.g, color.b, 0.25), false, 1.5)
	else:
		draw_circle(point, 3.0, color)
	draw_string(ThemeDB.fallback_font, point + Vector2(10, -9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, color)
