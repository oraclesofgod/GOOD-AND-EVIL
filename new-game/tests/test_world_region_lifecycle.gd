extends SceneTree

const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const BehaviourScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const CoordinatorScript = preload("res://scripts/world/world_spawn_coordinator.gd")
const LifecycleScript = preload("res://scripts/world/world_region_lifecycle.gd")
const SceneDefinitionScript = preload("res://scripts/world/world_actor_scene_definition.gd")
const SceneCatalogScript = preload("res://scripts/world/world_actor_scene_catalog.gd")
const NPCRuntimeScript = preload("res://scripts/behaviour/npc_life_runtime.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var registry := root.get_node("EntityRegistryService")
	var population := root.get_node("PopulationService")
	var profile := load("res://data/population/human_resident_population.tres") as PopulationProfile
	var world := Node3D.new()
	world.name = "StreamedTestRegion"
	root.add_child(world)
	var coordinator := CoordinatorScript.new()
	root.add_child(coordinator)
	var actor_scene := _make_npc_scene()
	var identity_template := IdentityScript.new()
	identity_template.entity_id = &"streaming_human_template"
	identity_template.entity_kind = &"human"
	identity_template.definition_id = &"human_resident"
	var definition := DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	var behaviour := BehaviourScript.new()
	behaviour.profile_id = &"streaming_human_behaviour"
	behaviour.need_definitions = [{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.01}]
	behaviour.goal_definitions = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.4, "weight": 1.0}]
	var scene_definition := SceneDefinitionScript.new()
	scene_definition.population_profile = profile
	scene_definition.actor_scene = actor_scene
	scene_definition.identity_template = identity_template
	scene_definition.entity_definition = definition
	scene_definition.behaviour_profile = behaviour
	scene_definition.asset_provenance_id = &"streaming_test_scene"
	var catalog := SceneCatalogScript.new()
	catalog.definitions = [scene_definition]
	if not _expect(profile != null and catalog.validation_errors().is_empty(), "The region lifecycle test needs a valid scene catalog."):
		_finish([world, coordinator])
		return
	var initial_position := Vector3(9.0, 0.0, -5.0)
	var spawn_config := {
		"entity_id": &"streaming_resident_001",
		"region_id": &"streaming_region_001",
		"identity": identity_template,
		"definition": definition,
		"population_profile": profile,
		"behaviour_profile": behaviour,
		"context_tags": PackedStringArray(["residential"]),
		"age_days": 1200.0,
		"sex": &"female",
		"household_id": &"streaming_household",
		"inherited_traits": {"resilience": 0.7},
		"position": initial_position
	}
	var initial_result: Dictionary = coordinator.spawn_actor(world, actor_scene, spawn_config)
	if not _expect(bool(initial_result.get("ok", false)), "Initial resident actor must spawn and register."):
		_finish([world, coordinator])
		return
	var initial_actor := initial_result.get("actor") as Node3D
	initial_position = Vector3(13.0, 0.0, -7.0)
	initial_actor.position = initial_position
	var runtime := _find_runtime(initial_actor)
	if not _expect(runtime != null and runtime is NPCLifeRuntime, "Spawned resident must contain its NPC life runtime."):
		_finish([world, coordinator])
		return
	runtime.need_state["hunger"] = 0.23
	if not _expect(runtime.save_life_state(), "NPC needs must save before region deactivation."):
		_finish([world, coordinator])
		return

	var lifecycle := LifecycleScript.new()
	lifecycle.world_parent = world
	lifecycle.scene_catalog = catalog
	lifecycle.max_actors_per_batch = 1
	root.add_child(lifecycle)
	if not _expect(lifecycle.request_region_unload(&"streaming_region_001") and not lifecycle.request_region_activation(&"streaming_region_001"), "Region unload must be queued and block a conflicting activation request."):
		_finish([world, coordinator, lifecycle])
		return
	await process_frame
	await process_frame
	if not _expect(lifecycle.get_queued_region_operation_count() == 0 and registry.call("get_entity", &"streaming_resident_001") == null, "Queued region unload must save and remove the live actor from the entity registry."):
		_finish([world, coordinator, lifecycle])
		return
	var persisted_snapshot: Dictionary = root.get_node("SaveService").call("load_population_snapshot")
	if not _expect(persisted_snapshot.get("members", []).size() == 1, "Queued region unload must persist the dormant population member."):
		_finish([world, coordinator, lifecycle])
		return
	var dormant: Array[Dictionary] = population.call("get_dormant_member_records", &"streaming_region_001", 10)
	if not _expect(dormant.size() == 1 and dormant[0].get("world_position") == initial_position, "Unloaded resident must remain dormant with its exact region-local position."):
		_finish([world, coordinator, lifecycle])
		return

	if not _expect(lifecycle.request_region_activation(&"streaming_region_001") and not lifecycle.request_region_activation(&"streaming_region_001") and not lifecycle.request_region_unload(&"streaming_region_001"), "Region activation requests must be queued once and deduplicated."):
		_finish([world, coordinator, lifecycle])
		return
	await process_frame
	await process_frame
	var restored_actor := registry.call("get_entity", &"streaming_resident_001") as Node3D
	if not _expect(lifecycle.get_queued_region_operation_count() == 0 and restored_actor != null and restored_actor != initial_actor, "Queued region activation must recreate the resident actor from its approved scene."):
		_finish([world, coordinator, lifecycle])
		return
	var restored_runtime := _find_runtime(restored_actor)
	var restored_record: Dictionary = population.call("get_member_record", &"streaming_resident_001")
	if not _expect(restored_actor.position == initial_position and is_equal_approx(float(restored_record.get("age_days", 0.0)), 1200.0) and restored_record.get("sex") == &"female", "Reactivated resident must retain position, age and sex."):
		_finish([world, coordinator, lifecycle])
		return
	if not _expect(restored_runtime is NPCLifeRuntime and is_equal_approx(float(restored_runtime.need_state.get("hunger", -1.0)), 0.23), "Reactivated NPC must restore its saved needs."):
		_finish([world, coordinator, lifecycle])
		return
	print("PASS: bounded region unload/reactivation, persistent population identity, exact spawn position, age/sex and NPC need-state restoration.")
	_finish([world, coordinator, lifecycle], 0)

func _make_npc_scene() -> PackedScene:
	var actor := CharacterBody3D.new()
	var runtime := Node.new()
	runtime.set_script(NPCRuntimeScript)
	actor.add_child(runtime)
	runtime.owner = actor
	var scene := PackedScene.new()
	var error := scene.pack(actor)
	actor.free()
	return scene if error == OK else null

func _find_runtime(actor: Node) -> Node:
	for child in actor.get_children():
		if child.get_script() == NPCRuntimeScript:
			return child
	return null

func _finish(nodes: Array = [], exit_code: int = 1) -> void:
	for node in nodes:
		if is_instance_valid(node):
			node.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("WORLD REGION LIFECYCLE TEST FAILURE: " + message)
	return false
