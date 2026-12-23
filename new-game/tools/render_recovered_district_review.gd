extends SceneTree
## Renders the recovered district GLB directly in Godot.
## This is an isolated asset review, not the gameplay scene or approved city art.

const DISTRICT_PATH := "res://assets/recovered_candidate/world/golden_hour_district/district.glb"
const ENVIRONMENT_PATH := "res://assets/recovered_candidate/world/golden_hour_district/environment.tres"
const OUTPUT_DIR := ".build/district-review"
const WIDTH := 1600
const HEIGHT := 900

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := ResourceLoader.load(DISTRICT_PATH) as PackedScene
	if packed == null:
		push_error("Could not load recovered district GLB: " + DISTRICT_PATH)
		quit(1)
		return
	var district := packed.instantiate() as Node3D
	if district == null:
		push_error("Recovered district root is not Node3D.")
		quit(1)
		return
	root.add_child(district)
	await process_frame

	var bounds := _playable_bounds(district)
	if bounds.size.length() < 1.0:
		push_error("Could not calculate district mesh bounds.")
		quit(1)
		return
	var center := bounds.get_center()
	var extent := bounds.size
	var ground_level := bounds.position.y
	print("DISTRICT_GROUND_LEVEL=", ground_level)
	print("DISTRICT_BOUNDS_CENTER=", center, " SIZE=", extent)

	var world_environment := WorldEnvironment.new()
	var environment := ResourceLoader.load(ENVIRONMENT_PATH) as Environment
	if environment == null:
		push_error("Could not load district environment.")
		quit(1)
		return
	world_environment.environment = environment
	root.add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "ReviewSun"
	sun.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	root.add_child(sun)

	var viewport := root.get_viewport()
	viewport.size = Vector2i(WIDTH, HEIGHT)
	var output_root := OS.get_environment("GITHUB_WORKSPACE")
	if output_root.is_empty():
		output_root = ProjectSettings.globalize_path("res://..")
	var output_path := output_root.path_join(OUTPUT_DIR)
	DirAccess.make_dir_recursive_absolute(output_path)

	await _capture_view(
		district,
		viewport,
		output_path.path_join("01_district_overview.png"),
		center + Vector3(extent.x * 0.34, maxf(extent.y * 1.55, 42.0), extent.z * 0.42),
		center + Vector3(0.0, 1.5, 0.0),
		"01  DISTRICT OVERVIEW"
	)
	await _capture_view(
		district,
		viewport,
		output_path.path_join("02_street_level.png"),
		Vector3(center.x + 5.0, ground_level + 1.7, center.z + 8.0),
		Vector3(center.x, ground_level + 1.6, center.z),
		"02  STREET-LEVEL DETAIL"
	)
	await _capture_view(
		district,
		viewport,
		output_path.path_join("03_street_oblique.png"),
		Vector3(center.x - 8.0, ground_level + 2.2, center.z + 6.0),
		Vector3(center.x, ground_level + 1.6, center.z),
		"03  STREET / FACADE OBLIQUE"
	)

	print("DISTRICT_REVIEW_STATUS=ACTUAL_GODOT_RENDER_NOT_APPROVED")
	quit(0)

func _playable_bounds(root_node: Node3D) -> AABB:
	var combined := AABB()
	var found := false
	for node in root_node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var local_bounds := mesh_instance.mesh.get_aabb()
		var world_bounds := mesh_instance.global_transform * local_bounds
		# Exclude the oversized terrain/base slab so the cameras frame authored blocks.
		if world_bounds.size.x > 120.0 or world_bounds.size.z > 120.0:
			continue
		if world_bounds.size.length() < 0.05:
			continue
		if not found:
			combined = world_bounds
			found = true
		else:
			combined = combined.merge(world_bounds)
	return combined if found else AABB()

func _capture_view(
	district: Node3D,
	viewport: Viewport,
	file_path: String,
	camera_position: Vector3,
	target: Vector3,
	view_label: String
) -> void:
	var camera := Camera3D.new()
	camera.name = "ReviewCamera"
	camera.position = camera_position
	camera.fov = 58.0
	district.add_child(camera)
	camera.look_at(target, Vector3.UP)
	camera.current = true

	var overlay := CanvasLayer.new()
	district.add_child(overlay)
	var backing := ColorRect.new()
	backing.color = Color(0.025, 0.035, 0.05, 0.94)
	backing.size = Vector2(WIDTH, 76)
	overlay.add_child(backing)
	var label := Label.new()
	label.text = "GOOD & EVIL  |  GODOT 4.4.1  |  RECOVERED DISTRICT GLB  |  " + view_label + "\nACTUAL ENGINE RENDER  •  REVIEW CANDIDATE — NOT APPROVED"
	label.position = Vector2(22, 10)
	label.size = Vector2(WIDTH - 44, 60)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	overlay.add_child(label)

	for frame in range(10):
		await process_frame
		await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Empty render for " + view_label)
		quit(1)
		return
	var error := image.save_png(file_path)
	if error != OK:
		push_error("Could not save render: " + file_path)
		quit(1)
		return
	print("RENDERED=", file_path)
	overlay.queue_free()
	camera.queue_free()
	await process_frame
