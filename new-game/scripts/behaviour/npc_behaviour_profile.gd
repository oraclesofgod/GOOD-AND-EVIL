class_name NPCBehaviourProfile
extends Resource
## Reusable data-driven needs and goal rules for human NPCs.
## Actions are semantic IDs consumed by movement, interaction and animation systems.

const CURRENT_SCHEMA_VERSION := 1
const MAX_NEEDS := 16
const MAX_GOALS := 64

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var profile_id: StringName
@export var need_definitions: Array[Dictionary] = []
@export var goal_definitions: Array[Dictionary] = []

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported NPC behaviour profile schema.")
	if profile_id.is_empty():
		errors.append("Behaviour profile ID is required.")
	if need_definitions.is_empty() or need_definitions.size() > MAX_NEEDS:
		errors.append("Behaviour profile must define between 1 and %d needs." % MAX_NEEDS)
	if goal_definitions.is_empty() or goal_definitions.size() > MAX_GOALS:
		errors.append("Behaviour profile must define between 1 and %d goals." % MAX_GOALS)
	var need_ids := {}
	for need in need_definitions:
		if not need is Dictionary:
			errors.append("Every need definition must be a Dictionary.")
			continue
		var need_id := str(need.get("id", "")).strip_edges()
		if need_id.is_empty() or need_ids.has(need_id):
			errors.append("Need IDs must be present and unique.")
		need_ids[need_id] = true
		var decay := float(need.get("decay_per_game_hour", -1.0))
		var initial := float(need.get("initial_value", 1.0))
		if not is_finite(decay) or decay < 0.0 or decay > 1.0:
			errors.append("Need decay must be finite and between 0 and 1 per game hour.")
		if not is_finite(initial) or initial < 0.0 or initial > 1.0:
			errors.append("Initial need values must be between 0 and 1.")
	var goal_ids := {}
	for goal in goal_definitions:
		if not goal is Dictionary:
			errors.append("Every goal definition must be a Dictionary.")
			continue
		var goal_id := str(goal.get("id", "")).strip_edges()
		var need_id := str(goal.get("need_id", "")).strip_edges()
		var action_id := str(goal.get("action_id", "")).strip_edges()
		if goal_id.is_empty() or goal_ids.has(goal_id):
			errors.append("Goal IDs must be present and unique.")
		goal_ids[goal_id] = true
		if not need_ids.has(need_id):
			errors.append("Goal %s references an undefined need." % goal_id)
		if action_id.is_empty():
			errors.append("Goal %s requires a semantic action ID." % goal_id)
		var threshold := float(goal.get("threshold", -1.0))
		var weight := float(goal.get("weight", 1.0))
		if not is_finite(threshold) or threshold < 0.0 or threshold > 1.0:
			errors.append("Goal thresholds must be between 0 and 1.")
		if not is_finite(weight) or weight <= 0.0 or weight > 100.0:
			errors.append("Goal weights must be greater than zero and no more than 100.")
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()
