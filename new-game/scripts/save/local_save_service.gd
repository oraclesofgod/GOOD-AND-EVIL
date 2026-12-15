extends Node
class_name LocalSaveService

const SAVE_PATH := "user://good_and_evil_profile.cfg"
const TEMP_PATH := "user://good_and_evil_profile.tmp"
const BACKUP_PATH := "user://good_and_evil_profile.bak"
const SCHEMA_VERSION := 1

func save_progress(objective_id: String, completed: bool, checkpoint: Vector3) -> bool:
	if objective_id.strip_edges().is_empty() or not _is_valid_vector3(checkpoint):
		return false
	_recover_save_state()
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("progress", "objective_id", objective_id)
	config.set_value("progress", "completed", completed)
	config.set_value("player", "checkpoint", checkpoint)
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

func _recover_save_state() -> void:
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		# The new save was activated before an interrupted backup cleanup.
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(absolute_backup)
	elif FileAccess.file_exists(BACKUP_PATH):
		# Preserve the last known-good save if activation was interrupted.
		var restore_error := DirAccess.rename_absolute(absolute_backup, absolute_save)
		if restore_error != OK:
			push_error("Unable to recover previous save: %s" % restore_error)

func _is_valid_vector3(value: Variant) -> bool:
	if typeof(value) != TYPE_VECTOR3:
		return false
	var point: Vector3 = value
	return is_finite(point.x) and is_finite(point.y) and is_finite(point.z)
