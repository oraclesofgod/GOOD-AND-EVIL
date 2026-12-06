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
@export var max_speed_kph: float = 145.0

var _driver: GoodAndEvilHeroController
var _seat: Node3D
var _exit_point: Node3D
var _vehicle_camera: Camera3D
var _steering_input := 0.0

func _ready() -> void:
	_seat = get_node_or_null(seat_path) as Node3D
	_exit_point = get_node_or_null(exit_path) as Node3D
	_vehicle_camera = get_node_or_null(vehicle_camera_path) as Camera3D
	if _seat == null or _exit_point == null:
		push_error("Vehicle requires authored Seat and ExitPoint markers.")
	if _vehicle_camera != null:
		_vehicle_camera.current = false

func get_interaction_label() -> String:
	return "Exit vehicle" if _driver != null else "Enter vehicle"

func interact(actor: Node) -> bool:
	if not actor is GoodAndEvilHeroController:
		return false
	if _driver == actor:
		exit_driver()
		return true
	if _driver != null:
		return false
	return bool(actor.call("enter_vehicle", self))

func accept_driver(actor: GoodAndEvilHeroController) -> bool:
	if _driver != null or _seat == null:
		return false
	_driver = actor
	_driver.global_transform = _seat.global_transform
	if _vehicle_camera != null:
		_vehicle_camera.current = true
	driver_changed.emit(true)
	return true

func exit_driver() -> void:
	if _driver == null:
		return
	var old_driver := _driver
	_driver = null
	if _vehicle_camera != null:
		_vehicle_camera.current = false
	if _exit_point != null:
		old_driver.global_transform = _exit_point.global_transform
	old_driver.finish_vehicle_exit()
	driver_changed.emit(false)

func _physics_process(delta: float) -> void:
	if _driver == null:
		engine_force = 0.0
		brake = brake_force * 0.15
		steering = move_toward(steering, 0.0, steering_response * delta)
		return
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
