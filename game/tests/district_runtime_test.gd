extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not _validate_camera_relative_movement():
		quit(1)
		return
	for district_path in [
		"res://assets/world/golden_hour_district/district.glb",
		"res://assets/world/golden_hour_district/district_mobile.glb",
	]:
		var district_scene := load(district_path) as PackedScene
		if district_scene == null:
			push_error("District runtime test: GLB failed to import: %s" % district_path)
			quit(1)
			return
		var instance := district_scene.instantiate()
		if instance == null or _count_mesh_instances(instance) < 50:
			push_error("District runtime test: GLB failed to instantiate or has insufficient geometry: %s" % district_path)
			quit(1)
			return
		instance.free()

	if not await _validate_platform(1, "res://assets/world/golden_hour_district/district_mobile.glb", "res://assets/world/golden_hour_district/district_manifest_desktop.json"):
		quit(1)
		return
	if not await _validate_platform(2, "res://assets/world/golden_hour_district/district_mobile.glb", "res://assets/world/golden_hour_district/district_manifest_mobile.json"):
		quit(1)
		return
	print("PASS district runtime: desktop and forced-mobile selectors, GLBs and collision manifests validated independently.")
	quit(0)

func _validate_platform(mode: int, expected_glb: String, expected_manifest: String) -> bool:
	var packed := load("res://scenes/world.tscn") as PackedScene
	if packed == null:
		push_error("District runtime test: world scene failed to load.")
		return false
	var world := packed.instantiate()
	world.set("platform_override", mode)
	root.add_child(world)
	await process_frame
	await process_frame

	if world.get("selected_district_path") != expected_glb:
		push_error("District runtime test: platform override %d selected wrong GLB: %s" % [mode, world.get("selected_district_path")])
		world.queue_free()
		return false
	if world.get("selected_manifest_path") != expected_manifest:
		push_error("District runtime test: platform override %d selected wrong manifest: %s" % [mode, world.get("selected_manifest_path")])
		world.queue_free()
		return false
	if world.get_node_or_null("FirstLivingDistrict") == null:
		push_error("District runtime test: selected district did not instantiate for mode %d." % mode)
		world.queue_free()
		return false

	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(expected_manifest))
	if not parsed is Dictionary:
		push_error("District runtime test: manifest invalid: %s" % expected_manifest)
		world.queue_free()
		return false

	var expected_counts := {
		"BuildingCollision": (parsed.get("building_collision_segments", []) as Array).size(),
		"CurbCollision": (parsed.get("curb_segments", []) as Array).size(),
		"WalkableSurfaceCollision": (parsed.get("walkable_surfaces", []) as Array).size(),
		"StreetLampCollision": (parsed.get("street_lamp_positions", []) as Array).size(),
		"TreeTrunkCollision": (parsed.get("tree_positions", []) as Array).size(),
		"StreetPropCollision": (parsed.get("prop_colliders", []) as Array).size(),
	}
	for prefix in expected_counts:
		var actual := 0
		for child in world.get_children():
			if child.name.begins_with(prefix):
				actual += 1
		if actual != expected_counts[prefix]:
			push_error("District runtime test: %s count %d != manifest %d for mode %d." % [prefix, actual, expected_counts[prefix], mode])
			world.queue_free()
			return false

	if world.get_tree().get_nodes_in_group("district_npcs").size() < 3:
		push_error("District runtime test: first-district NPC test population did not spawn.")
		world.queue_free()
		return false
	for boundary_name in ["North", "South", "East", "West"]:
		if world.get_node_or_null("LockedExpansionBoundary_" + boundary_name) == null or world.get_node_or_null("ExpansionLock_" + boundary_name) == null:
			push_error("District runtime test: locked expansion boundary or floating lock missing: %s." % boundary_name)
			world.queue_free()
			return false

	# CentralStreet_0_0 is a known doorway-bearing residence in both exports.
	# A ray through its authored entrance must not be blocked by the building shell.
	var door_query := PhysicsRayQueryParameters3D.create(
		Vector3(-36.0, 1.0, 16.0),
		Vector3(-36.0, 1.0, 11.0)
	)
	var door_hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(door_query)
	if not door_hit.is_empty():
		push_error("District runtime test: building collision blocks a known ground-floor doorway for mode %d." % mode)
		world.queue_free()
		return false

	# CentralStreet_0_1 uses variation 1, whose centre facade bay contains
	# door_offset_small_01. Probe the left, centre and right of that full bay
	# so the collision opening cannot silently assume a centred door insert.
	for offset_x in [-25.2, -24.0, -22.8]:
		var offset_door_query := PhysicsRayQueryParameters3D.create(
			Vector3(offset_x, 1.0, 16.0),
			Vector3(offset_x, 1.0, 11.0)
		)
		var offset_door_hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(offset_door_query)
		if not offset_door_hit.is_empty():
			push_error("District runtime test: offset residential doorway bay is blocked at x=%f for mode %d." % [offset_x, mode])
			world.queue_free()
			return false

	# The church is also a modular building and must retain its south-facing entrance.
	var church_door_query := PhysicsRayQueryParameters3D.create(
		Vector3(47.0, 1.0, -18.0),
		Vector3(47.0, 1.0, -25.0)
	)
	var church_door_hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(church_door_query)
	if not church_door_hit.is_empty():
		push_error("District runtime test: church entrance is blocked by generated collision for mode %d." % mode)
		world.queue_free()
		return false

	if world.get_node_or_null("ContinuousDistrictGroundCollision") == null or world.get_node_or_null("ChurchLandmarkTrigger") == null:
		push_error("District runtime test: required ground collision or landmark trigger missing for mode %d." % mode)
		world.queue_free()
		return false
	world.queue_free()
	await process_frame
	return true

func _count_mesh_instances(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_mesh_instances(child)
	return count


func _validate_camera_relative_movement() -> bool:
	var controller := load("res://scripts/hero_controller.gd")
	var cases := [
		{"yaw": 0.0, "input": Vector2(0, -1), "expected": Vector3(0, 0, -1)},
		{"yaw": 0.0, "input": Vector2(1, 0), "expected": Vector3(1, 0, 0)},
		{"yaw": PI * 0.5, "input": Vector2(0, -1), "expected": Vector3(-1, 0, 0)},
		{"yaw": PI * 0.5, "input": Vector2(1, 0), "expected": Vector3(0, 0, -1)},
		{"yaw": PI, "input": Vector2(0, -1), "expected": Vector3(0, 0, 1)},
		{"yaw": -PI * 0.5, "input": Vector2(0, -1), "expected": Vector3(1, 0, 0)},
	]
	for item in cases:
		var actual: Vector3 = controller.camera_relative_direction(item.input, item.yaw)
		if actual.distance_to(item.expected) > 0.001:
			push_error("Camera-relative movement basis mismatch at yaw %f: %s != %s" % [item.yaw, actual, item.expected])
			return false
	var diagonal: Vector3 = controller.camera_relative_direction(Vector2(1, -1), 0.0)
	if absf(diagonal.length() - 1.0) > 0.001 or diagonal.distance_to(Vector3(1, 0, -1).normalized()) > 0.001:
		push_error("Camera-relative diagonal movement is not normalized or correctly oriented.")
		return false
	print("PASS camera-relative movement: forward/right basis remains aligned at 0, 90, 180 and -90 degrees.")
	return true
