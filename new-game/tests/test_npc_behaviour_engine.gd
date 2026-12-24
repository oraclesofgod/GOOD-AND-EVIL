extends SceneTree

## Regression contract for reusable NPC needs and deterministic goal selection.

const ProfileScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const EngineScript = preload("res://scripts/behaviour/npc_behaviour_engine.gd")

func _initialize() -> void:
	var profile = ProfileScript.new()
	profile.profile_id = &"resident_daily_life"
	var needs: Array[Dictionary] = [
		{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.12},
		{"id": "rest", "initial_value": 1.0, "decay_per_game_hour": 0.05}
	]
	var goals: Array[Dictionary] = [
		{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.35, "weight": 1.0, "required_context_tags": ["food_available"]},
		{"id": "rest", "need_id": "rest", "action_id": "seek_rest", "threshold": 0.25, "weight": 1.2, "required_context_tags": []}
	]
	profile.need_definitions = needs
	profile.goal_definitions = goals
	if not _expect(profile.is_valid(), "A well-formed reusable NPC behaviour profile must validate."):
		quit(1)
		return
	var state := EngineScript.create_initial_need_state(profile)
	if not _expect(state.get("hunger") == 1.0 and state.get("rest") == 1.0, "Initial need state must follow the profile."):
		quit(1)
		return
	var progressed := EngineScript.advance_need_state(profile, state, 5.0)
	if not _expect(is_equal_approx(float(progressed.get("hunger", 1.0)), 0.4), "Need decay must use elapsed game hours, not frame count."):
		quit(1)
		return
	if not _expect(EngineScript.advance_need_state(profile, state, -1.0).is_empty(), "Negative elapsed time must be rejected."):
		quit(1)
		return
	if not _expect(EngineScript.advance_need_state(profile, {"hunger": -0.1}, 1.0).is_empty(), "Out-of-range saved need values must be rejected."):
		quit(1)
		return
	if not _expect(EngineScript.choose_goal(profile, {"hunger": 1.2, "rest": 0.2}).is_empty(), "Goal selection must reject need values outside the normalized range."):
		quit(1)
		return
	if not _expect(EngineScript.choose_goal(profile, {"hunger": 0.2, "rest": 0.2, "unknown": 0.1}).is_empty(), "Unknown saved need IDs must be rejected."):
		quit(1)
		return
	var no_food_goal := EngineScript.choose_goal(profile, {"hunger": 0.2, "rest": 0.2})
	if not _expect(no_food_goal.get("action_id", "") != "seek_food", "A context-gated food goal must not run without food availability."):
		quit(1)
		return
	var selected := EngineScript.choose_goal(profile, {"hunger": 0.2, "rest": 0.2}, PackedStringArray(["food_available"]))
	if not _expect(selected.get("action_id") == "seek_rest", "Goal selection must rank eligible need urgency and weight deterministically."):
		quit(1)
		return
	profile.goal_definitions[0]["need_id"] = "missing_need"
	if not _expect(not profile.is_valid(), "Goals referencing undefined needs must be rejected."):
		quit(1)
		return
	print("PASS: reusable NPC needs, bounded time-based progression, context gating and deterministic goal selection.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC BEHAVIOUR TEST FAILURE: " + message)
	return false
