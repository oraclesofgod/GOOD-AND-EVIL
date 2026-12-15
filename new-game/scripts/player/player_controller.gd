extends CharacterBody3D
class_name PlayerController

signal interaction_prompt_changed(prompt: String)

@export var walk_speed := 4.2
@export var sprint_speed := 6.4
@export var jump_velocity := 4.8
@export var acceleration := 18.0
@export var rotation_speed := 12.0

@onready var camera_rig: ThirdPersonCamera = $CameraRig
@onready var interaction_ray: RayCast3D = $CameraRig/PitchPivot/SpringArm3D/Camera3D/InteractionRay
var current_interaction_prompt := ""

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

static func calculate_world_direction(input_2d: Vector2, camera_basis: Basis) -> Vector3:
	var forward := -camera_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera_basis.x
	right.y = 0.0
	right = right.normalized()
	return (right * input_2d.x - forward * input_2d.y).normalized()

func _ready() -> void:
	GameInput.ensure_actions()
	var touch_controls := get_node_or_null("MobileControls/TouchSurface")
	if touch_controls and touch_controls.has_signal("look_delta"):
		touch_controls.look_delta.connect(camera_rig.apply_touch_look)
	interaction_ray.add_exception(self)
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		var saved: Dictionary = save_service.call("load_progress")
		if saved.has("checkpoint"):
			global_position = saved["checkpoint"]

func _process(_delta: float) -> void:
	var prompt := ""
	if interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target != null and target.has_method("interact"):
			prompt = str(target.get("prompt_text"))
	if prompt != current_interaction_prompt:
		current_interaction_prompt = prompt
		interaction_prompt_changed.emit(prompt)
	if Input.is_action_just_pressed("interact") and interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target != null and target.has_method("interact"):
			target.interact(self)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := calculate_world_direction(input_2d, camera_rig.global_basis)
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := direction * speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if direction.length_squared() > 0.001:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, rotation_speed * delta)

	move_and_slide()
