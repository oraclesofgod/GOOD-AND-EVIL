extends Control
class_name MobileTouchControls

signal look_delta(delta: Vector2)
signal zoom_delta(distance_delta: float)

const JOYSTICK_RADIUS := 76.0
const DEAD_ZONE := 0.18
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_touches: Dictionary = {}
var previous_pinch_distance := 0.0
var active_buttons: Dictionary = {}
var button_fingers: Dictionary = {}
var touch_enabled := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_enabled = OS.has_feature("mobile")
	visible = touch_enabled
	set_process_input(touch_enabled)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_all_touch_input()

func _input_router() -> Node:
	return get_node_or_null("/root/InputIntent")

func _cancel_all_touch_input() -> void:
	var router := _input_router()
	if router != null:
		router.call("clear_touch_state")
	move_finger = -1
	look_finger = -1
	move_vector = Vector2.ZERO
	look_touches.clear()
	button_fingers.clear()
	active_buttons.clear()
	previous_pinch_distance = 0.0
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
		elif look_touches.has(event.index):
			_update_look_touch(event.index, event.position, event.relative)

func _begin_touch(index: int, position: Vector2) -> void:
	var size := get_viewport_rect().size
	if position.x < size.x * 0.42 and move_finger == -1:
		move_finger = index
		move_origin = position
		move_vector = Vector2.ZERO
		queue_redraw()
		return
	if _press_button_at_position(index, position, size):
		return
	if position.x > size.x * 0.58:
		look_touches[index] = position
		if look_touches.size() == 1:
			look_finger = index
		else:
			look_finger = -1
			previous_pinch_distance = _current_pinch_distance()

func _end_touch(index: int) -> void:
	if index == move_finger:
		move_finger = -1
		move_vector = Vector2.ZERO
		_update_move_actions()
		queue_redraw()
	if button_fingers.has(index):
		var action := str(button_fingers[index])
		button_fingers.erase(index)
		var action_still_held := false
		for held_action in button_fingers.values():
			if str(held_action) == action:
				action_still_held = true
				break
		if not action_still_held:
			active_buttons.erase(action)
			var router := _input_router()
			if router != null:
				router.call("set_touch_action", action, false)
		queue_redraw()
	if look_touches.has(index):
		look_touches.erase(index)
		previous_pinch_distance = 0.0
		if look_touches.size() == 1:
			look_finger = int(look_touches.keys()[0])
		else:
			look_finger = -1

func _update_look_touch(index: int, position: Vector2, relative: Vector2) -> void:
	look_touches[index] = position
	if look_touches.size() >= 2:
		var distance := _current_pinch_distance()
		if previous_pinch_distance > 0.0:
			var change := distance - previous_pinch_distance
			if absf(change) >= 0.5:
				zoom_delta.emit(change)
		previous_pinch_distance = distance
		return
	look_delta.emit(relative)

func _current_pinch_distance() -> float:
	if look_touches.size() < 2:
		return 0.0
	var indices := look_touches.keys()
	var first: Vector2 = look_touches[indices[0]]
	var second: Vector2 = look_touches[indices[1]]
	return first.distance_to(second)

func _press_button_at_position(index: int, position: Vector2, size: Vector2) -> bool:
	for spec in _button_specs(size):
		var center: Vector2 = spec["center"]
		var radius: float = spec["radius"]
		if position.distance_to(center) <= radius:
			var action := str(spec["action"])
			button_fingers[index] = action
			active_buttons[action] = true
			var router := _input_router()
			if router != null:
				router.call("set_touch_action", action, true)
			queue_redraw()
			return true
	return false

func _button_specs(size: Vector2) -> Array[Dictionary]:
	return [
		{"action": "pause", "name": "PAUSE", "center": Vector2(size.x * 0.91, size.y * 0.13), "radius": 31.0},
		{"action": "sprint", "name": "SPRINT", "center": Vector2(size.x * 0.88, size.y * 0.58), "radius": 38.0},
		{"action": "interact", "name": "INTERACT", "center": Vector2(size.x * 0.69, size.y * 0.83), "radius": 42.0},
		{"action": "jump", "name": "JUMP", "center": Vector2(size.x * 0.88, size.y * 0.83), "radius": 42.0}
	]

func _update_move_actions() -> void:
	var normalized := Vector2.ZERO if move_vector.length() <= DEAD_ZONE else move_vector.limit_length(1.0)
	var router := _input_router()
	if router != null:
		router.call("set_touch_move_vector", normalized)

func _draw() -> void:
	if not touch_enabled:
		return
	var size := get_viewport_rect().size
	for spec in _button_specs(size):
		var name: String = spec["name"]
		var center: Vector2 = spec["center"]
		var radius: float = spec["radius"]
		var action: String = spec["action"]
		var pressed := action in active_buttons
		draw_circle(center, radius, Color(0.06, 0.08, 0.1, 0.72 if pressed else 0.42))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.88, 0.83, 0.7, 0.8), 2.0)
		draw_string(ThemeDB.fallback_font, center + Vector2(-radius * 0.62, 5.0), name, HORIZONTAL_ALIGNMENT_CENTER, radius * 1.24, 12, Color(1, 1, 1, 0.95))
	if move_finger != -1:
		draw_circle(move_origin, JOYSTICK_RADIUS, Color(0.1, 0.1, 0.1, 0.28))
		draw_circle(move_origin + move_vector * JOYSTICK_RADIUS, 28.0, Color(0.85, 0.85, 0.85, 0.55))
