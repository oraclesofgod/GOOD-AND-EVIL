extends Control
class_name GoodAndEvilMobileCameraPad

signal look_delta(value: Vector2)
signal zoom_delta(value: float)

var _touch_positions: Dictionary = {}
var _touch_index: int = -1
var _last_position: Vector2 = Vector2.ZERO
var _last_pinch_distance: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_positions[event.index] = event.position
			if _touch_positions.size() >= 2:
				_touch_index = -1
				_last_pinch_distance = _current_pinch_distance()
			elif _touch_positions.size() == 1:
				_touch_index = event.index
				_last_position = event.position
			accept_event()
		else:
			_touch_positions.erase(event.index)
			if _touch_positions.size() >= 2:
				_last_pinch_distance = _current_pinch_distance()
			elif _touch_positions.size() == 1:
				var remaining_index := int(_touch_positions.keys()[0])
				_touch_index = remaining_index
				_last_position = _touch_positions[remaining_index]
				_last_pinch_distance = 0.0
			else:
				_touch_index = -1
				_last_pinch_distance = 0.0
			accept_event()
	elif event is InputEventScreenDrag and _touch_positions.has(event.index):
		if _touch_positions.size() >= 2:
			_touch_positions[event.index] = event.position
			var distance := _current_pinch_distance()
			if _last_pinch_distance > 0.0:
				var change := distance - _last_pinch_distance
				if absf(change) >= 0.5:
					zoom_delta.emit(change)
			_last_pinch_distance = distance
		else:
			var previous: Vector2 = _touch_positions[event.index]
			look_delta.emit(event.position - previous)
			_touch_positions[event.index] = event.position
			_last_position = event.position
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1 and _touch_positions.is_empty():
			_touch_index = 0
			_last_position = event.position
			accept_event()
		elif not event.pressed and _touch_index == 0:
			_touch_index = -1
			accept_event()
	elif event is InputEventMouseMotion and _touch_index == 0:
		look_delta.emit(event.position - _last_position)
		_last_position = event.position
		accept_event()

func _current_pinch_distance() -> float:
	if _touch_positions.size() < 2:
		return 0.0
	var keys := _touch_positions.keys()
	var first: Vector2 = _touch_positions[keys[0]]
	var second: Vector2 = _touch_positions[keys[1]]
	return first.distance_to(second)
