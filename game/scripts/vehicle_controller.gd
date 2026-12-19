extends VehicleBody3D
class_name GoodAndEvilVehicle

## Physics-driven vehicle controller. The authored vehicle scene must include
## four correctly positioned VehicleWheel3D nodes and a collision body.
signal driver_changed(has_driver: bool)

@export var engine_power: float = 1450.0
@export var reverse_power: float = 720.0
@export var steering_limit_degrees: float = 27.0
@export var steering_response: float = 3.2
@export var brake_force: float = 38.0
@export var seat_path: NodePath = ^"Seat"
@export var exit_path: NodePath = ^"ExitPoint"
@export var vehicle_camera_path: NodePath = ^"VehicleCamera"
@export var entry_door_hinge_path: NodePath = ^"EntryDoorHinge"
@export_range(45.0, 100.0, 1.0) var entry_door_open_degrees: float = 72.0
@export_range(0.15, 0.8, 0.05) var entry_door_duration: float = 0.32
@export var max_speed_kph: float = 145.0

var _driver: GoodAndEvilHeroController
var _seat: Node3D
var _exit_point: Node3D
var _vehicle_camera: Camera3D
var _vehicle_camera_pivot: Node3D
var _vehicle_camera_look_delta := Vector2.ZERO
var _vehicle_camera_yaw := 0.0
var _vehicle_camera_pitch := -0.12
var _steering_input := 0.0
var _entry_door_hinge: Node3D
var _door_tween: Tween
var _pending_driver: GoodAndEvilHeroController
var _exiting := false

func _ready() -> void:
	_seat = get_node_or_null(seat_path) as Node3D
	_exit_point = get_node_or_null(exit_path) as Node3D
	_vehicle_camera = get_node_or_null(vehicle_camera_path) as Camera3D
	_vehicle_camera_pivot = _vehicle_camera.get_parent() as Node3D if _vehicle_camera != null else null
	_entry_door_hinge = get_node_or_null(entry_door_hinge_path) as Node3D
	if _seat == null or _exit_point == null:
		push_error("Vehicle requires authored Seat and ExitPoint markers.")
	if _vehicle_camera != null:
		_vehicle_camera.current = false

func get_interaction_label() -> String:
	return "Exit vehicle" if _driver != null else "Enter vehicle"

func add_mobile_camera_delta(value: Vector2) -> void:
	_vehicle_camera_look_delta += value

func interact(actor: Node) -> bool:
	if not actor is GoodAndEvilHeroController:
		return false
	if _driver == actor:
		return exit_driver()
	if _driver != null or _pending_driver != null:
		return false
	_pending_driver = actor as GoodAndEvilHeroController
	if _animate_entry_door(true):
		_door_tween.finished.connect(_complete_entry.bind(_pending_driver), CONNECT_ONE_SHOT)
	else:
		_complete_entry(_pending_driver)
	return true

func _complete_entry(actor: GoodAndEvilHeroController) -> void:
	_pending_driver = null
	if not is_instance_valid(actor):
		_animate_entry_door(false)
		return
	if not actor.enter_vehicle(self):
		_animate_entry_door(false)

func accept_driver(actor: GoodAndEvilHeroController) -> bool:
	if _driver != null or _seat == null:
		return false
	_driver = actor
	_driver.global_transform = _seat.global_transform
	if _vehicle_camera != null:
		_vehicle_camera.current = true
	driver_changed.emit(true)
	_animate_entry_door(false)
	return true

func exit_driver() -> bool:
	if _driver == null or _exiting or linear_velocity.length() * 3.6 > 5.0:
		return false
	_exiting = true
	if _animate_entry_door(true):
		_door_tween.finished.connect(_complete_exit, CONNECT_ONE_SHOT)
	else:
		_complete_exit()
	return true

func _complete_exit() -> void:
	var old_driver := _driver
	_driver = null
	_exiting = false
	if old_driver != null and is_instance_valid(old_driver):
		if _vehicle_camera != null:
			_vehicle_camera.current = false
		if _exit_point != null:
			old_driver.global_transform = _exit_point.global_transform
		old_driver.finish_vehicle_exit()
	driver_changed.emit(false)
	_animate_entry_door(false)

func _animate_entry_door(open: bool) -> bool:
	if _entry_door_hinge == null:
		return false
	if _door_tween != null and _door_tween.is_running():
		_door_tween.kill()
	var angle := deg_to_rad(entry_door_open_degrees) if open else 0.0
	_door_tween = create_tween()
	_door_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_door_tween.tween_property(_entry_door_hinge, "rotation:y", angle, entry_door_duration)
	return true

func _physics_process(delta: float) -> void:
	if _exiting:
		engine_force = 0.0
		brake = brake_force * 1.5
		steering = 0.0
		return
	if _driver == null:
		engine_force = 0.0
		brake = brake_force * 0.15
		steering = move_toward(steering, 0.0, steering_response * delta)
		return
	_update_vehicle_camera(delta)
	var forward_input := -_driver.move_input.y
	var steer_input := _driver.move_input.x
	if _driver.move_input.length() < 0.05:
		forward_input = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		steer_input = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var speed_kph := linear_velocity.length() * 3.6
	var speed_factor := clampf(1.0 - speed_kph / maxf(max_speed_kph, 1.0), 0.12, 1.0)
	engine_force = forward_input * (engine_power if forward_input >= 0.0 else reverse_power) * speed_factor
	brake = brake_force if _driver.mobile_vehicle_brake or Input.is_action_pressed("run") else 0.0
	_steering_input = move_toward(_steering_input, steer_input, steering_response * delta)
	steering = deg_to_rad(steering_limit_degrees) * _steering_input


func _update_vehicle_camera(delta: float) -> void:
	if _vehicle_camera_pivot == null or _vehicle_camera == null or not _vehicle_camera.current:
		_vehicle_camera_look_delta = Vector2.ZERO
		return
	_vehicle_camera_yaw -= _vehicle_camera_look_delta.x * 0.0035
	_vehicle_camera_pitch = clampf(_vehicle_camera_pitch - _vehicle_camera_look_delta.y * 0.0028, -0.58, 0.12)
	_vehicle_camera_look_delta = Vector2.ZERO
	if _driver != null:
		for device in Input.get_connected_joypads():
			var look := Vector2(Input.get_joy_axis(device, JOY_AXIS_RIGHT_X), Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y))
			if look.length() > 0.14:
				_vehicle_camera_yaw -= look.x * 2.4 * delta
				_vehicle_camera_pitch = clampf(_vehicle_camera_pitch - look.y * 1.8 * delta, -0.58, 0.12)
				break
	_vehicle_camera_pivot.rotation.y = _vehicle_camera_yaw
	_vehicle_camera_pivot.rotation.x = _vehicle_camera_pitch
