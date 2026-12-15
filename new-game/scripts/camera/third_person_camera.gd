extends Node3D
class_name ThirdPersonCamera

@export var mouse_sensitivity := 0.0025
@export var minimum_pitch_degrees := -35.0
@export var maximum_pitch_degrees := 65.0
@export var follow_smoothing := 14.0
@export var gamepad_look_speed := 2.4

@onready var pitch_pivot: Node3D = $PitchPivot
@onready var spring_arm: SpringArm3D = $PitchPivot/SpringArm3D

var look_input := Vector2.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	spring_arm.add_excluded_object(get_parent().get_rid())

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		look_input.y -= event.relative.y * mouse_sensitivity

func apply_touch_look(delta: Vector2) -> void:
	rotate_y(-delta.x * mouse_sensitivity * 1.8)
	look_input.y -= delta.y * mouse_sensitivity * 1.8

func _process(delta: float) -> void:
	var stick_look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	rotate_y(-stick_look.x * gamepad_look_speed * delta)
	look_input.y -= stick_look.y * gamepad_look_speed * delta
	var pitch := pitch_pivot.rotation.x + look_input.y
	pitch_pivot.rotation.x = clampf(pitch, deg_to_rad(minimum_pitch_degrees), deg_to_rad(maximum_pitch_degrees))
	look_input = Vector2.ZERO
