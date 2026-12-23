extends Node
class_name LocalSaveService

const SAVE_PATH := "user://good_and_evil_profile.cfg"
const TEMP_PATH := "user://good_and_evil_profile.tmp"
const BACKUP_PATH := "user://good_and_evil_profile.bak"
const SCHEMA_VERSION := 1
const CHARACTER_PROFILE_SCHEMA := 3

func save_world_clock_state(world_time_seconds: float, saved_unix_time: float) -> bool:
	if not is_finite(world_time_seconds) or world_time_seconds < 0.0:
		return false
	if not is_finite(saved_unix_time) or saved_unix_time <= 0.0:
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("world_clock", "world_time_seconds", world_time_seconds)
	config.set_value("world_clock", "saved_unix_time", saved_unix_time)
	return _write_config_atomically(config)

func load_world_clock_state() -> Dictionary:
	_recover_save_state()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	var world_time: Variant = config.get_value("world_clock", "world_time_seconds", -1.0)
	var saved_unix: Variant = config.get_value("world_clock", "saved_unix_time", -1.0)
	if (typeof(world_time) != TYPE_FLOAT and typeof(world_time) != TYPE_INT) or not is_finite(float(world_time)) or float(world_time) < 0.0:
		return {}
	if (typeof(saved_unix) != TYPE_FLOAT and typeof(saved_unix) != TYPE_INT) or not is_finite(float(saved_unix)) or float(saved_unix) <= 0.0:
		return {}
	return {
		"world_time_seconds": float(world_time),
		"saved_unix_time": float(saved_unix)
	}

func save_progress(objective_id: String, completed: bool, checkpoint: Vector3) -> bool:
	if objective_id.strip_edges().is_empty() or not _is_valid_vector3(checkpoint):
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("progress", "objective_id", objective_id)
	config.set_value("progress", "completed", completed)
	config.set_value("player", "checkpoint", checkpoint)
	return _write_config_atomically(config)

func save_npc_state(npc_id: String, state: Dictionary) -> bool:
	if npc_id.strip_edges().is_empty() or not _is_valid_npc_state(state):
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	var all_states: Variant = config.get_value("population", "npc_states", {})
	if typeof(all_states) != TYPE_DICTIONARY:
		return false
	var updated: Dictionary = all_states.duplicate(true)
	updated[npc_id] = state.duplicate(true)
	if updated.size() > 5000:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("population", "npc_states", updated)
	return _write_config_atomically(config)

func load_npc_state(npc_id: String) -> Dictionary:
	if npc_id.strip_edges().is_empty():
		return {}
	_recover_save_state()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	if not config.has_section_key("population", "npc_states"):
		return {}
	var all_states: Variant = config.get_value("population", "npc_states", {})
	if typeof(all_states) != TYPE_DICTIONARY or not all_states.has(npc_id):
		return {}
	var state: Variant = all_states[npc_id]
	if typeof(state) != TYPE_DICTIONARY or not _is_valid_npc_state(state):
		return {}
	return state.duplicate(true)

func _is_valid_npc_state(state: Dictionary) -> bool:
	if int(state.get("schema_version", -1)) != 1:
		return false
	if typeof(state.get("profile_id", null)) != TYPE_STRING or str(state.get("profile_id", "")).strip_edges().is_empty():
		return false
	var needs: Variant = state.get("needs", null)
	if typeof(needs) != TYPE_DICTIONARY or needs.is_empty() or needs.size() > 16:
		return false
	for need_id in needs:
		if str(need_id).strip_edges().is_empty():
			return false
		var value: Variant = needs[need_id]
		if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or not is_finite(float(value)) or float(value) < 0.0 or float(value) > 1.0:
			return false
	var saved_time: Variant = state.get("saved_world_time_seconds", null)
	if (typeof(saved_time) != TYPE_FLOAT and typeof(saved_time) != TYPE_INT) or not is_finite(float(saved_time)) or float(saved_time) < 0.0:
		return false
	var goal_id: Variant = state.get("active_goal_id", "")
	if typeof(goal_id) != TYPE_STRING:
		return false
	return true

func save_population_snapshot(snapshot: Dictionary) -> bool:
	if not _is_valid_population_snapshot(snapshot):
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("population", "runtime_snapshot", snapshot.duplicate(true))
	return _write_config_atomically(config)

func load_population_snapshot() -> Dictionary:
	_recover_save_state()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	if not config.has_section_key("population", "runtime_snapshot"):
		return {}
	var snapshot: Variant = config.get_value("population", "runtime_snapshot", {})
	if typeof(snapshot) != TYPE_DICTIONARY or not _is_valid_population_snapshot(snapshot):
		return {}
	return snapshot.duplicate(true)

func _is_valid_population_snapshot(snapshot: Dictionary) -> bool:
	if int(snapshot.get("schema_version", -1)) != 1:
		return false
	var saved_world_time: Variant = snapshot.get("saved_world_time_seconds", null)
	if (typeof(saved_world_time) != TYPE_FLOAT and typeof(saved_world_time) != TYPE_INT) or not is_finite(float(saved_world_time)) or float(saved_world_time) < 0.0:
		return false
	var members: Variant = snapshot.get("members", null)
	var pending: Variant = snapshot.get("pending_births", null)
	var birth_counts: Variant = snapshot.get("birth_counts_by_day", null)
	if typeof(members) != TYPE_ARRAY or members.size() > 10000:
		return false
	if typeof(pending) != TYPE_ARRAY or pending.size() > 512:
		return false
	if typeof(birth_counts) != TYPE_DICTIONARY or birth_counts.size() > 16:
		return false
	var seen_ids := {}
	for record in members:
		if typeof(record) != TYPE_DICTIONARY or not _is_valid_population_record(record, false):
			return false
		var entity_id := str(record.get("entity_id", ""))
		if seen_ids.has(entity_id):
			return false
		seen_ids[entity_id] = true
	for record in pending:
		if typeof(record) != TYPE_DICTIONARY or not _is_valid_population_record(record, true):
			return false
		var offspring_id := str(record.get("offspring_id", ""))
		if seen_ids.has(offspring_id):
			return false
		seen_ids[offspring_id] = true
	for day in birth_counts:
		var count: Variant = birth_counts[day]
		if not str(day).is_valid_int() or typeof(count) != TYPE_INT or int(count) < 0 or int(count) > 100:
			return false
	return true

func _is_valid_population_record(record: Dictionary, is_pending: bool) -> bool:
	var id_key := "offspring_id" if is_pending else "entity_id"
	for key in [id_key, "region_id", "species_id", "profile_path"]:
		if typeof(record.get(key, null)) != TYPE_STRING or str(record.get(key, "")).strip_edges().is_empty():
			return false
	if not str(record.get("profile_path", "")).begins_with("res://data/population/"):
		return false
	var parents: Variant = record.get("parent_ids", null)
	var traits: Variant = record.get("inherited_traits", {}) if is_pending else record.get("traits", null)
	if typeof(parents) != TYPE_PACKED_STRING_ARRAY or parents.size() > 2 or typeof(traits) != TYPE_DICTIONARY or traits.size() > 64:
		return false
	if is_pending:
		var due: Variant = record.get("due_world_time_seconds", null)
		if (typeof(due) != TYPE_FLOAT and typeof(due) != TYPE_INT) or not is_finite(float(due)) or float(due) < 0.0:
			return false
		if typeof(record.get("ready_emitted", null)) != TYPE_BOOL:
			return false
		var offspring_sex: Variant = record.get("sex", "none")
		if typeof(offspring_sex) != TYPE_STRING or str(offspring_sex) not in ["male", "female", "none"]:
			return false
	else:
		var age: Variant = record.get("age_days", null)
		var saved_time: Variant = record.get("saved_world_time_seconds", null)
		var cooldown: Variant = record.get("reproduction_cooldown_days", null)
		if (typeof(age) != TYPE_FLOAT and typeof(age) != TYPE_INT) or not is_finite(float(age)) or float(age) < 0.0:
			return false
		if (typeof(saved_time) != TYPE_FLOAT and typeof(saved_time) != TYPE_INT) or not is_finite(float(saved_time)) or float(saved_time) < 0.0:
			return false
		if (typeof(cooldown) != TYPE_FLOAT and typeof(cooldown) != TYPE_INT) or not is_finite(float(cooldown)) or float(cooldown) < 0.0:
			return false
		if typeof(record.get("life_stage", null)) != TYPE_STRING or typeof(record.get("sex", null)) != TYPE_STRING or typeof(record.get("household_id", null)) != TYPE_STRING:
			return false
		if record.has("world_position"):
			var position: Variant = record["world_position"]
			if not position is Vector3 or not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z):
				return false
	for key in traits:
		var value: Variant = traits[key]
		if typeof(value) == TYPE_FLOAT and not is_finite(float(value)):
			return false
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT and typeof(value) != TYPE_STRING and typeof(value) != TYPE_BOOL:
			return false
	return true

func save_character_appearance(profile: Dictionary) -> bool:
	if not _is_valid_character_profile(profile):
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("character", "appearance_profile", profile.duplicate(true))
	return _write_config_atomically(config)

func load_character_appearance() -> Dictionary:
	_recover_save_state()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return {}
	if int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	var profile: Variant = config.get_value("character", "appearance_profile", null)
	if typeof(profile) != TYPE_DICTIONARY or not _is_valid_character_profile(profile):
		return {}
	return profile.duplicate(true)

func load_progress() -> Dictionary:
	_recover_save_state()
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return {}
	if typeof(config.get_value("meta", "schema_version", null)) != TYPE_INT:
		return {}
	if int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	var objective_variant: Variant = config.get_value("progress", "objective_id", null)
	var completed_variant: Variant = config.get_value("progress", "completed", null)
	var checkpoint_variant: Variant = config.get_value("player", "checkpoint", null)
	if typeof(objective_variant) != TYPE_STRING or str(objective_variant).strip_edges().is_empty():
		return {}
	if typeof(completed_variant) != TYPE_BOOL or typeof(checkpoint_variant) != TYPE_VECTOR3:
		return {}
	if not _is_valid_vector3(checkpoint_variant):
		return {}
	return {
		"objective_id": str(objective_variant),
		"completed": bool(completed_variant),
		"checkpoint": checkpoint_variant
	}

func _load_existing_config() -> ConfigFile:
	var config := ConfigFile.new()
	if not FileAccess.file_exists(SAVE_PATH):
		return config
	if config.load(SAVE_PATH) != OK:
		push_error("Existing save could not be read; refusing to overwrite it.")
		return null
	if int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		push_error("Existing save schema is unsupported; refusing to overwrite it.")
		return null
	return config

func _write_config_atomically(config: ConfigFile) -> bool:
	var error := config.save(TEMP_PATH)
	if error != OK:
		push_error("Unable to write temporary save: %s" % error)
		return false
	var absolute_temp := ProjectSettings.globalize_path(TEMP_PATH)
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)
	var had_previous_save := FileAccess.file_exists(SAVE_PATH)
	if had_previous_save:
		var backup_error := DirAccess.rename_absolute(absolute_save, absolute_backup)
		if backup_error != OK:
			push_error("Unable to preserve previous save: %s" % backup_error)
			return false
	var activate_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if activate_error != OK:
		if had_previous_save:
			var restore_error := DirAccess.rename_absolute(absolute_backup, absolute_save)
			if restore_error != OK:
				push_error("Save activation failed and previous save restoration also failed: %s" % restore_error)
		push_error("Unable to activate new save: %s" % activate_error)
		return false
	if FileAccess.file_exists(BACKUP_PATH):
		var cleanup_error := DirAccess.remove_absolute(absolute_backup)
		if cleanup_error != OK:
			push_warning("New save is active, but its recovery backup could not be removed: %s" % cleanup_error)
	return true


func save_social_snapshot(snapshot: Dictionary) -> bool:
	if not _is_valid_social_snapshot(snapshot):
		return false
	_recover_save_state()
	var config := _load_existing_config()
	if config == null:
		return false
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("social", "runtime_snapshot", snapshot.duplicate(true))
	return _write_config_atomically(config)

func load_social_snapshot() -> Dictionary:
	_recover_save_state()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	if not config.has_section_key("social", "runtime_snapshot"):
		return {}
	var snapshot: Variant = config.get_value("social", "runtime_snapshot", {})
	return snapshot.duplicate(true) if typeof(snapshot) == TYPE_DICTIONARY and _is_valid_social_snapshot(snapshot) else {}

func _is_valid_social_snapshot(snapshot: Dictionary) -> bool:
	if int(snapshot.get("schema_version", -1)) != 1:
		return false
	var households: Variant = snapshot.get("households", null)
	var relationships: Variant = snapshot.get("relationships", null)
	if typeof(households) != TYPE_ARRAY or households.size() > 5000 or typeof(relationships) != TYPE_ARRAY or relationships.size() > 20000:
		return false
	var household_ids := {}
	var member_ids := {}
	for record in households:
		if typeof(record) != TYPE_DICTIONARY:
			return false
		var id: Variant = record.get("household_id", null)
		var region: Variant = record.get("region_id", null)
		var kind: Variant = record.get("household_type", null)
		var residence: Variant = record.get("residence_id", null)
		var members: Variant = record.get("members", null)
		if typeof(id) != TYPE_STRING or str(id).is_empty() or typeof(region) != TYPE_STRING or str(region).is_empty() or typeof(kind) != TYPE_STRING or kind not in ["family", "shared", "single", "institutional"] or typeof(residence) != TYPE_STRING or typeof(members) != TYPE_PACKED_STRING_ARRAY or members.size() > 64 or household_ids.has(id):
			return false
		household_ids[id] = true
		for member in members:
			if str(member).is_empty() or member_ids.has(str(member)):
				return false
			member_ids[str(member)] = true
	var pairs := {}
	for record in relationships:
		if typeof(record) != TYPE_DICTIONARY:
			return false
		var a: Variant = record.get("entity_a_id", null)
		var b: Variant = record.get("entity_b_id", null)
		var kind: Variant = record.get("relationship_type", null)
		if typeof(a) != TYPE_STRING or typeof(b) != TYPE_STRING or str(a).is_empty() or str(b).is_empty() or a == b or typeof(kind) != TYPE_STRING or kind not in ["family", "friend", "acquaintance", "romantic", "rival", "hostile", "professional"]:
			return false
		var affinity: Variant = record.get("affinity", null)
		var trust: Variant = record.get("trust", null)
		var familiarity: Variant = record.get("familiarity", null)
		for value in [affinity, trust, familiarity]:
			if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or not is_finite(float(value)):
				return false
		if float(affinity) < -1.0 or float(affinity) > 1.0 or float(trust) < -1.0 or float(trust) > 1.0 or float(familiarity) < 0.0 or float(familiarity) > 1.0:
			return false
		var pair := str(a) + "|" + str(b) if str(a) < str(b) else str(b) + "|" + str(a)
		if pairs.has(pair):
			return false
		pairs[pair] = true
	return true

func _is_valid_character_profile(profile: Dictionary) -> bool:
	if int(profile.get("schema_version", -1)) != CHARACTER_PROFILE_SCHEMA:
		return false
	var frame: Variant = profile.get("body_frame", null)
	if typeof(frame) != TYPE_INT or int(frame) < 0 or int(frame) > 2:
		return false
	var expected_foundation: String = ["male", "female", "neutral"][int(frame)]
	if str(profile.get("foundation_id", "")) != expected_foundation:
		return false
	var features: Variant = profile.get("facial_features", null)
	if typeof(features) != TYPE_DICTIONARY:
		return false
	for key in ["jaw_width", "cheek_fullness", "eye_spacing", "eye_size", "nose_width", "lip_fullness"]:
		var value: Variant = features.get(key, null)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			return false
		if not is_finite(float(value)) or float(value) < 0.0 or float(value) > 1.0:
			return false
	for key in ["stature_scale", "shoulder_scale", "torso_scale", "leg_scale", "hip_scale", "arm_scale"]:
		var value: Variant = profile.get(key, null)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			return false
		if not is_finite(float(value)):
			return false
	if str(profile.get("head_preset", "")).is_empty() or str(profile.get("hair_style", "")).is_empty() or str(profile.get("outfit_id", "")).is_empty():
		return false
	for key in ["skin_tone", "eye_color", "hair_color"]:
		if typeof(profile.get(key, null)) != TYPE_STRING:
			return false
	return true

func _recover_save_state() -> void:
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)
	var save_exists := FileAccess.file_exists(SAVE_PATH)
	var backup_exists := FileAccess.file_exists(BACKUP_PATH)
	if save_exists and _is_recoverable_save(SAVE_PATH):
		if backup_exists:
			var cleanup_error := DirAccess.remove_absolute(absolute_backup)
			if cleanup_error != OK:
				push_warning("Current save is valid, but its stale backup could not be removed: %s" % cleanup_error)
		return
	if backup_exists and _is_recoverable_save(BACKUP_PATH):
		if save_exists:
			var remove_error := DirAccess.remove_absolute(absolute_save)
			if remove_error != OK:
				push_error("Current save is invalid and could not be moved aside; recovery was stopped: %s" % remove_error)
				return
		var restore_error := DirAccess.rename_absolute(absolute_backup, absolute_save)
		if restore_error != OK:
			push_error("Unable to recover previous save: %s" % restore_error)
		return
	if save_exists:
		push_error("Current save is invalid and no valid recovery backup is available. Original files were preserved.")
	elif backup_exists:
		push_error("Recovery backup is invalid. Original backup was preserved.")

func _is_recoverable_save(path: String) -> bool:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return false
	if typeof(config.get_value("meta", "schema_version", null)) != TYPE_INT:
		return false
	if int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return false
	var sections := config.get_sections()
	var has_valid_domain_data := false
	if sections.has("world_clock"):
		var world_time: Variant = config.get_value("world_clock", "world_time_seconds", null)
		var saved_unix: Variant = config.get_value("world_clock", "saved_unix_time", null)
		if (typeof(world_time) != TYPE_FLOAT and typeof(world_time) != TYPE_INT) or not is_finite(float(world_time)) or float(world_time) < 0.0:
			return false
		if (typeof(saved_unix) != TYPE_FLOAT and typeof(saved_unix) != TYPE_INT) or not is_finite(float(saved_unix)) or float(saved_unix) <= 0.0:
			return false
		has_valid_domain_data = true
	if sections.has("population"):
		var has_valid_population_data := false
		if config.has_section_key("population", "npc_states"):
			var npc_states: Variant = config.get_value("population", "npc_states", {})
			if typeof(npc_states) != TYPE_DICTIONARY or npc_states.size() > 5000:
				return false
			for npc_id in npc_states:
				if str(npc_id).strip_edges().is_empty() or typeof(npc_states[npc_id]) != TYPE_DICTIONARY or not _is_valid_npc_state(npc_states[npc_id]):
					return false
			has_valid_population_data = true
		if config.has_section_key("population", "runtime_snapshot"):
			var population_snapshot: Variant = config.get_value("population", "runtime_snapshot", {})
			if typeof(population_snapshot) != TYPE_DICTIONARY or not _is_valid_population_snapshot(population_snapshot):
				return false
			has_valid_population_data = true
		if not has_valid_population_data:
			return false
		has_valid_domain_data = true
	if sections.has("social"):
		var social_snapshot: Variant = config.get_value("social", "runtime_snapshot", {})
		if typeof(social_snapshot) != TYPE_DICTIONARY or not _is_valid_social_snapshot(social_snapshot):
			return false
		has_valid_domain_data = true
	if sections.has("character"):
		var profile: Variant = config.get_value("character", "appearance_profile", null)
		if typeof(profile) != TYPE_DICTIONARY or not _is_valid_character_profile(profile):
			return false
		has_valid_domain_data = true
	if sections.has("progress") or sections.has("player"):
		var objective: Variant = config.get_value("progress", "objective_id", null)
		var completed: Variant = config.get_value("progress", "completed", null)
		var checkpoint: Variant = config.get_value("player", "checkpoint", null)
		if typeof(objective) != TYPE_STRING or str(objective).strip_edges().is_empty():
			return false
		if typeof(completed) != TYPE_BOOL or not _is_valid_vector3(checkpoint):
			return false
		has_valid_domain_data = true
	return has_valid_domain_data

func _is_valid_vector3(value: Variant) -> bool:
	if typeof(value) != TYPE_VECTOR3:
		return false
	var point: Vector3 = value
	return is_finite(point.x) and is_finite(point.y) and is_finite(point.z)
