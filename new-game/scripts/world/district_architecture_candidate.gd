extends Node3D
## Authored architectural massing study for the district blockout.
## This is a geometry/layout candidate, not final licensed environment art.

const BUILDINGS := [
	{"name": "WestCorner", "position": Vector3(-22, 0, -23), "height": 10.5, "width": 10.0, "depth": 13.0, "floors": 3, "tone": Color(0.48, 0.39, 0.29), "accent": Color(0.76, 0.66, 0.49), "style": 0},
	{"name": "WestTerrace", "position": Vector3(-22, 0, 23), "height": 8.0, "width": 10.0, "depth": 13.0, "floors": 2, "tone": Color(0.34, 0.40, 0.39), "accent": Color(0.68, 0.69, 0.60), "style": 1},
	{"name": "EastCorner", "position": Vector3(22, 0, -23), "height": 12.0, "width": 10.0, "depth": 13.0, "floors": 4, "tone": Color(0.39, 0.43, 0.47), "accent": Color(0.72, 0.73, 0.69), "style": 2},
	{"name": "EastTerrace", "position": Vector3(22, 0, 23), "height": 9.0, "width": 10.0, "depth": 13.0, "floors": 3, "tone": Color(0.51, 0.43, 0.34), "accent": Color(0.80, 0.70, 0.55), "style": 3}
]

var glass_material: StandardMaterial3D
var dark_material: StandardMaterial3D
var concrete_material: StandardMaterial3D

func _ready() -> void:
	_create_shared_materials()
	for spec in BUILDINGS:
		_build_building(spec)

func _create_shared_materials() -> void:
	glass_material = StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.075, 0.13, 0.16, 1.0)
	glass_material.metallic = 0.18
	glass_material.roughness = 0.24
	dark_material = StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.12, 0.13, 0.13, 1.0)
	dark_material.roughness = 0.82
	concrete_material = StandardMaterial3D.new()
	concrete_material.albedo_color = Color(0.58, 0.55, 0.49, 1.0)
	concrete_material.roughness = 0.92

func _build_building(spec: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = String(spec.name)
	body.add_to_group("district_architecture_candidate")
	body.position = spec.position
	add_child(body)

	var collision := CollisionShape3D.new()
	collision.name = "BuildingCollision"
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(float(spec.width), float(spec.height), float(spec.depth))
	collision.shape = collision_shape
	collision.position.y = float(spec.height) * 0.5
	body.add_child(collision)

	var wall_material := StandardMaterial3D.new()
	wall_material.albedo_color = spec.tone
	wall_material.roughness = 0.9
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = spec.accent
	trim_material.roughness = 0.82

	var width: float = float(spec.width)
	var depth: float = float(spec.depth)
	var height: float = float(spec.height)
	var floors: int = int(spec.floors)
	var wall := _box("MainMasonry", Vector3(0, height * 0.5, 0), Vector3(width - 0.35, height - 0.25, depth - 0.35), wall_material)
	body.add_child(wall)

	# A heavier plinth and a readable ground-floor commercial frontage.
	_add_band(body, "StonePlinth", 0.42, 0.34, width, depth, concrete_material)
	_add_band(body, "FloorStringCourse", 3.35, 0.16, width + 0.08, depth + 0.08, trim_material)
	_add_band(body, "RoofCornice", height - 0.38, 0.34, width + 0.42, depth + 0.42, trim_material)
	_add_band(body, "ParapetCap", height - 0.08, 0.16, width + 0.52, depth + 0.52, dark_material)

	_add_storefront(body, width, depth, trim_material, int(spec.style))
	for floor_index in range(1, floors):
		var floor_y := 3.35 + float(floor_index - 1) * 2.55 + 1.45
		_add_window_row(body, width, depth, floor_y, trim_material, int(spec.style), floor_index)

	_add_roof_details(body, width, depth, height, trim_material, int(spec.style))

func _box(node_name: String, position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.material_override = material
	return mesh_instance

func _add_band(parent: Node3D, node_name: String, y: float, thickness: float, width: float, depth: float, material: Material) -> void:
	var front := _box(node_name + "Front", Vector3(0, y, -depth * 0.5), Vector3(width, thickness, 0.18), material)
	var rear := _box(node_name + "Rear", Vector3(0, y, depth * 0.5), Vector3(width, thickness, 0.18), material)
	var left := _box(node_name + "Left", Vector3(-width * 0.5, y, 0), Vector3(0.18, thickness, depth), material)
	var right := _box(node_name + "Right", Vector3(width * 0.5, y, 0), Vector3(0.18, thickness, depth), material)
	parent.add_child(front)
	parent.add_child(rear)
	parent.add_child(left)
	parent.add_child(right)

func _add_storefront(parent: Node3D, width: float, depth: float, trim: Material, style: int) -> void:
	for side_sign in [-1.0, 1.0]:
		var z: float := side_sign * (depth * 0.5 + 0.035)
		var pane_width := 2.15 if style != 2 else 1.65
		for window_index in range(2):
			var x: float := (float(window_index) - 0.5) * (width * 0.46)
			parent.add_child(_box("ShopfrontGlass", Vector3(x, 1.85, z), Vector3(pane_width, 2.35, 0.10), glass_material))
			parent.add_child(_box("ShopfrontFrame", Vector3(x, 3.08, z), Vector3(pane_width + 0.16, 0.12, 0.18), trim))
		parent.add_child(_box("ShopfrontSignBand", Vector3(0, 3.22, z), Vector3(width - 0.8, 0.32, 0.24), dark_material))
		parent.add_child(_box("EntryDoor", Vector3(0, 1.55, z), Vector3(0.95, 2.7, 0.12), trim))

func _add_window_row(parent: Node3D, width: float, depth: float, y: float, trim: Material, style: int, floor_index: int) -> void:
	var count := 3 if style == 2 else 2
	for side_sign in [-1.0, 1.0]:
		var z: float := side_sign * (depth * 0.5 + 0.035)
		for index in range(count):
			var x: float := (float(index) - float(count - 1) * 0.5) * (width * 0.72 / float(maxi(count - 1, 1)))
			_add_window(parent, Vector3(x, y, z), Vector2(1.35 if style != 1 else 1.55, 1.55), trim, "FrontWindow")
	for side_sign in [-1.0, 1.0]:
		var x: float := side_sign * (width * 0.5 + 0.035)
		for index in range(2):
			var z: float := (float(index) - 0.5) * (depth * 0.66)
			_add_window(parent, Vector3(x, y, z), Vector2(1.45, 1.55), trim, "SideWindow")
	if style == 0 and floor_index == 1:
		for side_sign in [-1.0, 1.0]:
			var z: float := side_sign * (depth * 0.5 + 0.28)
			parent.add_child(_box("BalconySlab", Vector3(0, y - 0.92, z), Vector3(width * 0.72, 0.12, 0.72), concrete_material))
			parent.add_child(_box("BalconyRail", Vector3(0, y - 0.35, z + side_sign * 0.30), Vector3(width * 0.72, 0.08, 0.08), dark_material))

func _add_window(parent: Node3D, position: Vector3, dimensions: Vector2, trim: Material, node_name: String) -> void:
	var pane := _box(node_name + "Glass", position, Vector3(dimensions.x, dimensions.y, 0.10), glass_material)
	parent.add_child(pane)
	var frame_depth := 0.18
	parent.add_child(_box(node_name + "Lintel", position + Vector3(0, dimensions.y * 0.5 + 0.10, 0), Vector3(dimensions.x + 0.24, 0.16, frame_depth), trim))
	parent.add_child(_box(node_name + "Sill", position - Vector3(0, dimensions.y * 0.5 + 0.10, 0), Vector3(dimensions.x + 0.30, 0.18, frame_depth), trim))
	for side_sign in [-1.0, 1.0]:
		parent.add_child(_box(node_name + "Jamb", position + Vector3(side_sign * (dimensions.x * 0.5 + 0.06), 0, 0), Vector3(0.12, dimensions.y + 0.18, frame_depth), trim))

func _add_roof_details(parent: Node3D, width: float, depth: float, height: float, trim: Material, style: int) -> void:
	var service_width := 2.2 + float(style) * 0.25
	parent.add_child(_box("RoofServiceCore", Vector3(width * 0.20, height + 0.45, depth * 0.18), Vector3(service_width, 0.9, 2.1), concrete_material))
	parent.add_child(_box("RoofVent", Vector3(-width * 0.22, height + 0.25, -depth * 0.20), Vector3(1.0, 0.45, 0.85), dark_material))
	if style == 2:
		parent.add_child(_box("RoofCanopy", Vector3(0, height + 0.85, 0), Vector3(width * 0.68, 0.12, depth * 0.55), trim))
