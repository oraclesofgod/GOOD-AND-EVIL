extends Node
class_name DomainEventBus
## Central, versioned domain-event contract. Payloads are copied before emission.

signal event_published(event_name: String, envelope: Dictionary)

const ENVELOPE_SCHEMA_VERSION := 1
const EVENT_INTERACTION_TARGET_ACTIVATED := "interaction.target_activated"
const EVENT_MISSION_OBJECTIVE_COMPLETED := "mission.objective_completed"
const EVENT_SAVE_PROGRESS_COMMITTED := "save.progress_committed"
const EVENT_NPC_DIALOGUE_STARTED := "npc.dialogue_started"
const EVENT_NPC_DIALOGUE_LINE_PRESENTED := "npc.dialogue_line_presented"
const EVENT_NPC_DIALOGUE_CHOICE_SELECTED := "npc.dialogue_choice_selected"
const EVENT_NPC_DIALOGUE_COMPLETED := "npc.dialogue_completed"

const _EVENT_SCHEMAS := {
	EVENT_INTERACTION_TARGET_ACTIVATED: {
		"required": {"target_id": TYPE_STRING, "actor_kind": TYPE_STRING}
	},
	EVENT_MISSION_OBJECTIVE_COMPLETED: {
		"required": {"objective_id": TYPE_STRING}
	},
	EVENT_SAVE_PROGRESS_COMMITTED: {
		"required": {"record_id": TYPE_STRING}
	},
	EVENT_NPC_DIALOGUE_STARTED: {
		"required": {"npc_id": TYPE_STRING, "dialogue_id": TYPE_STRING, "actor_kind": TYPE_STRING}
	},
	EVENT_NPC_DIALOGUE_LINE_PRESENTED: {
		"required": {"npc_id": TYPE_STRING, "dialogue_id": TYPE_STRING, "line_id": TYPE_STRING}
	},
	EVENT_NPC_DIALOGUE_CHOICE_SELECTED: {
		"required": {"npc_id": TYPE_STRING, "dialogue_id": TYPE_STRING, "line_id": TYPE_STRING, "choice_id": TYPE_STRING}
	},
	EVENT_NPC_DIALOGUE_COMPLETED: {
		"required": {"npc_id": TYPE_STRING, "dialogue_id": TYPE_STRING, "outcome_id": TYPE_STRING}
	}
}

var _sequence := 0

func publish(event_name: String, payload: Dictionary) -> bool:
	if not _EVENT_SCHEMAS.has(event_name):
		push_warning("Rejected unknown domain event: %s" % event_name)
		return false
	if not _is_valid_payload(event_name, payload):
		push_warning("Rejected invalid payload for domain event: %s" % event_name)
		return false
	_sequence += 1
	var envelope := {
		"schema_version": ENVELOPE_SCHEMA_VERSION,
		"sequence": _sequence,
		"event_name": event_name,
		"payload": payload.duplicate(true)
	}
	event_published.emit(event_name, envelope)
	return true

func current_sequence() -> int:
	return _sequence

func _is_valid_payload(event_name: String, payload: Dictionary) -> bool:
	var schema: Dictionary = _EVENT_SCHEMAS[event_name]
	var required: Dictionary = schema["required"]
	for key in required:
		if not payload.has(key) or typeof(payload[key]) != int(required[key]):
			return false
		if typeof(payload[key]) == TYPE_STRING and str(payload[key]).strip_edges().is_empty():
			return false
	return true
