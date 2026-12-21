extends SceneTree

const MODEL_PATH := "res://assets/evaluation/good_and_evil_mpfb_evaluation.glb"

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var packed := ResourceLoader.load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Unable to load MPFB evaluation candidate")
		quit(1)
		return

	var world := Node3D.new()
	world.name = "GoodAndEvilCharacterDiagnostic"
	root.add_child(world)
	var character := packed.instantiate()
	world.add_child(character)

	var bounds := _collect_bounds(character)
	if bounds.size.length() <= 0.001:
		push_error("Character bounds are empty")
		quit(1)
		return

	var center := bounds.position + bounds.size * 0.5
	var extent := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var view_mode := OS.get_environment("GAE_CAMERA_MODE").to_lower()
	if view_mode not in ["full", "portrait", "face", "rig"]:
		view_mode = "full"
	if view_mode == "rig":
		_add_rig_markers(character, world, extent)
	var camera_target := center
	var camera_distance := extent * 2.65
	if view_mode == "portrait":
		camera_target.y += extent * 0.30
		camera_distance = extent * 1.55
	elif view_mode == "face":
		camera_target = _head_world_position(character, center + Vector3.UP * extent * 0.36)
		camera_target.y -= extent * 0.035
		camera_distance = extent * 0.48
	var camera := Camera3D.new()
	camera.name = "DiagnosticCamera"
	camera.fov = 35.0 if view_mode != "face" else 30.0
	camera.position = camera_target + Vector3(extent * 0.08, extent * 0.06, camera_distance)
	camera.current = true
	world.add_child(camera)
	# look_at must run after the camera enters the scene tree.
	camera.look_at(camera_target, Vector3.UP)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
	key_light.light_energy = 2.0
	world.add_child(key_light)
	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(-18.0, 145.0, 0.0)
	fill_light.light_energy = 0.65
	world.add_child(fill_light)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.075, 0.09, 0.12)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.67, 0.74)
	environment.ambient_light_energy = 0.75
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	world.add_child(world_environment)

	_add_diagnostic_tag()
	var viewport := root.get_viewport()
	viewport.transparent_bg = false
	for frame in range(10):
		await process_frame
		await RenderingServer.frame_post_draw

	var rendered := viewport.get_texture().get_image()
	if rendered == null or rendered.is_empty():
		push_error("Godot returned an empty diagnostic frame")
		quit(1)
		return

	var workspace := OS.get_environment("GITHUB_WORKSPACE")
	if workspace.is_empty():
		workspace = ProjectSettings.globalize_path("res://..")
	var output_path := workspace.path_join(".build/good-and-evil-godot-character-" + view_mode + ".png")
	DirAccess.make_dir_recursive_absolute(output_path.get_base_dir())
	var save_error := rendered.save_png(output_path)
	if save_error != OK:
		push_error("Failed to save Godot render: " + str(save_error))
		quit(1)
		return

	print("GOOD & EVIL ACTUAL GODOT RENDER")
	print("MODEL_BOUNDS=" + str(bounds))
	print("RENDER_SIZE=" + str(rendered.get_width()) + "x" + str(rendered.get_height()))
	print("CAMERA_MODE=" + view_mode)
	print("RENDER_FILE=" + output_path)
	quit(0)

func _add_diagnostic_tag() -> void:
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var strip := ColorRect.new()
	strip.color = Color(0.025, 0.035, 0.05, 0.94)
	strip.position = Vector2(0, 648)
	strip.size = Vector2(1280, 72)
	layer.add_child(strip)
	var label := Label.new()
	var sha := OS.get_environment("GITHUB_SHA")
	if sha.is_empty():
		sha = "LOCAL/UNPINNED"
	label.text = "GOOD & EVIL  |  GODOT 4.4.1  |  MPFB " + OS.get_environment("GAE_CANDIDATE_LABEL") + "  |  NOT APPROVED\nCOMMIT " + sha + "\nGL COMPATIBILITY / MESA SOFTWARE"
	label.position = Vector2(20, 652)
	label.size = Vector2(1240, 64)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	layer.add_child(label)

func _collect_bounds(node: Node) -> AABB:
	var accumulator := [AABB(), false]
	_collect_node_bounds(node, accumulator)
	return accumulator[0]

func _collect_node_bounds(node: Node, accumulator: Array) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var world_bounds := mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
			if not accumulator[1]:
				accumulator[0] = world_bounds
				accumulator[1] = true
			else:
				accumulator[0] = accumulator[0].merge(world_bounds)
	for child in node.get_children():
		_collect_node_bounds(child, accumulator)

func _add_rig_markers(character: Node, world: Node3D, extent: float) -> void:
	var skeleton := _find_skeleton(character)
	if skeleton == null:
		push_warning("RIG_DIAGNOSTIC: no Skeleton3D found")
		return
	var marker_specs := {
		"head": {"names": ["head", "Head", "mixamorig:Head", "mixamorig_Head", "DEF-head"], "color": Color(0.20, 0.95, 0.35)},
		"neck": {"names": ["neck", "neck_01", "Neck", "mixamorig:Neck", "mixamorig_Neck", "DEF-neck"], "color": Color(1.0, 0.82, 0.12)},
		"left_clavicle": {"names": ["clavicle_l", "Clavicle_L", "LeftShoulder", "mixamorig:LeftShoulder", "mixamorig_LeftShoulder", "DEF-shoulder.L"], "color": Color(0.15, 0.72, 1.0)},
		"right_clavicle": {"names": ["clavicle_r", "Clavicle_R", "RightShoulder", "mixamorig:RightShoulder", "mixamorig_RightShoulder", "DEF-shoulder.R"], "color": Color(0.15, 0.72, 1.0)}
	}
	var bone_names := PackedStringArray()
	for bone_index in range(skeleton.get_bone_count()):
		bone_names.append(skeleton.get_bone_name(bone_index))
	print("RIG_DIAGNOSTIC skeleton=", skeleton.name, " bone_count=", skeleton.get_bone_count(), " bones=", bone_names)
	var marker_radius := maxf(extent * 0.018, 0.012)
	for semantic_name in marker_specs:
		var spec: Dictionary = marker_specs[semantic_name]
		var bone_index := -1
		var matched_name := ""
		for candidate_name in spec["names"]:
			bone_index = skeleton.find_bone(candidate_name)
			if bone_index >= 0:
				matched_name = candidate_name
				break
		if bone_index < 0:
			push_warning("RIG_DIAGNOSTIC: no recognised bone for semantic slot " + semantic_name)
			continue
		var bone_pose := skeleton.get_bone_global_pose(bone_index)
		var marker_world_position: Vector3 = character.global_transform * skeleton.transform * bone_pose.origin
		var marker := MeshInstance3D.new()
		marker.name = "RigMarker_" + semantic_name
		var sphere := SphereMesh.new()
		sphere.radius = marker_radius
		sphere.height = marker_radius * 2.0
		marker.mesh = sphere
		var material := StandardMaterial3D.new()
		material.albedo_color = spec["color"]
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		marker.material_override = material
		world.add_child(marker)
		marker.position = world.to_local(marker_world_position)
		print("RIG_DIAGNOSTIC semantic=", semantic_name, " bone=", matched_name, " index=", bone_index, " world_position=", marker_world_position)


func _head_world_position(character: Node, fallback: Vector3) -> Vector3:
	var skeleton := _find_skeleton(character)
	if skeleton == null:
		return fallback
	var head_index := -1
	for candidate_name in ["head", "Head", "mixamorig:Head", "mixamorig_Head", "DEF-head"]:
		head_index = skeleton.find_bone(candidate_name)
		if head_index >= 0:
			break
	if head_index < 0:
		return fallback
	return character.global_transform * skeleton.transform * skeleton.get_bone_global_pose(head_index).origin


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

