extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var updater := AppUpdateCoordinator.new()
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
	assert(updater._validate_release(valid_release).is_empty(), "Valid signed-release payload should pass schema validation.")
	var wrong_package := valid_release.duplicate(true)
	wrong_package["package_id"] = "com.example.other"
	assert(not updater._validate_release(wrong_package).is_empty(), "Wrong package identity must be rejected.")
	var invalid_url := valid_release.duplicate(true)
	invalid_url["apk_url"] = "http://updates.example.com/app.apk"
	assert(not updater._validate_release(invalid_url).is_empty(), "Non-HTTPS APK URL must be rejected.")
	var invalid_hash := valid_release.duplicate(true)
	invalid_hash["apk_sha256"] = "not-a-hash"
	assert(not updater._validate_release(invalid_hash).is_empty(), "Malformed APK hash must be rejected.")
	var invalid_version := valid_release.duplicate(true)
	invalid_version["version_code"] = 12
	invalid_version["minimum_supported_version_code"] = 13
	assert(not updater._validate_release(invalid_version).is_empty(), "Minimum version cannot exceed the release version.")
	updater.free()
	print("APP UPDATE CONTRACT TESTS PASSED")
	quit(0)
