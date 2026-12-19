extends Node
class_name GoodAndEvilNPCDialogueService

## Data-driven dialogue sessions. Content is authored per NPC; this service
## handles branching, relationship gates and recording consequential choices.
signal conversation_started(npc_id: StringName, dialogue_id: StringName)
signal line_changed(npc_id: StringName, line_id: StringName, text: String)
signal conversation_ended(npc_id: StringName, dialogue_id: StringName)
signal choice_selected(npc_id: StringName, choice_id: StringName)

var _sessions: Dictionary = {}

func begin_conversation(npc_id: StringName, dialogue_id: StringName, lines: Array) -> bool:
	if npc_id == &"" or dialogue_id == &"" or lines.is_empty():
		return false
	if not NPCLifeDirector.has_profile(npc_id) or _sessions.has(npc_id):
		return false
	var indexed: Dictionary = {}
	for line in lines:
		if not line is Dictionary or not line.has("id") or not line.has("text"):
			return false
		var line_id := StringName(line.id)
		if line_id == &"" or indexed.has(line_id):
			return false
		var choices: Variant = line.get("choices", [])
		if not choices is Array:
			return false
		for choice in choices:
			if not choice is Dictionary or StringName(choice.get("id", &"")) == &"":
				return false
		indexed[line_id] = line.duplicate(true)
	for line_id in indexed:
		for choice in indexed[line_id].get("choices", []):
			var next_id := StringName(choice.get("next", &""))
			if next_id != &"" and not indexed.has(next_id):
				return false
	var first_id := StringName(lines[0].id)
	_sessions[npc_id] = {"dialogue_id": dialogue_id, "lines": indexed, "current": first_id}
	conversation_started.emit(npc_id, dialogue_id)
	_emit_current_line(npc_id)
	return true

func current_line(npc_id: StringName) -> Dictionary:
	if not _sessions.has(npc_id):
		return {}
	var session: Dictionary = _sessions[npc_id]
	var lines: Dictionary = session.lines
	if not lines.has(session.current):
		return {}
	return (lines[session.current] as Dictionary).duplicate(true)

func available_choices(npc_id: StringName) -> Array:
	var line := current_line(npc_id)
	var result: Array = []
	if line.is_empty():
		return result
	var relationship := NPCLifeDirector.relationship(npc_id)
	for choice in line.get("choices", []):
		var minimum_trust := int(choice.get("minimum_trust", -100))
		var required_memory := StringName(choice.get("requires_memory", &""))
		if int(relationship.get("trust", 0)) < minimum_trust:
			continue
		if required_memory != &"" and not NPCLifeDirector.has_memory(npc_id, required_memory):
			continue
		result.append((choice as Dictionary).duplicate(true))
	return result

func choose(npc_id: StringName, choice_id: StringName) -> bool:
	if not _sessions.has(npc_id) or choice_id == &"":
		return false
	var selected: Dictionary = {}
	for choice in available_choices(npc_id):
		if StringName(choice.get("id", &"")) == choice_id:
			selected = choice
			break
	if selected.is_empty():
		return false
	var next_id := StringName(selected.get("next", &""))
	var session: Dictionary = _sessions[npc_id]
	var lines: Dictionary = session.lines
	if next_id != &"" and not lines.has(next_id):
		return false
	if not NPCLifeDirector.adjust_relationship(npc_id, int(selected.get("trust_delta", 0)), int(selected.get("friendship_delta", 0))):
		return false
	var memory_id := StringName(selected.get("memory_id", &""))
	if memory_id != &"":
		NPCLifeDirector.remember_event(npc_id, memory_id, {"dialogue": session.dialogue_id, "choice": choice_id})
	choice_selected.emit(npc_id, choice_id)
	if next_id == &"":
		end_conversation(npc_id)
		return true
	session.current = next_id
	_sessions[npc_id] = session
	_emit_current_line(npc_id)
	return true

func end_conversation(npc_id: StringName) -> void:
	if not _sessions.has(npc_id):
		return
	var dialogue_id := StringName(_sessions[npc_id].dialogue_id)
	_sessions.erase(npc_id)
	conversation_ended.emit(npc_id, dialogue_id)

func is_conversing(npc_id: StringName) -> bool:
	return _sessions.has(npc_id)

func _emit_current_line(npc_id: StringName) -> void:
	var line := current_line(npc_id)
	if not line.is_empty():
		line_changed.emit(npc_id, StringName(line.id), String(line.text))
