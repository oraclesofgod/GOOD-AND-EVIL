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
		"morph_channels": 0
	}
	_inspect_node(instance, stats)

	print("GOOD & EVIL Godot character import validation:")
	print(JSON.stringify(stats))
	if stats.mesh_instances < 1 or stats.skeletons < 1 or stats.bones < 20:
		push_error("Candidate is missing expected skinned character structure")
		instance.free()
		quit(1)
		return
	if stats.surfaces < 1:
		push_error("Candidate has no renderable mesh surfaces")
		instance.free()
		quit(1)
		return

	instance.free()
	print("GODOT_IMPORT_VALIDATION=PASS")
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
	if node is Skeleton3D:
		var skeleton := node as Skeleton3D
		stats.skeletons += 1
		stats.bones += skeleton.get_bone_count()
	for child in node.get_children():
		_inspect_node(child, stats)
