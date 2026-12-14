extends Node

signal objective_changed(objective_text: String, is_complete: bool)

const OBJECTIVE_ID := "find_the_marker"
var objective_complete := false

func _ready() -> void:
	for target in get_tree().get_nodes_in_group("mission_interactables"):
		if target.has_signal("activated"):
			target.activated.connect(_on_target_activated)
	var saved := SaveService.load_progress()
	objective_complete = bool(saved.get("completed", false))
	_publish_objective()

func _on_target_activated(target_id: String) -> void:
	if target_id != "district_marker" or objective_complete:
		return
	objective_complete = true
	SaveService.save_progress(OBJECTIVE_ID, true, Vector3(0, 0, 5))
	_publish_objective()

func _publish_objective() -> void:
	var text := "Objective complete: inspect the district marker." if objective_complete else "Objective: find and inspect the district marker."
	objective_changed.emit(text, objective_complete)
