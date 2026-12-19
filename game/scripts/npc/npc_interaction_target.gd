extends Area3D
class_name GoodAndEvilNPCInteractionTarget

## Place this authored interaction area beneath an NPC scene. It exposes a
## proximity/raycast interaction without replacing the NPC's visual scene.
@export var npc_id: StringName
@export var greeting_label: String = "Talk"
@export var interaction_action: StringName = &"greet"

signal player_interacted(npc_id: StringName, actor: Node, result: Dictionary)

func _ready() -> void:
	input_ray_pickable = true
	add_to_group("npc_interaction_targets")

func get_interaction_label() -> String:
	if not NPCLifeDirector.has_profile(npc_id):
		return "Unavailable"
	return greeting_label

func interact(actor: Node) -> bool:
	if actor == null or not NPCLifeDirector.has_profile(npc_id):
		return false
	var result := NPCReactionDirector.react_to_player_action(npc_id, interaction_action, {
		"actor": actor.get_instance_id()
	})
	if result.is_empty():
		return false
	player_interacted.emit(npc_id, actor, result)
	return true
