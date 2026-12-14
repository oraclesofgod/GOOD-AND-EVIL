extends Node3D
## Runtime-generated diagnostic street network. Geometry is intentionally simple;
## the road graph and collision are real, but this is not final environment art.

const ROAD_WIDTH := 8.0
const SIDEWALK_WIDTH := 2.2
const ROAD_Y := 0.035
const SIDEWALK_Y := 0.12
const CURVE_STEPS := 5

var road_material: StandardMaterial3D
var sidewalk_material: StandardMaterial3D
var road_marking_material: StandardMaterial3D

func _ready() -> void:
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
	_build_network()

func _build_network() -> void:
	var roads := [
		# Main street: a broad, gentle S-curve through the district.
		[Vector2(-3.0, 27.0), Vector2(-2.0, 16.0), Vector2(0.0, 5.0), Vector2(1.5, -7.0), Vector2(3.0, -18.0), Vector2(2.0, -27.0)],
		# Cross street creates a clear four-way junction at the district centre.
		[Vector2(-27.0, 0.0), Vector2(-15.0, 0.0), Vector2(0.0, 0.0), Vector2(15.0, 0.0), Vector2(27.0, 0.0)],
		# Local connector branches from the main street to form a T-junction.
		[Vector2(1.0, -16.0), Vector2(9.0, -16.0), Vector2(18.0, -17.0), Vector2(27.0, -19.0)]
	]
	for points in roads:
		var smooth_points := _smooth_polyline(points)
		_add_strip(smooth_points, ROAD_WIDTH, ROAD_Y, road_material, "Road")
		_add_strip(smooth_points, ROAD_WIDTH + SIDEWALK_WIDTH * 2.0, SIDEWALK_Y, sidewalk_material, "SidewalkBase", ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5 + SIDEWALK_WIDTH)
		_add_strip(smooth_points, ROAD_WIDTH + SIDEWALK_WIDTH * 2.0, SIDEWALK_Y, sidewalk_material, "SidewalkBase", -ROAD_WIDTH * 0.5 - SIDEWALK_WIDTH, -ROAD_WIDTH * 0.5)

	_add_junction(Vector2(0.0, 0.0), 6.0, "FourWayJunction")
	_add_junction(Vector2(1.0, -16.0), 5.2, "TJunction")
	for points in roads:
		_add_dashed_centerline(_smooth_polyline(points))


func _add_dashed_centerline(points: PackedVector2Array) -> void:
	# Short, separated dashes follow each road's actual curve rather than
	# drawing a straight line through bends and junctions.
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
	return point.distance_to(Vector2.ZERO) < 7.0 or point.distance_to(Vector2(1.0, -16.0)) < 6.0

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

func _add_strip(points: PackedVector2Array, _unused_width: float, y: float, material: Material, node_prefix: String, inner_offset: float = -1.0, outer_offset: float = -1.0, create_collision: bool = true) -> void:
	var left_offset := inner_offset
	var right_offset := outer_offset
	if inner_offset == -1.0 and outer_offset == -1.0:
		left_offset = -ROAD_WIDTH * 0.5
		right_offset = ROAD_WIDTH * 0.5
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
