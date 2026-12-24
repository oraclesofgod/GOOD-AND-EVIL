extends CharacterBody3D
class_name PlayerController

signal interaction_prompt_changed(prompt: String)

@export var walk_speed := 4.2
@export var sprint_speed := 6.4
@export var jump_velocity := 4.8
@export var acceleration := 18.0
@export var ground_deceleration := 22.0
@export var air_control_acceleration := 4.0
@export var run_jump_forward_impulse := 2.2
@export var max_run_jump_speed := 8.2
@export var rotation_speed := 12.0

@onready var camera_rig: ThirdPersonCamera = $CameraRig
@onready var interaction_ray: RayCast3D = $CameraRig/PitchPivot/SpringArm3D/Camera3D/InteractionRay
@onready var input_intent: Node = get_node_or_null("/root/InputIntent")
var current_interaction_prompt := ""
var appearance_profile: CharacterAppearance
const PlayerCharacterFactory = preload("res://scripts/character/player_character_factory.gd")

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

static func calculate_world_direction(input_2d: Vector2, camera_basis: Basis) -> Vector3:
	var forward := -camera_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera_basis.x
	right.y = 0.0
	right = right.normalized()
	return (right * input_2d.x - forward * input_2d.y).normalized()

static func calculate_run_jump_planar_velocity(
	current_velocity: Vector3,
	move_direction: Vector3,
	running: bool,
	forward_impulse: float,
	maximum_speed: float
) -> Vector3:
	var planar_velocity := Vector3(current_velocity.x, 0.0, current_velocity.z)
	if not running or move_direction.length_squared() <= 0.0001:
		return planar_velocity
	var direction := Vector3(move_direction.x, 0.0, move_direction.z).normalized()
	return (planar_velocity + direction * maxf(0.0, forward_impulse)).limit_length(maxf(0.0, maximum_speed))

func _ready() -> void:
	add_to_group("player")
	GameInput.ensure_actions()
	var touch_controls := get_node_or_null("MobileControls/TouchSurface")
	if touch_controls:
		if touch_controls.has_signal("look_delta"):
			touch_controls.look_delta.connect(camera_rig.apply_touch_look)
		if touch_controls.has_signal("zoom_delta"):
			touch_controls.zoom_delta.connect(camera_rig.apply_touch_zoom)
	interaction_ray.add_exception(self)
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		appearance_profile = CharacterAppearance.new()
		var appearance_data: Dictionary = save_service.call("load_character_appearance")
		if not appearance_data.is_empty():
			if not appearance_profile.apply_profile_dictionary(appearance_data):
				push_warning("Saved character profile is invalid; development visual fallback will remain active.")
			else:
				var assembled_character := PlayerCharacterFactory.attach_to_player(self, appearance_profile)
				if assembled_character != null:
					var development_visual := get_node_or_null("DevelopmentVisual") as MeshInstance3D
					if development_visual != null:
						development_visual.visible = false
					assembled_character.set_meta("production_art_approved", false)
				else:
					push_warning("Saved appearance could not be assembled; development visual fallback remains active.")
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
	if input_intent != null and input_intent.call("consume_action_just_pressed", "interact") and interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target != null and target.has_method("interact"):
			target.interact(self)

func _physics_process(delta: float) -> void:
	var grounded := is_on_floor()
	if not grounded:
		velocity.y -= gravity * delta

	var input_2d: Vector2 = Vector2.ZERO
	if input_intent != null:
		input_2d = input_intent.call("get_move_vector")
	var direction := calculate_world_direction(input_2d, camera_rig.global_basis)
	var running: bool = input_intent != null and input_intent.call("is_action_pressed", "sprint")
	var speed := sprint_speed if running else walk_speed
	var target_velocity := direction * speed
	var control_rate := acceleration if grounded else air_control_acceleration

	if direction.length_squared() > 0.001:
		velocity.x = move_toward(velocity.x, target_velocity.x, control_rate * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, control_rate * delta)
	elif grounded:
		velocity.x = move_toward(velocity.x, 0.0, ground_deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, ground_deceleration * delta)

	if input_intent != null and input_intent.call("consume_action_just_pressed", "jump") and grounded:
		var planar_velocity := calculate_run_jump_planar_velocity(
			velocity,
			direction,
			running,
			run_jump_forward_impulse,
			max_run_jump_speed
		)
		velocity.x = planar_velocity.x
		velocity.z = planar_velocity.z
		velocity.y = jump_velocity

	if direction.length_squared() > 0.001:
		var target_yaw := atan2(-direction.x, -direction.z)
		var rotation_blend := 1.0 - exp(-maxf(0.01, rotation_speed) * delta)
		rotation.y = lerp_angle(rotation.y, target_yaw, rotation_blend)

	move_and_slide()
