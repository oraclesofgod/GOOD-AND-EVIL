extends SceneTree
## Review-only renderer for the recovered First Living District GLB.
## It does not add the candidate to the live gameplay scene.

const DISTRICT_PATH := "res://assets/recovered_candidate/world/golden_hour_district/district.glb"
const ENVIRONMENT_PATH := "res://assets/recovered_candidate/world/golden_hour_district/environment.tres"
const CAPTURE_SIZE := Vector2i(1600, 900)

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var packed := ResourceLoader.load(DISTRICT_PATH) as PackedScene
	if packed == null:
		push_error("Unable to load recovered district candidate.")
		quit(1)
		return

	var district := packed.instantiate()
	root.add_child(district)
	await process_frame
	await process_frame

	var meshes := district.find_children("*", "MeshInstance3D", true, false)
	for node in meshes:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.name.contains("DistrictTerrainBase") or mesh_instance.name.contains("GreenVerge"):
			var material := mesh_instance.get_active_material(0)
			print("DISTRICT_SURFACE_DIAGNOSTIC name=", mesh_instance.name, " material_type=", material.get_class() if material != null else "NULL")
			if material is StandardMaterial3D:
				print("DISTRICT_SURFACE_MATERIAL name=", material.resource_name, " imported_albedo=", material.albedo_color, " vertex_color_as_albedo=", material.vertex_color_use_as_albedo, " albedo_texture=", material.albedo_texture)
				# The source art brief specifies restrained dark-green terrain/verges.
				# Apply this override only to the isolated review instance; do not
				# mutate the recovered GLB or the live gameplay scene.
				var review_material := material.duplicate() as StandardMaterial3D
				review_material.albedo_color = Color(0.09, 0.16, 0.09)
				review_material.roughness = 0.95
				mesh_instance.set_surface_override_material(0, review_material)
				print("REVIEW_ONLY_TERRAIN_MATERIAL_OVERRIDE=", mesh_instance.name)
	if meshes.size() < 500:
		push_error("Recovered district candidate is missing expected mesh inventory: " + str(meshes.size()))
		quit(1)
		return

	var bounds := AABB()
	var has_bounds := false
	for node in meshes:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		if not has_bounds:
			bounds = world_bounds
			has_bounds = true
		else:
			bounds = bounds.merge(world_bounds)
	if not has_bounds or bounds.size.length() < 1.0:
		push_error("Recovered district candidate has invalid world bounds.")
		quit(1)
		return

	var center := bounds.position + bounds.size * 0.5
	var extent := bounds.size
	var world_environment := WorldEnvironment.new()
	var environment := ResourceLoader.load(ENVIRONMENT_PATH) as Environment
	if environment == null:
		push_error("Recovered district HDR environment failed to load.")
		quit(1)
		return
	world_environment.environment = environment
	root.add_child(world_environment)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, -32.0, 0.0)
	key.light_energy = 0.60
	key.shadow_enabled = true
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-22.0, 148.0, 0.0)
	fill.light_color = Color(0.78, 0.84, 1.0)
	fill.light_energy = 0.16
	fill.shadow_enabled = false
	root.add_child(fill)

	var camera := Camera3D.new()
	camera.fov = 54.0
	camera.near = 0.1
	camera.far = maxf(4000.0, bounds.size.length() * 5.0)
	root.add_child(camera)
	camera.current = true

	var tag_layer := CanvasLayer.new()
	root.add_child(tag_layer)
	var backing := ColorRect.new()
	backing.color = Color(0.025, 0.035, 0.05, 0.96)
	backing.size = Vector2(1600, 82)
	tag_layer.add_child(backing)
	var tag := Label.new()
	var sha := OS.get_environment("GITHUB_SHA")
	if sha.is_empty():
		sha = "LOCAL/UNPINNED"
	tag.text = "GOOD & EVIL  |  GODOT 4.4.1  |  ACTUAL GODOT RENDER  |  RECOVERED DISTRICT CANDIDATE\nCOMMIT " + sha + "  |  COMPATIBILITY / MESA SOFTWARE  |  REVIEW ONLY"
	tag.position = Vector2(22, 10)
	tag.size = Vector2(1550, 66)
	tag.add_theme_font_size_override("font_size", 17)
	tag.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	tag_layer.add_child(tag)

	var viewport := root.get_viewport()
	viewport.size = CAPTURE_SIZE
	var output_root := OS.get_environment("GITHUB_WORKSPACE")
	if output_root.is_empty():
		output_root = ProjectSettings.globalize_path("res://..")
	var output_dir := output_root.path_join(".build")
	DirAccess.make_dir_recursive_absolute(output_dir)

	# The exported source includes a 320 m terrain base and distant skyline.
	# Fit the overview to the playable blocks, not to the empty terrain margin.
	var views := {
		"overview": {
			"position": Vector3(145.0, 118.0, 145.0),
			"target": Vector3(0.0, 10.0, 0.0)
		},
		"street": {
			"position": Vector3(22.0, 8.0, 52.0),
			"target": Vector3(0.0, 5.0, 0.0)
		}
	}
	for view_name in views:
		var view: Dictionary = views[view_name]
		camera.position = view["position"]
		camera.look_at(view["target"], Vector3.UP)
		for frame in range(14):
			await process_frame
			await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		if image == null or image.is_empty():
			push_error("Godot returned an empty recovered district render: " + view_name)
			quit(1)
			return
		var filename: String = "good-and-evil-recovered-district-" + str(view_name) + ".png"
		var error := image.save_png(output_dir.path_join(filename))
		if error != OK:
			push_error("Unable to save recovered district render: " + str(error))
			quit(1)
			return
		print("RECOVERED_DISTRICT_RENDER=", filename, " MESHES=", meshes.size(), " STATUS=REVIEW_ONLY")
	print("RECOVERED_DISTRICT_BOUNDS=", bounds)
	quit(0)
