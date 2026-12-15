extends Node3D
## Diagnostic street network with continuous road collision, junction-aware
## sidewalks, corner pads and marked pedestrian crossings. Not final road art.

const ROAD_WIDTH := 8.0
const SIDEWALK_WIDTH := 2.2
const ROAD_Y := 0.035
const SIDEWALK_Y := 0.12
const CURVE_STEPS := 5
const FOUR_WAY_CENTER := Vector2(0.0, 0.0)
const T_JUNCTION_CENTER := Vector2(1.0, -16.0)
const SIDEWALK_JUNCTION_CLEARANCE := ROAD_WIDTH * 0.5 + SIDEWALK_WIDTH

var road_material: StandardMaterial3D
var sidewalk_material: StandardMaterial3D
var road_marking_material: StandardMaterial3D
var crosswalk_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_network()

func _create_materials() -> void:
	road_material = StandardMaterial3D.new()
	road_material.albedo_color = Color(0.075, 0.085, 0.095, 1.0)
	road_material.roughness = 0.88
	sidewalk_material = StandardMaterial3D.new()
	sidewalk_material.albedo_color = Color(0.48, 0.47, 0.43, 1.0)
	sidewalk_material.roughness = 0.92
	road_marking_material = StandardMaterial3D.new()
	road_marking_material.albedo_color = Color(0.92, 0.78, 0.28, 1.0)
	road_marking_material.roughness = 0.72
	road_marking_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crosswalk_material = StandardMaterial3D.new()
	crosswalk_material.albedo_color = Color(0.86, 0.87, 0.82, 1.0)
	crosswalk_material.roughness = 0.82
	crosswalk_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _build_network() -> void:
	var main_path := _smooth_polyline([
		Vector2(-3.0, 27.0), Vector2(-2.0, 16.0), Vector2(0.0, 5.0),
		Vector2(1.5, -7.0), Vector2(3.0, -18.0), Vector2(2.0, -27.0)
	])
	var cross_path := _smooth_polyline([
		Vector2(-27.0, 0.0), Vector2(-15.0, 0.0), Vector2(0.0, 0.0),
		Vector2(15.0, 0.0), Vector2(27.0, 0.0)
	])
	var connector_path := _smooth_polyline([
		Vector2(1.0, -16.0), Vector2(9.0, -16.0),
		Vector2(18.0, -17.0), Vector2(27.0, -19.0)
	])
	var roads: Array[PackedVector2Array] = [main_path, cross_path, connector_path]

	for points in roads:
		_add_strip(points, ROAD_WIDTH, ROAD_Y, road_material, "Road")
		_add_sidewalk_side(points, ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5 + SIDEWALK_WIDTH, "SidewalkPositive")
		_add_sidewalk_side(points, -ROAD_WIDTH * 0.5 - SIDEWALK_WIDTH, -ROAD_WIDTH * 0.5, "SidewalkNegative")

	_add_junction(FOUR_WAY_CENTER, 6.0, "FourWayJunction")
	_add_junction(T_JUNCTION_CENTER, 5.2, "TJunction")

	_add_junction_corner_pads(FOUR_WAY_CENTER, main_path, cross_path, true, "FourWayCorner")
	_add_junction_corner_pads(T_JUNCTION_CENTER, main_path, connector_path, false, "TCorner")

	_add_crosswalks(FOUR_WAY_CENTER, main_path, cross_path, true, "FourWayCrosswalk")
	_add_crosswalks(T_JUNCTION_CENTER, main_path, connector_path, false, "TCrosswalk")

	for points in roads:
		_add_dashed_centerline(points)

func _add_sidewalk_side(points: PackedVector2Array, inner_offset: float, outer_offset: float, node_prefix: String) -> void:
	var segment := PackedVector2Array()
	for point in points:
		if _inside_junction_clearance(point):
			_flush_sidewalk_segment(segment, inner_offset, outer_offset, node_prefix)
			segment = PackedVector2Array()
		else:
			segment.append(point)
	_flush_sidewalk_segment(segment, inner_offset, outer_offset, node_prefix)

func _flush_sidewalk_segment(segment: PackedVector2Array, inner_offset: float, outer_offset: float, node_prefix: String) -> void:
	if segment.size() >= 2:
		_add_strip(segment, SIDEWALK_WIDTH, SIDEWALK_Y, sidewalk_material, node_prefix, inner_offset, outer_offset)

func _inside_junction_clearance(point: Vector2) -> bool:
	return point.distance_to(FOUR_WAY_CENTER) < SIDEWALK_JUNCTION_CLEARANCE or point.distance_to(T_JUNCTION_CENTER) < SIDEWALK_JUNCTION_CLEARANCE

func _add_junction_corner_pads(center: Vector2, road_a: PackedVector2Array, road_b: PackedVector2Array, four_way: bool, node_prefix: String) -> void:
	var axis_a := _axis_at_nearest_point(road_a, center)
	var axis_b := _axis_at_nearest_point(road_b, center)
	if four_way:
		for sign_a in [-1, 1]:
			for sign_b in [-1, 1]:
				_add_corner_pad(center, axis_a, axis_b, sign_a, sign_b, node_prefix)
	else:
		# The side street joins from the positive axis_b direction, producing
		# two pedestrian corners while the opposite sidewalk stays continuous.
		for sign_a in [-1, 1]:
			_add_corner_pad(center, axis_a, axis_b, sign_a, 1, node_prefix)

func _axis_at_nearest_point(points: PackedVector2Array, center: Vector2) -> Vector2:
	if points.size() < 2:
		return Vector2.RIGHT
	var nearest_index := 0
	var nearest_distance := INF
	for index in range(points.size()):
		var distance := points[index].distance_squared_to(center)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = index
	var before := points[maxi(nearest_index - 1, 0)]
	var after := points[mini(nearest_index + 1, points.size() - 1)]
	var axis := (after - before).normalized()
	return axis if axis.length_squared() > 0.001 else Vector2.RIGHT

func _add_corner_pad(center: Vector2, axis_a: Vector2, axis_b: Vector2, sign_a: int, sign_b: int, node_prefix: String) -> void:
	var inner := ROAD_WIDTH * 0.5
	var outer := inner + SIDEWALK_WIDTH
	var p00 := center + axis_a * float(sign_a) * inner + axis_b * float(sign_b) * inner
	var p10 := center + axis_a * float(sign_a) * outer + axis_b * float(sign_b) * inner
	var p01 := center + axis_a * float(sign_a) * inner + axis_b * float(sign_b) * outer
	var p11 := center + axis_a * float(sign_a) * outer + axis_b * float(sign_b) * outer
	var vertices := PackedVector3Array([
		Vector3(p00.x, SIDEWALK_Y, p00.y),
		Vector3(p10.x, SIDEWALK_Y, p10.y),
		Vector3(p01.x, SIDEWALK_Y, p01.y),
		Vector3(p11.x, SIDEWALK_Y, p11.y)
	])
	var axis_cross := (p10 - p00).cross(p01 - p00)
	var indices := PackedInt32Array()
	if axis_cross > 0.0:
		indices.append_array(PackedInt32Array([0, 2, 1, 1, 2, 3]))
	else:
		indices.append_array(PackedInt32Array([0, 1, 2, 1, 3, 2]))
	_create_surface(vertices, indices, sidewalk_material, node_prefix, true)
	get_child(get_child_count() - 1).add_to_group("district_junction_corner")

func _add_crosswalks(center: Vector2, road_a: PackedVector2Array, road_b: PackedVector2Array, four_way: bool, node_prefix: String) -> void:
	var axis_a := _axis_at_nearest_point(road_a, center)
	var axis_b := _axis_at_nearest_point(road_b, center)
	for approach_sign in [-1, 1]:
		_add_crosswalk_approach(center, axis_a, axis_b, approach_sign, node_prefix + "A")
		if four_way:
			_add_crosswalk_approach(center, axis_b, axis_a, approach_sign, node_prefix + "B")
	if not four_way:
		_add_crosswalk_approach(center, axis_b, axis_a, 1, node_prefix + "Branch")

func _add_crosswalk_approach(center: Vector2, road_axis: Vector2, across_axis: Vector2, approach_sign: int, node_prefix: String) -> void:
	const STRIPE_COUNT := 5
	const STRIPE_LENGTH := 0.42
	const STRIPE_SPACING := 0.76
	const HALF_CROSSING_WIDTH := ROAD_WIDTH * 0.5 - 0.55
	for stripe_index in range(STRIPE_COUNT):
		var distance := 6.7 + float(stripe_index) * STRIPE_SPACING
		var stripe_center := center + road_axis * float(approach_sign) * distance
		var stripe_points := PackedVector2Array([
			stripe_center - across_axis * HALF_CROSSING_WIDTH,
			stripe_center + across_axis * HALF_CROSSING_WIDTH
		])
		_add_strip(
			stripe_points,
			STRIPE_LENGTH,
			ROAD_Y + 0.018,
			crosswalk_material,
			"CrosswalkStripe",
			-STRIPE_LENGTH * 0.5,
			STRIPE_LENGTH * 0.5,
			false
		)
		get_child(get_child_count() - 1).add_to_group("district_crosswalk_stripe")

func _add_dashed_centerline(points: PackedVector2Array) -> void:
	var dash_length := 3
	var gap_length := 3
	var cursor := 0
	while cursor < points.size() - 1:
		var dash_end := mini(cursor + dash_length, points.size() - 1)
		var dash_points := PackedVector2Array()
		for index in range(cursor, dash_end + 1):
			dash_points.append(points[index])
		if dash_points.size() >= 2:
			var midpoint := (dash_points[0] + dash_points[dash_points.size() - 1]) * 0.5
			if not _is_junction_clearance(midpoint):
				_add_strip(dash_points, 0.18, ROAD_Y + 0.012, road_marking_material, "CentreLine", -0.09, 0.09, false)
		cursor = dash_end + gap_length

func _is_junction_clearance(point: Vector2) -> bool:
	return point.distance_to(FOUR_WAY_CENTER) < 11.0 or point.distance_to(T_JUNCTION_CENTER) < 10.0

func _smooth_polyline(points: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 2, points.size() - 1)]
		for step in range(CURVE_STEPS):
			var t := float(step) / float(CURVE_STEPS)
			var p := 0.5 * ((2.0 * a) + (-before + b) * t + (2.0 * before - 5.0 * a + 4.0 * b - after) * t * t + (-before + 3.0 * a - 3.0 * b + after) * t * t * t)
			result.append(p)
	result.append(points[points.size() - 1])
	return result

func _add_strip(points: PackedVector2Array, width: float, y: float, material: Material, node_prefix: String, inner_offset: float = -1.0, outer_offset: float = -1.0, create_collision: bool = true) -> void:
	var left_offset := inner_offset
	var right_offset := outer_offset
	if inner_offset == -1.0 and outer_offset == -1.0:
		left_offset = -width * 0.5
		right_offset = width * 0.5
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in range(points.size()):
		var tangent: Vector2
		if i == 0:
			tangent = (points[1] - points[0]).normalized()
		elif i == points.size() - 1:
			tangent = (points[i] - points[i - 1]).normalized()
		else:
			tangent = (points[i + 1] - points[i - 1]).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		var left := points[i] + normal * left_offset
		var right := points[i] + normal * right_offset
		vertices.append(Vector3(left.x, y, left.y))
		vertices.append(Vector3(right.x, y, right.y))
	for i in range(points.size() - 1):
		var base := i * 2
		indices.append_array(PackedInt32Array([base, base + 2, base + 1, base + 1, base + 2, base + 3]))
	_create_surface(vertices, indices, material, node_prefix, create_collision)

func _add_junction(center: Vector2, radius: float, node_name: String) -> void:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	vertices.append(Vector3(center.x, ROAD_Y, center.y))
	var segments := 32
	for i in range(segments):
		var angle := TAU * float(i) / float(segments)
		vertices.append(Vector3(center.x + cos(angle) * radius, ROAD_Y, center.y + sin(angle) * radius))
	for i in range(segments):
		indices.append_array(PackedInt32Array([0, ((i + 1) % segments) + 1, i + 1]))
	_create_surface(vertices, indices, road_material, node_name)

func _create_surface(vertices: PackedVector3Array, indices: PackedInt32Array, material: Material, node_name: String, create_collision: bool = true) -> void:
	var normals := PackedVector3Array()
	for _vertex in vertices:
		normals.append(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	if not create_collision:
		var marking := MeshInstance3D.new()
		marking.name = node_name
		marking.mesh = mesh
		add_child(marking)
		return
	var body := StaticBody3D.new()
	body.name = node_name
	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	visual.mesh = mesh
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)
