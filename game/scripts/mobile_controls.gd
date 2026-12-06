extends CanvasLayer
class_name GoodAndEvilMobileControls

@export var hero_path: NodePath = ^"../../World/HeroAnchor/Hero"

var _hero: GoodAndEvilHeroController
var _joystick: GoodAndEvilMobileJoystick
var _camera_pad: GoodAndEvilMobileCameraPad
var _run_button: Button
var _jump_button: Button
var _interact_button: Button
var _brake_button: Button
var _wave_button: Button

func _ready() -> void:
	_hero = get_node_or_null(hero_path) as GoodAndEvilHeroController
	if _hero == null:
		_hero = get_tree().root.find_child("Hero", true, false) as GoodAndEvilHeroController
	if _hero == null:
		push_warning("Mobile controls could not find the production hero controller.")
		return
	_hero.vehicle_mode_changed.connect(_on_vehicle_mode_changed)
	_build_controls()

func _build_controls() -> void:
	var layer := Control.new()
	layer.name = "TouchLayer"
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(layer)

	_camera_pad = GoodAndEvilMobileCameraPad.new()
	_camera_pad.name = "CameraLookArea"
	_camera_pad.anchor_left = 0.42
	_camera_pad.anchor_top = 0.0
	_camera_pad.anchor_right = 1.0
	_camera_pad.anchor_bottom = 1.0
	_camera_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_camera_pad.look_delta.connect(_on_look_delta)
	layer.add_child(_camera_pad)

	_joystick = GoodAndEvilMobileJoystick.new()
	_joystick.name = "MovementJoystick"
	_joystick.radius = 88.0
	_joystick.anchor_left = 0.0
	_joystick.anchor_top = 1.0
	_joystick.anchor_right = 0.0
	_joystick.anchor_bottom = 1.0
	_joystick.offset_left = 34.0
	_joystick.offset_top = -252.0
	_joystick.offset_right = 252.0
	_joystick.offset_bottom = -34.0
	_joystick.vector_changed.connect(_on_move_vector)
	layer.add_child(_joystick)

	_run_button = _make_action_button("RUN", Vector2(-282.0, -162.0), Vector2(126.0, 126.0))
	_run_button.button_down.connect(func(): _hero.set_mobile_run(true))
	_run_button.button_up.connect(func(): _hero.set_mobile_run(false))
	layer.add_child(_run_button)

	_jump_button = _make_action_button("JUMP", Vector2(-142.0, -174.0), Vector2(142.0, 142.0))
	_jump_button.button_down.connect(_hero.request_mobile_jump)
	layer.add_child(_jump_button)

	_interact_button = _make_action_button("USE", Vector2(-274.0, -304.0), Vector2(112.0, 112.0))
	_interact_button.button_down.connect(_hero.try_interact)
	layer.add_child(_interact_button)

	_brake_button = _make_action_button("BRAKE", Vector2(-274.0, -304.0), Vector2(112.0, 112.0))
	_brake_button.visible = false
	_brake_button.button_down.connect(func(): _hero.set_mobile_vehicle_brake(true))
	_brake_button.button_up.connect(func(): _hero.set_mobile_vehicle_brake(false))
	layer.add_child(_brake_button)

	_wave_button = _make_action_button("WAVE", Vector2(-142.0, -430.0), Vector2(118.0, 100.0))
	_wave_button.button_down.connect(_hero.request_social_wave)
	layer.add_child(_wave_button)

func _make_action_button(caption: String, offset: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.name = caption
	button.text = caption
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.035, 0.055, 0.075, 0.72), Color(0.78, 0.85, 0.94, 0.72)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.10, 0.15, 0.20, 0.86), Color(0.92, 0.96, 1.0, 0.94)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.22, 0.34, 0.44, 0.94), Color(1.0, 1.0, 1.0, 1.0)))
	return button

func _button_style(fill: Color, outline: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(2)
	style.set_corner_radius_all(56)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _on_move_vector(value: Vector2) -> void:
	if _hero != null:
		_hero.set_mobile_move_vector(value)

func _on_look_delta(value: Vector2) -> void:
	if _hero != null:
		_hero.add_mobile_camera_delta(value)

func _on_vehicle_mode_changed(active: bool) -> void:
	if _brake_button != null:
		_brake_button.visible = active
	if _wave_button != null:
		_wave_button.visible = not active
	if _interact_button != null:
		_interact_button.visible = not active
	if not active and _hero != null:
		_hero.set_mobile_vehicle_brake(false)
