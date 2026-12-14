extends SceneTree

const Installer = preload("res://scripts/updates/content_pack_installer.gd")

func _initialize() -> void:
	var valid := PackedStringArray(["district/market.glb", "district/materials/stone.png", "narrative/intro.json", "audio/ambience.ogg"])
	if not _expect(Installer.validate_archive_entries(valid).is_empty(), "Approved asset types must pass."):
		return
	var unsafe := "district" + String.chr(92) + "escape.glb"
	for path in ["../escape.glb", "/absolute.glb", unsafe, "C:/drive.glb"]:
		if not _expect(not Installer.validate_archive_entries(PackedStringArray([path])).is_empty(), "Unsafe path must be rejected: " + path):
			return
	for path in ["scripts/update.gd", "scenes/remote.tscn", "plugins/native.gdextension", "bin/native.so"]:
		if not _expect(not Installer.validate_archive_entries(PackedStringArray([path])).is_empty(), "Executable content must be rejected: " + path):
			return
	var temp := "user://content_pack_hash_test.bin"
	var bytes := "GOOD_AND_EVIL_CONTENT_PACK_TEST".to_utf8_buffer()
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not _expect(file != null, "Hash fixture must be writable."):
		return
	file.store_buffer(bytes)
	file.close()
	if not _expect(Installer.verify_file(temp, bytes.size(), _hash_bytes(bytes)).is_empty(), "Matching size and hash must pass."):
		return
	if not _expect(not Installer.verify_file(temp, bytes.size() + 1, _hash_bytes(bytes)).is_empty(), "Wrong size must fail."):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	if not _test_streaming_extract_and_activation():
		return
	if not _test_interrupted_activation_recovery():
		return
	if not _test_casefold_and_windows_path_safety():
		return
	if not _test_startup_recovery_scan():
		return
	if not _test_recovery_rejects_external_paths():
		return
	print("PASS: GAE streaming extraction, activation and recovery.")
	quit(0)

func _test_streaming_extract_and_activation() -> bool:
	var package := "user://content_pack_fixture.gae"
	var staging := "user://content_pack_staging_test"
	var active := "user://content_pack_active_test"
	var backup := "user://content_pack_backup_test"
	var payload := JSON.stringify({"district":"starter","schema":1}).to_utf8_buffer()
	if not _write_pack_fixture(package, [{"path":"metadata/pack.json","bytes":payload}]):
		return false
	var package_size := FileAccess.get_file_as_bytes(package).size()
	if not _expect(Installer.verify_file(package, package_size, _hash_file(package)).is_empty(), "GAE fixture hash must pass."):
		return false
	var extraction_errors := Installer.extract_archive(package, staging)
	if not _expect(extraction_errors.is_empty(), "GAE fixture must stream into staging. Errors: " + str(extraction_errors)):
		return false
	if not _expect(FileAccess.get_file_as_string(staging.path_join("metadata/pack.json")) == payload.get_string_from_utf8(), "Streamed bytes must be preserved."):
		return false
	var active_abs := ProjectSettings.globalize_path(active)
	if not _expect(DirAccess.make_dir_recursive_absolute(active_abs) == OK, "Active fixture directory must be created."):
		return false
	var old := FileAccess.open(active.path_join("previous.json"), FileAccess.WRITE)
	if not _expect(old != null, "Old active fixture must be writable."):
		return false
	old.store_string("previous-good-content")
	old.close()
	if not _expect(Installer.activate_staged_pack(staging, active, backup).is_empty(), "Staged pack must activate."):
		return false
	if not _expect(FileAccess.file_exists(active.path_join("metadata/pack.json")), "New content must be active."):
		return false
	if not _expect(FileAccess.file_exists(backup.path_join("previous.json")), "Previous content must remain in backup."):
		return false
	Installer._remove_tree(active_abs)
	Installer._remove_tree(ProjectSettings.globalize_path(backup))
	Installer._remove_tree(ProjectSettings.globalize_path(staging))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(package))
	return true

func _test_interrupted_activation_recovery() -> bool:
	var active := ProjectSettings.globalize_path("user://content_recovery_active")
	var staging := ProjectSettings.globalize_path("user://content_recovery_staging")
	var backup := ProjectSettings.globalize_path("user://content_recovery_backup")
	var journal_path := active + ".activation.json"
	Installer._remove_tree(active)
	Installer._remove_tree(staging)
	Installer._remove_tree(backup)
	DirAccess.remove_absolute(journal_path)
	if not _expect(DirAccess.make_dir_recursive_absolute(backup) == OK, "Recovery backup must be created."):
		return false
	var old := FileAccess.open(backup.path_join("previous.json"), FileAccess.WRITE)
	if not _expect(old != null, "Recovery backup file must be writable."):
		return false
	old.store_string("last-known-good")
	old.close()
	if not _expect(DirAccess.make_dir_recursive_absolute(staging) == OK, "Recovery staging must be created."):
		return false
	var journal := {"schema":1,"active":active,"staging":staging,"backup":backup,"had_active":true}
	var jf := FileAccess.open(journal_path, FileAccess.WRITE)
	if not _expect(jf != null, "Recovery journal must be writable."):
		return false
	jf.store_string(JSON.stringify(journal))
	jf.close()
	if not _expect(Installer.recover_pending_activation(active, staging.get_base_dir(), backup.get_base_dir()).is_empty(), "Interrupted activation must recover."):
		return false
	if not _expect(FileAccess.get_file_as_string(active.path_join("previous.json")) == "last-known-good", "Recovery must restore previous content."):
		return false
	if not _expect(DirAccess.dir_exists_absolute(staging), "Staged content must remain for retry."):
		return false
	Installer._remove_tree(active)
	Installer._remove_tree(staging)
	DirAccess.remove_absolute(journal_path)
	return true

func _test_casefold_and_windows_path_safety() -> bool:
	for path in ["district/CON.glb", "district/LPT1.txt", "district/market.glb.", "district/space name.glb", "district/église.glb"]:
		if not _expect(not Installer.validate_archive_entries(PackedStringArray([path])).is_empty(), "Cross-platform unsafe or non-portable path must be rejected: " + path):
			return false
	if not _expect(not Installer.validate_archive_entries(PackedStringArray(["District/market.glb", "district/market.glb"])).is_empty(), "Case-folded duplicate paths must be rejected on all platforms."):
		return false
	return true

func _test_startup_recovery_scan() -> bool:
	var root := "user://content_recovery_scan"
	var root_abs := ProjectSettings.globalize_path(root)
	var active := root_abs.path_join("district_intro")
	var staging := ProjectSettings.globalize_path("user://content_recovery_scan_staging")
	var backup := ProjectSettings.globalize_path("user://content_recovery_scan_backup")
	Installer._remove_tree(root_abs)
	Installer._remove_tree(staging)
	Installer._remove_tree(backup)
	if not _expect(DirAccess.make_dir_recursive_absolute(root_abs) == OK, "Recovery scan root must be created."):
		return false
	if not _expect(DirAccess.make_dir_recursive_absolute(backup) == OK, "Recovery scan backup must be created."):
		return false
	var old := FileAccess.open(backup.path_join("previous.json"), FileAccess.WRITE)
	if not _expect(old != null, "Recovery scan backup file must be writable."):
		return false
	old.store_string("startup-recovered")
	old.close()
	if not _expect(DirAccess.make_dir_recursive_absolute(staging) == OK, "Recovery scan staging must be created."):
		return false
	var journal := {"schema":1,"active":active,"staging":staging,"backup":backup,"had_active":true}
	var jf := FileAccess.open(active + ".activation.json", FileAccess.WRITE)
	if not _expect(jf != null, "Recovery scan journal must be writable."):
		return false
	jf.store_string(JSON.stringify(journal))
	jf.close()
	var recovery_errors := Installer.recover_all_pending_activations(root, staging.get_base_dir(), backup.get_base_dir())
	if not _expect(recovery_errors.is_empty(), "Startup recovery scan must restore interrupted packs: " + str(recovery_errors)):
		return false
	if not _expect(FileAccess.get_file_as_string(active.path_join("previous.json")) == "startup-recovered", "Startup recovery scan must restore last-known-good content."):
		return false
	Installer._remove_tree(root_abs)
	Installer._remove_tree(staging)
	Installer._remove_tree(backup)
	return true


func _test_recovery_rejects_external_paths() -> bool:
	var active := ProjectSettings.globalize_path("user://journal_guard_active")
	var external_staging := ProjectSettings.globalize_path("user://outside_staging_target")
	var external_backup := ProjectSettings.globalize_path("user://outside_backup_target")
	var safe_staging_root := ProjectSettings.globalize_path("user://managed_staging")
	var safe_backup_root := ProjectSettings.globalize_path("user://managed_backups")
	for path in [active, external_staging, external_backup, safe_staging_root, safe_backup_root]:
		Installer._remove_tree(path)
	DirAccess.remove_absolute(active + ".activation.json")
	if not _expect(DirAccess.make_dir_recursive_absolute(external_backup) == OK, "External recovery target must be created."):
		return false
	var sentinel := FileAccess.open(external_backup.path_join("keep.txt"), FileAccess.WRITE)
	if not _expect(sentinel != null, "External recovery sentinel must be writable."):
		return false
	sentinel.store_string("must-not-move")
	sentinel.close()
	if not _expect(DirAccess.make_dir_recursive_absolute(external_staging) == OK, "External staging target must be created."):
		return false
	var journal := {"schema":1,"active":active,"staging":external_staging,"backup":external_backup,"had_active":true}
	var journal_file := FileAccess.open(active + ".activation.json", FileAccess.WRITE)
	if not _expect(journal_file != null, "Malicious recovery journal fixture must be writable."):
		return false
	journal_file.store_string(JSON.stringify(journal))
	journal_file.close()
	var errors := Installer.recover_pending_activation(active, safe_staging_root, safe_backup_root)
	if not _expect(not errors.is_empty(), "Recovery must reject journal paths outside managed directories."):
		return false
	if not _expect(FileAccess.file_exists(external_backup.path_join("keep.txt")), "Rejected recovery must preserve the external backup."):
		return false
	Installer._remove_tree(external_staging)
	Installer._remove_tree(external_backup)
	DirAccess.remove_absolute(active + ".activation.json")
	return true

func _write_pack_fixture(path: String, entries: Array) -> bool:
	var payload := PackedByteArray()
	var indexed: Array[Dictionary] = []
	var offset := 0
	for item in entries:
		var bytes: PackedByteArray = item["bytes"]
		indexed.append({"path":item["path"],"size_bytes":bytes.size(),"offset":offset,"sha256":_hash_bytes(bytes)})
		payload.append_array(bytes)
		offset += bytes.size()
	var header := JSON.stringify({"format_version":1,"entries":indexed}).to_utf8_buffer()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _expect(file != null, "GAE fixture must be writable."):
		return false
	file.store_buffer("GAEPACK1".to_ascii_buffer())
	file.store_64(header.size())
	file.store_buffer(header)
	file.store_buffer(payload)
	file.close()
	return true

func _hash_bytes(bytes: PackedByteArray) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish().hex_encode()

func _hash_file(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	while file.get_position() < file.get_length():
		var chunk := file.get_buffer(65536)
		if chunk.is_empty():
			file.close()
			return ""
		context.update(chunk)
	file.close()
	return context.finish().hex_encode()

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
