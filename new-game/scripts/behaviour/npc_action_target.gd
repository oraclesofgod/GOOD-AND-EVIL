extends Node3D
class_name NPCActionTarget
## Reusable world target that accepts a semantic NPC action and returns bounded need effects.
signal action_requested(actor: Node, goal: Dictionary)
signal action_performed(actor: Node, action_id: StringName)
@export var action_id: StringName
@export var need_effects: Dictionary = {}
@export var is_available := true
func _ready() -> void:
	add_to_group("npc_action_targets")
func can_accept_action(requested_action: StringName) -> bool:
	return is_available and not action_id.is_empty() and requested_action == action_id
func request_action(actor: Node, goal: Dictionary) -> Dictionary:
	if actor == null or not can_accept_action(StringName(goal.get("action_id", ""))):
		return {}
	for need_id in need_effects:
		var amount: Variant = need_effects[need_id]
		if (typeof(amount) != TYPE_FLOAT and typeof(amount) != TYPE_INT) or not is_finite(float(amount)) or absf(float(amount)) > 1.0:
			return {}
	action_requested.emit(actor, goal.duplicate(true))
	action_performed.emit(actor, action_id)
	return need_effects.duplicate(true)
