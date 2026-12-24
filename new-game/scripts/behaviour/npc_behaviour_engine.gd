class_name NPCBehaviourEngine
extends RefCounted
## Deterministic need progression and goal selection.
## Navigation, animation and world actions remain owned by their respective systems.

static func create_initial_need_state(profile: NPCBehaviourProfile) -> Dictionary:
	if profile == null or not profile.is_valid():
		return {}
	var state := {}
	for need in profile.need_definitions:
		var need_id := str(need.get("id", ""))
		state[need_id] = clampf(float(need.get("initial_value", 1.0)), 0.0, 1.0)
	return state

static func advance_need_state(
	profile: NPCBehaviourProfile,
	current_state: Dictionary,
	elapsed_game_hours: float
) -> Dictionary:
	if profile == null or not profile.is_valid():
		return {}
	if not is_finite(elapsed_game_hours) or elapsed_game_hours < 0.0:
		return {}
	if not _has_valid_state_values(profile, current_state):
		return {}
	var next_state := {}
	for need in profile.need_definitions:
		var need_id := str(need.get("id", ""))
		var current := float(current_state.get(need_id, need.get("initial_value", 1.0)))
		var decay := float(need.get("decay_per_game_hour", 0.0))
		next_state[need_id] = clampf(current - decay * elapsed_game_hours, 0.0, 1.0)
	return next_state

static func choose_goal(
	profile: NPCBehaviourProfile,
	need_state: Dictionary,
	context_tags: PackedStringArray = PackedStringArray()
) -> Dictionary:
	if profile == null or not profile.is_valid():
		return {}
	if not _has_valid_state_values(profile, need_state):
		return {}
	var best_goal: Dictionary = {}
	var best_score := -1.0
	for goal in profile.goal_definitions:
		var need_id := str(goal.get("need_id", ""))
		if not need_state.has(need_id):
			continue
		var need_value := float(need_state[need_id])
		var threshold := float(goal.get("threshold", 0.0))
		if need_value > threshold:
			continue
		var required_tags: Variant = goal.get("required_context_tags", [])
		if not required_tags is Array:
			continue
		var context_matches := true
		for tag in required_tags:
			if not context_tags.has(String(tag)):
				context_matches = false
				break
		if not context_matches:
			continue
		var any_tags: Variant = goal.get("any_context_tags", [])
		if not any_tags is Array:
			continue
		if not any_tags.is_empty():
			var any_match := false
			for tag in any_tags:
				if context_tags.has(String(tag)):
					any_match = true
					break
			if not any_match:
				continue
		var urgency := 1.0 - need_value
		var score := urgency * float(goal.get("weight", 1.0))
		if score > best_score or (is_equal_approx(score, best_score) and str(goal.get("id", "")) < str(best_goal.get("id", "~"))):
			best_score = score
			best_goal = goal.duplicate(true)
	if best_goal.is_empty():
		return {}
	best_goal["utility_score"] = best_score
	return best_goal

static func _has_valid_state_values(profile: NPCBehaviourProfile, state: Dictionary) -> bool:
	var known_ids := {}
	for need in profile.need_definitions:
		known_ids[str(need.get("id", ""))] = true
	for key in state:
		if not known_ids.has(str(key)):
			return false
		var value := float(state[key])
		if not is_finite(value) or value < 0.0 or value > 1.0:
			return false
	return true
