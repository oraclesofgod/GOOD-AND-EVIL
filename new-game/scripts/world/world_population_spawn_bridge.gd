extends Node
class_name WorldPopulationSpawnBridge
## Converts due population births into actors only through explicitly approved scene catalog entries.
## Missing assets and failed spawns leave the pending birth intact for a later retry.

signal offspring_spawned(offspring_id: StringName, actor: Node)
signal offspring_spawn_deferred(offspring_id: StringName, reason: String)

@export var world_parent_path: NodePath
@export var scene_catalog: WorldActorSceneCatalog

var _population: Node
var _coordinator: WorldSpawnCoordinator
var _world_parent: Node3D
var _in_flight: Dictionary = {}

func _ready() -> void:
	_population = get_node_or_null("/root/PopulationService")
	_coordinator = WorldSpawnCoordinator.new()
	add_child(_coordinator)
	_world_parent = get_node_or_null(world_parent_path) as Node3D if not world_parent_path.is_empty() else get_parent() as Node3D
	if _population == null:
		push_warning("World population spawn bridge requires PopulationService.")
		return
	if not _population.is_connected("offspring_ready", Callable(self, "_on_offspring_ready")):
		_population.connect("offspring_ready", Callable(self, "_on_offspring_ready"))
	_retry_due_births()

func _exit_tree() -> void:
	if _population != null and _population.is_connected("offspring_ready", Callable(self, "_on_offspring_ready")):
		_population.disconnect("offspring_ready", Callable(self, "_on_offspring_ready"))

func retry_due_births() -> int:
	if _population == null or _world_parent == null or scene_catalog == null:
		return 0
	var spawned := 0
	for record in _population.call("get_due_pending_birth_records"):
		if _try_spawn_birth(record):
			spawned += 1
	return spawned

func _retry_due_births() -> void:
	call_deferred("retry_due_births")

func _on_offspring_ready(record: Dictionary) -> void:
	_try_spawn_birth(record)

func _try_spawn_birth(record: Dictionary) -> bool:
	var offspring_id := StringName(record.get("offspring_id", ""))
	if offspring_id.is_empty() or _in_flight.has(offspring_id):
		return false
	if _population == null or _coordinator == null or _world_parent == null or scene_catalog == null:
		offspring_spawn_deferred.emit(offspring_id, "World parent or approved scene catalog is not ready.")
		return false
	var profile := record.get("profile") as PopulationProfile
	if profile == null:
		offspring_spawn_deferred.emit(offspring_id, "Pending birth has no valid population profile.")
		return false
	var scene_definition := scene_catalog.resolve(profile.profile_id)
	if scene_definition == null:
		offspring_spawn_deferred.emit(offspring_id, "No approved authored actor scene is registered for profile %s." % profile.profile_id)
		return false
	var config := {
		"entity_id": offspring_id,
		"region_id": StringName(record.get("region_id", &"")),
		"identity": scene_definition.identity_template,
		"definition": scene_definition.entity_definition,
		"population_profile": scene_definition.population_profile,
		"behaviour_profile": scene_definition.resolve_behaviour_profile(),
		"species": scene_definition.species_definition,
		"context_tags": scene_definition.context_tags.duplicate(),
		"age_days": 0.0,
		"sex": StringName(record.get("sex", &"none")),
		"household_id": StringName(record.get("household_id", &"")),
		"inherited_traits": record.get("inherited_traits", {}).duplicate(true),
		"position": Vector3.ZERO,
		"defer_population_registration": true
	}
	_in_flight[offspring_id] = true
	var result: Dictionary = _coordinator.spawn_actor(_world_parent, scene_definition.actor_scene, config)
	if not bool(result.get("ok", false)):
		_in_flight.erase(offspring_id)
		offspring_spawn_deferred.emit(offspring_id, str(result.get("error", "Actor spawn failed.")))
		return false
	var actor := result.get("actor") as Node
	var identity := result.get("identity") as EntityIdentity
	var runtime := result.get("runtime") as Node
	var completed := bool(_population.call("complete_birth", offspring_id, identity, scene_definition.entity_definition, actor, StringName(record.get("sex", &"none"))))
	if not completed:
		_world_parent.remove_child(actor)
		actor.queue_free()
		_in_flight.erase(offspring_id)
		offspring_spawn_deferred.emit(offspring_id, "Population service rejected birth completion; actor spawn was rolled back.")
		return false
	if runtime != null and runtime.has_method("adopt_population_registration"):
		runtime.call("adopt_population_registration")
	_in_flight.erase(offspring_id)
	offspring_spawned.emit(offspring_id, actor)
	return true
