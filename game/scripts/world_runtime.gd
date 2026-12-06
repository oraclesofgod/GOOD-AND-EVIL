extends Node3D
class_name GoodAndEvilDistrictRuntime

@export_file("*.glb") var desktop_district_path: String = "res://assets/world/golden_hour_district/district.glb"
@export_file("*.glb") var mobile_district_path: String = "res://assets/world/golden_hour_district/district_mobile.glb"

var _district: Node3D

func _ready() -> void:
	var selected_path := mobile_district_path if OS.has_feature("android") or OS.has_feature("ios") else desktop_district_path
	if not ResourceLoader.exists(selected_path):
		push_warning("The authored golden-hour district has not been generated yet: %s" % selected_path)
		return
	var packed := load(selected_path) as PackedScene
	if packed == null:
		push_error("District GLB did not import as a PackedScene: %s" % selected_path)
		return
	_district = packed.instantiate() as Node3D
	if _district == null:
		push_error("District root must be Node3D.")
		return
	_district.name = "GoldenHourDistrict"
	add_child(_district)
	_build_static_collision()
	_create_landmark_trigger()

func _build_static_collision() -> void:
	var ground := StaticBody3D.new()
	ground.name = "DistrictGroundCollision"
	add_child(ground)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(120.0, 0.5, 60.0)
	ground_shape.shape = ground_box
	ground.position = Vector3(0.0, -0.22, 0.0)
	ground.add_child(ground_shape)

	var house_x_positions: Array[float] = [-32.0, -16.0, 0.0, 16.0, 32.0] if OS.has_feature("android") or OS.has_feature("ios") else [-38.0, -19.0, 0.0, 19.0, 38.0]
	for side in [-1.0, 1.0]:
		for x in house_x_positions:
			_add_building_collision(Vector3(x, 3.0, -side * 16.0), Vector3(10.2, 6.2, 9.2))
	_add_building_collision(Vector3(47.0, 8.8, -26.0), Vector3(12.0, 17.6, 12.0))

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
