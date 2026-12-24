extends Node
class_name WorldSpawnCoordinator
## Instantiates authored living-entity scenes and binds their reusable runtime components.
## It coordinates identity, registration and rollback; it does not fabricate assets or behaviour profiles.

signal actor_spawned(entity_id: StringName, actor: Node, entity_kind: StringName)
signal actor_spawn_failed(entity_id: StringName, reason: String)

func spawn_actor(parent: Node3D, actor_scene: PackedScene, config: Dictionary) -> Dictionary:
	var entity_id := StringName(config.get("entity_id", ""))
	var region_id := StringName(config.get("region_id", ""))
	if parent == null or not is_instance_valid(parent):
		return _failure(entity_id, "A valid world parent is required.")
	if actor_scene == null or region_id.is_empty() or entity_id.is_empty():
		return _failure(entity_id, "An authored actor scene, stable entity ID and region ID are required.")
	var registry := get_node_or_null("/root/EntityRegistryService")
	if registry == null or registry.call("get_entity", entity_id) != null:
		return _failure(entity_id, "Entity registry is unavailable or the entity ID is already active.")
	var actor := actor_scene.instantiate()
	if actor == null or not actor is Node3D:
		if actor != null:
			actor.free()
		return _failure(entity_id, "Actor scene root must instantiate as Node3D.")
	var runtimes: Array[Node] = []
	_collect_life_runtimes(actor, runtimes)
	if runtimes.size() != 1:
		actor.free()
		return _failure(entity_id, "Actor scene must contain exactly one supported life runtime.")
	var identity_template := config.get("identity") as EntityIdentity
	var definition := config.get("definition") as EntityDefinition
	if identity_template == null or definition == null:
		actor.free()
		return _failure(entity_id, "Entity identity and definition resources are required.")
	var identity := identity_template.duplicate(true) as EntityIdentity
	if identity == null:
		actor.free()
		return _failure(entity_id, "Entity identity could not be duplicated.")
	identity.entity_id = entity_id
	identity.owner_region_id = region_id
	if not identity.is_valid() or not definition.is_valid() or identity.definition_id != definition.definition_id or identity.entity_kind != definition.entity_kind:
		actor.free()
		return _failure(entity_id, "Identity and entity definition are invalid or inconsistent.")
	var runtime := runtimes[0]
	runtime.set("identity", identity)
	runtime.set("definition", definition)
	var population_profile := config.get("population_profile") as PopulationProfile
	if runtime is NPCLifeRuntime:
		var behaviour_profile := config.get("behaviour_profile") as NPCBehaviourProfile
		if behaviour_profile == null or identity.entity_kind != &"human":
			actor.free()
			return _failure(entity_id, "NPC actors require a human identity and valid behaviour profile.")
		var npc_context_tags: Variant = config.get("context_tags", PackedStringArray())
		if not npc_context_tags is PackedStringArray:
			actor.free()
			return _failure(entity_id, "NPC context tags must be a PackedStringArray.")
		runtime.set("behaviour_profile", behaviour_profile)
		runtime.set("context_tags", npc_context_tags)
	elif runtime is SpeciesLifeRuntime:
		var species := config.get("species") as SpeciesDefinition
		if species == null or identity.entity_kind != &"animal":
			actor.free()
			return _failure(entity_id, "Animal actors require an animal identity and valid species definition.")
		runtime.set("species", species)
	else:
		actor.free()
		return _failure(entity_id, "Unsupported actor life runtime.")
	if population_profile != null:
		if not population_profile.is_valid() or population_profile.entity_kind != identity.entity_kind or population_profile.species_id != definition.species_id:
			actor.free()
			return _failure(entity_id, "Population profile does not match the actor definition.")
		var age_days_value: Variant = config.get("age_days", 0.0)
		var inherited_traits_value: Variant = config.get("inherited_traits", {})
		if (typeof(age_days_value) != TYPE_FLOAT and typeof(age_days_value) != TYPE_INT) or not is_finite(float(age_days_value)) or float(age_days_value) < 0.0 or not inherited_traits_value is Dictionary:
			actor.free()
			return _failure(entity_id, "Population age or inherited traits are invalid.")
		runtime.set("population_profile", population_profile)
		runtime.set("population_region_id", region_id)
		runtime.set("population_age_days", float(age_days_value))
		runtime.set("population_sex", StringName(config.get("sex", &"none")))
		runtime.set("household_id", StringName(config.get("household_id", &"")))
		runtime.set("inherited_traits", inherited_traits_value.duplicate(true))
		runtime.set("defer_population_registration", bool(config.get("defer_population_registration", false)))
	else:
		runtime.set("population_profile", null)
	var position_value: Variant = config.get("position", Vector3.ZERO)
	if not position_value is Vector3:
		actor.free()
		return _failure(entity_id, "Spawn position must be a Vector3.")
	actor.position = position_value
	parent.add_child(actor)
	var registered_actor: Node = registry.call("get_entity", entity_id) as Node
	var population_service := get_node_or_null("/root/PopulationService")
	var defer_population_registration := bool(config.get("defer_population_registration", false))
	var population_registered: bool = population_profile == null or defer_population_registration
	if population_profile != null and not defer_population_registration and population_service != null:
		var population_record: Dictionary = population_service.call("get_member_record", entity_id)
		population_registered = not population_record.is_empty()
	if registered_actor != actor or not population_registered:
		parent.remove_child(actor)
		actor.free()
		return _failure(entity_id, "Actor runtime failed entity or population registration; spawn was rolled back.")
	actor_spawned.emit(entity_id, actor, identity.entity_kind)
	return {"ok": true, "actor": actor, "identity": identity, "runtime": runtime, "error": ""}

func _collect_life_runtimes(node: Node, output: Array[Node]) -> void:
	for child in node.get_children():
		if child is NPCLifeRuntime or child is SpeciesLifeRuntime:
			output.append(child)
		_collect_life_runtimes(child, output)

func _failure(entity_id: StringName, reason: String) -> Dictionary:
	actor_spawn_failed.emit(entity_id, reason)
	return {"ok": false, "actor": null, "identity": null, "error": reason}
