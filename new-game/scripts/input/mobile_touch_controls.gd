extends Control
class_name MobileTouchControls

signal look_delta(delta: Vector2)

const JOYSTICK_RADIUS := 76.0
const DEAD_ZONE := 0.18
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var active_buttons: Dictionary = {}
var touch_enabled := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_enabled = OS.has_feature("mobile")
	visible = touch_enabled
	set_process_input(touch_enabled)

func _input(event: InputEvent) -> void:
	if not touch_enabled:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_touch(event.index, event.position)
		else:
			_end_touch(event.index)
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			move_vector = (event.position - move_origin) / JOYSTICK_RADIUS
			move_vector = move_vector.limit_length(1.0)
			_update_move_actions()
			queue_redraw()
		elif event.index == look_finger:
			look_delta.emit(event.relative)
	elif event is InputEventScreenTouch:
		pass

func _begin_touch(index: int, position: Vector2) -> void:
	var size := get_viewport_rect().size
	if position.x < size.x * 0.42 and move_finger == -1:
		move_finger = index
		move_origin = position
		move_vector = Vector2.ZERO
		queue_redraw()
	elif position.x > size.x * 0.58 and look_finger == -1:
		look_finger = index
		_press_button_for_position(position, size)

func _end_touch(index: int) -> void:
	if index == move_finger:
		move_finger = -1
		move_vector = Vector2.ZERO
		_update_move_actions()
		queue_redraw()
	if index == look_finger:
		_release_buttons()
		look_finger = -1

func _press_button_for_position(position: Vector2, size: Vector2) -> void:
	var x_ratio := position.x / size.x
	var y_ratio := position.y / size.y
	var action := ""
	if y_ratio > 0.68 and x_ratio > 0.78:
		action = "jump"
	elif y_ratio > 0.68 and x_ratio > 0.58:
		action = "interact"
	elif y_ratio > 0.48 and x_ratio > 0.78:
		action = "sprint"
	elif y_ratio < 0.24 and x_ratio > 0.82:
		action = "pause"
	if not action.is_empty():
		active_buttons[action] = true
		Input.action_press(action)

func _release_buttons() -> void:
	for action in active_buttons:
		Input.action_release(action)
	active_buttons.clear()

func _update_move_actions() -> void:
	_set_action("move_left", move_vector.x < -DEAD_ZONE)
	_set_action("move_right", move_vector.x > DEAD_ZONE)
	_set_action("move_forward", move_vector.y < -DEAD_ZONE)
	_set_action("move_back", move_vector.y > DEAD_ZONE)

func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action, absf(move_vector.x) if action in ["move_left", "move_right"] else absf(move_vector.y))
	else:
		Input.action_release(action)

func _draw() -> void:
	if not touch_enabled:
		return
	if move_finger != -1:
		draw_circle(move_origin, JOYSTICK_RADIUS, Color(0.1, 0.1, 0.1, 0.28))
		draw_circle(move_origin + move_vector * JOYSTICK_RADIUS, 28.0, Color(0.85, 0.85, 0.85, 0.55))
