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
	queue_redraw()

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
		queue_redraw()

func _release_buttons() -> void:
	for action in active_buttons:
		Input.action_release(action)
	active_buttons.clear()
	queue_redraw()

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
	var size := get_viewport_rect().size
	var button_specs := [
		{"name": "PAUSE", "center": Vector2(size.x * 0.91, size.y * 0.13), "radius": 31.0},
		{"name": "SPRINT", "center": Vector2(size.x * 0.88, size.y * 0.58), "radius": 38.0},
		{"name": "INTERACT", "center": Vector2(size.x * 0.69, size.y * 0.83), "radius": 42.0},
		{"name": "JUMP", "center": Vector2(size.x * 0.88, size.y * 0.83), "radius": 42.0}
	]
	for spec in button_specs:
		var name: String = spec["name"]
		var center: Vector2 = spec["center"]
		var radius: float = spec["radius"]
		var action := name.to_lower()
		var pressed := action in active_buttons
		draw_circle(center, radius, Color(0.06, 0.08, 0.1, 0.72 if pressed else 0.42))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.88, 0.83, 0.7, 0.8), 2.0)
		draw_string(ThemeDB.fallback_font, center + Vector2(-radius * 0.62, 5.0), name, HORIZONTAL_ALIGNMENT_CENTER, radius * 1.24, 12, Color(1, 1, 1, 0.95))
	if move_finger != -1:
		draw_circle(move_origin, JOYSTICK_RADIUS, Color(0.1, 0.1, 0.1, 0.28))
		draw_circle(move_origin + move_vector * JOYSTICK_RADIUS, 28.0, Color(0.85, 0.85, 0.85, 0.55))
