extends SceneTree

const CoordinatorScript = preload("res://scripts/world/world_spawn_coordinator.gd")
const NPCRuntimeScript = preload("res://scripts/behaviour/npc_life_runtime.gd")
const SpeciesRuntimeScript = preload("res://scripts/entity/species_life_runtime.gd")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const BehaviourScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const SpeciesScript = preload("res://scripts/entity/species_definition.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var registry := root.get_node("EntityRegistryService")
	var coordinator := CoordinatorScript.new()
	root.add_child(coordinator)
	var world := Node3D.new()
	root.add_child(world)
	var npc_scene := _make_scene(NPCRuntimeScript)
	var template_identity := IdentityScript.new()
	template_identity.entity_id = &"template_npc"
	template_identity.entity_kind = &"human"
	template_identity.definition_id = &"human_resident"
	var human_definition := DefinitionScript.new()
	human_definition.definition_id = &"human_resident"
	human_definition.entity_kind = &"human"
	human_definition.species_id = &"human"
	var behaviour := BehaviourScript.new()
	behaviour.profile_id = &"spawn_test_profile"
	var spawn_needs: Array[Dictionary] = [{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.05}]
	var spawn_goals: Array[Dictionary] = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.4, "weight": 1.0}]
	behaviour.need_definitions = spawn_needs
	behaviour.goal_definitions = spawn_goals
	var config := {
		"entity_id": &"spawned_npc_001",
		"region_id": &"district_spawn",
		"identity": template_identity,
		"definition": human_definition,
		"behaviour_profile": behaviour,
		"context_tags": PackedStringArray(["residential"]),
		"position": Vector3(4.0, 0.0, 8.0)
	}
	var result: Dictionary = coordinator.spawn_actor(world, npc_scene, config)
	if not _expect(bool(result.get("ok", false)), "A valid authored NPC scene must spawn and register."):
		_finish(coordinator, world)
		return
	var actor := result["actor"] as Node3D
	var spawned_identity := result["identity"] as EntityIdentity
	if not _expect(registry.call("get_entity", &"spawned_npc_001") == actor, "Spawned NPC must be discoverable through EntityRegistryService."):
		_finish(coordinator, world)
		return
	if not _expect(spawned_identity != template_identity and template_identity.entity_id == &"template_npc" and spawned_identity.owner_region_id == &"district_spawn", "Spawn must clone identity data and leave reusable template identity unchanged."):
		_finish(coordinator, world)
		return
	if not _expect(actor.position.is_equal_approx(Vector3(4.0, 0.0, 8.0)), "Spawn transform must be applied before actor activation."):
		_finish(coordinator, world)
		return
	var duplicate_result: Dictionary = coordinator.spawn_actor(world, npc_scene, config)
	if not _expect(not bool(duplicate_result.get("ok", true)) and world.get_child_count() == 1, "Duplicate live IDs must be rejected without leaving an extra actor."):
		_finish(coordinator, world)
		return
	world.remove_child(actor)
	actor.free()
	if not _expect(registry.call("get_entity", &"spawned_npc_001") == null, "Removing a spawned actor must release its entity registration."):
		_finish(coordinator, world)
		return
	var animal_scene := _make_scene(SpeciesRuntimeScript)
	var animal_identity := IdentityScript.new()
	animal_identity.entity_id = &"template_goat"
	animal_identity.entity_kind = &"animal"
	animal_identity.definition_id = &"goat_definition"
	var animal_definition := DefinitionScript.new()
	animal_definition.definition_id = &"goat_definition"
	animal_definition.entity_kind = &"animal"
	animal_definition.species_id = &"goat"
	animal_definition.capability_ids = PackedStringArray(["walk", "graze"])
	var species := SpeciesScript.new()
	species.species_id = &"goat"
	species.display_name = "Goat"
	species.capability_ids = PackedStringArray(["walk", "graze"])
	species.need_ids = PackedStringArray(["hunger", "thirst"])
	species.locomotion_modes = PackedStringArray(["walk"])
	species.visual_definition_id = &"goat_visual"
	species.audio_definition_id = &"goat_audio"
	var animal_config := {
		"entity_id": &"spawned_goat_001",
		"region_id": &"farm_region",
		"identity": animal_identity,
		"definition": animal_definition,
		"species": species
	}
	var animal_result: Dictionary = coordinator.spawn_actor(world, animal_scene, animal_config)
	if not _expect(bool(animal_result.get("ok", false)) and registry.call("get_entity", &"spawned_goat_001") == animal_result.get("actor"), "A valid species runtime scene must spawn and register through the same coordinator."):
		_finish(coordinator, world)
		return
	print("PASS: authored NPC/animal scene instantiation, cloned stable identity, region and transform binding, duplicate rejection and registry lifecycle.")
	_finish(coordinator, world, 0)

func _make_scene(runtime_script: Script) -> PackedScene:
	var actor := Node3D.new()
	var runtime := Node.new()
	runtime.set_script(runtime_script)
	actor.add_child(runtime)
	runtime.owner = actor
	var scene := PackedScene.new()
	var error := scene.pack(actor)
	actor.free()
	if error != OK:
		return null
	return scene

func _finish(coordinator: Node, world: Node, exit_code: int = 1) -> void:
	if is_instance_valid(world):
		world.queue_free()
	if is_instance_valid(coordinator):
		coordinator.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("WORLD SPAWN TEST FAILURE: " + message)
	return false
