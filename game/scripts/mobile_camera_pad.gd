extends Control
class_name GoodAndEvilMobileCameraPad

signal look_delta(value: Vector2)

var _touch_index: int = -1
var _last_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_last_position = event.position
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		look_delta.emit(event.position - _last_position)
		_last_position = event.position
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1:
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
