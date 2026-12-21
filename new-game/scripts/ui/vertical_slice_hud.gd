extends CanvasLayer

var app_update_button: Button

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
	prompt_label.text = "WASD / Arrows: Move    Shift: Sprint    Space: Jump    E: Interact    Right mouse: Look    Esc: Pause"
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

func _on_interaction_prompt_changed(prompt: String) -> void:
	if OS.has_feature("mobile"):
		prompt_label.text = "TAP INTERACT" if not prompt.is_empty() else ""
	else:
		prompt_label.text = "E  •  " + prompt if not prompt.is_empty() else "WASD / Arrows: Move    Shift: Sprint    Space: Jump    E: Interact    Right mouse: Look    Esc: Pause"

func _on_objective_changed(objective_text: String, _is_complete: bool) -> void:
	mission_label.text = objective_text

func _unhandled_input(event: InputEvent) -> void:
	if InputIntent.consume_action_just_pressed("pause"):
		get_tree().paused = not get_tree().paused
		status_label.text = "PAUSED" if get_tree().paused else "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"
		get_viewport().set_input_as_handled()
