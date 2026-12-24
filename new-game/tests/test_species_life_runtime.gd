extends SceneTree

const RuntimeScript = preload("res://scripts/entity/species_life_runtime.gd")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const SpeciesScript = preload("res://scripts/entity/species_definition.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var registry = root.get_node("EntityRegistryService")
	var actor := Node3D.new()
	var runtime = RuntimeScript.new()
	var identity = IdentityScript.new()
	identity.entity_id = &"goat_runtime_001"
	identity.entity_kind = &"animal"
	identity.definition_id = &"goat_entity"
	var definition = DefinitionScript.new()
	definition.definition_id = &"goat_entity"
	definition.entity_kind = &"animal"
	definition.species_id = &"goat"
	definition.capability_ids = PackedStringArray(["walk", "run", "graze"])
	var species = SpeciesScript.new()
	species.species_id = &"goat"
	species.display_name = "Goat"
	species.capability_ids = PackedStringArray(["walk", "run", "graze"])
	species.need_ids = PackedStringArray(["hunger", "thirst", "rest"])
	species.locomotion_modes = PackedStringArray(["walk", "run", "climb"])
	species.visual_definition_id = &"goat_visual_set"
	species.audio_definition_id = &"goat_audio_set"
	runtime.identity = identity
	runtime.definition = definition
	runtime.species = species
	actor.add_child(runtime)
	root.add_child(actor)
	await process_frame
	if not _expect(registry.call("get_entity", &"goat_runtime_001") == actor, "A valid live animal must register through the shared entity registry."):
		_finish(actor)
		return
	if not _expect(runtime.get_capabilities().has("graze") and runtime.get_need_ids().has("thirst") and runtime.get_locomotion_modes().has("climb"), "Species-specific capabilities, needs and locomotion must be exposed to dependent systems."):
		_finish(actor)
		return
	root.remove_child(actor)
	await process_frame
	if not _expect(registry.call("get_entity", &"goat_runtime_001") == null, "Removing an animal actor must unregister its identity."):
		_finish(actor)
		return
	print("PASS: animal identity/species matching, shared entity registration, species capability exposure and lifecycle cleanup.")
	_finish(actor, 0)

func _finish(actor: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("SPECIES LIFE RUNTIME TEST FAILURE: " + message)
	return false
