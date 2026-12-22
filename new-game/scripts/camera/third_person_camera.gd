extends Node3D
class_name ThirdPersonCamera

@export var mouse_sensitivity := 0.0025
@export var minimum_pitch_degrees := -35.0
@export var maximum_pitch_degrees := 65.0
@export var follow_smoothing := 14.0
@export var gamepad_look_speed := 2.4
@export var default_pitch_degrees := -8.0
@export var minimum_zoom_distance := 2.5
@export var maximum_zoom_distance := 6.2
@export var pinch_zoom_sensitivity := 0.012
@export var follow_offset := Vector3(0.0, 1.55, 0.0)

@onready var pitch_pivot: Node3D = $PitchPivot
@onready var spring_arm: SpringArm3D = $PitchPivot/SpringArm3D

var target_yaw := 0.0
var target_pitch := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var initial_global_transform := global_transform
	top_level = true
	global_transform = initial_global_transform
	target_yaw = global_rotation.y
	target_pitch = clamp_pitch(0.0, deg_to_rad(default_pitch_degrees), minimum_pitch_degrees, maximum_pitch_degrees)
	pitch_pivot.rotation.x = target_pitch
	var follow_target := get_parent() as Node3D
	if follow_target != null:
		global_position = follow_target.global_position + follow_offset
	spring_arm.add_excluded_object(get_parent().get_rid())

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look_delta(event.relative)

func _apply_look_delta(delta: Vector2) -> void:
	target_yaw -= delta.x * mouse_sensitivity
	target_pitch -= delta.y * mouse_sensitivity
	target_pitch = clampf(target_pitch, deg_to_rad(minimum_pitch_degrees), deg_to_rad(maximum_pitch_degrees))

func apply_touch_look(delta: Vector2) -> void:
	_apply_look_delta(delta * 1.8)

func apply_touch_zoom(distance_delta: float) -> void:
	spring_arm.spring_length = calculate_zoom_length(
		spring_arm.spring_length,
		distance_delta,
		pinch_zoom_sensitivity,
		minimum_zoom_distance,
		maximum_zoom_distance
	)

static func calculate_zoom_length(current_length: float, distance_delta: float, sensitivity: float, minimum_distance: float, maximum_distance: float) -> float:
	return clampf(current_length - distance_delta * sensitivity, minimum_distance, maximum_distance)

static func clamp_pitch(current_pitch: float, pitch_delta: float, minimum_degrees: float, maximum_degrees: float) -> float:
	return clampf(current_pitch + pitch_delta, deg_to_rad(minimum_degrees), deg_to_rad(maximum_degrees))

func _process(delta: float) -> void:
	var stick_look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	target_yaw -= stick_look.x * gamepad_look_speed * delta
	target_pitch -= stick_look.y * gamepad_look_speed * delta
	target_pitch = clampf(target_pitch, deg_to_rad(minimum_pitch_degrees), deg_to_rad(maximum_pitch_degrees))
	var blend := 1.0 - exp(-maxf(0.01, follow_smoothing) * delta)
	var follow_target := get_parent() as Node3D
	if follow_target != null and is_instance_valid(follow_target):
		var desired_position := follow_target.global_position + follow_offset
		global_position = global_position.lerp(desired_position, blend)
	rotation.y = lerp_angle(rotation.y, target_yaw, blend)
	pitch_pivot.rotation.x = lerpf(pitch_pivot.rotation.x, target_pitch, blend)
