extends SceneTree

const Installer = preload("res://scripts/updates/content_pack_installer.gd")

func _initialize() -> void:
	var valid_entries := PackedStringArray(["district/market.glb", "district/materials/stone.png", "narrative/intro.json", "audio/ambience.ogg"])
	if not _expect(Installer.validate_archive_entries(valid_entries).is_empty(), "Approved data and asset types must pass archive validation."):
		return
	for unsafe_path in ["../escape.glb", "/absolute.glb", "district\\escape.glb", "C:/drive.glb"]:
		if not _expect(not Installer.validate_archive_entries(PackedStringArray([unsafe_path])).is_empty(), "Unsafe archive paths must be rejected: " + unsafe_path):
			return
	for forbidden in ["scripts/update.gd", "scenes/remote.tscn", "plugins/native.gdextension", "bin/native.so"]:
		if not _expect(not Installer.validate_archive_entries(PackedStringArray([forbidden])).is_empty(), "Executable or engine-resource content must be rejected: " + forbidden):
			return

	var temp_path := "user://content_pack_hash_test.bin"
	var bytes := "GOOD_AND_EVIL_CONTENT_PACK_TEST".to_utf8_buffer()
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if not _expect(file != null, "Hash test fixture must be writable."):
		return
	file.store_buffer(bytes)
	file.close()
	var expected_hash := _hash_bytes(bytes)
	if not _expect(Installer.verify_file(temp_path, bytes.size(), expected_hash).is_empty(), "Matching file size and SHA-256 must pass."):
		return
	if not _expect(not Installer.verify_file(temp_path, bytes.size() + 1, expected_hash).is_empty(), "Mismatched file size must fail."):
		return
	if not _expect(not Installer.verify_file(temp_path, bytes.size(), "0".repeat(64)).is_empty(), "Mismatched SHA-256 must fail."):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))

	if not _test_archive_extract_and_activation():
		return
	print("PASS: content pack integrity, archive safety, extraction and activation tests.")
	quit(0)

func _test_archive_extract_and_activation() -> bool:
	var archive_path := "user://content_pack_fixture.zip"
	var staging_path := "user://content_pack_staging_test"
	var active_path := "user://content_pack_active_test"
	var backup_path := "user://content_pack_backup_test"
	var expected_bytes := "{\"district\":\"starter\",\"schema\":1}".to_utf8_buffer()
	var packer := ZIPPacker.new()
	if not _expect(packer.open(archive_path) == OK, "ZIP fixture must open for writing."):
		return false
	if not _expect(packer.start_file("metadata/pack.json") == OK, "ZIP fixture entry must start."):
		packer.close()
		return false
	packer.write_file(expected_bytes)
	packer.close_file()
	packer.close()
	if not _expect(Installer.verify_file(archive_path, FileAccess.get_file_as_bytes(archive_path).size(), _hash_file(archive_path)).is_empty(), "Generated ZIP fixture must pass its exact hash and size."):
		return false
	if not _expect(Installer.extract_archive(archive_path, staging_path).is_empty(), "A valid ZIP fixture must extract to staging."):
		return false
	var staged_file := staging_path.path_join("metadata/pack.json")
	if not _expect(FileAccess.file_exists(staged_file), "Expected content must exist in staging."):
		return false
	var active_absolute := ProjectSettings.globalize_path(active_path)
	if not _expect(DirAccess.make_dir_recursive_absolute(active_absolute) == OK, "Active content fixture directory must be created."):
		return false
	var old_file := FileAccess.open(active_path.path_join("previous.json"), FileAccess.WRITE)
	if not _expect(old_file != null, "Previous active content fixture must be writable."):
		return false
	old_file.store_string("previous-good-content")
	old_file.close()
	if not _expect(Installer.activate_staged_pack(staging_path, active_path, backup_path).is_empty(), "Staged content must activate successfully."):
		return false
	if not _expect(FileAccess.file_exists(active_path.path_join("metadata/pack.json")), "New content must be present at the active path."):
		return false
	if not _expect(FileAccess.file_exists(backup_path.path_join("previous.json")), "Previous active content must remain available as backup."):
		return false
	Installer._remove_tree(ProjectSettings.globalize_path(active_path))
	Installer._remove_tree(ProjectSettings.globalize_path(backup_path))
	Installer._remove_tree(ProjectSettings.globalize_path(staging_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archive_path))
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
