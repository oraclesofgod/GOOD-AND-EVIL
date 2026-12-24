extends SceneTree

const AppUpdater = preload("res://scripts/updates/app_update_coordinator.gd")
const MainMenu = preload("res://scripts/ui/main_menu.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var updater := AppUpdater.new()
	updater.expected_channel = "stable"
	updater.expected_package_id = "com.elohims.goodandevil"
	updater._installed_version_code = 12
	var valid_release := {
		"schema_version": 1,
		"channel": "stable",
		"package_id": "com.elohims.goodandevil",
		"app_version": "0.2.0",
		"version_code": 13,
		"minimum_supported_version_code": 10,
		"release_notes": "First complete release candidate.",
		"published_at": "2026-12-21T00:00:00Z",
		"expires_at": "2026-12-27T00:00:00Z",
		"apk_url": "https://updates.elohims.website/good-and-evil/0.2.0.apk",
		"apk_size_bytes": 104857600,
		"apk_sha256": "a".repeat(64),
		"signing_cert_sha256": "b".repeat(64),
		"mandatory": false
	}
	if not _expect(updater._validate_release(valid_release).is_empty(), "Valid signed-release payload should pass schema validation."):
		return
	if not _expect(not MainMenu.should_block_gameplay(false, AppUpdater.State.CHECKING, {}), "Development builds must not be blocked by the production update gate."):
		return
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.CHECKING, {}), "Production gameplay must be blocked immediately while the release check is pending."):
		return
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.FAILED, {}), "Production gameplay must remain blocked when update status cannot be verified."):
		return
	if not _expect(not MainMenu.should_block_gameplay(true, AppUpdater.State.FAILED, valid_release), "A failed optional download must not block gameplay after the signed manifest was verified."):
		return
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.FAILED, {}), "A failed manifest check without a verified release must keep production gameplay locked."):
		return
	var mandatory_for_gate := valid_release.duplicate(true)
	mandatory_for_gate["mandatory"] = true
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.FAILED, mandatory_for_gate), "A failed mandatory download must continue blocking gameplay."):
		return
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.IDLE, {}), "An idle production updater must not unlock gameplay before a release check has verified the app is current."):
		return
	if not _expect(not MainMenu.should_block_gameplay(true, AppUpdater.State.UP_TO_DATE, valid_release), "A signed manifest confirming the installed version is current must unlock production gameplay."):
		return
	if not _expect(not MainMenu.should_block_gameplay(true, AppUpdater.State.AVAILABLE, valid_release), "An optional update must not block production gameplay."):
		return
	for optional_state in [AppUpdater.State.DOWNLOADING, AppUpdater.State.VERIFYING, AppUpdater.State.READY_TO_INSTALL, AppUpdater.State.INSTALLER_OPENED]:
		if not _expect(not MainMenu.should_block_gameplay(true, optional_state, valid_release), "Optional updates must remain non-blocking while downloading, verifying, ready to install, or after installer handoff."):
			return
		if not _expect(MainMenu.should_block_gameplay(true, optional_state, mandatory_for_gate), "Mandatory updates must remain blocking throughout download, verification and installation."):
			return
	if not _expect(MainMenu.should_block_gameplay(true, AppUpdater.State.AVAILABLE, mandatory_for_gate), "A mandatory production update must block gameplay."):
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
	var no_expiry := valid_release.duplicate(true)
	no_expiry.erase("expires_at")
	if not _expect(not updater._validate_release(no_expiry).is_empty(), "Manifest without expiry must be rejected."):
		return
	var excessive_expiry := valid_release.duplicate(true)
	excessive_expiry["expires_at"] = "2027-01-10T00:00:00Z"
	if not _expect(not updater._validate_release(excessive_expiry).is_empty(), "Manifest validity beyond seven days must be rejected."):
		return
	var expired_manifest := valid_release.duplicate(true)
	expired_manifest["published_at"] = "2020-01-01T00:00:00Z"
	expired_manifest["expires_at"] = "2020-01-02T00:00:00Z"
	if not _expect(not updater._validate_release(expired_manifest).is_empty(), "Expired signed manifest must be rejected."):
		return
	var invalid_expiry_type := valid_release.duplicate(true)
	invalid_expiry_type["expires_at"] = 123456789
	if not _expect(not updater._validate_release(invalid_expiry_type).is_empty(), "Non-string expiry timestamp must be rejected."):
		return
	var future_publication := valid_release.duplicate(true)
	future_publication["published_at"] = "2035-01-01T00:00:00Z"
	future_publication["expires_at"] = "2035-01-02T00:00:00Z"
	if not _expect(not updater._validate_release(future_publication).is_empty(), "Future-dated signed manifest must be rejected."):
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
