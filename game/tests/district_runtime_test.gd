extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/world.tscn") as PackedScene
	if packed == null:
		push_error("District runtime test: world scene failed to load.")
		quit(1)
		return
	var world := packed.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	# Validate both platform GLBs through Godot's importer, not just raw GLB headers.
	for district_path in [
		"res://assets/world/golden_hour_district/district.glb",
		"res://assets/world/golden_hour_district/district_mobile.glb",
	]:
		var district_scene := load(district_path) as PackedScene
		if district_scene == null:
			push_error("District runtime test: GLB failed to import as PackedScene: %s" % district_path)
			quit(1)
			return
		var district_instance := district_scene.instantiate()
		if district_instance == null:
			push_error("District runtime test: GLB could not instantiate: %s" % district_path)
			quit(1)
			return
		var mesh_count := _count_mesh_instances(district_instance)
		district_instance.free()
		if mesh_count < 50:
			push_error("District runtime test: %s contains only %d mesh instances." % [district_path, mesh_count])
			quit(1)
			return

	var runtime_district := world.get_node_or_null("FirstLivingDistrict")
	if runtime_district == null:
		push_error("District runtime test: selected platform district did not instantiate in world.")
		quit(1)
		return

	var manifest_path := "res://assets/world/golden_hour_district/district_manifest_desktop.json"
	if not FileAccess.file_exists(manifest_path):
		push_error("District runtime test: desktop manifest is missing.")
		quit(1)
		return
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not manifest is Dictionary:
		push_error("District runtime test: desktop manifest is invalid.")
		quit(1)
		return

	var expected_buildings := (manifest.get("building_positions", []) as Array).size()
	var expected_curbs := (manifest.get("curb_segments", []) as Array).size()
	var expected_walkable := (manifest.get("walkable_surfaces", []) as Array).size()
	var expected_lamps := (manifest.get("street_lamp_positions", []) as Array).size()
	var expected_trees := (manifest.get("tree_positions", []) as Array).size()
	var expected_props := (manifest.get("prop_colliders", []) as Array).size()
	var building_count := 0
	var curb_count := 0
	var walkable_count := 0
	var lamp_count := 0
	var tree_count := 0
	var prop_count := 0
	for child in world.get_children():
		if child.name.begins_with("BuildingCollision"):
			building_count += 1
		elif child.name.begins_with("CurbCollision"):
			curb_count += 1
		elif child.name.begins_with("WalkableSurfaceCollision"):
			walkable_count += 1
		elif child.name.begins_with("StreetLampCollision"):
			lamp_count += 1
		elif child.name.begins_with("TreeTrunkCollision"):
			tree_count += 1
		elif child.name.begins_with("StreetPropCollision"):
			prop_count += 1

	if world.get_node_or_null("ContinuousDistrictGroundCollision") == null:
		push_error("District runtime test: continuous ground collision is missing.")
		quit(1)
		return
	if world.get_node_or_null("ChurchLandmarkTrigger") == null:
		push_error("District runtime test: church landmark trigger is missing.")
		quit(1)
		return
	if building_count != expected_buildings:
		push_error("District runtime test: building collision count %d != %d." % [building_count, expected_buildings])
		quit(1)
		return
	if curb_count != expected_curbs:
		push_error("District runtime test: curb collision count %d != %d." % [curb_count, expected_curbs])
		quit(1)
		return
	if walkable_count != expected_walkable:
		push_error("District runtime test: walkable surface collision count %d != %d." % [walkable_count, expected_walkable])
		quit(1)
		return
	if lamp_count != expected_lamps:
		push_error("District runtime test: lamp collision count %d != %d." % [lamp_count, expected_lamps])
		quit(1)
		return
	if tree_count != expected_trees:
		push_error("District runtime test: tree collision count %d != %d." % [tree_count, expected_trees])
		quit(1)
		return
	if prop_count != expected_props:
		push_error("District runtime test: prop collision count %d != %d." % [prop_count, expected_props])
		quit(1)
		return

	print("PASS district runtime: %d buildings, %d curbs, %d walkable surfaces, %d lamps, %d trees, %d props, continuous ground and landmark trigger" % [
		building_count, curb_count, walkable_count, lamp_count, tree_count, prop_count
	])
	quit(0)

func _count_mesh_instances(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_mesh_instances(child)
	return count
