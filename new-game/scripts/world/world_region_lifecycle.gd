extends Node
class_name WorldRegionLifecycle
## Bounded activation and unloading of population actors for a streamed region.
## Population records remain authoritative while actor scenes are dormant.

signal region_activation_completed(region_id: StringName, spawned: int, deferred: int)
signal region_unload_completed(region_id: StringName, unloaded: int, deferred: int)

@export var world_parent: Node3D
@export var scene_catalog: WorldActorSceneCatalog
@export_range(1, 256, 1) var max_actors_per_batch := 32

var _coordinator: WorldSpawnCoordinator
var _operation_queue: Array[Dictionary] = []
var _queued_operation_keys: Dictionary = {}
const MAX_QUEUED_REGION_OPERATIONS := 64

func _ready() -> void:
	_coordinator = WorldSpawnCoordinator.new()
	add_child(_coordinator)

func _process(_delta: float) -> void:
	if _operation_queue.is_empty():
		return
	var operation: Dictionary = _operation_queue.pop_front()
	var region_id := StringName(operation.get("region_id", &""))
	var operation_type := StringName(operation.get("type", &""))
	var key := _operation_key(operation_type, region_id)
	var result: Dictionary
	if operation_type == &"activate":
		result = activate_region(region_id, max_actors_per_batch)
	elif operation_type == &"unload":
		result = unload_region(region_id, max_actors_per_batch)
	else:
		_queued_operation_keys.erase(key)
		return
	var progressed := int(result.get("spawned", 0)) + int(result.get("unloaded", 0))
	if int(result.get("remaining", 0)) > 0 and progressed > 0:
		_operation_queue.append(operation)
	else:
		_queued_operation_keys.erase(key)

func request_region_activation(region_id: StringName) -> bool:
	return _queue_region_operation(&"activate", region_id)

func request_region_unload(region_id: StringName) -> bool:
	return _queue_region_operation(&"unload", region_id)

func cancel_region_operation(operation_type: StringName, region_id: StringName) -> bool:
	var key := _operation_key(operation_type, region_id)
	if not _queued_operation_keys.has(key):
		return false
	_queued_operation_keys.erase(key)
	for index in range(_operation_queue.size() - 1, -1, -1):
		var operation: Dictionary = _operation_queue[index]
		if _operation_key(StringName(operation.get("type", &"")), StringName(operation.get("region_id", &""))) == key:
			_operation_queue.remove_at(index)
	return true

func get_queued_region_operation_count() -> int:
	return _operation_queue.size()

func _queue_region_operation(operation_type: StringName, region_id: StringName) -> bool:
	if operation_type not in [&"activate", &"unload"] or region_id.is_empty():
		return false
	var key := _operation_key(operation_type, region_id)
	var opposite_type: StringName = &"unload" if operation_type == &"activate" else &"activate"
	if _queued_operation_keys.has(_operation_key(opposite_type, region_id)):
		return false
	if _queued_operation_keys.has(key):
		return false
	if _operation_queue.size() >= MAX_QUEUED_REGION_OPERATIONS:
		return false
	_queued_operation_keys[key] = true
	_operation_queue.append({"type": operation_type, "region_id": region_id})
	return true

func _operation_key(operation_type: StringName, region_id: StringName) -> String:
	return "%s:%s" % [operation_type, region_id]

func activate_region(region_id: StringName, batch_limit: int = -1) -> Dictionary:
	if region_id.is_empty() or world_parent == null or not is_instance_valid(world_parent) or scene_catalog == null:
		return {"spawned": 0, "deferred": 0, "remaining": 0, "error": "Region, world parent and approved scene catalog are required."}
	var catalog_errors := scene_catalog.validation_errors()
	if not catalog_errors.is_empty():
		return {"spawned": 0, "deferred": 0, "remaining": 0, "error": "; ".join(catalog_errors)}
	var population := get_node_or_null("/root/PopulationService")
	if population == null:
		return {"spawned": 0, "deferred": 0, "remaining": 0, "error": "PopulationService is unavailable."}
	var limit := maxi(1, batch_limit if batch_limit > 0 else max_actors_per_batch)
	var records: Array[Dictionary] = population.call("get_dormant_member_records", region_id, limit)
	var spawned := 0
	var deferred := 0
	for record in records:
		var profile := record.get("profile") as PopulationProfile
		var definition: WorldActorSceneDefinition = scene_catalog.resolve(profile.profile_id) if profile != null else null
		if definition == null:
			deferred += 1
			continue
		var saved_position: Variant = record.get("world_position", Vector3.ZERO)
		if not saved_position is Vector3:
			saved_position = Vector3.ZERO
		var config := {
			"entity_id": StringName(record.get("entity_id", &"")),
			"region_id": region_id,
			"identity": definition.identity_template,
			"definition": definition.entity_definition,
			"population_profile": definition.population_profile,
			"behaviour_profile": definition.resolve_behaviour_profile(),
			"species": definition.species_definition,
			"context_tags": definition.context_tags.duplicate(),
			"age_days": float(record.get("age_days", 0.0)),
			"sex": StringName(record.get("sex", &"none")),
			"household_id": StringName(record.get("household_id", &"")),
			"inherited_traits": record.get("traits", {}).duplicate(true),
			"position": saved_position
		}
		var result: Dictionary = _coordinator.spawn_actor(world_parent, definition.actor_scene, config)
		if bool(result.get("ok", false)):
			spawned += 1
		else:
			deferred += 1
	var remaining_records: Array[Dictionary] = population.call("get_dormant_member_records", region_id, 10000)
	var remaining := remaining_records.size()
	region_activation_completed.emit(region_id, spawned, deferred)
	return {"spawned": spawned, "deferred": deferred, "remaining": remaining, "error": ""}

func unload_region(region_id: StringName, batch_limit: int = -1) -> Dictionary:
	if region_id.is_empty():
		return {"unloaded": 0, "deferred": 0, "remaining": 0, "error": "A valid region ID is required."}
	var registry := get_node_or_null("/root/EntityRegistryService")
	var population := get_node_or_null("/root/PopulationService")
	if registry == null or population == null:
		return {"unloaded": 0, "deferred": 0, "remaining": 0, "error": "EntityRegistryService and PopulationService are required."}
	var limit := maxi(1, batch_limit if batch_limit > 0 else max_actors_per_batch)
	var ids: Array[StringName] = registry.call("get_registered_ids")
	var unloaded := 0
	var deferred := 0
	var remaining := 0
	for entity_id in ids:
		var actor := registry.call("get_entity", entity_id) as Node
		if actor == null:
			continue
		var runtime := _find_life_runtime(actor)
		if runtime == null:
			continue
		var identity := runtime.get("identity") as EntityIdentity
		if identity == null or identity.owner_region_id != region_id:
			continue
		if population.call("get_member_record", entity_id).is_empty():
			continue
		if unloaded >= limit:
			remaining += 1
			continue
		if runtime is NPCLifeRuntime and not runtime.save_life_state():
			deferred += 1
			remaining += 1
			continue
		if not bool(population.call("unload_member", entity_id)):
			deferred += 1
			remaining += 1
			continue
		var parent := actor.get_parent()
		if parent != null:
			parent.remove_child(actor)
		actor.free()
		unloaded += 1
	var snapshot_saved := true
	if unloaded > 0:
		snapshot_saved = bool(population.call("save_population_snapshot"))
	region_unload_completed.emit(region_id, unloaded, deferred)
	return {"unloaded": unloaded, "deferred": deferred, "remaining": remaining, "snapshot_saved": snapshot_saved, "error": ""}

func _find_life_runtime(node: Node) -> Node:
	for child in node.get_children():
		if child is NPCLifeRuntime or child is SpeciesLifeRuntime:
			return child
		var nested := _find_life_runtime(child)
		if nested != null:
			return nested
	return null
