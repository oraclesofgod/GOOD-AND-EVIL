extends SceneTree

const MODEL_PATH := "res://assets/evaluation/good_and_evil_mpfb_evaluation.glb"
const OUTPUT_PATH := "user://good_and_evil_character_diagnostic.png"

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var packed := ResourceLoader.load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Unable to load evaluation character")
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
	var camera := Camera3D.new()
	camera.name = "DiagnosticCamera"
	camera.fov = 35.0
	camera.position = center + Vector3(extent * 1.15, extent * 0.48, extent * 2.9)
	camera.look_at(center, Vector3.UP)
	camera.current = true
	world.add_child(camera)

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

	var viewport := root.get_viewport()
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for frame in range(8):
		await process_frame
		await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Godot returned an empty diagnostic frame")
		quit(1)
		return
	var absolute_path := ProjectSettings.globalize_path(OUTPUT_PATH)
	var save_error := image.save_png(absolute_path)
	if save_error != OK:
		push_error("Failed to save Godot render: " + str(save_error))
		quit(1)
		return

	print("GOOD & EVIL ACTUAL GODOT RENDER")
	print("MODEL_BOUNDS=" + str(bounds))
	print("RENDER_SIZE=" + str(image.get_width()) + "x" + str(image.get_height()))
	print("RENDER_FILE=" + absolute_path)
	quit(0)

func _collect_bounds(node: Node) -> AABB:
	var combined := AABB()
	var has_bounds := false
	_collect_node_bounds(node, combined, has_bounds)
	return combined

func _collect_node_bounds(node: Node, combined: AABB, has_bounds: bool) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var local_bounds := mesh_instance.mesh.get_aabb()
			var world_bounds := mesh_instance.global_transform * local_bounds
			if not has_bounds:
				combined.position = world_bounds.position
				combined.size = world_bounds.size
				has_bounds = true
			else:
				combined = combined.merge(world_bounds)
	for child in node.get_children():
		_collect_node_bounds(child, combined, has_bounds)
