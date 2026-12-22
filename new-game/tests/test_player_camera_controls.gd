extends SceneTree

const PlayerScene = preload("res://scenes/player/player.tscn")
const PlayerController = preload("res://scripts/player/player_controller.gd")
const ThirdPersonCamera = preload("res://scripts/camera/third_person_camera.gd")
const GameInput = preload("res://scripts/input/game_input.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	GameInput.ensure_actions()
	var router: Node = root.get_node("InputIntent")
	router.call("clear_touch_state")
	Input.action_release("move_forward")
	Input.action_release("move_right")
	Input.action_release("sprint")
	Input.action_release("jump")

	if not _test_input_bindings():
		_finish()
		return
	if not _test_direction_and_camera_math():
		_finish()
		return

	var floor_body := StaticBody3D.new()
	floor_body.name = "ControlsTestFloor"
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(40.0, 1.0, 40.0)
	floor_shape.shape = floor_box
	floor_shape.position.y = -0.5
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)

	var player: CharacterBody3D = PlayerScene.instantiate()
	player.name = "ControlsTestPlayer"
	root.add_child(player)
	await process_frame
	await physics_frame

	var camera_rig: ThirdPersonCamera = player.get_node("CameraRig")
	var touch_surface := player.get_node("MobileControls/TouchSurface")
	if not _expect(touch_surface.has_signal("look_delta") and touch_surface.has_signal("zoom_delta"), "Mobile touch controls must compile and expose camera look/zoom signals."):
		_finish(player, floor_body)
		return
	if not _expect(camera_rig.top_level, "Camera rig must not inherit player yaw; orbit must remain independent."):
		_finish(player, floor_body)
		return
	var initial_camera_yaw := camera_rig.global_rotation.y
	player.rotation.y = 1.1
	await process_frame
	if not _expect(is_equal_approx(camera_rig.global_rotation.y, initial_camera_yaw), "Turning the player must not rotate the camera orbit with the player."):
		_finish(player, floor_body)
		return
	player.global_position += Vector3(2.0, 0.0, 1.0)
	for _frame in range(30):
		camera_rig._process(1.0 / 60.0)
	var desired_camera_position := player.global_position + camera_rig.follow_offset
	if not _expect(camera_rig.global_position.distance_to(desired_camera_position) < 0.12, "Camera rig must smoothly follow the player's world position."):
		_finish(player, floor_body)
		return

	# Return to a neutral heading before validating camera-relative forward movement.
	player.rotation.y = 0.0
	camera_rig.target_yaw = 0.0
	camera_rig.rotation.y = 0.0
	Input.action_press("move_forward")
	for _frame in range(10):
		await physics_frame
	if not _expect(player.velocity.z < -0.1, "Forward input must move the player along camera-forward in world space."):
		_finish(player, floor_body)
		return

	Input.action_press("sprint")
	for _frame in range(18):
		await physics_frame
	if not _expect(absf(player.velocity.z) > 4.5, "Sprint must increase forward movement above the walking speed."):
		_finish(player, floor_body)
		return
	Input.action_release("sprint")
	Input.action_release("move_forward")
	for _frame in range(30):
		await physics_frame
	if not _expect(player.is_on_floor(), "Player must remain grounded after ordinary movement before jump validation."):
		_finish(player, floor_body)
		return

	Input.action_press("jump")
	# SceneTree.physics_frame is emitted before node _physics_process; wait for
	# the following signal so the controller has consumed the press edge.
	await physics_frame
	await physics_frame
	var jump_started := player.velocity.y > 0.0
	Input.action_release("jump")
	if not _expect(jump_started, "Jump press must produce upward velocity while grounded."):
		_finish(player, floor_body)
		return

	# Touch and hardware movement are additive and normalized, not mutually exclusive.
	Input.action_press("move_right")
	router.call("set_touch_move_vector", Vector2(0.0, -1.0))
	var combined: Vector2 = router.call("get_move_vector")
	if not _expect(combined.x > 0.0 and combined.y < 0.0 and is_equal_approx(combined.length(), 1.0), "Touch joystick and hardware movement must combine without exceeding unit magnitude."):
		_finish(player, floor_body)
		return
	router.call("clear_touch_state")
	Input.action_release("move_right")

	router.call("set_touch_action", "jump", true)
	var touch_jump_edge: bool = router.call("consume_action_just_pressed", "jump")
	var touch_jump_repeats: bool = router.call("consume_action_just_pressed", "jump")
	router.call("set_touch_action", "jump", false)
	if not _expect(touch_jump_edge and not touch_jump_repeats, "Touch jump must create exactly one press edge per press."):
		_finish(player, floor_body)
		return

	print("PASS: player movement, sprint, jump, camera orbit/follow, touch+hardware input and gamepad mappings.")
	_finish(player, floor_body, 0)

func _test_input_bindings() -> bool:
	for action_name in ["move_forward", "move_back", "move_left", "move_right", "look_left", "look_right", "look_up", "look_down", "jump", "sprint", "interact", "pause"]:
		if not _expect(InputMap.has_action(action_name), "Missing required input action: " + action_name):
			return false
	var has_forward_key := false
	var has_forward_axis := false
	for event in InputMap.action_get_events("move_forward"):
		if event is InputEventKey and event.physical_keycode == KEY_W:
			has_forward_key = true
		if event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_Y and event.axis_value < 0.0:
			has_forward_axis = true
	return _expect(has_forward_key and has_forward_axis, "Forward movement must be mapped to W and the left gamepad stick.")

func _test_direction_and_camera_math() -> bool:
	var forward := PlayerController.calculate_world_direction(Vector2(0.0, -1.0), Basis.IDENTITY)
	var right := PlayerController.calculate_world_direction(Vector2(1.0, 0.0), Basis.IDENTITY)
	var rotated_forward := PlayerController.calculate_world_direction(Vector2(0.0, -1.0), Basis(Vector3.UP, PI * 0.5))
	if not _expect(forward.is_equal_approx(Vector3(0.0, 0.0, -1.0)), "Forward movement must follow the camera's forward axis."):
		return false
	if not _expect(right.is_equal_approx(Vector3(1.0, 0.0, 0.0)), "Right movement must follow the camera's right axis."):
		return false
	if not _expect(rotated_forward.is_equal_approx(Vector3(-1.0, 0.0, 0.0)), "Camera-relative movement must rotate with camera yaw."):
		return false
	var jump_velocity := PlayerController.calculate_run_jump_planar_velocity(Vector3(1.0, 9.0, 0.0), Vector3(0.0, 0.0, -1.0), true, 2.2, 8.2)
	if not _expect(jump_velocity.is_equal_approx(Vector3(1.0, 0.0, -2.2)), "Running jump impulse must preserve existing planar momentum and add forward impulse."):
		return false
	if not _expect(is_equal_approx(ThirdPersonCamera.calculate_zoom_length(4.0, 10000.0, 0.012, 2.5, 6.2), 2.5), "Camera zoom must clamp at its minimum distance."):
		return false
	if not _expect(is_equal_approx(ThirdPersonCamera.calculate_zoom_length(4.0, -10000.0, 0.012, 2.5, 6.2), 6.2), "Camera zoom must clamp at its maximum distance."):
		return false
	var max_pitch := ThirdPersonCamera.clamp_pitch(0.0, deg_to_rad(100.0), -35.0, 65.0)
	return _expect(is_equal_approx(max_pitch, deg_to_rad(65.0)), "Camera pitch must clamp to the configured maximum.")

func _finish(player: Node = null, floor_body: Node = null, exit_code: int = 1) -> void:
	Input.action_release("move_forward")
	Input.action_release("move_right")
	Input.action_release("sprint")
	Input.action_release("jump")
	var router := root.get_node_or_null("InputIntent")
	if router != null:
		router.call("clear_touch_state")
	if player != null:
		player.queue_free()
	if floor_body != null:
		floor_body.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	return false
