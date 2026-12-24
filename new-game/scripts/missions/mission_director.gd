extends Node

signal objective_changed(objective_text: String, is_complete: bool)

const OBJECTIVE_ID := "find_the_marker"
const TARGET_ID := "district_marker"
const EVENT_INTERACTION_TARGET_ACTIVATED := "interaction.target_activated"
const EVENT_MISSION_OBJECTIVE_COMPLETED := "mission.objective_completed"
const EVENT_SAVE_PROGRESS_COMMITTED := "save.progress_committed"

var objective_complete := false

static func is_saved_objective_complete(saved: Dictionary) -> bool:
	return saved.get("objective_id", "") == OBJECTIVE_ID and typeof(saved.get("completed", false)) == TYPE_BOOL and bool(saved.get("completed", false))

func _ready() -> void:
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus != null and event_bus.has_signal("event_published"):
		event_bus.event_published.connect(_on_domain_event)
	var save_service := get_node_or_null("/root/SaveService")
	var saved: Dictionary = save_service.call("load_progress") if save_service != null else {}
	objective_complete = is_saved_objective_complete(saved)
	if objective_complete:
		_set_target_activation(true)
	_publish_objective()

func _on_domain_event(event_name: String, envelope: Dictionary) -> void:
	if event_name != EVENT_INTERACTION_TARGET_ACTIVATED or objective_complete:
		return
	if envelope.get("schema_version") != 1 or typeof(envelope.get("payload")) != TYPE_DICTIONARY:
		return
	var payload: Dictionary = envelope["payload"]
	if str(payload.get("target_id", "")) != TARGET_ID or str(payload.get("actor_kind", "")) != "player":
		return
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		return
	var target := _find_target(TARGET_ID)
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("save_progress"):
		if target != null and target.has_method("set_activated"):
			target.call("set_activated", false)
		return
	var committed: bool = save_service.call("save_progress", OBJECTIVE_ID, true, player.global_position)
	if not committed:
		if target != null and target.has_method("set_activated"):
			target.call("set_activated", false)
		push_warning("Mission progress was not committed; the interaction remains available for retry.")
		return
	objective_complete = true
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus != null:
		event_bus.call("publish", EVENT_SAVE_PROGRESS_COMMITTED, {"record_id": "progress:" + OBJECTIVE_ID})
		event_bus.call("publish", EVENT_MISSION_OBJECTIVE_COMPLETED, {"objective_id": OBJECTIVE_ID})
	_publish_objective()

func _find_target(expected_id: String) -> Node:
	for candidate in get_tree().get_nodes_in_group("mission_interactables"):
		if str(candidate.get("target_id")) == expected_id:
			return candidate
	return null

func _set_target_activation(value: bool) -> void:
	for target in get_tree().get_nodes_in_group("mission_interactables"):
		if target.has_method("set_activated"):
			target.call("set_activated", value)

func get_objective_text() -> String:
	return "Objective complete: inspect the district marker." if objective_complete else "Objective: find and inspect the district marker."

func _publish_objective() -> void:
	objective_changed.emit(get_objective_text(), objective_complete)
