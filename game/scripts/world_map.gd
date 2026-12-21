extends CanvasLayer
class_name GoodAndEvilWorldMap

const MAP_CANVAS_SCRIPT = preload("res://scripts/world_map_canvas.gd")
const GOLD := Color("#d8ad62")
const PANEL := Color("#0b1119")
var _hero: Node3D
var _panel: PanelContainer
var _map_canvas: Control
var _coordinate_label: Label
var _toggle_button: Button
var _is_open := false

func _ready() -> void:
	layer = 5
	_hero = get_tree().get_first_node_in_group("player") as Node3D
	_build_ui()
	_set_open(false)

func _process(_delta: float) -> void:
	if not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group("player") as Node3D
	if is_instance_valid(_hero) and _map_canvas != null:
		_map_canvas.set_player_position(_hero.global_position)
		_coordinate_label.text = "X  %0.1f     Z  %0.1f" % [_hero.global_position.x, _hero.global_position.z]
	var landmark := get_tree().get_first_node_in_group("map_landmark") as Node3D
	if _map_canvas != null:
		if is_instance_valid(landmark):
			_map_canvas.set_church_landmark(landmark.global_position, true)
		else:
			_map_canvas.set_church_landmark(Vector3.ZERO, false)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_set_open(not _is_open)
		get_viewport().set_input_as_handled()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	_toggle_button = Button.new()
	_toggle_button.text = "MAP"
	_toggle_button.anchor_left = 1.0
	_toggle_button.anchor_right = 1.0
	_toggle_button.offset_left = -104.0
	_toggle_button.offset_top = 20.0
	_toggle_button.offset_right = -24.0
	_toggle_button.offset_bottom = 64.0
	_toggle_button.focus_mode = Control.FOCUS_NONE
	_toggle_button.add_theme_color_override("font_color", Color("#f1dfbd"))
	_toggle_button.add_theme_stylebox_override("normal", _style(Color("#17232e"), GOLD))
	_toggle_button.add_theme_stylebox_override("hover", _style(Color("#263747"), Color("#f0d69b")))
	_toggle_button.pressed.connect(func(): _set_open(not _is_open))
	root.add_child(_toggle_button)

	_panel = PanelContainer.new()
	_panel.anchor_left = 1.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 0.0
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_width := minf(350.0, maxf(260.0, viewport_size.x - 24.0))
	var panel_bottom := minf(492.0, maxf(360.0, viewport_size.y - 12.0))
	_panel.offset_left = -panel_width - 12.0
	_panel.offset_top = 76.0
	_panel.offset_right = -12.0
	_panel.offset_bottom = panel_bottom
	_panel.add_theme_stylebox_override("panel", _style(PANEL, Color("#657582")))
	root.add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "DISTRICT NAVIGATION"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#f0d69b"))
	title.add_theme_font_size_override("font_size", 15)
	header.add_child(title)
	var close := Button.new()
	close.text = "CLOSE"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(func(): _set_open(false))
	header.add_child(close)

	var subtitle := Label.new()
	subtitle.text = "LIVE POSITION  ·  LOCAL WORLD COORDINATES"
	subtitle.add_theme_color_override("font_color", Color("#aebbc4"))
	subtitle.add_theme_font_size_override("font_size", 10)
	column.add_child(subtitle)

	_map_canvas = MAP_CANVAS_SCRIPT.new()
	_map_canvas.custom_minimum_size = Vector2(300, 270)
	_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_map_canvas)

	_coordinate_label = Label.new()
	_coordinate_label.text = "X  0.0     Z  0.0"
	_coordinate_label.add_theme_color_override("font_color", Color("#6ed3c0"))
	_coordinate_label.add_theme_font_size_override("font_size", 12)
	column.add_child(_coordinate_label)

	var legend := Label.new()
	legend.text = "● YOU     ● CHURCH LANDMARK     • WORLD ORIGIN"
	legend.add_theme_color_override("font_color", Color("#c3cbd0"))
	legend.add_theme_font_size_override("font_size", 10)
	column.add_child(legend)

func _style(fill: Color, outline: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = outline
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box

func _set_open(value: bool) -> void:
	_is_open = value
	if _panel != null:
		_panel.visible = value
	if _toggle_button != null:
		_toggle_button.text = "CLOSE MAP" if value else "MAP"
