extends CharacterBody3D
class_name NPCDialogueActor

@export var npc_id := ""
@export var dialogue_id := ""
@export var prompt_text := "Talk"
@export var dialogue_definition: Dictionary = {}

const CharacterTemplates = preload("res://scripts/character/character_template_factory.gd")
const NPCVisuals = preload("res://scripts/character/npc_visual_factory.gd")

func _ready() -> void:
	add_to_group("npc_dialogue_actors")
	if npc_id.strip_edges().is_empty():
		push_warning("NPC dialogue actor requires a stable npc_id.")
	call_deferred("_assemble_diagnostic_visual")


func _assemble_diagnostic_visual() -> void:
	var visual_root := get_node_or_null("VisualRoot") as Node3D
	var life_runtime := get_node_or_null("LifeRuntime") as NPCLifeRuntime
	if visual_root == null or life_runtime == null or life_runtime.identity == null:
		return
	var identity_id := String(life_runtime.identity.entity_id)
	if identity_id.is_empty():
		return
	var templates := CharacterTemplates.list_template_ids()
	if templates.is_empty():
		return
	var seed_value := absi(identity_id.hash())
	var template_id: StringName = templates[posmod(seed_value, templates.size())]
	var body_frame: StringName = &"male" if posmod(seed_value, 2) == 0 else &"female"
	var profile := CharacterTemplates.create(template_id, identity_id, [], seed_value, body_frame)
	var visual := NPCVisuals.create_actor(profile)
	if visual == null:
		push_warning("NPC visual assembly failed; actor remains available without a visual.")
		return
	visual.set_meta("visual_quality_tier", "procedural_diagnostic_foundation")
	visual.set_meta("production_art_approved", false)
	visual_root.add_child(visual)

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
