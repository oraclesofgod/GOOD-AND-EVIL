extends Node3D
class_name GoodAndEvilDistrictRuntime

const NPC_SCENE: PackedScene = preload("res://scenes/npc.tscn")

@export_file("*.glb") var desktop_district_path: String = "res://assets/world/golden_hour_district/district.glb"
@export_file("*.glb") var mobile_district_path: String = "res://assets/world/golden_hour_district/district_mobile.glb"
@export_file("*.json") var desktop_manifest_path: String = "res://assets/world/golden_hour_district/district_manifest_desktop.json"
@export_file("*.json") var mobile_manifest_path: String = "res://assets/world/golden_hour_district/district_manifest_mobile.json"

var _district: Node3D
var selected_district_path: String = ""
var selected_manifest_path: String = ""

# Test override: 0 = detect platform, 1 = desktop, 2 = mobile.
@export_enum("Auto", "Desktop", "Mobile") var platform_override: int = 0

func _ready() -> void:
	var mobile := _uses_mobile_assets()
	selected_district_path = mobile_district_path if mobile else desktop_district_path
	selected_manifest_path = mobile_manifest_path if mobile else desktop_manifest_path
	var selected_path := selected_district_path
	var manifest_path := selected_manifest_path
	if not ResourceLoader.exists(selected_path):
		push_warning("The authored first district has not been generated yet: %s" % selected_path)
		return
	var packed := load(selected_path) as PackedScene
	if packed == null:
		push_error("District GLB did not import as a PackedScene: %s" % selected_path)
		return
	_district = packed.instantiate() as Node3D
	if _district == null:
		push_error("District root must be Node3D.")
		return
	_district.name = "FirstLivingDistrict"
	add_child(_district)
	_build_static_collision(manifest_path)
	_create_landmark_trigger()
	_create_expansion_boundaries()
	_spawn_test_population()

func _uses_mobile_assets() -> bool:
	if platform_override == 2:
		return true
	if platform_override == 1:
		return false
	return OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web")

func _build_static_collision(manifest_path: String) -> void:
	var ground := StaticBody3D.new()
	ground.name = "ContinuousDistrictGroundCollision"
	add_child(ground)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(600.0, 0.5, 600.0)
	ground_shape.shape = ground_box
	ground.position = Vector3(0.0, -0.25, 0.0)
	ground.add_child(ground_shape)

	if not FileAccess.file_exists(manifest_path):
		push_error("District collision manifest missing: %s" % manifest_path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not parsed is Dictionary:
		push_error("District collision manifest is invalid: %s" % manifest_path)
		return
	var building_segments: Variant = parsed.get("building_collision_segments", [])
	if building_segments is Array and not building_segments.is_empty():
		for segment in building_segments:
			if not segment is Dictionary:
				continue
			var dimensions: Variant = segment.get("dimensions", [])
			if not dimensions is Array or dimensions.size() != 3:
				continue
			_add_rotated_box_collision(
				"BuildingCollision",
				Vector3(float(segment.get("x", 0.0)), float(segment.get("center_height", 3.4)), -float(segment.get("y", 0.0))),
				Vector3(float(dimensions[0]), float(dimensions[2]), float(dimensions[1])),
				float(segment.get("rotation", 0.0))
			)
	else:
		var positions: Variant = parsed.get("building_positions", [])
		var footprint: Variant = parsed.get("building_footprint_meters", [9.6, 9.6])
		var collision_height := float(parsed.get("building_collision_height_meters", 6.8))
		if not positions is Array or not footprint is Array or footprint.size() != 2:
			push_error("District collision manifest has invalid building geometry.")
			return
		for item in positions:
			if not item is Dictionary or not item.has("x") or not item.has("y"):
				push_error("District collision manifest contains an invalid building position.")
				return
			_add_building_collision(
				Vector3(float(item["x"]), collision_height * 0.5, -float(item["y"])),
				Vector3(float(footprint[0]), collision_height, float(footprint[1]))
			)


	var curb_segments: Variant = parsed.get("curb_segments", [])
	if curb_segments is Array:
		for segment in curb_segments:
			if not segment is Dictionary:
				continue
			var curb_dimensions: Variant = segment.get("dimensions", [])
			if not curb_dimensions is Array or curb_dimensions.size() != 3:
				continue
			var curb_height := float(curb_dimensions[2])
			_add_box_collision(
				"CurbCollision",
				Vector3(float(segment.get("x", 0.0)), curb_height * 0.5, -float(segment.get("y", 0.0))),
				Vector3(float(curb_dimensions[0]), curb_height, float(curb_dimensions[1]))
			)

	var walkable_surfaces: Variant = parsed.get("walkable_surfaces", [])
	if walkable_surfaces is Array:
		for surface in walkable_surfaces:
			if not surface is Dictionary:
				continue
			var walkable_dimensions: Variant = surface.get("dimensions", [])
			if not walkable_dimensions is Array or walkable_dimensions.size() != 3:
				continue
			var thickness := float(walkable_dimensions[2])
			var top_z := float(surface.get("top_z", 0.08))
			_add_box_collision(
				"WalkableSurfaceCollision",
				Vector3(float(surface.get("x", 0.0)), top_z - thickness * 0.5, -float(surface.get("y", 0.0))),
				Vector3(float(walkable_dimensions[0]), thickness, float(walkable_dimensions[1]))
			)

	var lamp_positions: Variant = parsed.get("street_lamp_positions", [])
	if lamp_positions is Array:
		for lamp_item in lamp_positions:
			if lamp_item is Dictionary:
				_add_cylinder_collision(
					"StreetLampCollision",
					Vector3(float(lamp_item.get("x", 0.0)), 1.95, -float(lamp_item.get("y", 0.0))),
					0.13, 3.9
				)

	var prop_colliders: Variant = parsed.get("prop_colliders", [])
	if prop_colliders is Array:
		for prop in prop_colliders:
			if not prop is Dictionary:
				continue
			var prop_dimensions: Variant = prop.get("dimensions", [])
			if not prop_dimensions is Array or prop_dimensions.size() != 3:
				continue
			var prop_height := float(prop_dimensions[2])
			_add_box_collision(
				"StreetPropCollision",
				Vector3(float(prop.get("x", 0.0)), prop_height * 0.5, -float(prop.get("y", 0.0))),
				Vector3(float(prop_dimensions[0]), prop_height, float(prop_dimensions[1]))
			)

	var tree_positions: Variant = parsed.get("tree_positions", [])
	if tree_positions is Array:
		for tree_item in tree_positions:
			if tree_item is Dictionary:
				_add_cylinder_collision(
					"TreeTrunkCollision",
					Vector3(float(tree_item.get("x", 0.0)), 1.5, -float(tree_item.get("y", 0.0))),
					0.32, 3.0
				)

func _add_box_collision(collision_name: String, center: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name + "_" + str(get_child_count())
	body.position = center
	add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dimensions
	shape.shape = box
	body.add_child(shape)

func _add_rotated_box_collision(collision_name: String, center: Vector3, dimensions: Vector3, yaw: float) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name + "_" + str(get_child_count())
	body.position = center
	body.rotation.y = yaw
	add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dimensions
	shape.shape = box
	body.add_child(shape)

func _add_cylinder_collision(collision_name: String, center: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name + "_" + str(get_child_count())
	body.position = center
	add_child(body)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)

func _add_building_collision(center: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "BuildingCollision_" + str(get_child_count())
	body.position = center
	add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dimensions
	shape.shape = box
	body.add_child(shape)

func _create_landmark_trigger() -> void:
	var trigger := Area3D.new()
	trigger.name = "ChurchLandmarkTrigger"
	trigger.position = Vector3(47.0, 1.0, -26.0)
	trigger.collision_layer = 0
	trigger.collision_mask = 2
	trigger.monitoring = true
	add_child(trigger)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 4.2
	shape.shape = sphere
	trigger.add_child(shape)
	trigger.body_entered.connect(_on_landmark_body_entered)

func _on_landmark_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if GoodAndEvilSaveService.checkpoint() == "church_landmark":
		return
	GoodAndEvilSaveService.set_checkpoint("church_landmark")
	GoodAndEvilSaveService.set_spawn_transform(Transform3D(Basis.IDENTITY, Vector3(40.0, 0.15, -26.0)))
	var director := get_tree().get_first_node_in_group("mission_director") as GoodAndEvilMissionDirector
	if director != null:
		director.add_objective_progress()


func _spawn_test_population() -> void:
	var routes := [
		{
			"name": "DistrictResident_A",
			"points": PackedVector3Array([Vector3(-36.0, 0.12, -9.0), Vector3(0.0, 0.12, -9.0), Vector3(36.0, 0.12, -9.0), Vector3(0.0, 0.12, -9.0)]),
			"palette": {"top": Color("#29465a"), "bottom": Color("#252a32"), "shoes": Color("#15191d")},
		},
		{
			"name": "DistrictResident_B",
			"points": PackedVector3Array([Vector3(36.0, 0.12, 9.0), Vector3(0.0, 0.12, 9.0), Vector3(-36.0, 0.12, 9.0), Vector3(0.0, 0.12, 9.0)]),
			"palette": {"top": Color("#5a302d"), "bottom": Color("#30343a"), "shoes": Color("#171717")},
		},
		{
			"name": "DistrictResident_C",
			"points": PackedVector3Array([Vector3(65.0, 0.12, 60.0), Vector3(65.0, 0.12, 0.0), Vector3(65.0, 0.12, -60.0), Vector3(65.0, 0.12, 0.0)]),
			"palette": {"top": Color("#526044"), "bottom": Color("#292d2b"), "shoes": Color("#171a18")},
		},
	]
	for route in routes:
		var npc := NPC_SCENE.instantiate() as CharacterBody3D
		if npc == null:
			push_error("Could not instantiate the district NPC scene.")
			continue
		npc.name = route["name"]
		add_child(npc)
		npc.call("configure_route", route["points"], route["palette"])

func _create_expansion_boundaries() -> void:
	# A clean, continuous perimeter keeps unfinished districts out of view and
	# makes the playable footprint explicit without filling it with placeholders.
	var barrier_material := StandardMaterial3D.new()
	barrier_material.albedo_color = Color(0.12, 0.42, 0.56, 0.18)
	barrier_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	barrier_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	barrier_material.emission_enabled = true
	barrier_material.emission = Color(0.10, 0.48, 0.68)
	barrier_material.emission_energy_multiplier = 0.45

	var boundaries := [
		{"name": "North", "center": Vector3(0.0, 2.0, -102.0), "size": Vector3(204.0, 4.0, 0.65), "lock": Vector3(0.0, 0.0, -99.0), "rotation": 0.0, "strip": Vector3(204.0, 0.12, 0.9)},
		{"name": "South", "center": Vector3(0.0, 2.0, 102.0), "size": Vector3(204.0, 4.0, 0.65), "lock": Vector3(0.0, 0.0, 99.0), "rotation": PI, "strip": Vector3(204.0, 0.12, 0.9)},
		{"name": "East", "center": Vector3(102.0, 2.0, 0.0), "size": Vector3(0.65, 4.0, 204.0), "lock": Vector3(99.0, 0.0, 0.0), "rotation": -PI * 0.5, "strip": Vector3(0.9, 0.12, 204.0)},
		{"name": "West", "center": Vector3(-102.0, 2.0, 0.0), "size": Vector3(0.65, 4.0, 204.0), "lock": Vector3(-99.0, 0.0, 0.0), "rotation": PI * 0.5, "strip": Vector3(0.9, 0.12, 204.0)},
	]
	for boundary in boundaries:
		var wall := StaticBody3D.new()
		wall.name = "LockedExpansionBoundary_" + boundary["name"]
		wall.position = boundary["center"]
		add_child(wall)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = boundary["size"]
		collision.shape = shape
		wall.add_child(collision)

		var visual := MeshInstance3D.new()
		visual.name = "BoundaryEnergyScreen"
		var screen := BoxMesh.new()
		screen.size = boundary["size"]
		visual.mesh = screen
		visual.material_override = barrier_material
		wall.add_child(visual)

		var strip := MeshInstance3D.new()
		strip.name = "BoundaryGroundTreatment"
		var strip_mesh := BoxMesh.new()
		strip_mesh.size = boundary["strip"]
		strip.mesh = strip_mesh
		strip.position = Vector3(boundary["center"].x, 0.06, boundary["center"].z)
		strip.material_override = barrier_material
		add_child(strip)

		_create_floating_lock(boundary["name"], boundary["lock"], float(boundary["rotation"]))

func _create_floating_lock(label: String, position: Vector3, facing: float) -> void:
	var marker := Node3D.new()
	marker.name = "ExpansionLock_" + label
	marker.position = position
	marker.rotation.y = facing
	add_child(marker)

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("#d9b66b")
	gold.metallic = 0.72
	gold.roughness = 0.28
	gold.emission_enabled = true
	gold.emission = Color("#8b672e")
	gold.emission_energy_multiplier = 0.35

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.25, 1.75, 0.34)
	body.mesh = body_mesh
	body.position = Vector3(0.0, 4.35, 0.0)
	body.material_override = gold
	marker.add_child(body)

	for side in [-1.0, 1.0]:
		var shackle_leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.22, 0.95, 0.22)
		shackle_leg.mesh = leg_mesh
		shackle_leg.position = Vector3(side * 0.52, 5.62, 0.0)
		shackle_leg.material_override = gold
		marker.add_child(shackle_leg)
	var shackle_top := MeshInstance3D.new()
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(1.26, 0.22, 0.22)
	shackle_top.mesh = top_mesh
	shackle_top.position = Vector3(0.0, 6.08, 0.0)
	shackle_top.material_override = gold
	marker.add_child(shackle_top)

	var keyhole := MeshInstance3D.new()
	var keyhole_mesh := CylinderMesh.new()
	keyhole_mesh.top_radius = 0.13
	keyhole_mesh.bottom_radius = 0.13
	keyhole_mesh.height = 0.08
	keyhole.mesh = keyhole_mesh
	keyhole.position = Vector3(0.0, 4.32, 0.22)
	keyhole.rotation.x = PI * 0.5
	keyhole.material_override = StandardMaterial3D.new()
	keyhole.material_override.albedo_color = Color("#20252b")
	marker.add_child(keyhole)

	var caption := Label3D.new()
	caption.text = "AREA LOCKED  •  EXPANSION AHEAD"
	caption.position = Vector3(0.0, 3.15, 0.0)
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.font_size = 42
	caption.pixel_size = 0.008
	caption.outline_size = 7
	caption.modulate = Color("#f1dfb5")
	marker.add_child(caption)
