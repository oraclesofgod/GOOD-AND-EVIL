extends CanvasLayer
class_name GoodAndEvilMobileControls

@export var hero_path: NodePath = ^"../../World/HeroAnchor/Hero"

const DESIGN_VIEWPORT := Vector2(1280.0, 720.0)
const MIN_UI_SCALE := 0.82
const MAX_UI_SCALE := 1.25

var _hero: GoodAndEvilHeroController
var _joystick: GoodAndEvilMobileJoystick
var _camera_pad: GoodAndEvilMobileCameraPad
var _run_button: Button
var _jump_button: Button
var _interact_button: Button
var _brake_button: Button
var _wave_button: Button
var _touch_layer: Control
var _ui_scale: float = 1.0

func _ready() -> void:
	_hero = get_node_or_null(hero_path) as GoodAndEvilHeroController
	if _hero == null:
		_hero = get_tree().root.find_child("Hero", true, false) as GoodAndEvilHeroController
	if _hero == null:
		push_warning("Mobile controls could not find the production hero controller.")
		return
	_hero.vehicle_mode_changed.connect(_on_vehicle_mode_changed)
	get_viewport().size_changed.connect(_apply_responsive_layout)
	_build_controls()
	_apply_responsive_layout()

func _build_controls() -> void:
	_touch_layer = Control.new()
	_touch_layer.name = "TouchLayer"
	_touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_touch_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_touch_layer)

	_camera_pad = GoodAndEvilMobileCameraPad.new()
	_camera_pad.name = "CameraLookArea"
	_camera_pad.anchor_left = 0.36
	_camera_pad.anchor_top = 0.0
	_camera_pad.anchor_right = 1.0
	_camera_pad.anchor_bottom = 1.0
	_camera_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_camera_pad.look_delta.connect(_on_look_delta)
	_camera_pad.zoom_delta.connect(_on_zoom_delta)
	_touch_layer.add_child(_camera_pad)

	_joystick = GoodAndEvilMobileJoystick.new()
	_joystick.name = "MovementJoystick"
	_joystick.anchor_left = 0.0
	_joystick.anchor_top = 1.0
	_joystick.anchor_right = 0.0
	_joystick.anchor_bottom = 1.0
	_joystick.vector_changed.connect(_on_move_vector)
	_touch_layer.add_child(_joystick)

	_run_button = _make_action_button("RUN")
	_run_button.button_down.connect(func(): _hero.set_mobile_run(true))
	_run_button.button_up.connect(func(): _hero.set_mobile_run(false))
	_touch_layer.add_child(_run_button)

	_jump_button = _make_action_button("JUMP")
	_jump_button.button_down.connect(_hero.request_mobile_jump)
	_touch_layer.add_child(_jump_button)

	_interact_button = _make_action_button("USE")
	_interact_button.button_down.connect(_hero.try_interact)
	_touch_layer.add_child(_interact_button)

	_brake_button = _make_action_button("BRAKE")
	_brake_button.visible = false
	_brake_button.button_down.connect(func(): _hero.set_mobile_vehicle_brake(true))
	_brake_button.button_up.connect(func(): _hero.set_mobile_vehicle_brake(false))
	_touch_layer.add_child(_brake_button)

	_wave_button = _make_action_button("WAVE")
	_wave_button.button_down.connect(_hero.request_social_wave)
	_touch_layer.add_child(_wave_button)

func _make_action_button(caption: String) -> Button:
	var button := Button.new()
	button.name = caption
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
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

func _apply_responsive_layout() -> void:
	if _touch_layer == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	_ui_scale = clampf(minf(viewport_size.x / DESIGN_VIEWPORT.x, viewport_size.y / DESIGN_VIEWPORT.y), MIN_UI_SCALE, MAX_UI_SCALE)

	# The movement pad and action targets scale with the actual display instead
	# of relying on fixed offsets that become tiny or overlap on different phones.
	var joystick_size := 224.0 * _ui_scale
	_joystick.radius = 88.0 * _ui_scale
	_joystick.offset_left = 24.0 * _ui_scale
	_joystick.offset_top = -joystick_size - 24.0 * _ui_scale
	_joystick.offset_right = 24.0 * _ui_scale + joystick_size
	_joystick.offset_bottom = -24.0 * _ui_scale

	var margin := 24.0 * _ui_scale
	var gap := 14.0 * _ui_scale
	var jump_size := Vector2.ONE * (132.0 * _ui_scale)
	var utility_size := Vector2.ONE * (108.0 * _ui_scale)
	var run_size := Vector2.ONE * (104.0 * _ui_scale)
	var wave_size := Vector2.ONE * (100.0 * _ui_scale)

	_place_bottom_right(_jump_button, margin, margin, jump_size)
	_place_bottom_right(_interact_button, margin + jump_size.x + gap, margin + 12.0 * _ui_scale, utility_size)
	_place_bottom_right(_brake_button, margin + jump_size.x + gap, margin + 12.0 * _ui_scale, utility_size)
	_place_bottom_right(_run_button, margin + jump_size.x + gap, margin + utility_size.y + gap + 12.0 * _ui_scale, run_size)
	_place_bottom_right(_wave_button, margin, margin + jump_size.y + gap, wave_size)

	for button in [_run_button, _jump_button, _interact_button, _brake_button, _wave_button]:
		button.add_theme_font_size_override("font_size", roundi(17.0 * _ui_scale))

func _place_bottom_right(control: Control, right_margin: float, bottom_margin: float, dimensions: Vector2) -> void:
	control.anchor_left = 1.0
	control.anchor_top = 1.0
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	control.offset_left = -right_margin - dimensions.x
	control.offset_top = -bottom_margin - dimensions.y
	control.offset_right = -right_margin
	control.offset_bottom = -bottom_margin

func _on_move_vector(value: Vector2) -> void:
	if _hero != null:
		_hero.set_mobile_move_vector(value)

func _on_look_delta(value: Vector2) -> void:
	if _hero != null:
		_hero.add_mobile_camera_delta(value)

func _on_zoom_delta(value: float) -> void:
	if _hero != null:
		_hero.add_mobile_camera_zoom(value)

func _on_vehicle_mode_changed(active: bool) -> void:
	if _brake_button != null:
		_brake_button.visible = active
	if _wave_button != null:
		_wave_button.visible = not active
	if not active and _hero != null:
		_hero.set_mobile_vehicle_brake(false)
