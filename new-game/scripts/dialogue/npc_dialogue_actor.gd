extends CharacterBody3D
class_name NPCDialogueActor

@export var npc_id := ""
@export var dialogue_id := ""
@export var prompt_text := "Talk"
@export var dialogue_definition: Dictionary = {}

func _ready() -> void:
	add_to_group("npc_dialogue_actors")
	if npc_id.strip_edges().is_empty():
		push_warning("NPC dialogue actor requires a stable npc_id.")

func interact(actor: Node) -> bool:
	if actor == null or not actor.is_in_group("player"):
		return false
	var director := get_node_or_null("/root/DialogueDirector")
	if director == null or not director.has_method("start_dialogue"):
		push_warning("NPC dialogue is unavailable because DialogueDirector is missing.")
		return false
	return bool(director.call("start_dialogue", npc_id, dialogue_id, dialogue_definition, actor))


func bind_entity_identity(entity_id: StringName) -> bool:
	if entity_id.is_empty():
		return false
	var stable_id := String(entity_id)
	if not npc_id.strip_edges().is_empty() and npc_id != stable_id:
		return false
	npc_id = stable_id
	return true
