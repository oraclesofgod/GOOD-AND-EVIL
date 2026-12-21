extends CanvasLayer

@onready var status_label: Label = $Margin/VBox/Status
@onready var prompt_label: Label = $Margin/VBox/Prompt
@onready var mission_label: Label = $Margin/VBox/Mission

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	status_label.text = "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"
	prompt_label.text = "WASD / Arrows: Move    Shift: Sprint    Space: Jump    E: Interact    Right mouse: Look    Esc: Pause"
	var player := get_parent().get_node_or_null("Player")
	if player and player.has_signal("interaction_prompt_changed"):
		player.interaction_prompt_changed.connect(_on_interaction_prompt_changed)
	var mission := get_parent().get_node_or_null("MissionDirector")
	if mission and mission.has_signal("objective_changed"):
		mission.objective_changed.connect(_on_objective_changed)
		_on_objective_changed(mission.get_objective_text(), mission.objective_complete)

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
