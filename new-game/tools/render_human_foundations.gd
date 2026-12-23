extends SceneTree
## Tagged render of original procedural male/female foundation geometry.
## It is a technical assembly preview, not final approved character art.

const Factory = preload("res://scripts/character/human_foundation_factory.gd")

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var world := Node3D.new()
	world.name = "OriginalHumanFoundationReview"
	root.add_child(world)
	var male := Factory.create_foundation(&"male", {"skin_tone":"#8c5b43", "outfit_color":"#263b4b"})
	var female := Factory.create_foundation(&"female", {"skin_tone":"#b77e5c", "outfit_color":"#674b3b"})
	male.position = Vector3(-0.62, 0, 0)
	female.position = Vector3(0.62, 0, 0)
	world.add_child(male)
	world.add_child(female)
	for actor in [male, female]:
		var rig := actor.get_node("Skeleton3D") as Skeleton3D
		rig.reset_bone_poses()
		rig.force_update_all_bone_transforms()
		for attachment in actor.find_children("*", "BoneAttachment3D", true, false):
			var meshes: Array = attachment.find_children("*", "MeshInstance3D", true, false)
			print("FOUNDATION_ATTACHMENT actor=%s bone=%s index=%d position=%s meshes=%d" % [actor.name, attachment.bone_name, attachment.bone_idx, attachment.global_position, meshes.size()])

	var camera := Camera3D.new()
	camera.position = Vector3(3.0, 1.9, 6.6)
	world.add_child(camera)
	camera.look_at(Vector3(0, 1.05, 0), Vector3.UP)
	camera.current = true
	camera.fov = 38.0

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-34, -28, 0)
	key.light_energy = 2.0
	world.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_energy = 0.7
	world.add_child(fill)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#101923")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a9b8c8")
	environment.ambient_light_energy = 0.75
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	world.add_child(world_environment)

	for frame in range(12):
		await process_frame
		await RenderingServer.frame_post_draw
	var viewport := root.get_viewport()
	var rendered := viewport.get_texture().get_image()
	if rendered == null or rendered.is_empty():
		push_error("Human foundation render is empty.")
		quit(1)
		return
	var workspace := OS.get_environment("GITHUB_WORKSPACE")
	if workspace.is_empty():
		workspace = ProjectSettings.globalize_path("res://..")
	var output := workspace.path_join(".build/good-and-evil-original-human-foundations.png")
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	var error := rendered.save_png(output)
	if error != OK:
		push_error("Unable to save foundation diagnostic: " + str(error))
		quit(1)
		return
	print("FOUNDATION_RENDER=" + output)
	print("FOUNDATION_TYPES=male,female")
	print("FOUNDATION_PROVENANCE=good_and_evil_original_procedural_foundation_v1")
	print("RENDER_DIMENSIONS=%dx%d" % [rendered.get_width(), rendered.get_height()])
	quit(0)
