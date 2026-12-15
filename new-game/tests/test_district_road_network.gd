extends SceneTree

func _initialize() -> void:
	var packed := load("res://scenes/world/district_blockout.tscn") as PackedScene
	if packed == null:
		_fail("District blockout scene could not be loaded.")
		return
	var district := packed.instantiate()
	root.add_child(district)
	await process_frame
	var corner_count := _count_named_nodes(district, "FourWayCorner") + _count_named_nodes(district, "TCorner")
	var crosswalk_count := _count_named_nodes(district, "CrosswalkStripe")
	if corner_count != 6:
		_fail("Expected six collision-backed junction corner pads; found %d." % corner_count)
		return
	if crosswalk_count != 35:
		_fail("Expected 35 pedestrian crossing stripes; found %d." % crosswalk_count)
		return
	for node in _collect_named_nodes(district, "FourWayCorner", "TCorner"):
		if not node is StaticBody3D or node.get_node_or_null("Collision") == null:
			_fail("Every junction corner pad must have walkable collision.")
			return
	print("PASS: junction-aware sidewalks, six corner pads, 35 crosswalk stripes and corner collision.")
	quit(0)

func _count_named_nodes(parent: Node, exact_name: String) -> int:
	var count := 1 if str(parent.name).begins_with(exact_name) else 0
	for child in parent.get_children():
		count += _count_named_nodes(child, exact_name)
	return count

func _collect_named_nodes(parent: Node, name_a: String, name_b: String) -> Array[Node]:
	var found: Array[Node] = []
	if str(parent.name).begins_with(name_a) or str(parent.name).begins_with(name_b):
		found.append(parent)
	for child in parent.get_children():
		found.append_array(_collect_named_nodes(child, name_a, name_b))
	return found

func _fail(message: String) -> void:
	push_error("DISTRICT ROAD TEST FAILURE: " + message)
	quit(1)
