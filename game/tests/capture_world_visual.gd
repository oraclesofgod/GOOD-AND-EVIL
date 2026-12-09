extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var packed := load("res://scenes/game_root.tscn") as PackedScene
	if packed == null:
		push_error("Visual review: game root scene failed to load.")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var world_environment := game.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if world_environment == null or world_environment.environment == null:
		push_error("Visual review: world environment is missing.")
		quit(1)
		return
	if world_environment.environment.ambient_light_source == Environment.AMBIENT_SOURCE_DISABLED:
		push_error("Visual review: sky ambient fill is disabled.")
		quit(1)
		return

	var hero := game.find_child("Hero", true, false) as GoodAndEvilHeroController
	if hero == null:
		push_error("Visual review: authored hero was not instantiated.")
		quit(1)
		return

	hero.global_position = Vector3(0.0, 0.0, 0.0)
	hero.camera_yaw = PI * 0.5
	hero.camera_pitch = -0.06
	hero._update_camera(1.0)
	await create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	var street_image := root.get_texture().get_image()
	if street_image == null or street_image.is_empty():
		push_error("Visual review: street camera returned an empty frame.")
		quit(1)
		return
	street_image.save_png("/tmp/good-and-evil-street.png")

	hero.global_position = Vector3(56.0, 0.0, 0.0)
	hero.camera_yaw = 0.0
	hero.camera_pitch = -0.06
	hero._update_camera(1.0)
	await create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	var cross_street_image := root.get_texture().get_image()
	if cross_street_image == null or cross_street_image.is_empty():
		push_error("Visual review: cross-street camera returned an empty frame.")
		quit(1)
		return
	cross_street_image.save_png("/tmp/good-and-evil-cross-street.png")
	print("PASS visual review: /tmp/good-and-evil-street.png and /tmp/good-and-evil-cross-street.png")
	quit(0)
