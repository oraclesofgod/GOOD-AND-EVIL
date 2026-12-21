extends SceneTree

const AppUpdater = preload("res://scripts/updates/app_update_coordinator.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var updater := AppUpdater.new()
	updater.expected_channel = "stable"
	updater.expected_package_id = "com.elohims.goodandevil.dev"
	updater._installed_version_code = 12
	var valid_release := {
		"schema_version": 1,
		"channel": "stable",
		"package_id": "com.elohims.goodandevil.dev",
		"app_version": "0.2.0",
		"version_code": 13,
		"minimum_supported_version_code": 10,
		"release_notes": "First complete release candidate.",
		"published_at": "2026-12-21T00:00:00Z",
		"apk_url": "https://updates.elohims.website/good-and-evil/0.2.0.apk",
		"apk_size_bytes": 104857600,
		"apk_sha256": "a".repeat(64),
		"signing_cert_sha256": "b".repeat(64),
		"mandatory": false
	}
	if not _expect(updater._validate_release(valid_release).is_empty(), "Valid signed-release payload should pass schema validation."):
		return
	if not _expect(not AppUpdater.is_update_mandatory(valid_release, 12), "A supported installation should not be forced to update when the publisher marks the release optional."):
		return
	if not _expect(updater.is_update_mandatory(valid_release, 9), "An installation below minimum_supported_version_code must be forced through the mandatory-update path."):
		return
	var explicitly_mandatory := valid_release.duplicate(true)
	explicitly_mandatory["mandatory"] = true
	if not _expect(updater.is_update_mandatory(explicitly_mandatory, 12), "Publisher-mandatory releases must remain mandatory for supported installations."):
		return
	var wrong_package := valid_release.duplicate(true)
	wrong_package["package_id"] = "com.example.other"
	if not _expect(not updater._validate_release(wrong_package).is_empty(), "Wrong package identity must be rejected."):
		return
	var invalid_url := valid_release.duplicate(true)
	invalid_url["apk_url"] = "http://updates.example.com/app.apk"
	if not _expect(not updater._validate_release(invalid_url).is_empty(), "Non-HTTPS APK URL must be rejected."):
		return
	var invalid_hash := valid_release.duplicate(true)
	invalid_hash["apk_sha256"] = "not-a-hash"
	if not _expect(not updater._validate_release(invalid_hash).is_empty(), "Malformed APK hash must be rejected."):
		return
	var invalid_version := valid_release.duplicate(true)
	invalid_version["version_code"] = 12
	invalid_version["minimum_supported_version_code"] = 13
	if not _expect(not updater._validate_release(invalid_version).is_empty(), "Minimum version cannot exceed the release version."):
		return
	var empty_version := valid_release.duplicate(true)
	empty_version["app_version"] = "  "
	if not _expect(not updater._validate_release(empty_version).is_empty(), "Empty app version must be rejected."):
		return
	var empty_timestamp := valid_release.duplicate(true)
	empty_timestamp["published_at"] = ""
	if not _expect(not updater._validate_release(empty_timestamp).is_empty(), "Empty publication timestamp must be rejected."):
		return
	var empty_notes := valid_release.duplicate(true)
	empty_notes["release_notes"] = ""
	if not _expect(not updater._validate_release(empty_notes).is_empty(), "Empty release notes must be rejected."):
		return
	updater.free()
	print("PASS: application updater manifest and release identity contract.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
