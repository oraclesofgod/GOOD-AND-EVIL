extends Control
class_name GoodAndEvilMobileJoystick

signal vector_changed(value: Vector2)

@export_range(24.0, 120.0) var radius: float = 88.0
@export_range(0.0, 1.0) var deadzone: float = 0.12

var _touch_index: int = -1
var _stick: Vector2 = Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_set_stick(Vector2.ZERO)
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1:
			_touch_index = 0
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and _touch_index == 0:
			_touch_index = -1
			_set_stick(Vector2.ZERO)
			accept_event()
	elif event is InputEventMouseMotion and _touch_index == 0:
		_update_stick(event.position)
		accept_event()

func _update_stick(position: Vector2) -> void:
	var offset := position - size * 0.5
	_set_stick((offset / radius).limit_length(1.0))

func _set_stick(value: Vector2) -> void:
	_stick = Vector2.ZERO if value.length() < deadzone else value
	vector_changed.emit(_stick)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, radius, Color(0.035, 0.055, 0.075, 0.40))
	draw_arc(center, radius, 0.0, TAU, 64, Color(0.78, 0.84, 0.91, 0.56), 2.5, true)
	draw_circle(center, radius * 0.56, Color(0.72, 0.79, 0.87, 0.10))
	draw_circle(center + _stick * radius * 0.62, radius * 0.34, Color(0.91, 0.95, 1.0, 0.82))
	draw_arc(center + _stick * radius * 0.62, radius * 0.34, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.90), 2.5, true)
