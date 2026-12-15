extends SceneTree

func _initialize() -> void:
	var packed := load("res://scenes/world/district_blockout.tscn") as PackedScene
	if packed == null:
		_fail("District blockout scene could not be loaded.")
		return
	var district := packed.instantiate()
	root.add_child(district)
	await process_frame
	var buildings := _collect_group_nodes(district, "district_architecture_candidate")
	if buildings.size() != 4:
		_fail("Expected four distinct authored architecture candidates; found %d." % buildings.size())
		return
	var heights: Array[float] = []
	var total_meshes := 0
	for building in buildings:
		var collision := building.get_node_or_null("BuildingCollision") as CollisionShape3D
		if collision == null or not collision.shape is BoxShape3D:
			_fail("Each building must have a footprint collision shape.")
			return
		var height := (collision.shape as BoxShape3D).size.y
		if heights.has(height):
			_fail("Building silhouettes must use distinct heights.")
			return
		heights.append(height)
		total_meshes += _count_meshes(building)
	if total_meshes < 100:
		_fail("Expected detailed facade, glazing, trim and roof study geometry; found %d mesh parts." % total_meshes)
		return
	print("PASS: four distinct building silhouettes, collision footprints and %d architectural mesh parts." % total_meshes)
	quit(0)

func _collect_group_nodes(parent: Node, group_name: String) -> Array[Node]:
	var found: Array[Node] = []
	if parent.is_in_group(group_name):
		found.append(parent)
	for child in parent.get_children():
		found.append_array(_collect_group_nodes(child, group_name))
	return found

func _count_meshes(parent: Node) -> int:
	var count := 1 if parent is MeshInstance3D else 0
	for child in parent.get_children():
		count += _count_meshes(child)
	return count

func _fail(message: String) -> void:
	push_error("DISTRICT ARCHITECTURE TEST FAILURE: " + message)
	quit(1)
