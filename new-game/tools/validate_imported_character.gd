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
		"skinned_meshes": 0,
		"valid_skeleton_paths": 0,
		"invalid_skeleton_paths": 0,
		"skin_bindings": 0,
		"invalid_skin_bindings": 0,
		"invalid_rest_transforms": 0,
		"invalid_mesh_bounds": 0,
		"duplicate_bone_names": 0,
		"morph_channels": 0,
		"animation_players": 0,
		"animation_clips": 0
	}
	_inspect_node(instance, stats)

	print("GOOD & EVIL Godot character import validation:")
	print(JSON.stringify(stats))
	var errors := PackedStringArray()
	if stats.mesh_instances < 1:
		errors.append("Candidate contains no MeshInstance3D nodes.")
	if stats.surfaces < 1:
		errors.append("Candidate has no renderable mesh surfaces.")
	if stats.skeletons < 1 or stats.bones < 20:
		errors.append("Candidate is missing an expected character skeleton (at least 20 bones).")
	if stats.duplicate_bone_names > 0:
		errors.append("A skeleton contains duplicate bone names.")
	if stats.skinned_meshes < 1:
		errors.append("Candidate contains no mesh with an explicit Skin resource.")
	if stats.invalid_skeleton_paths > 0 or stats.valid_skeleton_paths != stats.skinned_meshes:
		errors.append("One or more skinned meshes do not resolve to a Skeleton3D.")
	if stats.invalid_skin_bindings > 0:
		errors.append("One or more Skin bindings reference invalid skeleton bone indices.")
	if stats.invalid_rest_transforms > 0:
		errors.append("One or more skeleton rest transforms contain non-finite values.")
	if stats.invalid_mesh_bounds > 0:
		errors.append("One or more mesh bounds are empty or non-finite.")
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
	print("SKIN_BINDING_VALIDATION=PASS")
	print("REST_TRANSFORM_VALIDATION=PASS")
	print("MESH_BOUNDS_VALIDATION=PASS")
	print("ANIMATION_READINESS=NOT_VERIFIED" if stats.animation_clips == 0 else "ANIMATION_CLIPS=PRESENT")
	quit(0)

func _inspect_node(node: Node, stats: Dictionary) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		stats.mesh_instances += 1
		if mesh_instance.mesh != null:
			var mesh := mesh_instance.mesh
			stats.surfaces += mesh.get_surface_count()
			stats.morph_channels += mesh.get_blend_shape_count()
			var bounds := mesh.get_aabb()
			if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.is_zero_approx():
				stats.invalid_mesh_bounds += 1
			for surface_index in range(mesh.get_surface_count()):
				if mesh_instance.get_active_material(surface_index) != null:
					stats.materials += 1
		if mesh_instance.skin != null:
			stats.skinned_meshes += 1
			var target := mesh_instance.get_node_or_null(mesh_instance.skeleton)
			if target is Skeleton3D:
				stats.valid_skeleton_paths += 1
				var skeleton := target as Skeleton3D
				var skin := mesh_instance.skin
				for bind_index in range(skin.get_bind_count()):
					stats.skin_bindings += 1
					var bone_index := skin.get_bind_bone(bind_index)
					if bone_index < 0 or bone_index >= skeleton.get_bone_count():
						stats.invalid_skin_bindings += 1
			else:
				stats.invalid_skeleton_paths += 1
	if node is Skeleton3D:
		var skeleton := node as Skeleton3D
		stats.skeletons += 1
		stats.bones += skeleton.get_bone_count()
		var names := {}
		for bone_index in range(skeleton.get_bone_count()):
			var bone_name := skeleton.get_bone_name(bone_index)
			if names.has(bone_name):
				stats.duplicate_bone_names += 1
			names[bone_name] = true
			var rest := skeleton.get_bone_rest(bone_index)
			if not _is_finite_transform(rest):
				stats.invalid_rest_transforms += 1
	if node is AnimationPlayer:
		var player := node as AnimationPlayer
		stats.animation_players += 1
		stats.animation_clips += player.get_animation_list().size()
	for child in node.get_children():
		_inspect_node(child, stats)

func _is_finite_transform(value: Transform3D) -> bool:
	return value.origin.is_finite() and value.basis.x.is_finite() and value.basis.y.is_finite() and value.basis.z.is_finite()
