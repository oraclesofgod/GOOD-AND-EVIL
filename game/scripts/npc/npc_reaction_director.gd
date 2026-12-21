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
	var memory_id := _action_memory_id(action_id, context)
	if memory_id == &"":
		return {}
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

func _action_memory_id(action_id: StringName, context: Dictionary) -> StringName:
	var prefix := String(MEMORY_PREFIX) + String(action_id)
	if action_id == &"greet" or action_id == &"ignore":
		var clock := get_node_or_null("/root/WorldClock")
		if clock == null:
			return StringName(prefix)
		var day := int(clock.get("day"))
		var hour := float(clock.get("hour"))
		var two_hour_period := int(floor(hour / 2.0))
		return StringName("%s_day_%d_period_%d" % [prefix, day, two_hour_period])
	if action_id == &"keep_promise" or action_id == &"break_promise":
		var event_id := String(context.get("event_id", "")).strip_edges()
		if event_id.is_empty():
			return &""
		return StringName("%s_%s" % [prefix, event_id])
	return StringName(prefix)

func available_actions(npc_id: StringName) -> Array[StringName]:
	if not NPCLifeDirector.has_profile(npc_id):
		return []
	return ACTIONS.duplicate()
