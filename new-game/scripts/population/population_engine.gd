extends Node
class_name PopulationEngine
## Bounded population lifecycle and reproduction coordinator.
## World/Spawn creates actual actors after offspring_ready; this engine never fabricates assets.

signal member_registered(entity_id: StringName, region_id: StringName, life_stage: StringName)
signal member_unregistered(entity_id: StringName)
signal member_retired(entity_id: StringName)
signal life_stage_changed(entity_id: StringName, previous_stage: StringName, next_stage: StringName)
signal reproduction_scheduled(offspring_id: StringName, parent_ids: PackedStringArray, due_world_time_seconds: float)
signal offspring_ready(record: Dictionary)

const SECONDS_PER_GAME_DAY := 86400.0
const MAX_TRACKED_MEMBERS := 10000
const MAX_PENDING_BIRTHS := 512
const POPULATION_AUTOSAVE_INTERVAL_SECONDS := 60.0

var _members: Dictionary = {}
var _pending_births: Dictionary = {}
var _birth_counts_by_day: Dictionary = {}
var _restored_members: Dictionary = {}
var _snapshot_saved_world_time := 0.0
var _snapshot_dirty := false
var _autosave_elapsed_seconds := 0.0

func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0 or (_members.is_empty() and not _snapshot_dirty):
		return
	_autosave_elapsed_seconds += delta
	if _autosave_elapsed_seconds < POPULATION_AUTOSAVE_INTERVAL_SECONDS:
		return
	_refresh_active_member_positions()
	if _snapshot_dirty:
		save_population_snapshot()
	else:
		_autosave_elapsed_seconds = 0.0

func _refresh_active_member_positions() -> void:
	for entity_id in _members:
		var member: Dictionary = _members[entity_id]
		var actor_ref: WeakRef = member.get("actor_ref") as WeakRef
		if actor_ref == null:
			continue
		var actor: Object = actor_ref.get_ref()
		if not is_instance_valid(actor) or not actor is Node3D:
			continue
		var next_position: Vector3 = actor.position
		var previous_position: Vector3 = member.get("world_position", Vector3.ZERO)
		if previous_position.distance_squared_to(next_position) > 0.0001:
			member["world_position"] = next_position
			_snapshot_dirty = true

func _ready() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	var registry := get_node_or_null("/root/EntityRegistryService")
	if clock != null:
		clock.connect("time_advanced", Callable(self, "_on_time_advanced"))
	if registry != null:
		registry.connect("entity_unregistered", Callable(self, "_on_entity_unregistered"))
	call_deferred("_restore_population_snapshot")

func _exit_tree() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	var registry := get_node_or_null("/root/EntityRegistryService")
	if clock != null and clock.is_connected("time_advanced", Callable(self, "_on_time_advanced")):
		clock.disconnect("time_advanced", Callable(self, "_on_time_advanced"))
	if registry != null and registry.is_connected("entity_unregistered", Callable(self, "_on_entity_unregistered")):
		registry.disconnect("entity_unregistered", Callable(self, "_on_entity_unregistered"))

func register_member(
	identity: EntityIdentity,
	definition: EntityDefinition,
	actor: Node,
	profile: PopulationProfile,
	region_id: StringName,
	age_days: float = 0.0,
	sex: StringName = &"none",
	household_id: StringName = &"",
	traits: Dictionary = {},
	parent_ids: PackedStringArray = PackedStringArray()
) -> bool:
	if identity == null or definition == null or profile == null or not is_instance_valid(actor):
		return false
	if not identity.is_valid() or not definition.is_valid() or not profile.is_valid():
		return false
	if identity.entity_kind != profile.entity_kind or definition.entity_kind != profile.entity_kind:
		return false
	if definition.species_id != profile.species_id or identity.definition_id != definition.definition_id:
		return false
	if region_id.is_empty() or (not identity.owner_region_id.is_empty() and identity.owner_region_id != region_id):
		return false
	if not is_finite(age_days) or age_days < 0.0:
		return false
	if sex not in [&"male", &"female", &"none"]:
		return false
	if not _are_traits_valid(traits):
		return false
	if _members.has(identity.entity_id):
		return false
	var tracked_member_count := _members.size() + _restored_members.size()
	if _restored_members.has(identity.entity_id):
		tracked_member_count -= 1
	if tracked_member_count >= MAX_TRACKED_MEMBERS:
		return false
	var registry := get_node_or_null("/root/EntityRegistryService")
	if registry == null or registry.call("get_entity", identity.entity_id) != actor:
		return false
	var population_count := get_population_count(region_id)
	if _restored_members.has(identity.entity_id):
		population_count -= 1
	if population_count >= profile.max_population_per_region:
		return false
	var restored: Dictionary = _apply_restored_member(identity, definition, profile)
	if not restored.is_empty():
		age_days = float(restored["age_days"])
		sex = StringName(restored["sex"])
		household_id = StringName(restored["household_id"])
		traits = restored["traits"]
		profile = restored.get("profile", profile) as PopulationProfile
	var clock := get_node_or_null("/root/TimeEngine")
	var current_world_time := float(clock.get("world_time_seconds")) if clock != null else 0.0
	var stage := _get_life_stage(profile, age_days)
	_members[identity.entity_id] = {
		"entity_id": identity.entity_id,
		"entity_kind": identity.entity_kind,
		"species_id": definition.species_id,
		"region_id": region_id,
		"age_days": age_days,
		"saved_world_time_seconds": current_world_time,
		"world_position": actor.position if actor is Node3D else Vector3.ZERO,
		"sex": sex,
		"household_id": household_id,
		"parent_ids": restored.get("parent_ids", parent_ids).duplicate(),
		"reproduction_cooldown_days": float(restored.get("reproduction_cooldown_days", 0.0)),
		"life_stage": stage,
		"traits": traits.duplicate(true),
		"profile": profile,
		"actor_ref": weakref(actor),
		"identity": identity
	}
	_snapshot_dirty = true
	member_registered.emit(identity.entity_id, region_id, stage)
	return true

func create_population_snapshot() -> Dictionary:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock == null:
		return {}
	var snapshot_members: Array[Dictionary] = []
	for entity_id in _members:
		var active_record := _serialize_member_record(StringName(entity_id), _members[entity_id])
		if active_record.is_empty():
			return {}
		snapshot_members.append(active_record)
	for entity_id in _restored_members:
		var dormant_record := _serialize_member_record(StringName(entity_id), _restored_members[entity_id])
		if dormant_record.is_empty():
			return {}
		snapshot_members.append(dormant_record)
	snapshot_members.sort_custom(func(a: Dictionary, b: Dictionary): return str(a["entity_id"]) < str(b["entity_id"]))
	var snapshot_pending: Array[Dictionary] = []
	for offspring_id in _pending_births:
		var pending: Dictionary = _pending_births[offspring_id]
		var profile := pending["profile"] as PopulationProfile
		if profile == null or profile.resource_path.is_empty():
			return {}
		snapshot_pending.append({
			"offspring_id": str(offspring_id),
			"region_id": str(pending["region_id"]),
			"species_id": str(pending["species_id"]),
			"profile_path": profile.resource_path,
			"parent_ids": pending["parent_ids"].duplicate(),
			"household_id": str(pending["household_id"]),
			"sex": str(pending.get("sex", &"none")),
			"inherited_traits": pending["inherited_traits"].duplicate(true),
			"due_world_time_seconds": float(pending["due_world_time_seconds"]),
			"ready_emitted": false
		})
	var birth_counts := {}
	for day in _birth_counts_by_day:
		birth_counts[str(day)] = int(_birth_counts_by_day[day])
	return {
		"schema_version": 1,
		"saved_world_time_seconds": float(clock.get("world_time_seconds")),
		"members": snapshot_members,
		"pending_births": snapshot_pending,
		"birth_counts_by_day": birth_counts
	}

func _serialize_member_record(entity_id: StringName, member: Dictionary) -> Dictionary:
	var profile := member.get("profile") as PopulationProfile
	if profile == null or profile.resource_path.is_empty():
		return {}
	var saved_position: Vector3 = member.get("world_position", Vector3.ZERO)
	var actor_ref: WeakRef = member.get("actor_ref") as WeakRef
	if actor_ref != null:
		var actor: Object = actor_ref.get_ref()
		if is_instance_valid(actor) and actor is Node3D:
			saved_position = actor.position
	return {
		"entity_id": str(entity_id),
		"entity_kind": str(member["entity_kind"]),
		"species_id": str(member["species_id"]),
		"region_id": str(member["region_id"]),
		"age_days": float(member["age_days"]),
		"saved_world_time_seconds": float(member.get("saved_world_time_seconds", 0.0)),
		"world_position": saved_position,
		"sex": str(member["sex"]),
		"household_id": str(member["household_id"]),
		"parent_ids": member["parent_ids"].duplicate(),
		"reproduction_cooldown_days": float(member["reproduction_cooldown_days"]),
		"life_stage": str(member["life_stage"]),
		"traits": member["traits"].duplicate(true),
		"profile_path": profile.resource_path
	}

func save_population_snapshot() -> bool:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("save_population_snapshot"):
		return false
	var snapshot := create_population_snapshot()
	if snapshot.is_empty():
		return false
	var saved := bool(save_service.call("save_population_snapshot", snapshot))
	if saved:
		_snapshot_dirty = false
		_autosave_elapsed_seconds = 0.0
	return saved

func _restore_population_snapshot() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	var clock := get_node_or_null("/root/TimeEngine")
	if save_service == null or clock == null or not save_service.has_method("load_population_snapshot"):
		return
	var snapshot: Dictionary = save_service.call("load_population_snapshot")
	if snapshot.is_empty():
		return
	_snapshot_saved_world_time = float(snapshot["saved_world_time_seconds"])
	for record in snapshot["members"]:
		var entity_id := StringName(record["entity_id"])
		var profile := load(str(record["profile_path"])) as PopulationProfile
		if profile == null or not profile.is_valid():
			push_warning("Population member %s has an unavailable profile; its saved record remains unapplied." % entity_id)
			continue
		var restored: Dictionary = record.duplicate(true)
		restored["profile"] = profile
		restored["world_position"] = record.get("world_position", Vector3.ZERO)
		if not restored["world_position"] is Vector3:
			restored["world_position"] = Vector3.ZERO
		restored["_identity"] = null
		_restored_members[entity_id] = restored
	for record in snapshot["pending_births"]:
		var offspring_id := StringName(record["offspring_id"])
		var profile := load(str(record["profile_path"])) as PopulationProfile
		if profile == null or not profile.is_valid():
			push_warning("Pending offspring %s has an unavailable profile; its saved record remains unapplied." % offspring_id)
			continue
		_pending_births[offspring_id] = {
			"offspring_id": offspring_id,
			"region_id": StringName(record["region_id"]),
			"species_id": StringName(record["species_id"]),
			"profile": profile,
			"parent_ids": record["parent_ids"].duplicate(),
			"household_id": StringName(record["household_id"]),
			"sex": StringName(record.get("sex", &"none")),
			"inherited_traits": record["inherited_traits"].duplicate(true),
			"due_world_time_seconds": float(record["due_world_time_seconds"]),
			"ready_emitted": bool(record["ready_emitted"])
		}
	for day in snapshot["birth_counts_by_day"]:
		_birth_counts_by_day[int(day)] = int(snapshot["birth_counts_by_day"][day])
	_prune_birth_history(int(floor(float(clock.get("world_time_seconds")) / SECONDS_PER_GAME_DAY)))

func _apply_restored_member(identity: EntityIdentity, definition: EntityDefinition, profile: PopulationProfile) -> Dictionary:
	if not _restored_members.has(identity.entity_id):
		return {}
	var saved: Dictionary = _restored_members[identity.entity_id]
	var saved_profile := saved["profile"] as PopulationProfile
	if saved["entity_kind"] != str(identity.entity_kind) or saved["species_id"] != str(definition.species_id) or saved["region_id"] != str(identity.owner_region_id) or saved_profile == null or saved_profile.profile_id != profile.profile_id:
		push_warning("Saved population identity/profile does not match spawned entity %s; saved data was not applied." % identity.entity_id)
		return {}
	profile = saved_profile
	var clock := get_node_or_null("/root/TimeEngine")
	var current_time := float(clock.get("world_time_seconds")) if clock != null else _snapshot_saved_world_time
	var saved_member_time := float(saved.get("saved_world_time_seconds", _snapshot_saved_world_time))
	var elapsed_days := maxf(current_time - saved_member_time, 0.0) / SECONDS_PER_GAME_DAY
	var restored := saved.duplicate(true)
	restored["_identity"] = identity
	restored["age_days"] = float(saved["age_days"]) + elapsed_days
	restored["reproduction_cooldown_days"] = maxf(float(saved["reproduction_cooldown_days"]) - elapsed_days, 0.0)
	_restored_members.erase(identity.entity_id)
	return restored

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_population_snapshot()

func unregister_member(entity_id: StringName, preserve_population_record: bool = true) -> bool:
	if not _members.has(entity_id):
		return false
	var member: Dictionary = _members[entity_id]
	_members.erase(entity_id)
	if preserve_population_record:
		var dormant: Dictionary = member.duplicate(true)
		dormant.erase("actor_ref")
		_restored_members[entity_id] = dormant
	_snapshot_dirty = true
	member_unregistered.emit(entity_id)
	return true

func retire_member(entity_id: StringName) -> bool:
	var existed := _members.has(entity_id) or _restored_members.has(entity_id)
	_members.erase(entity_id)
	_restored_members.erase(entity_id)
	if existed:
		_snapshot_dirty = true
		member_unregistered.emit(entity_id)
		member_retired.emit(entity_id)
	return existed

func move_members_to_region(entity_ids: Array[StringName], next_region_id: StringName) -> bool:
	if entity_ids.is_empty() or next_region_id.is_empty():
		return false
	var unique_ids := {}
	var moving: Array[Dictionary] = []
	for entity_id in entity_ids:
		if entity_id.is_empty() or unique_ids.has(entity_id):
			return false
		unique_ids[entity_id] = true
		var member: Dictionary = _members.get(entity_id, _restored_members.get(entity_id, {}))
		if member.is_empty() or not member.has("profile"):
			return false
		if member["region_id"] != next_region_id:
			moving.append(member)
	if moving.is_empty():
		return true
	var projected_population := get_population_count(next_region_id) + moving.size()
	for member in moving:
		var profile := member["profile"] as PopulationProfile
		if profile == null or not profile.is_valid() or projected_population > profile.max_population_per_region:
			return false
	for member in moving:
		member["region_id"] = next_region_id
		var identity := member.get("identity") as EntityIdentity
		if identity != null:
			identity.owner_region_id = next_region_id
	_snapshot_dirty = true
	return true

func get_dormant_member_records(region_id: StringName, limit: int = 128) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	if region_id.is_empty() or limit < 1:
		return records
	var ids: Array[StringName] = []
	for entity_id in _restored_members:
		var member: Dictionary = _restored_members[entity_id]
		if member.get("region_id", &"") == region_id:
			ids.append(StringName(entity_id))
	ids.sort()
	for entity_id in ids:
		if records.size() >= limit:
			break
		var member: Dictionary = _restored_members[entity_id]
		var record := member.duplicate(true)
		record.erase("actor_ref")
		records.append(record)
	return records

func unload_member(entity_id: StringName) -> bool:
	if not _members.has(entity_id):
		return false
	var member: Dictionary = _members[entity_id]
	var actor_ref: WeakRef = member.get("actor_ref") as WeakRef
	if actor_ref != null:
		var actor: Object = actor_ref.get_ref()
		if is_instance_valid(actor) and actor is Node3D:
			member["world_position"] = actor.global_position
	return unregister_member(entity_id, true)

func get_member_record(entity_id: StringName) -> Dictionary:
	var source: Dictionary = _members.get(entity_id, _restored_members.get(entity_id, {}))
	if source.is_empty():
		return {}
	var record: Dictionary = source.duplicate(true)
	record.erase("profile")
	record.erase("actor_ref")
	return record

func get_member_count() -> int:
	return _members.size() + _restored_members.size()

func get_population_count(region_id: StringName) -> int:
	var count := 0
	for member in _members.values():
		if member["region_id"] == region_id:
			count += 1
	for member in _restored_members.values():
		if member["region_id"] == region_id:
			count += 1
	for birth in _pending_births.values():
		if birth["region_id"] == region_id:
			count += 1
	return count

func get_due_pending_birth_records() -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	var clock := get_node_or_null("/root/TimeEngine")
	if clock == null:
		return records
	var current_time := float(clock.get("world_time_seconds"))
	if not is_finite(current_time):
		return records
	for offspring_id in _pending_births:
		var pending: Dictionary = _pending_births[offspring_id]
		if float(pending.get("due_world_time_seconds", INF)) <= current_time:
			var record := pending.duplicate(false)
			record["inherited_traits"] = pending.get("inherited_traits", {}).duplicate(true)
			record["parent_ids"] = pending.get("parent_ids", PackedStringArray()).duplicate()
			records.append(record)
	records.sort_custom(func(a: Dictionary, b: Dictionary): return str(a["offspring_id"]) < str(b["offspring_id"]))
	return records

func get_pending_birth_count(region_id: StringName = &"") -> int:
	var count := 0
	for birth in _pending_births.values():
		if region_id.is_empty() or birth["region_id"] == region_id:
			count += 1
	return count

func request_reproduction(
	parent_a_id: StringName,
	parent_b_id: StringName,
	offspring_id: StringName,
	inheritance_seed: int = 0
) -> bool:
	if parent_a_id.is_empty() or offspring_id.is_empty() or offspring_id == parent_a_id or offspring_id == parent_b_id:
		return false
	if _members.has(offspring_id) or _pending_births.has(offspring_id) or _pending_births.size() >= MAX_PENDING_BIRTHS:
		return false
	if not _members.has(parent_a_id):
		return false
	var parent_a: Dictionary = _members[parent_a_id]
	var profile := parent_a["profile"] as PopulationProfile
	if profile == null or not profile.is_valid() or profile.reproduction_mode == &"none":
		return false
	var parents: Array[Dictionary] = [parent_a]
	if profile.reproduction_mode == &"sexual":
		if parent_b_id.is_empty() or parent_b_id == parent_a_id or not _members.has(parent_b_id):
			return false
		var parent_b: Dictionary = _members[parent_b_id]
		var parent_b_profile := parent_b["profile"] as PopulationProfile
		if parent_b_profile == null or parent_b_profile.profile_id != profile.profile_id or parent_b["species_id"] != parent_a["species_id"] or parent_b["region_id"] != parent_a["region_id"]:
			return false
		if not ((parent_a["sex"] == &"male" and parent_b["sex"] == &"female") or (parent_a["sex"] == &"female" and parent_b["sex"] == &"male")):
			return false
		parents.append(parent_b)
	elif profile.reproduction_mode == &"asexual":
		if not parent_b_id.is_empty():
			return false
	else:
		return false
	for parent in parents:
		var age := float(parent["age_days"])
		if age < profile.minimum_reproductive_age_days or age > profile.maximum_reproductive_age_days:
			return false
		if float(parent["reproduction_cooldown_days"]) > 0.0:
			return false
	var region_id: StringName = parent_a["region_id"]
	if get_population_count(region_id) >= profile.max_population_per_region:
		return false
	var clock := get_node_or_null("/root/TimeEngine")
	if clock == null:
		return false
	var current_world_time := float(clock.get("world_time_seconds"))
	var current_day := int(floor(current_world_time / SECONDS_PER_GAME_DAY))
	var births_today := int(_birth_counts_by_day.get(current_day, 0))
	if births_today >= profile.max_births_per_game_day:
		return false
	var parent_ids := PackedStringArray([str(parent_a_id)])
	var parent_b_traits: Dictionary = {}
	var household_id: StringName = parent_a["household_id"]
	if parents.size() == 2:
		parent_ids.append(str(parent_b_id))
		parent_b_traits = parents[1]["traits"]
		if parents[1]["household_id"] != household_id:
			household_id = &""
	var inherited_traits := _inherit_traits(parent_a["traits"], parent_b_traits, inheritance_seed)
	var offspring_sex: StringName = &"none"
	if profile.reproduction_mode == &"sexual":
		offspring_sex = &"female" if _stable_hash("%s:%d:sex" % [offspring_id, inheritance_seed]) % 2 == 0 else &"male"
	var due_time := current_world_time + profile.gestation_days * SECONDS_PER_GAME_DAY
	_pending_births[offspring_id] = {
		"offspring_id": offspring_id,
		"region_id": region_id,
		"species_id": parent_a["species_id"],
		"profile": profile,
		"parent_ids": parent_ids,
		"household_id": household_id,
		"sex": offspring_sex,
		"inherited_traits": inherited_traits,
		"due_world_time_seconds": due_time,
		"ready_emitted": false
	}
	for parent in parents:
		parent["reproduction_cooldown_days"] = profile.reproduction_cooldown_days
	_birth_counts_by_day[current_day] = births_today + 1
	_snapshot_dirty = true
	_prune_birth_history(current_day)
	reproduction_scheduled.emit(offspring_id, parent_ids.duplicate(), due_time)
	return true

func complete_birth(
	offspring_id: StringName,
	identity: EntityIdentity,
	definition: EntityDefinition,
	actor: Node,
	sex: StringName = &"none"
) -> bool:
	if not _pending_births.has(offspring_id) or identity == null or identity.entity_id != offspring_id:
		return false
	var pending: Dictionary = _pending_births[offspring_id]
	_pending_births.erase(offspring_id)
	var success := register_member(
		identity,
		definition,
		actor,
		pending["profile"],
		pending["region_id"],
		0.0,
		sex,
		pending["household_id"],
		pending["inherited_traits"],
		pending["parent_ids"]
	)
	if not success:
		_pending_births[offspring_id] = pending
	return success

func _on_time_advanced(_previous: float, current: float, delta_game_seconds: float) -> void:
	if not is_finite(delta_game_seconds) or delta_game_seconds <= 0.0:
		return
	if _members.is_empty() and _restored_members.is_empty() and _pending_births.is_empty() and _birth_counts_by_day.is_empty():
		return
	_snapshot_dirty = true
	var delta_days := delta_game_seconds / SECONDS_PER_GAME_DAY
	var stale_ids: Array[StringName] = []
	for entity_id in _members:
		var member: Dictionary = _members[entity_id]
		var actor_ref: WeakRef = member["actor_ref"]
		if not is_instance_valid(actor_ref.get_ref()):
			stale_ids.append(entity_id)
			continue
		var profile := member["profile"] as PopulationProfile
		var previous_stage: StringName = member["life_stage"]
		member["age_days"] = float(member["age_days"]) + delta_days
		member["saved_world_time_seconds"] = current
		member["reproduction_cooldown_days"] = maxf(float(member["reproduction_cooldown_days"]) - delta_days, 0.0)
		var next_stage := _get_life_stage(profile, float(member["age_days"]))
		if next_stage != previous_stage:
			member["life_stage"] = next_stage
			life_stage_changed.emit(entity_id, previous_stage, next_stage)
	for entity_id in stale_ids:
		unregister_member(entity_id)
	_process_due_births(current)

func _process_due_births(current_world_time: float) -> void:
	for offspring_id in _pending_births.keys():
		var pending: Dictionary = _pending_births[offspring_id]
		if not bool(pending["ready_emitted"]) and float(pending["due_world_time_seconds"]) <= current_world_time:
			pending["ready_emitted"] = true
			var payload := pending.duplicate(false)
			payload["inherited_traits"] = pending["inherited_traits"].duplicate(true)
			offspring_ready.emit(payload)

func _on_entity_unregistered(entity_id: StringName) -> void:
	unregister_member(entity_id)

func _get_life_stage(profile: PopulationProfile, age_days: float) -> StringName:
	if age_days < 365.0:
		return &"infant"
	if age_days < profile.maturity_age_days:
		return &"juvenile"
	if age_days < profile.senior_age_days:
		return &"adult"
	return &"elder"

func _are_traits_valid(traits: Dictionary) -> bool:
	if traits.size() > 64:
		return false
	for key in traits:
		if str(key).strip_edges().is_empty():
			return false
		var value: Variant = traits[key]
		if typeof(value) == TYPE_FLOAT:
			if not is_finite(float(value)):
				return false
		elif typeof(value) != TYPE_INT and typeof(value) != TYPE_STRING and typeof(value) != TYPE_BOOL:
			return false
	return true

func _inherit_traits(parent_a: Dictionary, parent_b: Dictionary, seed_value: int) -> Dictionary:
	var keys: Array[String] = []
	for key in parent_a:
		keys.append(str(key))
	for key in parent_b:
		if not keys.has(str(key)):
			keys.append(str(key))
	keys.sort()
	var inherited := {}
	for key in keys:
		var has_a := parent_a.has(key)
		var has_b := parent_b.has(key)
		if has_a and has_b and (typeof(parent_a[key]) == TYPE_INT or typeof(parent_a[key]) == TYPE_FLOAT) and (typeof(parent_b[key]) == TYPE_INT or typeof(parent_b[key]) == TYPE_FLOAT):
			inherited[key] = (float(parent_a[key]) + float(parent_b[key])) * 0.5
		elif has_a and has_b:
			inherited[key] = parent_a[key] if (_stable_hash("%d:%s" % [seed_value, key]) % 2 == 0) else parent_b[key]
		elif has_a:
			inherited[key] = parent_a[key]
		else:
			inherited[key] = parent_b[key]
	return inherited

func _stable_hash(value: String) -> int:
	var result := 17
	for index in range(value.length()):
		result = int((result * 31 + value.unicode_at(index)) % 2147483647)
	return result

func _prune_birth_history(current_day: int) -> void:
	for day in _birth_counts_by_day.keys():
		if int(day) < current_day - 7:
			_birth_counts_by_day.erase(day)
