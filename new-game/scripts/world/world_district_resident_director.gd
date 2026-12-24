extends Node
class_name WorldDistrictResidentDirector
## Creates a bounded set of district residents from explicitly approved actor-scene definitions.
## No scene catalog or spawn slots means no residents are fabricated.

signal resident_spawned(entity_id: StringName, actor: Node)
signal resident_spawn_deferred(entity_id: StringName, reason: String)
signal population_plan_rejected(reason: String)

@export var world_parent_path: NodePath
@export var scene_catalog: WorldActorSceneCatalog
@export var region_id: StringName = &""
@export_range(0, 64, 1) var max_active_residents := 8
@export var spawn_slots: PackedVector3Array = PackedVector3Array()
@export var auto_populate_on_ready := true

var _world_parent: Node3D
var _coordinator: WorldSpawnCoordinator
var _spawned_by_id: Dictionary = {}
var _attempted_ids: Dictionary = {}

func _ready() -> void:
	_world_parent = get_node_or_null(world_parent_path) as Node3D if not world_parent_path.is_empty() else get_parent() as Node3D
	_coordinator = WorldSpawnCoordinator.new()
	_coordinator.name = "ResidentSpawnCoordinator"
	add_child(_coordinator)
	if auto_populate_on_ready:
		call_deferred("populate_district")


func populate_district() -> int:
	if _world_parent == null or not is_instance_valid(_world_parent):
		population_plan_rejected.emit("A valid district WorldActors parent is required.")
		return 0
	if region_id.is_empty():
		population_plan_rejected.emit("A stable district region_id is required.")
		return 0
	if scene_catalog == null:
		population_plan_rejected.emit("No approved actor-scene catalog is assigned; district population remains empty.")
		return 0
	if not scene_catalog.validation_errors().is_empty():
		population_plan_rejected.emit("Actor-scene catalog failed validation; no residents were spawned.")
		return 0
	if spawn_slots.is_empty() or max_active_residents <= 0:
		return 0

	var definitions: Array[WorldActorSceneDefinition] = []
	for definition in scene_catalog.definitions:
		if definition != null:
			definitions.append(definition)
	definitions.sort_custom(func(a: WorldActorSceneDefinition, b: WorldActorSceneDefinition) -> bool:
		return String(a.population_profile.profile_id) < String(b.population_profile.profile_id)
	)
	if definitions.is_empty():
		population_plan_rejected.emit("Approved actor-scene catalog contains no resident definitions.")
		return 0

	var active_limit := mini(max_active_residents, spawn_slots.size())
	var spawned_count := 0
	for slot_index in range(active_limit):
		var definition := definitions[posmod(slot_index, definitions.size())]
		var entity_id := _make_entity_id(slot_index, definition.population_profile.profile_id)
		if _spawned_by_id.has(entity_id) or _attempted_ids.has(entity_id):
			continue
		_attempted_ids[entity_id] = true
		var config := {
			"entity_id": entity_id,
			"region_id": region_id,
			"identity": definition.identity_template,
			"definition": definition.entity_definition,
			"population_profile": definition.population_profile,
			"behaviour_profile": definition.resolve_behaviour_profile(),
			"species": definition.species_definition,
			"context_tags": definition.resolve_context_tags(),
			"age_days": 0.0,
			"sex": &"none",
			"household_id": &"",
			"inherited_traits": {},
			"position": spawn_slots[slot_index],
			"defer_population_registration": false
		}
		var result: Dictionary = _coordinator.spawn_actor(_world_parent, definition.actor_scene, config)
		if not bool(result.get("ok", false)):
			_attempted_ids.erase(entity_id)
			resident_spawn_deferred.emit(entity_id, str(result.get("error", "Resident spawn failed.")))
			continue
		var actor := result.get("actor") as Node
		_spawned_by_id[entity_id] = actor
		resident_spawned.emit(entity_id, actor)
		spawned_count += 1
	return spawned_count


func get_resident_count() -> int:
	var count := 0
	for entity_id in _spawned_by_id.keys():
		var actor: Variant = _spawned_by_id[entity_id]
		if is_instance_valid(actor):
			count += 1
	return count


func _make_entity_id(slot_index: int, profile_id: StringName) -> StringName:
	return StringName("%s_resident_%02d_%s" % [region_id, slot_index + 1, String(profile_id)])
