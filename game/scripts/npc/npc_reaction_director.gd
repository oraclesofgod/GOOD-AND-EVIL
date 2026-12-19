extends Node
class_name GoodAndEvilNPCReactionDirector

## Deterministic, authored reactions to player actions. Personality, trust and
## remembered events influence the response; this is a rule system, not an LLM.
signal reaction_resolved(npc_id: StringName, action_id: StringName, response_id: StringName)

const ACTIONS := [&"greet", &"help", &"keep_promise", &"break_promise", &"ignore"]
const MEMORY_PREFIX := &"player_action_"

func react_to_player_action(npc_id: StringName, action_id: StringName, context: Dictionary = {}) -> Dictionary:
	if not NPCLifeDirector.has_profile(npc_id) or not ACTIONS.has(action_id):
		return {}
	var memory_id := StringName(String(MEMORY_PREFIX) + String(action_id))
	if NPCLifeDirector.has_memory(npc_id, memory_id):
		return {"response": &"remembered", "repeat": true, "memory_id": memory_id}
	var empathy := NPCLifeDirector.personality_trait(npc_id, &"empathy")
	var sociability := NPCLifeDirector.personality_trait(npc_id, &"sociability")
	var patience := NPCLifeDirector.personality_trait(npc_id, &"patience")
	var trust_delta := 0
	var friendship_delta := 0
	var response_id: StringName = &"neutral_acknowledgement"
	match action_id:
		&"greet":
			friendship_delta = 1 + int(round(float(sociability) / 50.0))
			response_id = &"warm_greeting" if sociability >= 25 else &"reserved_greeting"
		&"help":
			trust_delta = 2 + int(round(float(empathy) / 50.0))
			friendship_delta = 1
			response_id = &"grateful"
		&"keep_promise":
			trust_delta = 3 + int(round(float(patience) / 50.0))
			friendship_delta = 1
			response_id = &"promise_kept"
		&"break_promise":
			trust_delta = -3 - int(round(float(patience) / 50.0))
			friendship_delta = -1
			response_id = &"disappointed"
		&"ignore":
			friendship_delta = -1 if sociability >= 50 else 0
			response_id = &"noticed_ignored" if sociability >= 50 else &"no_reaction"
	NPCLifeDirector.adjust_relationship(npc_id, trust_delta, friendship_delta)
	var details := context.duplicate(true)
	details["action"] = action_id
	details["response"] = response_id
	NPCLifeDirector.remember_event(npc_id, memory_id, details)
	reaction_resolved.emit(npc_id, action_id, response_id)
	return {"response": response_id, "repeat": false, "memory_id": memory_id, "trust_delta": trust_delta, "friendship_delta": friendship_delta}

func available_actions(npc_id: StringName) -> Array[StringName]:
	if not NPCLifeDirector.has_profile(npc_id):
		return []
	return ACTIONS.duplicate()
