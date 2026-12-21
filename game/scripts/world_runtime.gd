extends Node3D
class_name GoodAndEvilDistrictRuntime

@export_file("*.glb") var desktop_district_path: String = "res://assets/world/golden_hour_district/district.glb"
@export_file("*.glb") var mobile_district_path: String = "res://assets/world/golden_hour_district/district_mobile.glb"

var _district: Node3D

func _ready() -> void:
	var selected_path := mobile_district_path if OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web") else desktop_district_path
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
	_build_authored_static_collision()
	_create_landmark_trigger()

# Collision is authored alongside the environment. Never guess building or ground
# dimensions from a layout that may change independently of the visible GLB.
func _build_authored_static_collision() -> void:
	var collision_meshes: Array[MeshInstance3D] = []
	_collect_authored_collision_meshes(_district, collision_meshes)
	for mesh_instance in collision_meshes:
		mesh_instance.create_trimesh_collision()
		mesh_instance.visible = false
		mesh_instance.add_to_group("world_collision_source")
	if collision_meshes.is_empty():
		push_warning("District has no explicitly named collision meshes. World collision remains disabled until authored collision geometry is supplied.")

func _collect_authored_collision_meshes(node: Node, output: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			var mesh_instance := child as MeshInstance3D
			var node_name := mesh_instance.name.to_lower()
			if node_name.ends_with("_collision") or node_name.ends_with("_collider"):
				if mesh_instance.mesh != null:
					output.append(mesh_instance)
		_collect_authored_collision_meshes(child, output)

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
