extends Node
class_name InputIntentRouter

## Merges hardware InputMap state with independent touch state.
## Touch never calls Input.action_press/release, so it cannot cancel a keyboard/gamepad hold.

var _touch_move := Vector2.ZERO
var _touch_actions: Dictionary = {}
var _touch_pressed_edges: Dictionary = {}

func _ready() -> void:
	GameInput.ensure_actions()

func set_touch_move_vector(value: Vector2) -> void:
	_touch_move = value.limit_length(1.0)

func set_touch_action(action_name: String, pressed: bool) -> void:
	if pressed:
		if not bool(_touch_actions.get(action_name, false)):
			_touch_pressed_edges[action_name] = true
		_touch_actions[action_name] = true
	else:
		_touch_actions.erase(action_name)

static func combine_move_vectors(hardware: Vector2, touch: Vector2) -> Vector2:
	return (hardware + touch).limit_length(1.0)

static func is_action_active(hardware_pressed: bool, touch_pressed: bool) -> bool:
	return hardware_pressed or touch_pressed

func clear_touch_state() -> void:
	_touch_move = Vector2.ZERO
	_touch_actions.clear()
	_touch_pressed_edges.clear()

func get_move_vector() -> Vector2:
	var hardware := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return combine_move_vectors(hardware, _touch_move)

func is_action_pressed(action_name: String) -> bool:
	return is_action_active(Input.is_action_pressed(action_name), bool(_touch_actions.get(action_name, false)))

func consume_action_just_pressed(action_name: String) -> bool:
	var touch_edge := bool(_touch_pressed_edges.get(action_name, false))
	if touch_edge:
		_touch_pressed_edges.erase(action_name)
	return touch_edge or Input.is_action_just_pressed(action_name)
