extends SceneTree

const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const ProfileScript = preload("res://scripts/population/population_profile.gd")
const SaveScript = preload("res://scripts/save/local_save_service.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_clear_save_files()
	var registry := root.get_node("EntityRegistryService")
	var population = root.get_node("PopulationService")
	var clock = root.get_node("TimeEngine")
	clock.world_time_seconds = 0.0
	var profile = load("res://data/population/human_resident_population.tres") as PopulationProfile
	profile.profile_id = &"human_resident_population"
	profile.entity_kind = &"human"
	profile.species_id = &"human"
	profile.reproduction_mode = &"sexual"
	profile.max_population_per_region = 3
	profile.max_births_per_game_day = 1
	profile.maturity_age_days = 6570.0
	profile.senior_age_days = 23725.0
	profile.minimum_reproductive_age_days = 6570.0
	profile.maximum_reproductive_age_days = 23725.0
	profile.gestation_days = 1.0
	profile.reproduction_cooldown_days = 30.0
	if not _expect(profile.is_valid(), "A bounded human population profile must validate."):
		_finish([])
		return

	var male = _create_member("population_parent_male", &"male", 7000.0, {"strength": 0.8, "hair": "black"}, profile, registry, population)
	if male.is_empty():
		_finish([])
		return
	var female = _create_member("population_parent_female", &"female", 7100.0, {"strength": 0.4, "hair": "brown"}, profile, registry, population)
	if female.is_empty():
		_finish([male.actor])
		return
	if not _expect(population.get_population_count(&"district_a") == 2, "Registered population must be counted by world region."):
		_finish([male.actor, female.actor])
		return

	var ready_records: Array[Dictionary] = []
	population.offspring_ready.connect(func(record: Dictionary): ready_records.append(record))
	if not _expect(population.request_reproduction(male.identity.entity_id, female.identity.entity_id, &"population_child_001", 17), "Eligible parents must be able to schedule a bounded offspring lifecycle."):
		_finish([male.actor, female.actor])
		return
	if not _expect(population.get_pending_birth_count(&"district_a") == 1 and population.get_population_count(&"district_a") == 3, "Pending births must count against the regional population cap."):
		_finish([male.actor, female.actor])
		return
	if not _expect(not population.request_reproduction(male.identity.entity_id, female.identity.entity_id, &"population_child_002", 18), "Parent cooldown and daily birth cap must prevent immediate repeat reproduction."):
		_finish([male.actor, female.actor])
		return

	population.call("_on_time_advanced", 0.0, 86400.0, 86400.0)
	if not _expect(ready_records.size() == 1, "A due gestation must emit exactly one offspring-ready spawn request."):
		_finish([male.actor, female.actor])
		return
	var child_record: Dictionary = ready_records[0]
	if not _expect(child_record.get("parent_ids", PackedStringArray()).size() == 2 and child_record.get("offspring_id") == &"population_child_001", "Offspring records must retain stable parent and child identities."):
		_finish([male.actor, female.actor])
		return
	if not _expect(is_equal_approx(float(child_record.get("inherited_traits", {}).get("strength", -1.0)), 0.6), "Numeric inherited traits must be combined deterministically from both parents."):
		_finish([male.actor, female.actor])
		return
	if not _expect(population.get_member_record(male.identity.entity_id).get("reproduction_cooldown_days", -1.0) > 0.0, "Scheduling reproduction must apply a cooldown to each parent."):
		_finish([male.actor, female.actor])
		return

	if not _expect(population.save_population_snapshot(), "Population members and pending births must save through the shared atomic save service."):
		_finish([male.actor, female.actor])
		return
	var persisted_population: Dictionary = root.get_node("SaveService").call("load_population_snapshot")
	if not _expect(persisted_population.get("members", []).size() == 2 and persisted_population.get("pending_births", []).size() == 1, "The persisted snapshot must retain live parents and their pending offspring."):
		_finish([male.actor, female.actor])
		return
	if not _expect(persisted_population["pending_births"][0].get("ready_emitted", true) == false, "A due birth must be replayable after restart until a real child actor is registered."):
		_finish([male.actor, female.actor])
		return

	male.actor.position = Vector3(11.0, 0.0, 7.0)
	population.call("_process", 60.0)
	var moved_snapshot: Dictionary = root.get_node("SaveService").call("load_population_snapshot")
	var moved_member: Dictionary = {}
	for saved_member in moved_snapshot.get("members", []):
		if str(saved_member.get("entity_id", "")) == str(male.identity.entity_id):
			moved_member = saved_member
			break
	if not _expect(moved_member.get("world_position") == Vector3(11.0, 0.0, 7.0), "The periodic population checkpoint must capture active residents after they move."):
		_finish([male.actor, female.actor])
		return

	var child_actor := CharacterBody3D.new()
	root.add_child(child_actor)
	var child_identity = IdentityScript.new()
	child_identity.entity_id = &"population_child_001"
	child_identity.entity_kind = &"human"
	child_identity.definition_id = &"human_resident"
	child_identity.owner_region_id = &"district_a"
	var child_definition = DefinitionScript.new()
	child_definition.definition_id = &"human_resident"
	child_definition.entity_kind = &"human"
	child_definition.species_id = &"human"
	if not _expect(registry.call("register_entity", child_identity, child_definition, child_actor), "World spawning must register a created offspring with the shared Entity Engine."):
		_finish([male.actor, female.actor, child_actor])
		return
	if not _expect(population.complete_birth(&"population_child_001", child_identity, child_definition, child_actor, StringName(child_record.get("sex", &"none"))), "A spawned child must complete its pending population birth record."):
		_finish([male.actor, female.actor, child_actor])
		return
	var registered_child: Dictionary = population.get_member_record(&"population_child_001")
	if not _expect(registered_child.get("life_stage") == &"infant" and registered_child.get("parent_ids", PackedStringArray()).size() == 2 and registered_child.get("sex") in [&"male", &"female"], "New sexual offspring must enter the infant life stage with family links and a stable sex."):
		_finish([male.actor, female.actor, child_actor])
		return
	if not _expect(population.get_population_count(&"district_a") == 3 and population.get_pending_birth_count() == 0, "Completing a birth must atomically exchange the pending slot for a live member."):
		_finish([male.actor, female.actor, child_actor])
		return

	var household_service := root.get_node("HouseholdService")
	var relationship_service := root.get_node("RelationshipService")
	var household_record: Dictionary = household_service.call("get_household", &"household_01")
	if not _expect(household_record.get("members", PackedStringArray()).size() == 3, "Population registration must synchronize all residents into their declared household."):
		_finish([male.actor, female.actor, child_actor])
		return
	if not _expect(relationship_service.call("get_relationship", male.identity.entity_id, child_identity.entity_id).get("relationship_type") == &"family" and relationship_service.call("get_relationship", female.identity.entity_id, child_identity.entity_id).get("relationship_type") == &"family", "Offspring parent IDs must establish family relationships when the child registers."):
		_finish([male.actor, female.actor, child_actor])
		return
	if not _expect(household_service.call("save_snapshot"), "Integrated household and relationship state must save through the shared service."):
		_finish([male.actor, female.actor, child_actor])
		return
	var persisted_social: Dictionary = root.get_node("SaveService").call("load_social_snapshot")
	if not _expect(persisted_social.get("households", []).size() == 1 and persisted_social.get("relationships", []).size() == 2, "Atomic social save must preserve the household and both parent-child relationships."):
		_finish([male.actor, female.actor, child_actor])

	if not _expect(household_service.call("move_household", &"household_01", &"district_b"), "A household move must coordinate population region migration."):
		_finish([male.actor, female.actor, child_actor])
	if not _expect(population.get_member_record(male.identity.entity_id).get("region_id") == &"district_b" and population.get_member_record(female.identity.entity_id).get("region_id") == &"district_b" and population.get_member_record(child_identity.entity_id).get("region_id") == &"district_b", "Every household resident must move in population records together."):
		_finish([male.actor, female.actor, child_actor])
	if not _expect(male.identity.owner_region_id == &"district_b" and female.identity.owner_region_id == &"district_b" and child_identity.owner_region_id == &"district_b", "Active resident identity region ownership must follow the household move."):
		_finish([male.actor, female.actor, child_actor])
		return

	var male_record_before_unload: Dictionary = population.get_member_record(male.identity.entity_id)
	if not _expect(registry.call("unregister_entity", male.identity.entity_id), "Unloading a region actor must unregister its active entity instance."):
		_finish([male.actor, female.actor, child_actor])
		return
	if not _expect(population.get_population_count(&"district_b") == 3 and population.get_member_record(male.identity.entity_id).get("traits", {}).get("strength") == 0.8, "Region unload must preserve the resident's population record and not erase the population."):
		_finish([male.actor, female.actor, child_actor])
		return
	population.call("_process", 60.0)
	var autosaved_population: Dictionary = root.get_node("SaveService").call("load_population_snapshot")
	if not _expect(autosaved_population.get("members", []).size() == 3, "A dirty population must autosave after its bounded interval, including dormant residents."):
		_finish([male.actor, female.actor, child_actor])
		return
	root.remove_child(male.actor)
	male.actor.queue_free()
	var replacement_actor := CharacterBody3D.new()
	root.add_child(replacement_actor)
	if not _expect(registry.call("register_entity", male.identity, _make_definition(), replacement_actor), "A returning resident actor must be able to reclaim its stable entity identity."):
		_finish([female.actor, child_actor, replacement_actor])
		return
	var replacement_definition = _make_definition()
	if not _expect(population.register_member(male.identity, replacement_definition, replacement_actor, profile, &"district_b", 0.0, &"male", &"household_01", {}), "A returning resident must reattach to its dormant population record."):
		_finish([female.actor, child_actor, replacement_actor])
		return
	male.actor = replacement_actor
	if not _expect(is_equal_approx(float(population.get_member_record(male.identity.entity_id).get("age_days", -1.0)), float(male_record_before_unload.get("age_days", -2.0))) and is_equal_approx(float(population.get_member_record(male.identity.entity_id).get("traits", {}).get("strength", -1.0)), 0.8), "Reactivated resident must retain age and inherited identity traits."):
		_finish([male.actor, female.actor, child_actor])

	if not _expect(population.retire_member(child_identity.entity_id), "Permanent resident retirement must be distinct from temporary region unload."):
		_finish([male.actor, female.actor, child_actor])
	if not _expect(relationship_service.call("get_relationship_count") == 0 and household_service.call("get_household_for_member", child_identity.entity_id).is_empty(), "Permanent retirement must remove social links and household membership without affecting other residents."):
		_finish([male.actor, female.actor, child_actor])
		return

	print("PASS: bounded regional population, age/cooldown progression, reproduction eligibility, gestation events, inherited traits and offspring registration.")
	_finish([male.actor, female.actor, child_actor], 0)

func _create_member(entity_id: String, sex: StringName, age_days: float, traits: Dictionary, profile: Resource, registry: Node, population: Node) -> Dictionary:
	var actor := CharacterBody3D.new()
	root.add_child(actor)
	var identity = IdentityScript.new()
	identity.entity_id = StringName(entity_id)
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	identity.owner_region_id = &"district_a"
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	if not bool(registry.call("register_entity", identity, definition, actor)):
		actor.queue_free()
		return {}
	if not bool(population.call("register_member", identity, definition, actor, profile, &"district_a", age_days, sex, &"household_01", traits)):
		registry.call("unregister_entity", identity.entity_id)
		actor.queue_free()
		return {}
	return {"actor": actor, "identity": identity}

func _finish(actors: Array, exit_code: int = 1) -> void:
	var registry := root.get_node("EntityRegistryService")
	for actor in actors:
		if is_instance_valid(actor):
			for entity_id in registry.call("get_registered_ids"):
				if registry.call("get_entity", entity_id) == actor:
					registry.call("unregister_entity", entity_id)
				actor.queue_free()
	await process_frame
	_clear_save_files()
	quit(exit_code)

func _make_definition() -> Resource:
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	return definition

func _clear_save_files() -> void:
	for path in [SaveScript.SAVE_PATH, SaveScript.TEMP_PATH, SaveScript.BACKUP_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("POPULATION ENGINE TEST FAILURE: " + message)
	return false
