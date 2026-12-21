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

func get_move_vector() -> Vector2:
	var hardware := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return (hardware + _touch_move).limit_length(1.0)

func is_action_pressed(action_name: String) -> bool:
	return Input.is_action_pressed(action_name) or bool(_touch_actions.get(action_name, false))

func consume_action_just_pressed(action_name: String) -> bool:
	var touch_edge := bool(_touch_pressed_edges.get(action_name, false))
	if touch_edge:
		_touch_pressed_edges.erase(action_name)
	return touch_edge or Input.is_action_just_pressed(action_name)
