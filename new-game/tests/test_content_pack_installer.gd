extends SceneTree

const Installer = preload("res://scripts/updates/content_pack_installer.gd")

func _initialize() -> void:
	var valid_entries := PackedStringArray(["district/market.glb", "district/materials/stone.png", "narrative/intro.json", "audio/ambience.ogg"])
	if not _expect(Installer.validate_archive_entries(valid_entries).is_empty(), "Approved data and asset types must pass archive validation."):
		return
	for unsafe_path in ["../escape.glb", "/absolute.glb", "district\\\\escape.glb", "C:/drive.glb"]:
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
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	var expected_hash := context.finish().hex_encode()
	if not _expect(Installer.verify_file(temp_path, bytes.size(), expected_hash).is_empty(), "Matching file size and SHA-256 must pass."):
		return
	if not _expect(not Installer.verify_file(temp_path, bytes.size() + 1, expected_hash).is_empty(), "Mismatched file size must fail."):
		return
	if not _expect(not Installer.verify_file(temp_path, bytes.size(), "0".repeat(64)).is_empty(), "Mismatched SHA-256 must fail."):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
	print("PASS: content pack path, file integrity and executable-content rejection tests.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
