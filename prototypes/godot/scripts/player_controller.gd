extends CharacterBody3D
class_name PlayerController

@export var walk_speed := 5.2
@export var run_speed := 8.0
@export var acceleration := 18.0
@export var gravity := 22.0
@export var jump_velocity := 6.2
@export var mouse_sensitivity := 0.003

var touch_move := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := -0.16
var camera_distance := 5.2
var running := false
var jump_requested := false
var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
    name = "Player"
    _build_character()
    _build_camera()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.82
    var body_mesh := MeshInstance3D.new()
    body_mesh.name = "Body"
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.91
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.055, 0.075, 0.09)
    material.roughness = 0.78
    body_mesh.material_override = material
    add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.position.y = 1.88
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.35, 0.22, 0.15)
    head.material_override = skin
    add_child(head)

    var collision := CollisionShape3D.new()
    collision.name = "CollisionShape3D"
    var shape := CapsuleShape3D.new()
    shape.radius = 0.36
    shape.height = 1.82
    collision.shape = shape
    collision.position.y = 0.91
    add_child(collision)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position.y = 1.5
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.position = Vector3(0.0, 0.7, camera_distance)
    camera.fov = 68.0
    camera.current = true
    camera_pivot.add_child(camera)
    _update_camera()

func _physics_process(delta: float) -> void:
    var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var input_vector := keyboard if keyboard.length() > 0.05 else touch_move
    var basis := camera_pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    var speed := run_speed if running or Input.is_action_pressed("run") else walk_speed
    var target := direction * speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif jump_requested or Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    jump_requested = false
    move_and_slide()

    if direction.length() > 0.08:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)

func set_touch_move(value: Vector2) -> void:
    touch_move = value.limit_length(1.0)

func request_jump() -> void:
    jump_requested = true

func rotate_camera(delta_pixels: Vector2) -> void:
    camera_yaw -= delta_pixels.x * mouse_sensitivity
    camera_pitch = clamp(camera_pitch - delta_pixels.y * mouse_sensitivity, -0.65, 0.18)
    _update_camera()

func zoom_camera(amount: float) -> void:
    camera_distance = clamp(camera_distance + amount, 2.8, 9.0)
    _update_camera()

func _update_camera() -> void:
    camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)
    var desired_local := Vector3(0.0, 0.7, camera_distance)
    var desired_world := camera_pivot.global_transform * desired_local
    var ray_start := camera_pivot.global_position
    var ray_end := desired_world
    var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
    query.exclude = [get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var safe_world_position: Vector3 = hit.position + hit.normal * 0.18
        camera.position = camera_pivot.to_local(safe_world_position)
    else:
        camera.position = desired_local
    var look_target := camera_pivot.global_position - camera_pivot.global_transform.basis.z * camera_distance * 1.4
    camera.look_at(look_target, Vector3.UP)
