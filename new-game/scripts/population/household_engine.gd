extends Node
class_name HouseholdEngine
## Owns household identity, membership and residence assignment. Population owns demographics.

signal household_created(household_id: StringName, region_id: StringName)
signal member_joined(household_id: StringName, entity_id: StringName)
signal member_left(household_id: StringName, entity_id: StringName)
signal residence_changed(household_id: StringName, previous_residence_id: StringName, next_residence_id: StringName)
signal household_region_changed(household_id: StringName, previous_region_id: StringName, next_region_id: StringName)

const MAX_HOUSEHOLDS := 5000
const MAX_MEMBERS_PER_HOUSEHOLD := 64
const VALID_HOUSEHOLD_TYPES := [&"family", &"shared", &"single", &"institutional"]

var _households: Dictionary = {}
var _member_to_household: Dictionary = {}
var _dirty := false
var _autosave_elapsed := 0.0

func _ready() -> void:
	call_deferred("_restore")
	var population := get_node_or_null("/root/PopulationService")
	if population != null:
		population.connect("member_registered", Callable(self, "_on_population_member_registered"))
		population.connect("member_retired", Callable(self, "_on_population_member_retired"))

func _process(delta: float) -> void:
	if not _dirty or not is_finite(delta) or delta <= 0.0:
		return
	_autosave_elapsed += delta
	if _autosave_elapsed >= 60.0:
		save_snapshot()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_snapshot()

func _restore() -> void:
	var save := get_node_or_null("/root/SaveService")
	if save == null:
		return
	var snapshot: Dictionary = save.call("load_social_snapshot")
	if not snapshot.is_empty():
		var household_only := {"schema_version": 1, "households": snapshot.get("households", [])}
		if not restore_snapshot(household_only):
			push_warning("Saved household snapshot was rejected.")

func save_snapshot() -> bool:
	var save := get_node_or_null("/root/SaveService")
	var relationship := get_node_or_null("/root/RelationshipService")
	if save == null:
		return false
	var relationships: Dictionary = relationship.call("create_snapshot") if relationship != null else {"schema_version": 1, "relationships": []}
	var snapshot := create_snapshot()
	snapshot["relationships"] = relationships.get("relationships", [])
	if bool(save.call("save_social_snapshot", snapshot)):
		_dirty = false
		_autosave_elapsed = 0.0
		return true
	return false

func _on_population_member_retired(entity_id: StringName) -> void:
	remove_member(entity_id)

func _on_population_member_registered(entity_id: StringName, region_id: StringName, _life_stage: StringName) -> void:
	var population := get_node_or_null("/root/PopulationService")
	if population == null:
		return
	var record: Dictionary = population.call("get_member_record", entity_id)
	var household_id := StringName(record.get("household_id", ""))
	if household_id.is_empty():
		return
	if not _households.has(household_id):
		create_household(household_id, region_id, &"family")
	if not _member_to_household.has(entity_id):
		add_member(household_id, entity_id)

func create_household(household_id: StringName, region_id: StringName, household_type: StringName = &"family", residence_id: StringName = &"") -> bool:
	if household_id.is_empty() or region_id.is_empty() or _households.has(household_id):
		return false
	if household_type not in VALID_HOUSEHOLD_TYPES or _households.size() >= MAX_HOUSEHOLDS:
		return false
	_households[household_id] = {"household_id": household_id, "region_id": region_id, "household_type": household_type, "residence_id": residence_id, "members": PackedStringArray()}
	_dirty = true
	household_created.emit(household_id, region_id)
	return true

func add_member(household_id: StringName, entity_id: StringName) -> bool:
	if entity_id.is_empty() or not _households.has(household_id) or _member_to_household.has(entity_id):
		return false
	var household: Dictionary = _households[household_id]
	var members: PackedStringArray = household["members"]
	if members.size() >= MAX_MEMBERS_PER_HOUSEHOLD:
		return false
	members.append(entity_id)
	household["members"] = members
	_member_to_household[entity_id] = household_id
	_dirty = true
	member_joined.emit(household_id, entity_id)
	return true

func transfer_member(entity_id: StringName, next_household_id: StringName) -> bool:
	if not _member_to_household.has(entity_id) or not _households.has(next_household_id):
		return false
	var previous_id: StringName = _member_to_household[entity_id]
	if previous_id == next_household_id:
		return true
	var next_members: PackedStringArray = _households[next_household_id]["members"]
	if next_members.size() >= MAX_MEMBERS_PER_HOUSEHOLD:
		return false
	_remove_member(previous_id, entity_id)
	return add_member(next_household_id, entity_id)

func remove_member(entity_id: StringName) -> bool:
	if not _member_to_household.has(entity_id):
		return false
	return _remove_member(_member_to_household[entity_id], entity_id)

func _remove_member(household_id: StringName, entity_id: StringName) -> bool:
	var household: Dictionary = _households[household_id]
	var members: PackedStringArray = household["members"]
	var index := members.find(entity_id)
	if index < 0:
		return false
	members.remove_at(index)
	household["members"] = members
	_member_to_household.erase(entity_id)
	_dirty = true
	member_left.emit(household_id, entity_id)
	return true

func set_residence(household_id: StringName, residence_id: StringName) -> bool:
	if not _households.has(household_id):
		return false
	var household: Dictionary = _households[household_id]
	var previous: StringName = household["residence_id"]
	if previous == residence_id:
		return true
	household["residence_id"] = residence_id
	_dirty = true
	residence_changed.emit(household_id, previous, residence_id)
	return true

func move_household(household_id: StringName, region_id: StringName) -> bool:
	if not _households.has(household_id) or region_id.is_empty():
		return false
	var household: Dictionary = _households[household_id]
	var previous: StringName = household["region_id"]
	if previous == region_id:
		return true
	var members: PackedStringArray = household["members"]
	if not members.is_empty():
		var population := get_node_or_null("/root/PopulationService")
		if population == null or not population.has_method("move_members_to_region"):
			return false
		var member_ids: Array[StringName] = []
		for entity_id in members:
			member_ids.append(StringName(entity_id))
		if not bool(population.call("move_members_to_region", member_ids, region_id)):
			return false
	household["region_id"] = region_id
	_dirty = true
	household_region_changed.emit(household_id, previous, region_id)
	return true

func get_household(household_id: StringName) -> Dictionary:
	if not _households.has(household_id):
		return {}
	return _households[household_id].duplicate(true)

func get_household_for_member(entity_id: StringName) -> StringName:
	return _member_to_household.get(entity_id, &"")

func get_household_count() -> int:
	return _households.size()

func create_snapshot() -> Dictionary:
	var records: Array[Dictionary] = []
	for id in _households:
		var record: Dictionary = _households[id].duplicate(true)
		record["household_id"] = str(record["household_id"])
		record["region_id"] = str(record["region_id"])
		record["household_type"] = str(record["household_type"])
		record["residence_id"] = str(record["residence_id"])
		record["members"] = record["members"].duplicate()
		records.append(record)
	records.sort_custom(func(a: Dictionary, b: Dictionary): return str(a["household_id"]) < str(b["household_id"]))
	return {"schema_version": 1, "households": records}

func restore_snapshot(snapshot: Dictionary) -> bool:
	if int(snapshot.get("schema_version", -1)) != 1 or typeof(snapshot.get("households", null)) != TYPE_ARRAY or snapshot["households"].size() > MAX_HOUSEHOLDS:
		return false
	var households := {}
	var member_index := {}
	for record in snapshot["households"]:
		if typeof(record) != TYPE_DICTIONARY:
			return false
		var id := StringName(record.get("household_id", ""))
		var region := StringName(record.get("region_id", ""))
		var kind := StringName(record.get("household_type", ""))
		var members: Variant = record.get("members", null)
		if id.is_empty() or region.is_empty() or kind not in VALID_HOUSEHOLD_TYPES or typeof(members) != TYPE_PACKED_STRING_ARRAY or members.size() > MAX_MEMBERS_PER_HOUSEHOLD or households.has(id):
			return false
		for entity_id in members:
			if StringName(entity_id).is_empty() or member_index.has(StringName(entity_id)):
				return false
			member_index[StringName(entity_id)] = id
		households[id] = {"household_id": id, "region_id": region, "household_type": kind, "residence_id": StringName(record.get("residence_id", "")), "members": members.duplicate()}
	_households = households
	_member_to_household = member_index
	return true
