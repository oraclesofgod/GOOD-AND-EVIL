extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var errors: Array[String] = []
	var packed := load("res://scenes/world.tscn") as PackedScene
	if packed == null:
		push_error("District acceptance: world scene failed to load.")
		quit(1)
		return

	var world := packed.instantiate() as Node3D
	world.set("platform_override", 2)
	root.add_child(world)
	await process_frame
	await physics_frame
	await process_frame

	if world.get("selected_district_path") != "res://assets/world/golden_hour_district/district_mobile.glb":
		errors.append("Android runtime did not select district_mobile.glb.")
	if world.get("selected_manifest_path") != "res://assets/world/golden_hour_district/district_manifest_mobile.json":
		errors.append("Android runtime did not select the mobile collision manifest.")
	if world.get_node_or_null("FirstLivingDistrict") == null:
		errors.append("Mobile first district did not instantiate.")

	var world_environment := world.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment == null or world_environment.environment == null:
		errors.append("World environment or its authored lighting resource is missing.")
	elif world_environment.environment.ambient_light_source == Environment.AMBIENT_SOURCE_DISABLED:
		errors.append("Sky-based ambient fill is disabled; shadowed gameplay surfaces will remain too dark.")
	if world.get_tree().get_nodes_in_group("district_npcs").size() < 3:
		errors.append("First-district NPC test population is missing.")

	var world_3d: World3D = world.get_world_3d()
	var space: PhysicsDirectSpaceState3D = world_3d.direct_space_state
	var boundary_probes := [
		{"name": "North", "from": Vector3(0.0, 1.0, -100.0), "to": Vector3(0.0, 1.0, -104.0)},
		{"name": "South", "from": Vector3(0.0, 1.0, 100.0), "to": Vector3(0.0, 1.0, 104.0)},
		{"name": "East", "from": Vector3(100.0, 1.0, 0.0), "to": Vector3(104.0, 1.0, 0.0)},
		{"name": "West", "from": Vector3(-100.0, 1.0, 0.0), "to": Vector3(-104.0, 1.0, 0.0)},
	]
	for probe in boundary_probes:
		var name := String(probe["name"])
		if world.get_node_or_null("LockedExpansionBoundary_" + name) == null or world.get_node_or_null("ExpansionLock_" + name) == null:
			errors.append("%s expansion lock or physical boundary is missing." % name)
		var query := PhysicsRayQueryParameters3D.create(probe["from"], probe["to"])
		var hit: Dictionary = space.intersect_ray(query)
		var collider := hit.get("collider") as Node if not hit.is_empty() else null
		if collider == null or collider.name != "LockedExpansionBoundary_" + name:
			errors.append("%s expansion boundary does not physically block traversal." % name)

	# A solid residential facade must block passage, while its authored doorway stays open.
	var wall_query := PhysicsRayQueryParameters3D.create(
		Vector3(-36.0, 3.0, 26.0),
		Vector3(-36.0, 3.0, 20.0)
	)
	var wall_hit: Dictionary = space.intersect_ray(wall_query)
	var wall_collider := wall_hit.get("collider") as Node if not wall_hit.is_empty() else null
	if wall_collider == null or not wall_collider.name.begins_with("BuildingCollision_"):
		errors.append("A solid residential wall is not physically blocking the player.")

	var door_query := PhysicsRayQueryParameters3D.create(
		Vector3(-36.0, 1.0, 16.0),
		Vector3(-36.0, 1.0, 11.0)
	)
	if not space.intersect_ray(door_query).is_empty():
		errors.append("The known residential doorway is blocked by generated collision.")

	if world.get_node_or_null("ChurchLandmarkTrigger") == null:
		errors.append("Church landmark trigger is missing.")
	var player := Node3D.new()
	player.name = "SaveLoadProbePlayer"
	player.add_to_group("player")
	root.add_child(player)

	if GoodAndEvilSaveService.checkpoint().is_empty():
		var director := GoodAndEvilMissionDirector.new()
		director.name = "TestMissionDirector"
		director.add_to_group("mission_director")
		root.add_child(director)
		director.start_mission("FIRST LIGHT", "A new day begins in the district.", "Reach the church landmark", 1)
		world.call("_on_landmark_body_entered", player)
		if director.mission_active or director.objective_progress != 1:
			errors.append("Reaching the church did not complete the FIRST LIGHT objective.")
		director.queue_free()
	else:
		# The second process must load the saved checkpoint rather than replay the encounter.
		world.call("_on_landmark_body_entered", player)

	if GoodAndEvilSaveService.checkpoint() != "church_landmark":
		errors.append("Church landmark did not persist the checkpoint.")

	var saved := ConfigFile.new()
	if saved.load(GoodAndEvilSaveService.SAVE_PATH) != OK:
		errors.append("Progress save file could not be reopened from disk.")
	else:
		if String(saved.get_value("progress", "checkpoint", "")) != "church_landmark":
			errors.append("Reopened save file does not contain the church checkpoint.")
		var saved_spawn: Variant = saved.get_value("progress", "spawn_transform", null)
		if not saved_spawn is Transform3D:
			errors.append("Reopened save file does not contain a spawn Transform3D.")
		elif saved_spawn.origin.distance_to(Vector3(40.0, 0.15, -26.0)) > 0.01:
			errors.append("Reopened save file contains an incorrect church respawn position.")
		if GoodAndEvilSaveService.spawn_transform().origin.distance_to(Vector3(40.0, 0.15, -26.0)) > 0.01:
			errors.append("Save service did not reload the church respawn transform from disk.")

	player.queue_free()
	world.queue_free()
	await process_frame

	if not errors.is_empty():
		for error in errors:
			push_error(error)
		quit(1)
		return

	print("GOOD AND EVIL | mobile district boundaries, wall/door collision and persistent checkpoint: PASS")
	quit(0)
