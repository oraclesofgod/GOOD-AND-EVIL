extends Node
class_name NPCDialogueDirector

signal dialogue_started(npc_id: String, dialogue_id: String)
signal line_presented(npc_id: String, dialogue_id: String, line: Dictionary)
signal dialogue_completed(npc_id: String, dialogue_id: String, outcome_id: String)

const MAX_SESSION_TRANSITIONS := 64
var _active_session: Dictionary = {}
var _line_map: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func is_dialogue_active() -> bool:
	return not _active_session.is_empty()

func start_dialogue(npc_id: String, dialogue_id: String, definition: Dictionary, actor: Node) -> bool:
	if is_dialogue_active() or npc_id.strip_edges().is_empty() or dialogue_id.strip_edges().is_empty():
		return false
	if actor == null or not actor.is_in_group("player"):
		return false
	var errors := NPCDialogueDefinition.validate(definition)
	if not errors.is_empty():
		push_warning("NPC dialogue rejected: " + " ".join(errors))
		return false
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus == null or not event_bus.has_method("publish"):
		push_warning("NPC dialogue rejected: DomainEvents service is unavailable.")
		return false
	var start_line_id := str(definition.get("start_line_id", ""))
	if not bool(event_bus.call("publish", DomainEventBus.EVENT_NPC_DIALOGUE_STARTED, {
		"npc_id": npc_id,
		"dialogue_id": dialogue_id,
		"actor_kind": "player"
	})):
		return false
	_line_map = NPCDialogueDefinition.build_line_map(definition)
	_active_session = {
		"npc_id": npc_id,
		"dialogue_id": dialogue_id,
		"current_line_id": start_line_id,
		"transition_count": 0
	}
	dialogue_started.emit(npc_id, dialogue_id)
	if not _present_current_line():
		_complete("line_present_failed")
		return false
	return true

func select_choice(choice_id: String) -> bool:
	if not is_dialogue_active() or choice_id.strip_edges().is_empty():
		return false
	var current_line_id := str(_active_session.get("current_line_id", ""))
	if not _line_map.has(current_line_id):
		return false
	var line: Dictionary = _line_map[current_line_id]
	var selected_choice: Dictionary = {}
	for choice in line.get("choices", []):
		if str(choice.get("id", "")) == choice_id:
			selected_choice = choice
			break
	if selected_choice.is_empty():
		return false
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus == null or not bool(event_bus.call("publish", DomainEventBus.EVENT_NPC_DIALOGUE_CHOICE_SELECTED, {
		"npc_id": str(_active_session["npc_id"]),
		"dialogue_id": str(_active_session["dialogue_id"]),
		"line_id": current_line_id,
		"choice_id": choice_id
	})):
		return false
	var transition_count := int(_active_session.get("transition_count", 0)) + 1
	_active_session["transition_count"] = transition_count
	var next_line_id := str(selected_choice.get("next_line_id", ""))
	if next_line_id.is_empty():
		return _complete(choice_id)
	if transition_count >= MAX_SESSION_TRANSITIONS:
		return _complete("transition_limit")
	if not _line_map.has(next_line_id):
		return _complete("invalid_transition")
	_active_session["current_line_id"] = next_line_id
	if not _present_current_line():
		return _complete("line_present_failed")
	return true

func close_dialogue() -> bool:
	if not is_dialogue_active():
		return false
	return _complete("closed")

func get_current_line_id() -> String:
	return str(_active_session.get("current_line_id", ""))

func get_current_line() -> Dictionary:
	var line_id := get_current_line_id()
	if not _line_map.has(line_id):
		return {}
	return _line_map[line_id].duplicate(true)

func get_current_choices() -> Array:
	return get_current_line().get("choices", []).duplicate(true)

func _present_current_line() -> bool:
	var npc_id := str(_active_session.get("npc_id", ""))
	var dialogue_id := str(_active_session.get("dialogue_id", ""))
	var line := get_current_line()
	if line.is_empty():
		return false
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus == null or not bool(event_bus.call("publish", DomainEventBus.EVENT_NPC_DIALOGUE_LINE_PRESENTED, {
		"npc_id": npc_id,
		"dialogue_id": dialogue_id,
		"line_id": str(line.get("id", ""))
	})):
		return false
	line_presented.emit(npc_id, dialogue_id, line)
	return true

func _complete(outcome_id: String) -> bool:
	if not is_dialogue_active():
		return false
	var npc_id := str(_active_session.get("npc_id", ""))
	var dialogue_id := str(_active_session.get("dialogue_id", ""))
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus == null or not bool(event_bus.call("publish", DomainEventBus.EVENT_NPC_DIALOGUE_COMPLETED, {
		"npc_id": npc_id,
		"dialogue_id": dialogue_id,
		"outcome_id": outcome_id
	})):
		return false
	_active_session.clear()
	_line_map.clear()
	dialogue_completed.emit(npc_id, dialogue_id, outcome_id)
	return true
