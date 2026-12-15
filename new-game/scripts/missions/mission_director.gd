extends Node

signal objective_changed(objective_text: String, is_complete: bool)

const OBJECTIVE_ID := "find_the_marker"
var objective_complete := false

static func is_saved_objective_complete(saved: Dictionary) -> bool:
	return saved.get("objective_id", "") == OBJECTIVE_ID and typeof(saved.get("completed", false)) == TYPE_BOOL and bool(saved.get("completed", false))

func _ready() -> void:
	for target in get_tree().get_nodes_in_group("mission_interactables"):
		if target.has_signal("activated"):
			target.activated.connect(_on_target_activated)
	var save_service := get_node_or_null("/root/SaveService")
	var saved: Dictionary = save_service.call("load_progress") if save_service != null else {}
	objective_complete = is_saved_objective_complete(saved)
	if objective_complete:
		for target in get_tree().get_nodes_in_group("mission_interactables"):
			if target.has_method("set"):
				target.set("has_activated", true)
	_publish_objective()

func _on_target_activated(target_id: String) -> void:
	if target_id != "district_marker" or objective_complete:
		return
	objective_complete = true
	var player := get_parent().get_node_or_null("Player")
	var checkpoint: Vector3 = player.global_position if player else Vector3(0, 0, 5)
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		save_service.call("save_progress", OBJECTIVE_ID, true, checkpoint)
	_publish_objective()

func get_objective_text() -> String:
	return "Objective complete: inspect the district marker." if objective_complete else "Objective: find and inspect the district marker."

func _publish_objective() -> void:
	objective_changed.emit(get_objective_text(), objective_complete)
