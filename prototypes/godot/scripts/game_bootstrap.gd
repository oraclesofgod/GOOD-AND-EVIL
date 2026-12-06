extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const WorldScript = preload("res://scripts/world_builder.gd")
const JoystickScript = preload("res://scripts/virtual_joystick.gd")
const PedestrianScript = preload("res://scripts/pedestrian_controller.gd")

var player: CharacterBody3D
var look_touch_id := -1
var previous_look := Vector2.ZERO

func _ready() -> void:
    _configure_input()
    var builder = WorldScript.new()
    builder.name = "LivingDistrict"
    add_child(builder)
    builder.build()
    player = PlayerScript.new()
    player.position = Vector3(0.0, 0.0, 8.0)
    add_child(player)
    _spawn_pedestrians()
    _build_hud()

func _spawn_pedestrians() -> void:
    var routes := [
        Vector3(-9.3, 0.0, -12.0),
        Vector3(9.3, 0.0, -42.0),
        Vector3(-9.3, 0.0, -76.0),
        Vector3(9.3, 0.0, -96.0)
    ]
    for index in range(routes.size()):
        var pedestrian = PedestrianScript.new()
        pedestrian.name = "Pedestrian %02d" % (index + 1)
        pedestrian.position = routes[index]
        pedestrian.travel_direction = 1.0 if index % 2 == 0 else -1.0
        add_child(pedestrian)

func _configure_input() -> void:
    _add_key_action("move_forward", [KEY_W, KEY_UP])
    _add_key_action("move_back", [KEY_S, KEY_DOWN])
    _add_key_action("move_left", [KEY_A, KEY_LEFT])
    _add_key_action("move_right", [KEY_D, KEY_RIGHT])
    _add_key_action("run", [KEY_SHIFT])
    _add_key_action("jump", [KEY_SPACE])
    _add_key_action("interact", [KEY_E])

func _add_key_action(action: String, keys: Array) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for keycode in keys:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        InputMap.action_add_event(action, event)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileHUD"
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    var mission := Label.new()
    mission.text = "DISTRICT 01\nOPEN WORLD EXPLORATION"
    mission.position = Vector2(28, 24)
    mission.add_theme_font_size_override("font_size", 19)
    mission.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
    root.add_child(mission)

    var objective := Label.new()
    objective.text = "GOOD AND EVIL  •  FIRST LIVING DISTRICT"
    objective.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
    objective.position = Vector2(-390, 28)
    objective.add_theme_font_size_override("font_size", 11)
    objective.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82))
    root.add_child(objective)

    var interaction_hint := Label.new()
    interaction_hint.name = "InteractionHint"
    interaction_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
    interaction_hint.position = Vector2(-180, 76)
    interaction_hint.size = Vector2(360, 34)
    interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    interaction_hint.add_theme_font_size_override("font_size", 16)
    interaction_hint.add_theme_color_override("font_color", Color(1.0, 0.9, 0.58))
    interaction_hint.visible = false
    root.add_child(interaction_hint)

    var feedback := Label.new()
    feedback.name = "InteractionFeedback"
    feedback.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
    feedback.position = Vector2(-220, 112)
    feedback.size = Vector2(440, 30)
    feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    feedback.add_theme_font_size_override("font_size", 13)
    feedback.add_theme_color_override("font_color", Color(0.94, 0.94, 0.88))
    root.add_child(feedback)

    player.interaction_prompt_changed.connect(func(prompt: String):
        interaction_hint.text = prompt + "  •  E"
        interaction_hint.visible = not prompt.is_empty()
        interact_button.visible = not prompt.is_empty()
    )
    player.interaction_feedback.connect(func(message: String):
        feedback.text = message
    )

    var interact_button := _hud_button(root, "TALK", Vector2(-150, -240), "interact")
    interact_button.visible = false
    interact_button.pressed.connect(player.request_interact)

    var joystick = JoystickScript.new()
    joystick.name = "MovementJoystick"
    joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.position = Vector2(30, -162)
    joystick.player = player
    root.add_child(joystick)

    _hud_button(root, "RUN", Vector2(-150, -158), "run")
    _hud_button(root, "JUMP", Vector2(-150, -76), "jump")

    var hint := Label.new()
    hint.text = "WASD / ARROWS  •  DRAG TO LOOK  •  WHEEL TO ZOOM"
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    hint.position.y = -26
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 10)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
    root.add_child(hint)

func _hud_button(root: Control, label: String, offset: Vector2, action: String) -> Button:
    var button := Button.new()
    button.text = label
    button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
    button.position = offset
    button.size = Vector2(68, 68)
    button.add_theme_font_size_override("font_size", 11)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.12, 0.14, 0.78)))
    button.add_theme_stylebox_override("pressed", _button_style(Color(0.76, 0.64, 0.39, 0.9)))
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    root.add_child(button)
    return button

func _button_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 34
    style.corner_radius_top_right = 34
    style.corner_radius_bottom_left = 34
    style.corner_radius_bottom_right = 34
    style.border_width_left = 1
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 1
    style.border_color = Color(1, 1, 1, 0.55)
    return style

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        player.rotate_camera(event.relative)
    elif event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            player.zoom_camera(-0.45)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            player.zoom_camera(0.45)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            look_touch_id = event.index
            previous_look = event.position
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        player.rotate_camera(event.position - previous_look)
        previous_look = event.position
    elif event is InputEventMagnifyGesture:
        player.zoom_camera(-event.factor)
