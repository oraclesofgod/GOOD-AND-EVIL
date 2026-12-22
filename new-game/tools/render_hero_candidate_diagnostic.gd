extends SceneTree

const CAPTURE_SIZE := Vector2i(1600, 900)
const HERO_DESKTOP := "res://assets/recovered_candidate/hero/good_and_evil_hero.glb"
const HERO_MOBILE := "res://assets/recovered_candidate/hero/good_and_evil_hero_mobile.glb"
const OUTPUT_NAME := "good-and-evil-hero-candidate-diagnostic.png"

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var world := Node3D.new()
	world.name = "HeroCandidateDiagnostic"
	root.add_child(world)
	var desktop := _load_hero(HERO_DESKTOP, "DesktopCandidate", Vector3(-0.82, 0.0, 0.0))
	var mobile := _load_hero(HERO_MOBILE, "MobileCandidate", Vector3(0.82, 0.0, 0.0))
	if desktop == null or mobile == null:
		push_error("Could not load both recovered hero candidates for visual diagnostic.")
		quit(1)
		return
	world.add_child(desktop)
	world.add_child(mobile)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8.0, 5.0)
	floor_mesh.mesh = plane
	floor_mesh.position = Vector3(0.0, -0.025, 0.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.16, 0.19, 0.23)
	floor_material.roughness = 0.92
	floor_mesh.material_override = floor_material
	world.add_child(floor_mesh)

	var key_light := DirectionalLight3D.new()
	key_light.rotation = Vector3(deg_to_rad(-48.0), deg_to_rad(-28.0), 0.0)
	key_light.light_energy = 1.35
	key_light.shadow_enabled = true
	world.add_child(key_light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-3.0, 3.2, 4.0)
	fill.light_energy = 1.4
	fill.omni_range = 12.0
	world.add_child(fill)

	var camera := Camera3D.new()
	camera.position = Vector3(3.8, 2.5, 7.2)
	camera.fov = 34.0
	world.add_child(camera)
	camera.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)
	camera.current = true

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.10)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.82, 0.9)
	environment.ambient_light_energy = 0.8
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	world.add_child(world_environment)

	var layer := CanvasLayer.new()
	world.add_child(layer)
	var backing := ColorRect.new()
	backing.color = Color(0.02, 0.03, 0.045, 0.96)
	backing.size = Vector2(1600, 92)
	layer.add_child(backing)
	var header := Label.new()
	var commit_sha := OS.get_environment("GITHUB_SHA")
	if commit_sha.is_empty():
		commit_sha = "LOCAL/UNPINNED"
	header.text = "GOOD & EVIL  |  GODOT 4.4.1  |  RECOVERED HERO CANDIDATES  |  VISUAL REVIEW ONLY\nCOMMIT " + commit_sha + "  |  DESKTOP LEFT  •  MOBILE RIGHT  |  NOT PRODUCTION-APPROVED"
	header.position = Vector2(22, 12)
	header.size = Vector2(1550, 70)
	header.add_theme_font_size_override("font_size", 17)
	header.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	layer.add_child(header)

	var labels := HBoxContainer.new()
	labels.position = Vector2(0, 820)
	labels.size = Vector2(1600, 52)
	labels.add_theme_constant_override("separation", 0)
	layer.add_child(labels)
	var left := Label.new()
	left.text = "  DESKTOP GLB  |  9.69 MB  |  69 BONES  |  25 CLIPS"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_theme_font_size_override("font_size", 18)
	labels.add_child(left)
	var right := Label.new()
	right.text = "MOBILE GLB  |  6.08 MB  |  69 BONES  |  25 CLIPS  "
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right.add_theme_font_size_override("font_size", 18)
	labels.add_child(right)

	var viewport := root.get_viewport()
	viewport.size = CAPTURE_SIZE
	for frame in range(20):
		await process_frame
		await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Godot returned an empty hero diagnostic frame.")
		quit(1)
		return
	var workspace := OS.get_environment("GITHUB_WORKSPACE")
	if workspace.is_empty():
		workspace = ProjectSettings.globalize_path("res://..")
	var output := workspace.path_join(".build").path_join(OUTPUT_NAME)
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	var error := image.save_png(output)
	if error != OK:
		push_error("Could not save hero diagnostic: " + str(error))
		quit(1)
		return
	print("HERO_DIAGNOSTIC=" + output)
	print("STATUS=VISUAL_REVIEW_ONLY_NOT_APPROVED")
	quit(0)

func _load_hero(path: String, node_name: String, position: Vector3) -> Node3D:
	if not ResourceLoader.exists(path):
		push_error("Missing hero candidate: " + path)
		return null
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_error("Hero candidate did not import as PackedScene: " + path)
		return null
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_error("Hero candidate root is not Node3D: " + path)
		return null
	instance.name = node_name
	instance.position = position
	for player_node in instance.find_children("*", "AnimationPlayer", true, false):
		var player := player_node as AnimationPlayer
		if player.has_animation("Idle"):
			player.play("Idle")
		elif player.has_animation("idle"):
			player.play("idle")
	return instance
