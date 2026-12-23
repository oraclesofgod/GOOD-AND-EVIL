extends SceneTree

const SaveService = preload("res://scripts/save/local_save_service.gd")
const Appearance = preload("res://scripts/character/character_appearance.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup_files()
	var service := SaveService.new()
	root.add_child(service)
	await process_frame

	var saved_unix_time := Time.get_unix_time_from_system()
	if not _expect(service.save_world_clock_state(172800.0, saved_unix_time), "A valid world-clock-only save must be created atomically."):
		_finish(service)
		return
	var loaded_clock_state := service.load_world_clock_state()
	if not _expect(is_equal_approx(float(loaded_clock_state.get("world_time_seconds", -1.0)), 172800.0) and is_equal_approx(float(loaded_clock_state.get("saved_unix_time", -1.0)), saved_unix_time), "World time and its real-time checkpoint must reload even when no other save section exists."):
		_finish(service)
		return
	if not _expect(not service.save_world_clock_state(INF, saved_unix_time) and not service.save_world_clock_state(10.0, -1.0), "Invalid world-clock snapshots must be rejected."):
		_finish(service)
		return

	var appearance = Appearance.new()
	var profile: Dictionary = appearance.to_profile_dictionary()
	if not _expect(service.save_character_appearance(profile), "A valid character profile must save atomically."):
		_finish(service)
		return
	var loaded_profile: Dictionary = service.load_character_appearance()
	if not _expect(not loaded_profile.is_empty(), "Saved character profile must reload."):
		_finish(service)
		return
	if not _expect(loaded_profile.get("foundation_id", "") == "neutral", "Reloaded profile must preserve its body foundation."):
		_finish(service)
		return

	var checkpoint := Vector3(12.5, 0.0, -8.25)
	if not _expect(service.save_progress("find_the_marker", true, checkpoint), "Mission progress and checkpoint must save."):
		_finish(service)
		return
	var progress: Dictionary = service.load_progress()
	if not _expect(progress.get("objective_id", "") == "find_the_marker", "Mission objective ID must reload."):
		_finish(service)
		return
	if not _expect(progress.get("completed", false) == true, "Mission completion must reload."):
		_finish(service)
		return
	if not _expect(progress.get("checkpoint", Vector3.ZERO).is_equal_approx(checkpoint), "Checkpoint must reload without precision loss."):
		_finish(service)
		return

	var npc_state := {
		"schema_version": 1,
		"profile_id": "resident_profile_v1",
		"needs": {"hunger": 0.42, "rest": 0.76},
		"active_goal_id": "seek_food",
		"saved_world_time_seconds": 43200.0
	}
	if not _expect(service.save_npc_state("resident_001", npc_state), "A valid NPC life state must save atomically."):
		_finish(service)
		return
	var loaded_npc_state := service.load_npc_state("resident_001")
	if not _expect(loaded_npc_state.get("profile_id", "") == "resident_profile_v1" and is_equal_approx(float(loaded_npc_state.get("needs", {}).get("hunger", -1.0)), 0.42), "NPC needs and profile identity must survive save and reload."):
		_finish(service)
		return
	var invalid_npc_state := npc_state.duplicate(true)
	invalid_npc_state["needs"]["hunger"] = 1.5
	if not _expect(not service.save_npc_state("resident_001", invalid_npc_state), "Out-of-range NPC need values must be rejected without overwriting valid state."):
		_finish(service)
		return
	if not _expect(is_equal_approx(float(service.load_npc_state("resident_001").get("needs", {}).get("hunger", -1.0)), 0.42), "Rejected NPC state must preserve the last valid save."):
		_finish(service)
		return

	var population_snapshot := {
		"schema_version": 1,
		"saved_world_time_seconds": 172800.0,
		"members": [{
			"entity_id": "resident_001",
			"entity_kind": "human",
			"species_id": "human",
			"region_id": "district_a",
			"age_days": 7000.0,
			"saved_world_time_seconds": 172800.0,
			"sex": "female",
			"household_id": "home_01",
			"parent_ids": PackedStringArray(["parent_a", "parent_b"]),
			"reproduction_cooldown_days": 12.0,
			"life_stage": "adult",
			"traits": {"stamina": 0.75, "hair": "black"},
			"profile_path": "res://data/population/human_resident_population.tres"
		}],
		"pending_births": [{
			"offspring_id": "resident_child_001",
			"region_id": "district_a",
			"species_id": "human",
			"profile_path": "res://data/population/human_resident_population.tres",
			"parent_ids": PackedStringArray(["parent_a", "parent_b"]),
			"household_id": "home_01",
			"inherited_traits": {"stamina": 0.65},
			"due_world_time_seconds": 190000.0,
			"ready_emitted": false
		}],
		"birth_counts_by_day": {"2": 1}
	}
	if not _expect(service.save_population_snapshot(population_snapshot), "A valid population and pending-birth snapshot must save atomically."):
		_finish(service)
		return
	var loaded_population := service.load_population_snapshot()
	if not _expect(loaded_population.get("members", []).size() == 1 and loaded_population.get("pending_births", []).size() == 1, "Population members and scheduled offspring must reload together."):
		_finish(service)
		return
	var invalid_population := population_snapshot.duplicate(true)
	invalid_population["members"].append(invalid_population["members"][0].duplicate(true))
	if not _expect(not service.save_population_snapshot(invalid_population), "Duplicate population identities must be rejected."):
		_finish(service)
		return
	if not _expect(service.load_population_snapshot().get("members", []).size() == 1, "Rejected population snapshots must preserve the previous valid population save."):
		_finish(service)
		return

	var social_snapshot := {
		"schema_version": 1,
		"households": [{
			"household_id": "home_01",
			"region_id": "district_a",
			"household_type": "family",
			"residence_id": "residence_01",
			"members": PackedStringArray(["resident_001", "resident_002"])
		}],
		"relationships": [{
			"entity_a_id": "resident_001",
			"entity_b_id": "resident_002",
			"relationship_type": "family",
			"affinity": 0.8,
			"trust": 0.9,
			"familiarity": 1.0
		}]
	}
	if not _expect(service.save_social_snapshot(social_snapshot), "Household and relationship state must save atomically together."):
		_finish(service)
		return
	var loaded_social := service.load_social_snapshot()
	if not _expect(loaded_social.get("households", []).size() == 1 and loaded_social.get("relationships", []).size() == 1, "Household and relationship records must reload together."):
		_finish(service)
		return
	var invalid_social := social_snapshot.duplicate(true)
	invalid_social["relationships"][0]["trust"] = 2.0
	if not _expect(not service.save_social_snapshot(invalid_social) and service.load_social_snapshot().get("relationships", []).size() == 1, "Invalid social state must be rejected without damaging the last valid snapshot."):
		_finish(service)
		return

	var invalid_profile := profile.duplicate(true)
	invalid_profile["foundation_id"] = "not_a_real_foundation"
	if not _expect(not service.save_character_appearance(invalid_profile), "Invalid profile must be rejected."):
		_finish(service)
		return
	if not _expect(service.load_progress().get("objective_id", "") == "find_the_marker", "Rejecting a profile must not damage saved mission progress."):
		_finish(service)
		return
	if not _expect(not service.save_progress("", true, checkpoint), "Empty objective IDs must be rejected."):
		_finish(service)
		return
	if not _expect(not service.save_progress("find_the_marker", true, Vector3(INF, 0.0, 0.0)), "Non-finite checkpoints must be rejected."):
		_finish(service)
		return
	if not _expect(service.load_character_appearance().get("foundation_id", "") == "neutral", "Rejected writes must preserve the previous valid profile."):
		_finish(service)
		return

	var active_file := FileAccess.open(SaveService.SAVE_PATH, FileAccess.READ)
	if not _expect(active_file != null, "A committed save must be readable before recovery testing."):
		_finish(service)
		return
	var saved_bytes := active_file.get_buffer(active_file.get_length())
	active_file.close()
	var backup_file := FileAccess.open(SaveService.BACKUP_PATH, FileAccess.WRITE)
	if not _expect(backup_file != null, "Recovery backup fixture must be writable."):
		_finish(service)
		return
	backup_file.store_buffer(saved_bytes)
	backup_file.close()
	var corrupt_file := FileAccess.open(SaveService.SAVE_PATH, FileAccess.WRITE)
	if not _expect(corrupt_file != null, "Corrupt-save fixture must be writable."):
		_finish(service)
		return
	corrupt_file.store_string("[broken")
	corrupt_file.close()
	var recovered_progress: Dictionary = service.load_progress()
	if not _expect(recovered_progress.get("objective_id", "") == "find_the_marker", "A valid backup must restore a corrupt active save."):
		_finish(service)
		return
	if not _expect(service.load_character_appearance().get("foundation_id", "") == "neutral", "Recovery must preserve character appearance from the backup."):
		_finish(service)
		return
	if not _expect(not FileAccess.file_exists(SaveService.BACKUP_PATH), "A successfully restored backup must become the active save, not remain stale."):
		_finish(service)
		return

	var invalid_active := FileAccess.open(SaveService.SAVE_PATH, FileAccess.WRITE)
	invalid_active.store_string("[invalid_active")
	invalid_active.close()
	var invalid_backup := FileAccess.open(SaveService.BACKUP_PATH, FileAccess.WRITE)
	invalid_backup.store_string("[invalid_backup")
	invalid_backup.close()
	var unreadable_progress: Dictionary = service.load_progress()
	if not _expect(unreadable_progress.is_empty(), "Two invalid save candidates must not be presented as valid progress."):
		_finish(service)
		return
	if not _expect(FileAccess.file_exists(SaveService.SAVE_PATH) and FileAccess.file_exists(SaveService.BACKUP_PATH), "When neither save candidate is valid, preserve both originals for manual recovery."):
		_finish(service)
		return

	print("PASS: atomic saves, NPC and population state persistence, profile/progress reload, invalid-write preservation, valid-backup recovery, and preservation when all save candidates are invalid.")
	_finish(service, 0)

func _finish(service: Node, exit_code: int = 1) -> void:
	service.queue_free()
	await process_frame
	_cleanup_files()
	quit(exit_code)

func _cleanup_files() -> void:
	for path in [SaveService.SAVE_PATH, SaveService.TEMP_PATH, SaveService.BACKUP_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	return false
