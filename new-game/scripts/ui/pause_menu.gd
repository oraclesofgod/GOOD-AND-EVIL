extends CanvasLayer
class_name PauseMenu

## Lightweight pause layer. Its Control overlay remains interactive while gameplay is paused.

var _overlay: Control
var _panel: PanelContainer
var _input_intent: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_input_intent = get_node_or_null("/root/InputIntent")
	_build_ui()
	_overlay.visible = false

func _process(_delta: float) -> void:
	if _input_intent != null and _input_intent.has_method("consume_action_just_pressed"):
		if _input_intent.call("consume_action_just_pressed", "pause"):
			toggle_pause()

func toggle_pause() -> void:
	if get_tree().paused:
		resume()
	else:
		pause()

func pause() -> void:
	get_tree().paused = true
	_overlay.visible = true

func resume() -> void:
	_overlay.visible = false
	get_tree().paused = false

func _build_ui() -> void:
	_overlay = Control.new()
	_overlay.name = "PauseOverlay"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.015, 0.025, 0.04, 0.78)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(backdrop)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.position = Vector2(-170, -130)
	_panel.size = Vector2(340, 260)
	_panel.add_theme_stylebox_override("panel", _panel_style())
	_overlay.add_child(_panel)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 14)
	_panel.add_child(stack)

	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", Color("#d4bd8c"))
	stack.add_child(heading)

	var note := Label.new()
	note.text = "Your journey is safely paused."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Color("#c5cbd0"))
	stack.add_child(note)

	var resume_button := Button.new()
	resume_button.text = "RESUME JOURNEY"
	resume_button.custom_minimum_size = Vector2(250, 44)
	resume_button.pressed.connect(resume)
	stack.add_child(resume_button)

	var menu_button := Button.new()
	menu_button.text = "RETURN TO MAIN MENU"
	menu_button.custom_minimum_size = Vector2(250, 44)
	menu_button.pressed.connect(_return_to_menu)
	stack.add_child(menu_button)

func _return_to_menu() -> void:
	get_tree().paused = false
	_overlay.visible = false
	var error := get_tree().change_scene_to_file("res://scenes/startup/startup_router.tscn")
	if error != OK:
		push_error("Unable to return to the main menu (error %d)." % error)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101923")
	style.border_color = Color("#b99c68")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	return style
