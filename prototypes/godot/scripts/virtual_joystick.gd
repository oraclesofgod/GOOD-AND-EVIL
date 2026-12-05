extends Control

var player: Node
var active_touch := -1
var center := Vector2.ZERO
var knob := Vector2.ZERO
var radius := 48.0

func _ready() -> void:
    custom_minimum_size = Vector2(132, 132)
    size = Vector2(132, 132)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and active_touch == -1:
            active_touch = event.index
            center = event.position
            knob = center
            accept_event()
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            knob = center
            if player:
                player.set_touch_move(Vector2.ZERO)
            queue_redraw()
            accept_event()
    elif event is InputEventScreenDrag and event.index == active_touch:
        knob = center + (event.position - center).limit_length(radius)
        if player:
            var offset := (knob - center) / radius
            player.set_touch_move(Vector2(offset.x, offset.y))
        queue_redraw()
        accept_event()

func _draw() -> void:
    var origin := size * 0.5
    draw_circle(origin, radius + 8.0, Color(0.025, 0.04, 0.05, 0.35))
    draw_arc(origin, radius + 8.0, 0.0, TAU, 64, Color(1, 1, 1, 0.38), 2.0)
    var handle := origin
    if active_touch != -1:
        handle = origin + (knob - center).limit_length(radius)
    draw_circle(handle, 25.0, Color(0.82, 0.78, 0.68, 0.66))
    draw_arc(handle, 25.0, 0.0, TAU, 48, Color(1, 1, 1, 0.7), 1.5)
