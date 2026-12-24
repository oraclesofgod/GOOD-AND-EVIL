extends CanvasLayer

var app_update_button: Button
var pause_overlay: ColorRect
var pause_panel: PanelContainer
var dialogue_panel: PanelContainer
var dialogue_speaker_label: Label
var dialogue_text_label: Label
var dialogue_choices_container: VBoxContainer
var dialogue_pause_owned := false

const AppUpdateCoordinatorScript = preload("res://scripts/updates/app_update_coordinator.gd")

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
	var app_updates := get_node_or_null("/root/AppUpdates")
	if app_updates != null and app_updates.has_signal("state_changed"):
		app_updates.state_changed.connect(_on_app_update_state_changed)
	_build_pause_menu()
	_build_dialogue_panel()
	var dialogue_director := get_node_or_null("/root/DialogueDirector")
	if dialogue_director != null:
		dialogue_director.dialogue_started.connect(_on_dialogue_started)
		dialogue_director.line_presented.connect(_on_dialogue_line_presented)
		dialogue_director.dialogue_completed.connect(_on_dialogue_completed)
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
	var app_updates := get_node_or_null("/root/AppUpdates")
	if app_updates == null:
		status_label.text = "APP UPDATE: service unavailable"
		return
	var error: Error = OK
	match int(app_updates.get("state")):
		AppUpdateCoordinatorScript.State.AVAILABLE:
			error = app_updates.call("download_update")
		AppUpdateCoordinatorScript.State.READY_TO_INSTALL:
			error = app_updates.call("request_install")
		_:
			error = app_updates.call("check_for_app_update")
	if error != OK:
		status_label.text = "APP UPDATE: " + str(app_updates.get("state"))

func _on_app_update_state_changed(update_state: int, message: String) -> void:
	status_label.text = "GOOD & EVIL  •  " + message
	match update_state:
		AppUpdateCoordinatorScript.State.AVAILABLE:
			app_update_button.text = "DOWNLOAD UPDATE"
		AppUpdateCoordinatorScript.State.READY_TO_INSTALL:
			app_update_button.text = "INSTALL UPDATE"
		AppUpdateCoordinatorScript.State.DOWNLOADING:
			app_update_button.text = "DOWNLOADING…"
		AppUpdateCoordinatorScript.State.INSTALLER_OPENED:
			app_update_button.text = "INSTALLER OPENED"
		_:
			app_update_button.text = "CHECK FOR APP UPDATES"

func _build_dialogue_panel() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.name = "DialoguePanel"
	dialogue_panel.anchor_left = 0.08
	dialogue_panel.anchor_right = 0.92
	dialogue_panel.anchor_top = 0.62
	dialogue_panel.anchor_bottom = 0.96
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	dialogue_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	dialogue_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101923")
	panel_style.border_color = Color("#b99c68")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(dialogue_panel)

	var content := VBoxContainer.new()
	content.name = "DialogueContent"
	content.add_theme_constant_override("separation", 10)
	dialogue_panel.add_child(content)

	dialogue_speaker_label = Label.new()
	dialogue_speaker_label.name = "DialogueSpeaker"
	dialogue_speaker_label.add_theme_color_override("font_color", Color("#d9bd83"))
	dialogue_speaker_label.add_theme_font_size_override("font_size", 18)
	content.add_child(dialogue_speaker_label)

	dialogue_text_label = Label.new()
	dialogue_text_label.name = "DialogueText"
	dialogue_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text_label.add_theme_color_override("font_color", Color("#f0eee8"))
	dialogue_text_label.add_theme_font_size_override("font_size", 16)
	content.add_child(dialogue_text_label)

	dialogue_choices_container = VBoxContainer.new()
	dialogue_choices_container.name = "DialogueChoices"
	dialogue_choices_container.add_theme_constant_override("separation", 7)
	content.add_child(dialogue_choices_container)

func _on_dialogue_started(npc_id: String, _dialogue_id: String) -> void:
	dialogue_speaker_label.text = npc_id.replace("_", " ").capitalize()
	dialogue_panel.visible = true
	dialogue_pause_owned = not get_tree().paused
	if dialogue_pause_owned:
		get_tree().paused = true

func _on_dialogue_line_presented(_npc_id: String, _dialogue_id: String, line: Dictionary) -> void:
	dialogue_text_label.text = str(line.get("text", ""))
	for child in dialogue_choices_container.get_children():
		dialogue_choices_container.remove_child(child)
		child.queue_free()
	for choice_value in line.get("choices", []):
		if not choice_value is Dictionary:
			continue
		var choice: Dictionary = choice_value
		var choice_id := str(choice.get("id", ""))
		var button := Button.new()
		button.text = str(choice.get("text", ""))
		button.custom_minimum_size = Vector2(0, 42)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.process_mode = Node.PROCESS_MODE_ALWAYS
		button.pressed.connect(_on_dialogue_choice_pressed.bind(choice_id))
		dialogue_choices_container.add_child(button)

func _on_dialogue_choice_pressed(choice_id: String) -> void:
	var director := get_node_or_null("/root/DialogueDirector")
	if director == null or not bool(director.call("select_choice", choice_id)):
		status_label.text = "DIALOGUE: unable to select that response."

func _on_dialogue_completed(_npc_id: String, _dialogue_id: String, _outcome_id: String) -> void:
	dialogue_panel.visible = false
	if dialogue_pause_owned:
		get_tree().paused = false
	dialogue_pause_owned = false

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
	var dialogue_director := get_node_or_null("/root/DialogueDirector")
	var input_router := get_node_or_null("/root/InputIntent")
	if dialogue_director != null and dialogue_director.call("is_dialogue_active"):
		if input_router != null and input_router.call("consume_action_just_pressed", "pause"):
			dialogue_director.call("close_dialogue")
			get_viewport().set_input_as_handled()
		return
	if input_router != null and input_router.call("consume_action_just_pressed", "pause"):
		if get_tree().paused:
			_resume_game()
		else:
			_save_current_progress()
			pause_overlay.visible = true
			get_tree().paused = true
			status_label.text = "PAUSED"
		get_viewport().set_input_as_handled()
