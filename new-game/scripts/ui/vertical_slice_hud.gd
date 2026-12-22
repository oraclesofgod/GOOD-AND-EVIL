extends CanvasLayer

var app_update_button: Button
var pause_overlay: ColorRect
var pause_panel: PanelContainer

@onready var status_label: Label = $Margin/VBox/Status
@onready var prompt_label: Label = $Margin/VBox/Prompt
@onready var mission_label: Label = $Margin/VBox/Mission

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	status_label.text = "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"
	app_update_button = Button.new()
	app_update_button.text = "CHECK FOR APP UPDATES"
	app_update_button.custom_minimum_size = Vector2(190, 38)
	$Margin/VBox.add_child(app_update_button)
	app_update_button.pressed.connect(_handle_app_update_action)
	AppUpdates.state_changed.connect(_on_app_update_state_changed)
	_build_pause_menu()
	var map_button := Button.new()
	map_button.text = "WORLD MAP"
	map_button.custom_minimum_size = Vector2(150, 38)
	$Margin/VBox.add_child(map_button)
	map_button.pressed.connect(_toggle_world_map)
	var character_button := Button.new()
	character_button.text = "EDIT CHARACTER"
	character_button.custom_minimum_size = Vector2(150, 38)
	$Margin/VBox.add_child(character_button)
	character_button.pressed.connect(_open_character_editor)
	prompt_label.text = _default_control_hint()
	var player := get_parent().get_node_or_null("Player")
	if player and player.has_signal("interaction_prompt_changed"):
		player.interaction_prompt_changed.connect(_on_interaction_prompt_changed)
	var mission := get_parent().get_node_or_null("MissionDirector")
	if mission and mission.has_signal("objective_changed"):
		mission.objective_changed.connect(_on_objective_changed)
		_on_objective_changed(mission.get_objective_text(), mission.objective_complete)

func _handle_app_update_action() -> void:
	var error: Error = OK
	match AppUpdates.state:
		AppUpdates.State.AVAILABLE:
			error = AppUpdates.download_update()
		AppUpdates.State.READY_TO_INSTALL:
			error = AppUpdates.request_install()
		_:
			error = AppUpdates.check_for_app_update()
	if error != OK:
		status_label.text = "APP UPDATE: " + str(AppUpdates.state)

func _on_app_update_state_changed(update_state: int, message: String) -> void:
	status_label.text = "GOOD & EVIL  •  " + message
	match update_state:
		AppUpdates.State.AVAILABLE:
			app_update_button.text = "DOWNLOAD UPDATE"
		AppUpdates.State.READY_TO_INSTALL:
			app_update_button.text = "INSTALL UPDATE"
		AppUpdates.State.DOWNLOADING:
			app_update_button.text = "DOWNLOADING…"
		AppUpdates.State.INSTALLER_OPENED:
			app_update_button.text = "INSTALLER OPENED"
		_:
			app_update_button.text = "CHECK FOR APP UPDATES"

func _toggle_world_map() -> void:
	var map := get_node_or_null("WorldMapOverlay")
	if map == null:
		map = preload("res://scenes/ui/world_map_overlay.tscn").instantiate()
		map.name = "WorldMapOverlay"
		add_child(map)
	else:
		map.queue_free()

func _open_character_editor() -> void:
	get_tree().paused = false
	var error := get_tree().change_scene_to_file("res://scenes/character_creation/character_creator.tscn")
	if error != OK:
		push_error("Unable to open character creator: %s" % error)

func _build_pause_menu() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0.015, 0.025, 0.04, 0.88)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pause_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	pause_panel = PanelContainer.new()
	pause_panel.custom_minimum_size = Vector2(300, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111a23")
	style.border_color = Color("#b99c68")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	pause_panel.add_theme_stylebox_override("panel", style)
	center.add_child(pause_panel)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	pause_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "JOURNEY PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#b99c68"))
	stack.add_child(heading)
	_add_pause_button(stack, "RESUME JOURNEY", _resume_game)
	_add_pause_button(stack, "WORLD MAP", _toggle_world_map)
	_add_pause_button(stack, "MAIN MENU", _return_to_main_menu)
	_add_pause_button(stack, "EXIT GAME", _exit_game)

func _add_pause_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(240, 42)
	button.pressed.connect(action)
	parent.add_child(button)

func _save_current_progress() -> void:
	var player := get_parent().get_node_or_null("Player")
	var mission := get_parent().get_node_or_null("MissionDirector")
	if player == null or not is_instance_valid(player):
		return
	var completed := mission != null and bool(mission.get("objective_complete"))
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null:
		push_warning("Progress was not saved because SaveService is unavailable.")
		return
	var saved: bool = save_service.call("save_progress", "find_the_marker", completed, player.global_position)
	if not saved:
		push_warning("Progress checkpoint could not be saved.")

func _resume_game() -> void:
	pause_overlay.visible = false
	get_tree().paused = false
	status_label.text = "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"

func _return_to_main_menu() -> void:
	_save_current_progress()
	get_tree().paused = false
	var error := get_tree().change_scene_to_file("res://scenes/startup/startup_router.tscn")
	if error != OK:
		status_label.text = "Unable to return to the main menu (%d)." % error

func _exit_game() -> void:
	_save_current_progress()
	get_tree().paused = false
	get_tree().quit()

func _default_control_hint() -> String:
	if OS.has_feature("mobile"):
		return "LEFT SIDE: MOVE    RIGHT SIDE: LOOK    PINCH: ZOOM    TAP: ACTIONS"
	return "WASD / Arrows: Move    Shift: Sprint    Space: Jump    E: Interact    Right mouse: Look    Esc: Pause"

func _on_interaction_prompt_changed(prompt: String) -> void:
	if OS.has_feature("mobile"):
		prompt_label.text = "TAP INTERACT" if not prompt.is_empty() else _default_control_hint()
	else:
		prompt_label.text = "E  •  " + prompt if not prompt.is_empty() else _default_control_hint()

func _on_objective_changed(objective_text: String, _is_complete: bool) -> void:
	mission_label.text = objective_text

func _unhandled_input(event: InputEvent) -> void:
	if InputIntent.consume_action_just_pressed("pause"):
		if get_tree().paused:
			_resume_game()
		else:
			_save_current_progress()
			pause_overlay.visible = true
			get_tree().paused = true
			status_label.text = "PAUSED"
		get_viewport().set_input_as_handled()
