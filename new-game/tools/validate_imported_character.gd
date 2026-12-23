extends SceneTree

const CANDIDATE_PATH := "res://assets/evaluation/good_and_evil_mpfb_evaluation.glb"

func _initialize() -> void:
	call_deferred("_validate")

func _validate() -> void:
	var packed := ResourceLoader.load(CANDIDATE_PATH) as PackedScene
	if packed == null:
		push_error("Candidate GLB did not import as a PackedScene: " + CANDIDATE_PATH)
		quit(1)
		return

	var instance := packed.instantiate()
	if instance == null:
		push_error("Candidate PackedScene could not be instantiated")
		quit(1)
		return

	var stats := {
		"mesh_instances": 0,
		"surfaces": 0,
		"materials": 0,
		"skeletons": 0,
		"bones": 0,
		"unique_bone_names": 0,
		"skinned_meshes": 0,
		"valid_skeleton_paths": 0,
		"invalid_skeleton_paths": 0,
		"morph_channels": 0,
		"animation_players": 0,
		"animation_clips": 0
	}
	_inspect_node(instance, stats)
	stats.unique_bone_names = _count_unique_bones(instance)

	print("GOOD & EVIL Godot character import validation:")
	print(JSON.stringify(stats))
	var errors := PackedStringArray()
	if stats.mesh_instances < 1:
		errors.append("Candidate contains no MeshInstance3D nodes.")
	if stats.surfaces < 1:
		errors.append("Candidate has no renderable mesh surfaces.")
	if stats.skeletons < 1 or stats.bones < 20:
		errors.append("Candidate is missing an expected character skeleton (at least 20 bones).")
	if stats.unique_bone_names != stats.bones:
		errors.append("Skeleton bone names are not unique.")
	if stats.skinned_meshes < 1:
		errors.append("Candidate contains no mesh with an explicit Skin resource.")
	if stats.invalid_skeleton_paths > 0 or stats.valid_skeleton_paths != stats.skinned_meshes:
		errors.append("One or more skinned meshes do not resolve to a Skeleton3D.")
	if stats.animation_clips == 0:
		push_warning("Candidate has no animation clips; animation readiness remains NOT VERIFIED.")
	if stats.morph_channels == 0:
		push_warning("Candidate has no morph channels; body/face customization remains NOT VERIFIED.")

	instance.free()
	if not errors.is_empty():
		for error in errors:
			push_error(error)
		quit(1)
		return
	print("GODOT_IMPORT_RIG_STRUCTURE=PASS")
	print("ANIMATION_READINESS=NOT_VERIFIED" if stats.animation_clips == 0 else "ANIMATION_CLIPS=PRESENT")
	quit(0)

func _inspect_node(node: Node, stats: Dictionary) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		stats.mesh_instances += 1
		if mesh_instance.mesh != null:
			stats.surfaces += mesh_instance.mesh.get_surface_count()
			stats.morph_channels += mesh_instance.mesh.get_blend_shape_count()
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				if mesh_instance.get_active_material(surface_index) != null:
					stats.materials += 1
		if mesh_instance.skin != null:
			stats.skinned_meshes += 1
			var target := mesh_instance.get_node_or_null(mesh_instance.skeleton)
			if target is Skeleton3D:
				stats.valid_skeleton_paths += 1
			else:
				stats.invalid_skeleton_paths += 1
	if node is Skeleton3D:
		var skeleton := node as Skeleton3D
		stats.skeletons += 1
		stats.bones += skeleton.get_bone_count()
	if node is AnimationPlayer:
		var player := node as AnimationPlayer
		stats.animation_players += 1
		stats.animation_clips += player.get_animation_list().size()
	for child in node.get_children():
		_inspect_node(child, stats)

func _count_unique_bones(root: Node) -> int:
	var names := {}
	var skeletons := root.find_children("*", "Skeleton3D", true, false)
	for node in skeletons:
		var skeleton := node as Skeleton3D
		for bone_index in range(skeleton.get_bone_count()):
			names[skeleton.get_bone_name(bone_index)] = true
	return names.size()
