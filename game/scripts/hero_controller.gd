extends CharacterBody3D
class_name GoodAndEvilHeroController

## New production controller. Visual identity is supplied by an authored rigged
## hero scene; this controller never creates a capsule or generic fallback mesh.

@export_group("Movement")
@export var walk_speed: float = 2.35
@export var run_speed: float = 5.5
@export var acceleration: float = 14.0
@export var deceleration: float = 18.0
@export var jump_velocity: float = 5.7
@export var gravity: float = 16.5
@export_range(0.0, 1.0) var analog_deadzone: float = 0.12

@export_group("Rig")
@export var visual_root_path: NodePath = ^"VisualRoot"
@export var animation_tree_path: NodePath
@export var camera_rig_path: NodePath = ^"CameraRig"

@export_group("Camera zoom")
@export_range(2.0, 4.0, 0.1) var min_camera_distance: float = 2.5
@export_range(4.0, 8.0, 0.1) var max_camera_distance: float = 6.2
@export_range(0.001, 0.03, 0.001) var pinch_zoom_sensitivity: float = 0.012

var move_input: Vector2 = Vector2.ZERO
var camera_yaw: float = 0.0
var camera_pitch: float = -0.12
var camera_look_delta: Vector2 = Vector2.ZERO
var camera_zoom_delta: float = 0.0
var is_running: bool = false
var mobile_jump_requested: bool = false
signal interaction_target_changed(label: String)
signal vehicle_mode_changed(active: bool)
var _current_interactable: Node
var _current_interaction_label: String = ""
var _visual_root: Node3D
var _animation_tree: AnimationTree
var _camera_rig: Node3D
var _social_action_requested: String = ""
var _driving_vehicle: GoodAndEvilVehicle
var mobile_vehicle_brake: bool = false

func _ready() -> void:
	add_to_group("player")
	_visual_root = get_node_or_null(visual_root_path) as Node3D
	_animation_tree = get_node_or_null(animation_tree_path) as AnimationTree if not animation_tree_path.is_empty() else null
	_camera_rig = get_node_or_null(camera_rig_path) as Node3D
	if _visual_root == null:
		push_error("Production hero scene requires an authored VisualRoot node.")
	if _camera_rig == null:
		push_error("Production hero scene requires its dedicated CameraRig.")
	floor_snap_length = 0.28
	safe_margin = 0.02
	floor_max_angle = deg_to_rad(48.0)

static func camera_relative_direction(input_vector: Vector2, yaw: float) -> Vector3:
	# Godot's camera looks down local -Z. Its positive yaw rotates that
	# forward vector toward -X, so movement must use the same basis.
	var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	return (right * input_vector.x - forward * input_vector.y).normalized()


func set_mobile_move_vector(value: Vector2) -> void:
	move_input = value.limit_length(1.0) if value.length() >= analog_deadzone else Vector2.ZERO

func add_mobile_camera_delta(value: Vector2) -> void:
	camera_look_delta += value

func add_mobile_camera_zoom(value: float) -> void:
	camera_zoom_delta = clampf(camera_zoom_delta + value, -300.0, 300.0)

func set_mobile_run(active: bool) -> void:
	is_running = active

func set_mobile_vehicle_brake(active: bool) -> void:
	mobile_vehicle_brake = active

func request_mobile_jump() -> void:
	mobile_jump_requested = true

func request_social_wave() -> bool:
	return request_social_action("wave")

func request_social_action(action_id: String) -> bool:
	if _driving_vehicle != null or Vector2(velocity.x, velocity.z).length() > 0.2 or not is_on_floor():
		return false
	if _visual_root == null or not _visual_root.has_method("play_social_action"):
		return false
	return bool(_visual_root.call("play_social_action", action_id))

func _find_interactable() -> Node:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var origin := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin - camera.global_basis.z * 3.2)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var target := hit.collider as Node
	while target != null and not target.has_method("interact"):
		target = target.get_parent()
	return target

func _update_interaction_target() -> void:
	var target := _find_interactable()
	var next_label := String(target.call("get_interaction_label")) if target != null and target.has_method("get_interaction_label") else ""
	if target == _current_interactable and next_label == _current_interaction_label:
		return
	_current_interactable = target
	_current_interaction_label = next_label
	interaction_target_changed.emit(next_label)

func try_interact() -> bool:
	if _driving_vehicle != null:
		return _driving_vehicle.exit_driver()
	var target := _find_interactable()
	if target == null:
		return false
	return bool(target.call("interact", self))

func enter_vehicle(vehicle: GoodAndEvilVehicle) -> bool:
	if vehicle == null or _driving_vehicle != null or not is_on_floor():
		return false
	if not vehicle.accept_driver(self):
		return false
	_driving_vehicle = vehicle
	vehicle_mode_changed.emit(true)
	velocity = Vector3.ZERO
	if _visual_root != null:
		_visual_root.visible = false
	var body_shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if body_shape != null:
		body_shape.disabled = true
	return true

func finish_vehicle_exit() -> void:
	_driving_vehicle = null
	mobile_vehicle_brake = false
	vehicle_mode_changed.emit(false)
	velocity = Vector3.ZERO
	if _visual_root != null:
		_visual_root.visible = true
	var body_shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if body_shape != null:
		body_shape.disabled = false
	var hero_camera := _camera_rig.find_child("Camera3D", true, false) as Camera3D if _camera_rig != null else null
	if hero_camera != null:
		hero_camera.current = true

func _process(_delta: float) -> void:
	# Aim after SpringArm3D has updated its child transform for this rendered frame.
	_aim_camera_at_hero()

func _aim_camera_at_hero() -> void:
	if _camera_rig == null:
		return
	var camera := _camera_rig.get_node_or_null("ShoulderPivot/SpringArm3D/Camera3D") as Camera3D
	if camera == null:
		return
	var look_target := global_position + Vector3(0.0, 1.15, 0.0)
	if camera.global_position.distance_to(look_target) > 0.05:
		camera.look_at(look_target, Vector3.UP)

func _physics_process(delta: float) -> void:
	if _driving_vehicle != null:
		if Input.is_action_just_pressed("interact"):
			_driving_vehicle.exit_driver()
		else:
			var seat := _driving_vehicle.get_node_or_null(_driving_vehicle.seat_path) as Node3D
			if seat != null:
				global_transform = seat.global_transform
		return
	if Input.is_action_just_pressed("interact"):
		try_interact()
	if InputMap.has_action("social_wave") and Input.is_action_just_pressed("social_wave"):
		request_social_wave()
	var input_vector := move_input
	if input_vector == Vector2.ZERO:
		input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	input_vector = input_vector.limit_length(1.0)

	# Apply this frame's camera input before deriving movement. Previously the
	# camera rotated after move_and_slide(), leaving movement one physics frame
	# behind the visible camera and making fast swipes feel directionally wrong.
	_update_camera(delta)

	var jump_pressed := Input.is_action_just_pressed("jump") or mobile_jump_requested
	mobile_jump_requested = false
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_pressed:
		velocity.y = jump_velocity

	var movement_yaw := _camera_rig.rotation.y if _camera_rig != null else camera_yaw
	var direction := camera_relative_direction(input_vector, movement_yaw)
	var target_speed := run_speed if is_running or Input.is_action_pressed("run") else walk_speed
	var target_velocity := direction * target_speed
	var rate := acceleration if direction.length_squared() > 0.001 else deceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
	move_and_slide()

	if direction.length_squared() > 0.001 and _visual_root != null:
		var target_angle := atan2(direction.x, direction.z)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_angle, minf(12.0 * delta, 1.0))

	_update_animation()
	_update_interaction_target()

func _update_animation() -> void:
	var planar_speed := Vector2(velocity.x, velocity.z).length()
	if _animation_tree != null:
		_animation_tree.set("parameters/Move/blend_position", planar_speed / maxf(run_speed, 0.01))
		_animation_tree.set("parameters/conditions/is_grounded", is_on_floor())
		_animation_tree.set("parameters/conditions/is_jumping", not is_on_floor() and velocity.y > 0.0)
	elif _visual_root != null and _visual_root.has_method("set_motion_state"):
		_visual_root.call(
			"set_motion_state",
			planar_speed,
			is_on_floor(),
			velocity.y,
			is_running or Input.is_action_pressed("run")
		)

func _update_camera(delta: float) -> void:
	if _camera_rig == null:
		return
	camera_look_delta = camera_look_delta.limit_length(240.0)
	camera_yaw -= camera_look_delta.x * 0.0035
	camera_pitch = clampf(camera_pitch + camera_look_delta.y * 0.0028, -0.65, 0.22)
	camera_look_delta = Vector2.ZERO
	var spring_arm := _camera_rig.get_node_or_null("ShoulderPivot/SpringArm3D") as SpringArm3D
	if spring_arm != null and absf(camera_zoom_delta) > 0.001:
		spring_arm.spring_length = clampf(
			spring_arm.spring_length - camera_zoom_delta * pinch_zoom_sensitivity,
			min_camera_distance,
			max_camera_distance
		)
	camera_zoom_delta = 0.0
	_camera_rig.rotation.y = lerp_angle(_camera_rig.rotation.y, camera_yaw, minf(14.0 * delta, 1.0))
	_camera_rig.rotation.x = lerpf(_camera_rig.rotation.x, camera_pitch, minf(14.0 * delta, 1.0))
