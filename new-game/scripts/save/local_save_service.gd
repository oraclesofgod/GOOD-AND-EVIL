extends Node
class_name LocalSaveService

const SAVE_PATH := "user://good_and_evil_profile.cfg"
const TEMP_PATH := "user://good_and_evil_profile.tmp"
const SCHEMA_VERSION := 1

func save_progress(objective_id: String, completed: bool, checkpoint: Vector3) -> bool:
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
	if FileAccess.file_exists(SAVE_PATH):
		var remove_error := DirAccess.remove_absolute(absolute_save)
		if remove_error != OK:
			push_error("Unable to replace previous save: %s" % remove_error)
			return false
	var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if rename_error != OK:
		push_error("Unable to activate save: %s" % rename_error)
		return false
	return true

func load_progress() -> Dictionary:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return {}
	if int(config.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		return {}
	return {
		"objective_id": str(config.get_value("progress", "objective_id", "find_the_marker")),
		"completed": bool(config.get_value("progress", "completed", false)),
		"checkpoint": config.get_value("player", "checkpoint", Vector3(0, 0, 5))
	}
