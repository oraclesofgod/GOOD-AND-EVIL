extends Node
class_name GameInput

const ACTIONS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"look_left": [],
	"look_right": [],
	"look_up": [],
	"look_down": [],
	"jump": [KEY_SPACE],
	"sprint": [KEY_SHIFT],
	"interact": [KEY_E],
	"pause": [KEY_ESCAPE],
}

const JOY_BUTTON_BINDINGS := {
	"jump": JOY_BUTTON_A,
	"sprint": JOY_BUTTON_LEFT_STICK,
	"interact": JOY_BUTTON_X,
	"pause": JOY_BUTTON_START,
}

const JOY_AXIS_BINDINGS := {
	"move_left": {"axis": JOY_AXIS_LEFT_X, "value": -1.0},
	"move_right": {"axis": JOY_AXIS_LEFT_X, "value": 1.0},
	"move_forward": {"axis": JOY_AXIS_LEFT_Y, "value": -1.0},
	"move_back": {"axis": JOY_AXIS_LEFT_Y, "value": 1.0},
	"look_left": {"axis": JOY_AXIS_RIGHT_X, "value": -1.0},
	"look_right": {"axis": JOY_AXIS_RIGHT_X, "value": 1.0},
	"look_up": {"axis": JOY_AXIS_RIGHT_Y, "value": -1.0},
	"look_down": {"axis": JOY_AXIS_RIGHT_Y, "value": 1.0},
}

static func ensure_actions() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode in ACTIONS[action_name]:
			if not _has_key_binding(action_name, keycode):
				var key_event := InputEventKey.new()
				key_event.physical_keycode = keycode
				InputMap.action_add_event(action_name, key_event)

	for action_name in JOY_BUTTON_BINDINGS:
		var button_index: int = JOY_BUTTON_BINDINGS[action_name]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if not _has_joy_button_binding(action_name, button_index):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = button_index
			InputMap.action_add_event(action_name, button_event)

	for action_name in JOY_AXIS_BINDINGS:
		var axis_binding: Dictionary = JOY_AXIS_BINDINGS[action_name]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if not _has_joy_axis_binding(action_name, int(axis_binding["axis"]), float(axis_binding["value"])):
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = int(axis_binding["axis"])
			axis_event.axis_value = float(axis_binding["value"])
			InputMap.action_add_event(action_name, axis_event)

static func _has_key_binding(action_name: String, keycode: int) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey and event.physical_keycode == keycode:
			return true
	return false

static func _has_joy_button_binding(action_name: String, button_index: int) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventJoypadButton and event.button_index == button_index:
			return true
	return false

static func _has_joy_axis_binding(action_name: String, axis: int, axis_value: float) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventJoypadMotion and event.axis == axis and signf(event.axis_value) == signf(axis_value):
			return true
	return false
