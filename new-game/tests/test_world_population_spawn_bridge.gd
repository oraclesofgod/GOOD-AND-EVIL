extends SceneTree

const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const BehaviourScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const CoordinatorScript = preload("res://scripts/world/world_spawn_coordinator.gd")
const BridgeScript = preload("res://scripts/world/world_population_spawn_bridge.gd")
const SceneDefinitionScript = preload("res://scripts/world/world_actor_scene_definition.gd")
const SceneCatalogScript = preload("res://scripts/world/world_actor_scene_catalog.gd")
const NPCRuntimeScript = preload("res://scripts/behaviour/npc_life_runtime.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var registry := root.get_node("EntityRegistryService")
	var population := root.get_node("PopulationService")
	var clock := root.get_node("TimeEngine")
	clock.world_time_seconds = 0.0
	var profile := (load("res://data/population/human_resident_population.tres") as PopulationProfile).duplicate(true) as PopulationProfile
	profile.profile_id = &"bridge_test_population"
	profile.max_population_per_region = 3
	profile.max_births_per_game_day = 1
	profile.gestation_days = 0.0
	profile.reproduction_cooldown_days = 30.0
	var male := _register_parent(&"bridge_parent_male", &"male", 7000.0, profile, registry, population)
	var female := _register_parent(&"bridge_parent_female", &"female", 7000.0, profile, registry, population)
	if not _expect(not male.is_empty() and not female.is_empty(), "Both parent actors must register before the birth test."):
		_finish()
		return
	if not _expect(population.call("request_reproduction", male["identity"].entity_id, female["identity"].entity_id, &"bridge_child_001", 7), "Eligible parent residents must schedule the test offspring."):
		_finish([male["actor"], female["actor"]])
		return

	var world := Node3D.new()
	world.name = "WorldActors"
	root.add_child(world)
	var bridge := BridgeScript.new()
	bridge.world_parent_path = NodePath("../WorldActors")
	root.add_child(bridge)
	var deferred_reasons: Array[String] = []
	bridge.offspring_spawn_deferred.connect(func(_id: StringName, reason: String): deferred_reasons.append(reason))
	population.call("_on_time_advanced", 0.0, 1.0, 1.0)
	if not _expect(population.get_pending_birth_count() == 1 and not deferred_reasons.is_empty(), "A due birth without an approved scene must remain pending and report why it was deferred."):
		_finish([male["actor"], female["actor"], world, bridge])
		return

	var actor_scene := _make_npc_scene()
	var identity_template := IdentityScript.new()
	identity_template.entity_id = &"human_resident_template"
	identity_template.entity_kind = &"human"
	identity_template.definition_id = &"human_resident"
	var definition := DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	var behaviour := BehaviourScript.new()
	behaviour.profile_id = &"bridge_test_behaviour"
	behaviour.need_definitions = [{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.01}]
	behaviour.goal_definitions = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.4, "weight": 1.0}]
	var scene_definition := SceneDefinitionScript.new()
	scene_definition.population_profile = profile
	scene_definition.actor_scene = actor_scene
	scene_definition.identity_template = identity_template
	scene_definition.entity_definition = definition
	scene_definition.behaviour_profile = behaviour
	scene_definition.asset_provenance_id = &"test_only_generated_scene"
	var catalog := SceneCatalogScript.new()
	catalog.definitions = [scene_definition]
	if not _expect(catalog.validation_errors().is_empty() and catalog.resolve(profile.profile_id) == scene_definition, "A complete, uniquely keyed approved scene definition must resolve."):
		_finish([male["actor"], female["actor"], world, bridge])
		return
	bridge.scene_catalog = catalog
	if not _expect(bridge.retry_due_births() == 1, "A deferred due birth must retry once its approved scene catalog becomes available."):
		_finish([male["actor"], female["actor"], world, bridge])
		return
	var child: Node = registry.call("get_entity", &"bridge_child_001") as Node
	var child_record: Dictionary = population.call("get_member_record", &"bridge_child_001")
	if not _expect(child != null and child_record.get("parent_ids", PackedStringArray()).size() == 2 and child_record.get("sex") in [&"male", &"female"] and population.get_pending_birth_count() == 0, "Successful scene spawn must complete the pending birth and retain both parent links."):
		_finish([male["actor"], female["actor"], world, bridge])
		return
	if not _expect(population.get_population_count(&"bridge_test_region") == 3, "The completed birth must exchange its pending regional slot for one registered resident."):
		_finish([male["actor"], female["actor"], world, bridge])
		return
	print("PASS: pending birth deferral, approved scene catalog resolution, safe retry, transactional population registration and family lineage.")
	_finish([male["actor"], female["actor"], world, bridge], 0)

func _register_parent(entity_id: StringName, sex: StringName, age_days: float, profile: PopulationProfile, registry: Node, population: Node) -> Dictionary:
	var actor := CharacterBody3D.new()
	root.add_child(actor)
	var identity := IdentityScript.new()
	identity.entity_id = entity_id
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	identity.owner_region_id = &"bridge_test_region"
	var definition := DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	if not bool(registry.call("register_entity", identity, definition, actor)):
		actor.queue_free()
		return {}
	if not bool(population.call("register_member", identity, definition, actor, profile, &"bridge_test_region", age_days, sex)):
		registry.call("unregister_entity", entity_id)
		actor.queue_free()
		return {}
	return {"actor": actor, "identity": identity}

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

func _finish(nodes: Array = [], exit_code: int = 1) -> void:
	for node in nodes:
		if is_instance_valid(node):
			node.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("WORLD POPULATION SPAWN TEST FAILURE: " + message)
	return false
