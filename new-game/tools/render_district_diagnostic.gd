extends SceneTree

const OUTPUT_NAME := "good-and-evil-district-diagnostic.png"
const DIAGNOSTIC_SCENE := "res://scenes/world/vertical_slice_world.tscn"
const CAPTURE_SIZE := Vector2i(1600, 900)

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	# The configured main scene is a startup router; render the actual world scene directly.
	var scene_path := DIAGNOSTIC_SCENE
	var packed := ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		push_error("Unable to load configured main scene: " + scene_path)
		quit(1)
		return

	var world := packed.instantiate()
	root.add_child(world)
	var player := world.get_node_or_null("Player")
	if player == null:
		push_error("Configured main scene has no Player node")
		quit(1)
		return

	# Keep the real district and its runtime geometry, but remove gameplay-only
	# overlays so the capture documents the world rather than UI layout.
	var hud := world.get_node_or_null("HUD")
	if hud != null:
		hud.visible = false
	var mobile_controls := player.get_node_or_null("MobileControls")
	if mobile_controls != null:
		mobile_controls.visible = false

	var camera := Camera3D.new()
	camera.name = "DistrictDiagnosticCamera"
	camera.position = Vector3(34.0, 30.0, 38.0)
	camera.fov = 58.0
	world.add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.current = true

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.12, 0.16, 0.20)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	environment.ambient_light_energy = 0.7
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	world.add_child(world_environment)

	var tag_layer := CanvasLayer.new()
	world.add_child(tag_layer)
	var tag_backing := ColorRect.new()
	tag_backing.color = Color(0.025, 0.035, 0.05, 0.94)
	tag_backing.position = Vector2.ZERO
	tag_backing.size = Vector2(1600, 82)
	tag_layer.add_child(tag_backing)
	var tag := Label.new()
	var commit_sha := OS.get_environment("GITHUB_SHA")
	if commit_sha.is_empty():
		commit_sha = "LOCAL/UNPINNED"
	tag.text = "GOOD & EVIL  |  GODOT 4.4.1  |  ACTUAL GODOT RENDER  |  DISTRICT DIAGNOSTIC ONLY\nCOMMIT " + commit_sha + "  |  COMPATIBILITY / MESA SOFTWARE"
	tag.position = Vector2(22, 10)
	tag.size = Vector2(1550, 66)
	tag.add_theme_font_size_override("font_size", 17)
	tag.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	tag_layer.add_child(tag)

	var viewport := root.get_viewport()
	viewport.size = CAPTURE_SIZE
	for frame in range(12):
		await process_frame
		await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Godot returned an empty district diagnostic frame")
		quit(1)
		return

	var output_root := OS.get_environment("GITHUB_WORKSPACE")
	if output_root.is_empty():
		output_root = ProjectSettings.globalize_path("res://..")
	var output_path := output_root.path_join(".build").path_join(OUTPUT_NAME)
	DirAccess.make_dir_recursive_absolute(output_path.get_base_dir())
	var error := image.save_png(output_path)
	if error != OK:
		push_error("Unable to save district diagnostic: " + str(error))
		quit(1)
		return

	print("GOOD & EVIL ACTUAL GODOT DISTRICT RENDER")
	print("SCENE=" + scene_path)
	print("RENDER_SIZE=" + str(image.get_width()) + "x" + str(image.get_height()))
	print("RENDER_FILE=" + output_path)
	print("STATUS=DIAGNOSTIC_ONLY_NOT_APPROVED_ART")
	quit(0)
