extends CanvasLayer

@onready var status_label: Label = $Margin/VBox/Status
@onready var prompt_label: Label = $Margin/VBox/Prompt

func _ready() -> void:
	status_label.text = "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"
	prompt_label.text = "WASD / Arrows: Move    Shift: Sprint    Space: Jump    Right mouse: Look    Esc: Pause"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		status_label.text = "PAUSED" if get_tree().paused else "GOOD & EVIL  •  DEVELOPMENT BLOCKOUT"
		get_viewport().set_input_as_handled()
