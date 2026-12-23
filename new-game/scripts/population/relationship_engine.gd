extends Node
class_name RelationshipEngine
## Owns pairwise social state. It does not decide dialogue, animation or NPC goals.

signal relationship_created(entity_a_id: StringName, entity_b_id: StringName, relationship_type: StringName)
signal relationship_changed(entity_a_id: StringName, entity_b_id: StringName, relationship_type: StringName, affinity: float, trust: float, familiarity: float)

const MAX_RELATIONSHIPS := 20000
const VALID_TYPES := [&"family", &"friend", &"acquaintance", &"romantic", &"rival", &"hostile", &"professional"]

var _relationships: Dictionary = {}
var _dirty := false

func _ready() -> void:
	call_deferred("_restore")
	var population := get_node_or_null("/root/PopulationService")
	if population != null:
		population.connect("member_registered", Callable(self, "_on_population_member_registered"))
		population.connect("member_retired", Callable(self, "_on_population_member_retired"))

var _autosave_elapsed := 0.0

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
		var relationship_only := {"schema_version": 1, "relationships": snapshot.get("relationships", [])}
		if not restore_snapshot(relationship_only):
			push_warning("Saved relationship snapshot was rejected.")

func save_snapshot() -> bool:
	var save := get_node_or_null("/root/SaveService")
	var household := get_node_or_null("/root/HouseholdService")
	if save == null:
		return false
	var households: Dictionary = household.call("create_snapshot") if household != null else {"schema_version": 1, "households": []}
	var snapshot := create_snapshot()
	snapshot["households"] = households.get("households", [])
	if bool(save.call("save_social_snapshot", snapshot)):
		_dirty = false
		_autosave_elapsed = 0.0
		return true
	return false

func _on_population_member_retired(entity_id: StringName) -> void:
	remove_entity(entity_id)

func _on_population_member_registered(entity_id: StringName, _region_id: StringName, _life_stage: StringName) -> void:
	var population := get_node_or_null("/root/PopulationService")
	if population == null:
		return
	var record: Dictionary = population.call("get_member_record", entity_id)
	for parent in record.get("parent_ids", PackedStringArray()):
		if not StringName(parent).is_empty() and not get_relationship(StringName(parent), entity_id).is_empty():
			continue
		if not StringName(parent).is_empty():
			set_relationship(StringName(parent), entity_id, &"family", 0.8, 0.8, 1.0)

func set_relationship(entity_a_id: StringName, entity_b_id: StringName, relationship_type: StringName, affinity: float = 0.0, trust: float = 0.0, familiarity: float = 0.0) -> bool:
	if entity_a_id.is_empty() or entity_b_id.is_empty() or entity_a_id == entity_b_id or relationship_type not in VALID_TYPES:
		return false
	if not is_finite(affinity) or not is_finite(trust) or not is_finite(familiarity):
		return false
	if affinity < -1.0 or affinity > 1.0 or trust < -1.0 or trust > 1.0 or familiarity < 0.0 or familiarity > 1.0:
		return false
	var key := _pair_key(entity_a_id, entity_b_id)
	var created := not _relationships.has(key)
	if created and _relationships.size() >= MAX_RELATIONSHIPS:
		return false
	var a_first := str(entity_a_id) < str(entity_b_id)
	_relationships[key] = {"entity_a_id": entity_a_id if a_first else entity_b_id, "entity_b_id": entity_b_id if a_first else entity_a_id, "relationship_type": relationship_type, "affinity": affinity, "trust": trust, "familiarity": familiarity}
	if created:
		relationship_created.emit(entity_a_id, entity_b_id, relationship_type)
	_dirty = true
	relationship_changed.emit(entity_a_id, entity_b_id, relationship_type, affinity, trust, familiarity)
	return true

func adjust_relationship(entity_a_id: StringName, entity_b_id: StringName, affinity_delta: float = 0.0, trust_delta: float = 0.0, familiarity_delta: float = 0.0) -> bool:
	if not is_finite(affinity_delta) or not is_finite(trust_delta) or not is_finite(familiarity_delta):
		return false
	var current := get_relationship(entity_a_id, entity_b_id)
	if current.is_empty():
		return false
	return set_relationship(entity_a_id, entity_b_id, current["relationship_type"], clampf(float(current["affinity"]) + affinity_delta, -1.0, 1.0), clampf(float(current["trust"]) + trust_delta, -1.0, 1.0), clampf(float(current["familiarity"]) + familiarity_delta, 0.0, 1.0))

func get_relationship(entity_a_id: StringName, entity_b_id: StringName) -> Dictionary:
	if entity_a_id.is_empty() or entity_b_id.is_empty() or entity_a_id == entity_b_id:
		return {}
	return _relationships.get(_pair_key(entity_a_id, entity_b_id), {}).duplicate(true)

func remove_relationship(entity_a_id: StringName, entity_b_id: StringName) -> bool:
	var removed := _relationships.erase(_pair_key(entity_a_id, entity_b_id))
	_dirty = _dirty or removed
	return removed

func remove_entity(entity_id: StringName) -> int:
	var keys: Array = []
	for key in _relationships:
		var record: Dictionary = _relationships[key]
		if record["entity_a_id"] == entity_id or record["entity_b_id"] == entity_id:
			keys.append(key)
	for key in keys:
		_relationships.erase(key)
	if not keys.is_empty():
		_dirty = true
	return keys.size()

func create_snapshot() -> Dictionary:
	var records: Array[Dictionary] = []
	for key in _relationships:
		var record: Dictionary = _relationships[key].duplicate(true)
		record["entity_a_id"] = str(record["entity_a_id"])
		record["entity_b_id"] = str(record["entity_b_id"])
		record["relationship_type"] = str(record["relationship_type"])
		records.append(record)
	records.sort_custom(func(a: Dictionary, b: Dictionary): return _pair_key(a["entity_a_id"], a["entity_b_id"]) < _pair_key(b["entity_a_id"], b["entity_b_id"]))
	return {"schema_version": 1, "relationships": records}

func restore_snapshot(snapshot: Dictionary) -> bool:
	if int(snapshot.get("schema_version", -1)) != 1 or typeof(snapshot.get("relationships", null)) != TYPE_ARRAY or snapshot["relationships"].size() > MAX_RELATIONSHIPS:
		return false
	var restored := {}
	for record in snapshot["relationships"]:
		if typeof(record) != TYPE_DICTIONARY:
			return false
		var a := StringName(record.get("entity_a_id", ""))
		var b := StringName(record.get("entity_b_id", ""))
		var kind := StringName(record.get("relationship_type", ""))
		var affinity: Variant = record.get("affinity", null)
		var trust: Variant = record.get("trust", null)
		var familiarity: Variant = record.get("familiarity", null)
		if a.is_empty() or b.is_empty() or a == b or kind not in VALID_TYPES:
			return false
		for value in [affinity, trust, familiarity]:
			if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or not is_finite(float(value)):
				return false
		if float(affinity) < -1.0 or float(affinity) > 1.0 or float(trust) < -1.0 or float(trust) > 1.0 or float(familiarity) < 0.0 or float(familiarity) > 1.0:
			return false
		var key := _pair_key(a, b)
		if restored.has(key):
			return false
		restored[key] = {"entity_a_id": a if str(a) < str(b) else b, "entity_b_id": b if str(a) < str(b) else a, "relationship_type": kind, "affinity": float(affinity), "trust": float(trust), "familiarity": float(familiarity)}
	_relationships = restored
	return true

func get_relationship_count() -> int:
	return _relationships.size()

func _pair_key(a: StringName, b: StringName) -> String:
	return str(a) + "|" + str(b) if str(a) < str(b) else str(b) + "|" + str(a)
