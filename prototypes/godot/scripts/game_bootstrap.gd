extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const WorldScript = preload("res://scripts/world_builder.gd")
const JoystickScript = preload("res://scripts/virtual_joystick.gd")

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
    _build_hud()

func _configure_input() -> void:
    _add_key_action("move_forward", [KEY_W, KEY_UP])
    _add_key_action("move_back", [KEY_S, KEY_DOWN])
    _add_key_action("move_left", [KEY_A, KEY_LEFT])
    _add_key_action("move_right", [KEY_D, KEY_RIGHT])
    _add_key_action("run", [KEY_SHIFT])
    _add_key_action("jump", [KEY_SPACE])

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
    mission.text = "◆  MAIN MISSION\n     Meet the contact at the church"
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

func _circle_texture(color: Color, diameter: int) -> ImageTexture:
    var image := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
    var center := Vector2(diameter * 0.5, diameter * 0.5)
    for y in range(diameter):
        for x in range(diameter):
            if Vector2(x, y).distance_to(center) <= diameter * 0.5 - 1:
                image.set_pixel(x, y, color)
    return ImageTexture.create_from_image(image)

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
        player.zoom_camera(-event.factor)    var joystick = JoystickScript.new()
    joystick.name = "MovementJoystick"
    joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.position = Vector2(30, -162)
    joystick.player = player
    root.add_child(joystick)

    var run_button := _hud_button(root, "RUN", Vector2(-142, -160), "run")
    var jump_button := _hud_button(root, "JUMP", Vector2(-142, -76), "jump")
    run_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
    jump_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
    var hint := Label.new()
    hint.text = "WASD / ARROWS  •  DRAG TO LOOK  •  WHEEL TO ZOOM"
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    hint.position.y = -26
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 10)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
    root.add_child(hint)

func _hud_button(root: Control, label: String, offset: Vector2, action: String) -> TouchScreenButton:
    var button := TouchScreenButton.new()
    button.position = offset
    button.action = action
    button.texture_normal = _circle_texture(Color(0.1, 0.13, 0.15, 0.68), 64)
    button.texture_pressed = _circle_texture(Color(0.76, 0.64, 0.39, 0.85), 64)
    var circle := CircleShape2D.new()
    circle.radius = 32
    button.shape = circle
    root.add_child(button)
    var text_label := Label.new()
    text_label.text = label
    text_label.position = offset + Vector2(-25, -9)
    text_label.add_theme_font_size_override("font_size", 10)
    text_label.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(text_label)
    return button

func _circle_texture(color: Color, diameter: int) -> ImageTexture:
    var image := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
    var center := Vector2(diameter * 0.5, diameter * 0.5)
    for y in range(diameter):
        for x in range(diameter):
            if Vector2(x, y).distance_to(center) <= diameter * 0.5 - 1:
                image.set_pixel(x, y, color)
    return ImageTexture.create_from_image(image)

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
