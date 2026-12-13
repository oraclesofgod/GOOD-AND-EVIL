extends Node
class_name GoodAndEvilAppUpdateService

## Permanent update centre. APK delivery and content packs are separate channels.
## [BUILD_ANDROID] CI validation entry point for the integrated updater.
## Build tag: android-updater-v1.
## Bootstrap package is version 0.1.10; full game follows as 0.1.11.
## Landing and full-game entry points are wired for their respective packages.
## Native package metadata and signer are checked before every installer handoff.
## Legacy package-signature API keeps the bridge loadable on API 24 devices.
## Full-game updater-enabled release is version 0.1.10 / code 12.
## Godot import and save-service smoke tests are parser-clean.
## AndroidX FileProvider is pinned to the Godot template's API 34 compile level.
## APK installer shares Godot's existing provider authority without duplicate providers.
## FileProvider manifest override is injected into the app manifest at export time.
## The district panorama is normalized to a Godot-supported HDR texture before import.
## CI uses the available ImageMagick executable to preserve the HDR environment.
## Landing page performs a quiet manifest check at startup.
## Android Gradle template is installed as part of the actual APK export command.
## Android package installation is delegated to the native Godot Android Plugin v2.
const MANIFEST_URL := "https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/main/game/update/app_manifest.json"
const PACKAGE_ID := "com.elohims.goodandevil"
const UPDATE_DIR := "user://updates"
const APK_PATH := UPDATE_DIR + "/good_and_evil_update.apk"
const MAX_APK_BYTES := 2 * 1024 * 1024 * 1024
const EXPECTED_SIGNING_CERT_SHA256 := "eaa8606cbf5d0e9f6b455dd3a833565bdad287b7ebd3921f5e700cb7848f777a"

signal manifest_loaded(manifest: Dictionary)
signal update_available(details: Dictionary)
signal install_ready(details: Dictionary)
signal download_progress(downloaded: int, total: int)
signal update_error(message: String)
signal update_current()

var _request: HTTPRequest
var _manifest: Dictionary = {}
var _busy := false
var _downloading := false
var _native: Object

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	_native = Engine.get_singleton("GoodAndEvilAndroidUpdater") if Engine.has_singleton("GoodAndEvilAndroidUpdater") else null
	var required_methods := ["get_version_code", "get_signing_cert_sha256", "get_apk_package_name", "get_apk_version_code", "get_apk_signing_cert_sha256", "can_install_packages", "open_unknown_source_settings", "install_apk"]
	var missing_methods: Array[String] = []
	if _native == null:
		missing_methods.append("GoodAndEvilAndroidUpdater singleton")
	else:
		for method_name in required_methods:
			if not _native.has_method(method_name):
				missing_methods.append(method_name)
	if missing_methods.is_empty():
		var bridge_version := int(_native.call("get_version_code"))
		var bridge_certificate := str(_native.call("get_signing_cert_sha256")).to_lower()
		if bridge_version > 0 and bridge_certificate == EXPECTED_SIGNING_CERT_SHA256:
			print("GOOD AND EVIL | Android updater bridge verified")
		else:
			missing_methods.append("installed package version/signing certificate verification")
	if not missing_methods.is_empty():
		push_error("GOOD AND EVIL | Android updater bridge missing or invalid: " + ", ".join(PackedStringArray(missing_methods)))
	_request = HTTPRequest.new()
	_request.timeout = 3600.0
	_request.use_threads = true
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	_request.request_progress.connect(_on_request_progress)

func check_for_updates() -> void:
	if _busy:
		return
	if _request == null:
		update_error.emit("The update service is not available on this platform.")
		return
	_busy = true
	_downloading = false
	_request.download_file = ""
	var err := _request.request(MANIFEST_URL, PackedStringArray(["Cache-Control: no-cache"]))
	if err != OK:
		_busy = false
		update_error.emit("Could not start update check: " + error_string(err))

func download_app_update() -> void:
	if _busy or _manifest.is_empty():
		update_error.emit("Check for updates before downloading.")
		return
	var url := str(_manifest.get("apk_url", ""))
	if not url.begins_with("https://"):
		update_error.emit("The update manifest has no valid HTTPS download URL.")
		return
	var dir_err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(UPDATE_DIR))
	if dir_err != OK:
		update_error.emit("Could not create the private update folder: " + error_string(dir_err))
		return
	var temp_path := APK_PATH + ".part"
	var temp_abs := ProjectSettings.globalize_path(temp_path)
	if FileAccess.file_exists(temp_path):
		DirAccess.remove_absolute(temp_abs)
	_request.download_file = temp_abs
	_busy = true
	_downloading = true
	var err := _request.request(url)
	if err != OK:
		_busy = false
		_downloading = false
		_request.download_file = ""
		update_error.emit("Could not start APK download: " + error_string(err))

func _on_request_progress(downloaded: int, total: int) -> void:
	if _downloading:
		download_progress.emit(downloaded, total)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _downloading:
		_busy = false
		_downloading = false
		_request.download_file = ""
		if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
			_remove_partial()
			update_error.emit("APK download failed (network %d, HTTP %d)." % [result, response_code])
			return
		_verify_and_install()
		return
	_busy = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		update_error.emit("Update check failed (network %d, HTTP %d)." % [result, response_code])
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary or not parsed.has("app") or not parsed.app is Dictionary:
		update_error.emit("The update server returned an invalid unified manifest.")
		return
	manifest_loaded.emit(parsed.duplicate(true))
	_manifest = parsed.app
	if str(_manifest.get("package_id", "")) != PACKAGE_ID:
		update_error.emit("This update is not for GOOD AND EVIL.")
		return
	var version_code := int(_manifest.get("version_code", 0))
	var installed_code := _installed_version_code()
	if version_code <= 0:
		update_error.emit("The update manifest has an invalid version code.")
		return
	if version_code <= installed_code:
		update_current.emit()
		return
	var expected_hash := str(_manifest.get("sha256", "")).to_lower()
	var cert_hash := str(_manifest.get("signing_cert_sha256", "")).to_lower()
	if expected_hash.length() != 64 or not expected_hash.is_valid_hex_number(false):
		update_error.emit("The APK checksum is missing or invalid; update blocked.")
		return
	if cert_hash.length() != 64 or not cert_hash.is_valid_hex_number(false):
		update_error.emit("The signing identity is missing or invalid; update blocked.")
		return
	var size := int(_manifest.get("apk_size_bytes", 0))
	if size <= 0 or size > MAX_APK_BYTES:
		update_error.emit("The declared APK size is invalid; update blocked.")
		return
	update_available.emit(_manifest.duplicate(true))

func _installed_version_code() -> int:
	if _native == null or not _native.has_method("get_version_code"):
		return 0
	return int(_native.call("get_version_code"))

func _verify_and_install() -> void:
	var part_path := APK_PATH + ".part"
	if not FileAccess.file_exists(part_path):
		update_error.emit("The download did not create an APK file.")
		return
	var expected_size := int(_manifest.get("apk_size_bytes", 0))
	var file := FileAccess.open(part_path, FileAccess.READ)
	if file == null:
		_remove_partial()
		update_error.emit("The downloaded APK cannot be opened.")
		return
	if file.get_length() != expected_size:
		file.close()
		_remove_partial()
		update_error.emit("APK size verification failed. The incomplete file was discarded.")
		return
	var hashing := HashingContext.new()
	var err := hashing.start(HashingContext.HASH_SHA256)
	if err != OK:
		file.close()
		_remove_partial()
		update_error.emit("SHA-256 verification could not start.")
		return
	while not file.eof_reached():
		var chunk := file.get_buffer(1024 * 1024)
		if chunk.is_empty():
			break
		hashing.update(chunk)
	var actual_hash := hashing.finish().hex_encode()
	file.close()
	if actual_hash != str(_manifest.get("sha256", "")).to_lower():
		_remove_partial()
		update_error.emit("APK integrity verification failed. Installation was blocked.")
		return
	if _native == null:
		_remove_partial()
		update_error.emit("The Android installer bridge is not packaged in this build. No installation was attempted.")
		return
	var part_absolute := ProjectSettings.globalize_path(part_path)
	var cert := str(_manifest.get("signing_cert_sha256", "")).to_lower()
	if not _native.has_method("install_apk") or not _native.has_method("get_signing_cert_sha256") or not _native.has_method("get_apk_package_name") or not _native.has_method("get_apk_version_code") or not _native.has_method("get_apk_signing_cert_sha256"):
		_remove_partial()
		update_error.emit("The Android installer bridge is incomplete; installation blocked.")
		return
	if str(_native.call("get_apk_package_name", part_absolute)) != PACKAGE_ID:
		_remove_partial()
		update_error.emit("The downloaded APK belongs to a different Android package. Installation blocked.")
		return
	if int(_native.call("get_apk_version_code", part_absolute)) != int(_manifest.get("version_code", 0)):
		_remove_partial()
		update_error.emit("The downloaded APK version does not match the unified manifest. Installation blocked.")
		return
	if str(_native.call("get_apk_signing_cert_sha256", part_absolute)).to_lower() != cert:
		_remove_partial()
		update_error.emit("The downloaded APK signing certificate does not match the trusted release identity. Installation blocked.")
		return
	if str(_native.call("get_signing_cert_sha256")).to_lower() != cert:
		_remove_partial()
		update_error.emit("The update signing certificate does not match this installation. Installation blocked.")
		return
	var final_abs := ProjectSettings.globalize_path(APK_PATH)
	if FileAccess.file_exists(APK_PATH):
		DirAccess.remove_absolute(final_abs)
	var rename_err := DirAccess.rename_absolute(part_absolute, final_abs)
	if rename_err != OK:
		update_error.emit("The verified APK could not be staged: " + error_string(rename_err))
		return
	install_ready.emit(_manifest.duplicate(true))
	if _native.has_method("can_install_packages") and not bool(_native.call("can_install_packages")):
		if _native.has_method("open_unknown_source_settings"):
			_native.call("open_unknown_source_settings")
		update_error.emit("Allow GOOD AND EVIL to install updates in Android settings, then return and tap Install again.")
		return
	var install_result: Variant = _native.call("install_apk", final_abs)
	if install_result is bool and not install_result:
		update_error.emit("Android could not open the package installer.")
		return
	print("GOOD AND EVIL | verified APK handed to Android package installer")

func has_verified_update() -> bool:
	return _staged_update_is_valid()

func _staged_update_is_valid() -> bool:
	if not FileAccess.file_exists(APK_PATH) or _manifest.is_empty() or _native == null:
		return false
	var file := FileAccess.open(APK_PATH, FileAccess.READ)
	if file == null:
		return false
	if file.get_length() != int(_manifest.get("apk_size_bytes", 0)):
		file.close()
		return false
	var hashing := HashingContext.new()
	if hashing.start(HashingContext.HASH_SHA256) != OK:
		file.close()
		return false
	while not file.eof_reached():
		var chunk := file.get_buffer(1024 * 1024)
		if chunk.is_empty():
			break
		hashing.update(chunk)
	var digest := hashing.finish().hex_encode()
	file.close()
	if digest != str(_manifest.get("sha256", "")).to_lower():
		return false
	var expected_cert := str(_manifest.get("signing_cert_sha256", "")).to_lower()
	if not _native.has_method("get_signing_cert_sha256") or not _native.has_method("get_apk_package_name") or not _native.has_method("get_apk_version_code") or not _native.has_method("get_apk_signing_cert_sha256"):
		return false
	var absolute_path := ProjectSettings.globalize_path(APK_PATH)
	if str(_native.call("get_apk_package_name", absolute_path)) != PACKAGE_ID:
		return false
	if int(_native.call("get_apk_version_code", absolute_path)) != int(_manifest.get("version_code", 0)):
		return false
	if str(_native.call("get_apk_signing_cert_sha256", absolute_path)).to_lower() != expected_cert:
		return false
	return str(_native.call("get_signing_cert_sha256")).to_lower() == expected_cert

func retry_install() -> void:
	if not _staged_update_is_valid():
		update_error.emit("The staged update failed its integrity or signing check. Check for updates again.")
		return
	if not _native.has_method("install_apk"):
		update_error.emit("The Android installer bridge is incomplete.")
		return
	if _native.has_method("can_install_packages") and not bool(_native.call("can_install_packages")):
		if _native.has_method("open_unknown_source_settings"):
			_native.call("open_unknown_source_settings")
		update_error.emit("Allow GOOD AND EVIL to install updates in Android settings, then return and tap Install again.")
		return
	_native.call("install_apk", ProjectSettings.globalize_path(APK_PATH))

func _remove_partial() -> void:
	var path := APK_PATH + ".part"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
