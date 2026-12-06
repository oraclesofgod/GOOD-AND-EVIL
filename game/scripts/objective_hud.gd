extends CanvasLayer
class_name GoodAndEvilObjectiveHUD

var _mission_title: Label
var _mission_description: Label
var _objective: Label
var _progress_text: Label
var _progress_bar: ProgressBar
var _depths: Label
var _director: GoodAndEvilMissionDirector
var _last_depths: int = -1

func _ready() -> void:
	_build()
	_director = get_tree().get_first_node_in_group("mission_director") as GoodAndEvilMissionDirector
	if _director != null:
		_director.mission_changed.connect(_on_mission_changed)
		_director.objective_changed.connect(_on_objective_changed)
		_director.mission_completed.connect(_on_mission_completed)
	_refresh_depths()

func _process(_delta: float) -> void:
	_refresh_depths()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var viewport_width := get_viewport().get_visible_rect().size.x
	var mission_width := minf(340.0, viewport_width * 0.57)
	var depths_width := minf(166.0, viewport_width * 0.34)

	var mission_panel := PanelContainer.new()
	mission_panel.name = "MissionPanel"
	mission_panel.position = Vector2(18.0, 18.0)
	mission_panel.custom_minimum_size = Vector2(mission_width, 132.0)
	mission_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025,0.039,0.055,0.82), Color(0.45,0.65,0.82,0.28)))
	root.add_child(mission_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	mission_panel.add_child(row)

	var accent := ColorRect.new()
	accent.custom_minimum_size = Vector2(3.0, 94.0)
	accent.color = Color(0.28,0.67,0.96,0.95)
	row.add_child(accent)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 4)
	row.add_child(content)

	var eyebrow := Label.new()
	eyebrow.text = "CURRENT OBJECTIVE"
	eyebrow.add_theme_font_size_override("font_size", 10)
	eyebrow.add_theme_color_override("font_color", Color(0.44,0.72,0.94,1))
	content.add_child(eyebrow)

	_mission_title = Label.new()
	_mission_title.text = "GOOD AND EVIL"
	_mission_title.add_theme_font_size_override("font_size", 18)
	_mission_title.add_theme_color_override("font_color", Color(0.97,0.98,1,1))
	_mission_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_mission_title)

	_mission_description = Label.new()
	_mission_description.text = "Explore the district"
	_mission_description.add_theme_font_size_override("font_size", 12)
	_mission_description.add_theme_color_override("font_color", Color(0.69,0.75,0.82,1))
	_mission_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_mission_description)

	var objective_row := HBoxContainer.new()
	objective_row.add_theme_constant_override("separation", 8)
	content.add_child(objective_row)

	_objective = Label.new()
	_objective.text = "Explore freely"
	_objective.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_objective.add_theme_font_size_override("font_size", 12)
	_objective.add_theme_color_override("font_color", Color(0.88,0.91,0.95,1))
	objective_row.add_child(_objective)

	_progress_text = Label.new()
	_progress_text.text = ""
	_progress_text.add_theme_font_size_override("font_size", 11)
	_progress_text.add_theme_color_override("font_color", Color(0.48,0.72,0.92,1))
	objective_row.add_child(_progress_text)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 5)
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.min_value = 0
	_progress_bar.max_value = 1
	_progress_bar.value = 0
	_progress_bar.show_percentage = false
	_progress_bar.add_theme_stylebox_override("background", _bar_style(Color(0.14,0.19,0.24,0.95)))
	_progress_bar.add_theme_stylebox_override("fill", _bar_style(Color(0.27,0.66,0.96,1)))
	content.add_child(_progress_bar)

	var depths_panel := PanelContainer.new()
	depths_panel.name = "DepthsPanel"
	depths_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	depths_panel.position = Vector2(-depths_width-18.0, 18.0)
	depths_panel.custom_minimum_size = Vector2(depths_width, 48.0)
	depths_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025,0.039,0.055,0.82), Color(0.34,0.57,0.78,0.34)))
	root.add_child(depths_panel)

	var depths_row := HBoxContainer.new()
	depths_row.alignment = BoxContainer.ALIGNMENT_CENTER
	depths_row.add_theme_constant_override("separation", 8)
	depths_panel.add_child(depths_row)

	var depths_icon := Label.new()
	depths_icon.text = "◆"
	depths_icon.add_theme_font_size_override("font_size", 17)
	depths_icon.add_theme_color_override("font_color", Color(0.31,0.72,1,1))
	depths_row.add_child(depths_icon)

	_depths = Label.new()
	_depths.text = "0 DEPTHS"
	_depths.add_theme_font_size_override("font_size", 13)
	_depths.add_theme_color_override("font_color", Color(0.96,0.98,1,1))
	depths_row.add_child(_depths)

func _panel_style(fill: Color, outline: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.shadow_color = Color(0,0,0,0.24)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0,3)
	return style

func _bar_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(4)
	return style

func _on_mission_changed(title: String, description: String) -> void:
	_mission_title.text = title
	_mission_description.text = description
	_objective.text = "New objective"
	_progress_text.text = ""
	_progress_bar.max_value = 1
	_progress_bar.value = 0

func _on_objective_changed(text: String, current: int, target: int) -> void:
	_objective.text = text
	_progress_text.text = "%d/%d" % [current, target]
	_progress_bar.max_value = maxi(target, 1)
	_progress_bar.value = current

func _on_mission_completed(title: String) -> void:
	_mission_title.text = "MISSION COMPLETE"
	_mission_description.text = title
	_objective.text = "District objective secured"
	_progress_text.text = "100%"
	_progress_bar.max_value = 1
	_progress_bar.value = 1

func _refresh_depths() -> void:
	if _depths == null:
		return
	var current := GoodAndEvilSaveService.depths()
	if current == _last_depths:
		return
	_last_depths = current
	_depths.text = "%s DEPTHS" % _format_number(current)

func _format_number(value: int) -> String:
	if value >= 1000000:
		return "%.1fM" % (float(value)/1000000.0)
	if value >= 1000:
		return "%.1fK" % (float(value)/1000.0)
	return str(value)
