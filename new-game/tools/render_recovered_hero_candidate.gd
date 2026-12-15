extends SceneTree

const HERO_PATH := "res://assets/recovered_candidate/hero/good_and_evil_hero.glb"
const CAPTURE_SIZE := Vector2i(1600, 900)

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var packed := ResourceLoader.load(HERO_PATH) as PackedScene
	if packed == null:
		push_error("Unable to load recovered desktop hero candidate.")
		quit(1)
		return
	var hero := packed.instantiate()
	root.add_child(hero)
	var animation_players := hero.find_children("*", "AnimationPlayer", true, false)
	if animation_players.is_empty():
		push_error("Hero candidate has no AnimationPlayer.")
		quit(1)
		return
	var animation_player := animation_players[0] as AnimationPlayer
	if animation_player.has_animation("Idle"):
		animation_player.play("Idle")

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.11, 0.13, 0.16)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.82, 0.84, 0.9)
	environment.ambient_light_energy = 1.05
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.0
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	root.add_child(world_environment)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
	light.light_energy = 1.2
	light.shadow_enabled = true
	root.add_child(light)

	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(-18.0, 152.0, 0.0)
	fill_light.light_color = Color(0.78, 0.84, 1.0)
	fill_light.light_energy = 0.72
	fill_light.shadow_enabled = false
	root.add_child(fill_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-12.0, 72.0, 0.0)
	rim_light.light_color = Color(1.0, 0.78, 0.58)
	rim_light.light_energy = 0.85
	rim_light.shadow_enabled = false
	root.add_child(rim_light)

	var camera := Camera3D.new()
	camera.fov = 42.0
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
	tag.text = "GOOD & EVIL  |  GODOT 4.4.1  |  ACTUAL GODOT RENDER  |  RECOVERED HERO CANDIDATE\nCOMMIT " + sha + "  |  COMPATIBILITY / MESA SOFTWARE  |  REVIEW ONLY"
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

	for view in ["front", "rear"]:
		camera.position = Vector3(0.12, 1.02, 2.95) if view == "front" else Vector3(0.12, 1.02, -2.95)
		camera.look_at(Vector3(0.0, 0.92, 0.0), Vector3.UP)
		for frame in range(12):
			await process_frame
			await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		if image == null or image.is_empty():
			push_error("Godot returned an empty hero candidate render: " + view)
			quit(1)
			return
		var filename: String = "good-and-evil-hero-candidate-" + str(view) + ".png"
		var output_path := output_dir.path_join(filename)
		var error := image.save_png(output_path)
		if error != OK:
			push_error("Unable to save hero candidate render: " + str(error))
			quit(1)
			return
		print("HERO_CANDIDATE_RENDER=", output_path, " VIEW=", view, " STATUS=REVIEW_ONLY")
	quit(0)
