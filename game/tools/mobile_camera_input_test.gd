extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var errors: Array[String] = []
	var pad := GoodAndEvilMobileCameraPad.new()
	root.add_child(pad)
	pad.size = Vector2(640.0, 720.0)
	var look_events: Array[Vector2] = []
	var zoom_events: Array[float] = []
	pad.look_delta.connect(func(value: Vector2) -> void: look_events.append(value))
	pad.zoom_delta.connect(func(value: float) -> void: zoom_events.append(value))

	var first_down := InputEventScreenTouch.new()
	first_down.index = 0
	first_down.pressed = true
	first_down.position = Vector2(100.0, 100.0)
	pad._gui_input(first_down)

	var first_drag := InputEventScreenDrag.new()
	first_drag.index = 0
	first_drag.position = Vector2(110.0, 100.0)
	pad._gui_input(first_drag)
	if look_events.size() != 1 or look_events[0].distance_to(Vector2(10.0, 0.0)) > 0.01:
		errors.append("Single-finger camera orbit did not preserve its drag delta.")

	var second_down := InputEventScreenTouch.new()
	second_down.index = 1
	second_down.pressed = true
	second_down.position = Vector2(300.0, 100.0)
	pad._gui_input(second_down)

	var second_drag := InputEventScreenDrag.new()
	second_drag.index = 1
	second_drag.position = Vector2(350.0, 100.0)
	pad._gui_input(second_drag)
	if zoom_events.is_empty() or zoom_events[0] < 49.0:
		errors.append("Two-finger spread did not emit a positive pinch-zoom delta.")
	if look_events.size() != 1:
		errors.append("Camera orbit continued while the user was pinching to zoom.")

	var second_up := InputEventScreenTouch.new()
	second_up.index = 1
	second_up.pressed = false
	second_up.position = Vector2(350.0, 100.0)
	pad._gui_input(second_up)
	var resumed_drag := InputEventScreenDrag.new()
	resumed_drag.index = 0
	resumed_drag.position = Vector2(120.0, 100.0)
	pad._gui_input(resumed_drag)
	if look_events.size() != 2 or look_events[1].distance_to(Vector2(10.0, 0.0)) > 0.01:
		errors.append("One-finger orbit did not resume cleanly after pinch release.")

	var hero_scene := load("res://scenes/hero.tscn") as PackedScene
	var hero := hero_scene.instantiate() as GoodAndEvilHeroController if hero_scene != null else null
	if hero == null:
		errors.append("Could not instantiate production hero for camera zoom test.")
	else:
		root.add_child(hero)
		await process_frame
		var spring_arm := hero.get_node_or_null("CameraRig/ShoulderPivot/SpringArm3D") as SpringArm3D
		if spring_arm == null:
			errors.append("Production third-person spring arm is missing.")
		else:
			hero.pinch_zoom_sensitivity = 0.02
			hero.add_mobile_camera_zoom(300.0)
			hero._update_camera(1.0)
			if absf(spring_arm.spring_length - hero.min_camera_distance) > 0.01:
				errors.append("Camera zoom-in did not clamp at the configured minimum distance.")
			hero.add_mobile_camera_zoom(-300.0)
			hero._update_camera(1.0)
			if absf(spring_arm.spring_length - hero.max_camera_distance) > 0.01:
				errors.append("Camera zoom-out did not clamp at the configured maximum distance.")

	if errors.size() > 0:
		for error in errors:
			push_error(error)
		if hero != null:
			hero.queue_free()
		pad.queue_free()
		await process_frame
		quit(1)
		return

	print("GOOD AND EVIL | mobile orbit, pinch zoom, touch hand-off and zoom clamps: PASS")
	if hero != null:
		hero.queue_free()
	pad.queue_free()
	await process_frame
	quit(0)
