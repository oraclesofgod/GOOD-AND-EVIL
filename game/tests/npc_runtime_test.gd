extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var errors: Array[String] = []
	var packed := load("res://scenes/npc.tscn") as PackedScene
	if packed == null:
		push_error("NPC runtime test: could not load npc.tscn.")
		quit(1)
		return

	var npc := packed.instantiate() as CharacterBody3D
	if npc == null:
		push_error("NPC runtime test: npc.tscn did not instantiate as CharacterBody3D.")
		quit(1)
		return
	root.add_child(npc)
	await process_frame

	if npc.collision_layer != 4 or npc.collision_mask != 5:
		errors.append("NPC collision layers must detect world and player while remaining independently identifiable.")
	if not npc.is_in_group("district_npcs"):
		errors.append("NPC did not register in the district_npcs group.")
	if String(npc.call("get_interaction_label")) != "Greet resident":
		errors.append("NPC interaction label is missing or incorrect.")

	var visual_root := npc.get_node_or_null("VisualRoot") as Node3D
	if visual_root == null or visual_root.get_child_count() == 0:
		errors.append("NPC production character GLB did not load.")
	else:
		var bounds := _measure_visual_vertical_bounds(visual_root)
		var height := bounds.y - bounds.x
		if absf(height - 1.78) > 0.03:
			errors.append("NPC visual height %.3f m does not match its 1.78 m collision capsule." % height)
		if absf(bounds.x) > 0.03:
			errors.append("NPC feet are not grounded at visual origin (min y %.3f m)." % bounds.x)

		var players := visual_root.find_children("*", "AnimationPlayer", true, false)
		if players.is_empty():
			errors.append("NPC rig has no AnimationPlayer.")
		else:
			var player := players[0] as AnimationPlayer
			var greeted := bool(npc.call("interact", Node3D.new()))
			if not greeted:
				errors.append("NPC greeting interaction did not start.")
			elif not String(player.current_animation).to_lower().contains("wave"):
				errors.append("NPC greeting did not play the wave animation.")

	if errors.size() > 0:
		for error in errors:
			push_error(error)
		npc.queue_free()
		await process_frame
		quit(1)
		return

	print("GOOD AND EVIL | NPC runtime, visual scale, grounding and greeting interaction: PASS")
	npc.queue_free()
	await process_frame
	quit(0)

func _measure_visual_vertical_bounds(visual_root: Node3D) -> Vector2:
	var lowest_y := INF
	var highest_y := -INF
	for item in visual_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var bounds := mesh_instance.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for y in [bounds.position.y, bounds.end.y]:
				for z in [bounds.position.z, bounds.end.z]:
					var point := visual_root.to_local(mesh_instance.to_global(Vector3(x, y, z)))
					lowest_y = minf(lowest_y, point.y)
					highest_y = maxf(highest_y, point.y)
	return Vector2(lowest_y, highest_y)
