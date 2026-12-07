extends Node3D
class_name GoodAndEvilDistrictRuntime

@export_file("*.glb") var desktop_district_path: String = "res://assets/world/golden_hour_district/district.glb"
@export_file("*.glb") var mobile_district_path: String = "res://assets/world/golden_hour_district/district_mobile.glb"
@export_file("*.json") var desktop_manifest_path: String = "res://assets/world/golden_hour_district/district_manifest_desktop.json"
@export_file("*.json") var mobile_manifest_path: String = "res://assets/world/golden_hour_district/district_manifest_mobile.json"

var _district: Node3D

func _ready() -> void:
	var mobile := OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web")
	var selected_path := mobile_district_path if mobile else desktop_district_path
	var manifest_path := mobile_manifest_path if mobile else desktop_manifest_path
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
	var positions: Variant = parsed.get("building_positions", [])
	var footprint: Variant = parsed.get("building_footprint_meters", [9.6, 9.6])
	var collision_height := float(parsed.get("building_collision_height_meters", 6.2))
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

func _add_building_collision(center: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "BuildingCollision"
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
	trigger.collision_mask = 1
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
