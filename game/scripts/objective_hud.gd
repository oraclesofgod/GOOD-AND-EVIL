extends CanvasLayer
class_name GoodAndEvilObjectiveHUD

var _mission_title: Label
var _mission_description: Label
var _objective: Label
var _depths: Label
var _director: GoodAndEvilMissionDirector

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
	var panel := PanelContainer.new()
	panel.position = Vector2(28, 26)
	panel.custom_minimum_size = Vector2(330, 112)
	panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	panel.add_child(stack)
	_mission_title = Label.new()
	_mission_title.text = "GOOD AND EVIL"
	_mission_title.add_theme_font_size_override("font_size", 18)
	stack.add_child(_mission_title)
	_mission_description = Label.new()
	_mission_description.text = "Explore the district"
	_mission_description.add_theme_font_size_override("font_size", 13)
	stack.add_child(_mission_description)
	_objective = Label.new()
	_objective.text = "Explore freely"
	_objective.add_theme_font_size_override("font_size", 14)
	stack.add_child(_objective)
	_depths = Label.new()
	_depths.text = "◆ 0 DEPTHS"
	_depths.add_theme_font_size_override("font_size", 13)
	_depths.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(_depths)
	_depths.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_depths.position = Vector2(-190, 28)
	_depths.size = Vector2(164, 36)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.04, 0.055, 0.76)
	style.border_color = Color(0.75, 0.82, 0.9, 0.42)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _on_mission_changed(title: String, description: String) -> void:
	_mission_title.text = title
	_mission_description.text = description

func _on_objective_changed(text: String, current: int, target: int) -> void:
	_objective.text = "%s  %d/%d" % [text, current, target]

func _on_mission_completed(title: String) -> void:
	_mission_title.text = "MISSION COMPLETE"
	_mission_description.text = title
	_objective.text = "Continue exploring"

func _refresh_depths() -> void:
	if _depths != null:
		_depths.text = "◆ %s DEPTHS" % GoodAndEvilSaveService.depths()
