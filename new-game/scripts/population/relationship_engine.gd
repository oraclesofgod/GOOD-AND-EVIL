extends Node
class_name RelationshipEngine
## Owns pairwise social state. It does not decide dialogue, animation or NPC goals.

signal relationship_created(entity_a_id: StringName, entity_b_id: StringName, relationship_type: StringName)
signal relationship_changed(entity_a_id: StringName, entity_b_id: StringName, relationship_type: StringName, affinity: float, trust: float, familiarity: float)

const MAX_RELATIONSHIPS := 20000
const VALID_TYPES := [&"family", &"friend", &"acquaintance", &"romantic", &"rival", &"hostile", &"professional"]

var _relationships: Dictionary = {}\nvar _dirty := false\n\nfunc _ready() -> void:\n\tcall_deferred("_restore")\n\tvar population := get_node_or_null("/root/PopulationService")\n\tif population != null:\n\t\tpopulation.connect("member_registered", Callable(self, "_on_population_member_registered"))\n\nfunc _process(_delta: float) -> void:\n\tpass\n\nfunc _notification(what: int) -> void:\n\tif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:\n\t\tsave_snapshot()\n\nfunc _restore() -> void:\n\tvar save := get_node_or_null("/root/SaveService")\n\tif save == null:\n\t\treturn\n\tvar snapshot: Dictionary = save.call("load_social_snapshot")\n\tif not snapshot.is_empty():\n\t\tvar relationship_only := {"schema_version": 1, "relationships": snapshot.get("relationships", [])}\n\t\tif not restore_snapshot(relationship_only):\n\t\t\tpush_warning("Saved relationship snapshot was rejected.")\n\nfunc save_snapshot() -> bool:\n\tvar save := get_node_or_null("/root/SaveService")\n\tvar household := get_node_or_null("/root/HouseholdService")\n\tif save == null:\n\t\treturn false\n\tvar households: Dictionary = household.call("create_snapshot") if household != null else {"schema_version": 1, "households": []}\n\tvar snapshot := create_snapshot()\n\tsnapshot["households"] = households.get("households", [])\n\tif bool(save.call("save_social_snapshot", snapshot)):\n\t\t_dirty = false\n\t\treturn true\n\treturn false\n\nfunc _on_population_member_registered(entity_id: StringName, _region_id: StringName, _life_stage: StringName) -> void:\n\tvar population := get_node_or_null("/root/PopulationService")\n\tif population == null:\n\t\treturn\n\tvar record: Dictionary = population.call("get_member_record", entity_id)\n\tfor parent in record.get("parent_ids", PackedStringArray()):\n\t\tif not StringName(parent).is_empty() and not get_relationship(StringName(parent), entity_id).is_empty():\n\t\t\tcontinue\n\t\tif not StringName(parent).is_empty():\n\t\t\tset_relationship(StringName(parent), entity_id, &"family", 0.8, 0.8, 1.0)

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
	_dirty = true\n\trelationship_changed.emit(entity_a_id, entity_b_id, relationship_type, affinity, trust, familiarity)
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
	var removed := _relationships.erase(_pair_key(entity_a_id, entity_b_id))\n\t_dirty = _dirty or removed\n\treturn removed

func remove_entity(entity_id: StringName) -> int:
	var keys: Array = []
	for key in _relationships:
		var record: Dictionary = _relationships[key]
		if record["entity_a_id"] == entity_id or record["entity_b_id"] == entity_id:
			keys.append(key)
	for key in keys:
		_relationships.erase(key)
	return keys.size()

func create_snapshot() -> Dictionary:
	var records: Array[Dictionary] = []
	for key in _relationships:
		records.append(_relationships[key].duplicate(true))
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
