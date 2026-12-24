extends Node
class_name AppUpdateCoordinator
## Native application updater. This is deliberately separate from ContentUpdates:
## it handles executable APKs, while ContentUpdates handles data-only GAE packs.
## Android installation is always handed to the OS package installer for consent.

signal state_changed(state: int, message: String)
signal update_available(release: Dictionary)
signal download_progress(bytes_downloaded: int, bytes_total: int)
signal installation_requested(version_code: int)
signal update_error(message: String)

enum State { IDLE, CHECKING, AVAILABLE, DOWNLOADING, VERIFYING, READY_TO_INSTALL, INSTALLER_OPENED, FAILED, UP_TO_DATE }

const NATIVE_PLUGIN_NAME := "GoodAndEvilAndroidUpdater"
const MANIFEST_SCHEMA_VERSION := 1
const MAX_MANIFEST_BYTES := 256 * 1024
const MAX_APK_BYTES := 1500 * 1024 * 1024
const DOWNLOAD_REDIRECT_LIMIT := 8
const MIN_FREE_SPACE_RESERVE_BYTES := 64 * 1024 * 1024
const DOWNLOAD_PATH := "user://cache/app_updates/pending_update.apk"
const VERIFIED_MANIFEST_CACHE_PATH := "user://cache/app_updates/verified_manifest.json"
const MAX_MANIFEST_LIFETIME_SECONDS := 604800
const MAX_OFFLINE_CACHE_AGE_SECONDS := 259200

@export var manifest_url := ""
@export_multiline var publisher_public_key_pem := ""
@export var expected_package_id := "com.elohims.goodandevil.dev"
@export var expected_channel := "stable"

var state: State = State.IDLE
var release: Dictionary = {}
var _installed_version_code := 0
var _http := HTTPRequest.new()
var _downloaded_bytes := 0
var _total_bytes := 0

func _ready() -> void:
	UpdateBuildConfig.configure_app_updater(self)
	_http.timeout = 45.0
	_http.max_redirects = DOWNLOAD_REDIRECT_LIMIT
	_http.body_size_limit = MAX_MANIFEST_BYTES
	_http.request_completed.connect(_on_request_completed)
	_http.download_file = ""
	add_child(_http)

func _process(_delta: float) -> void:
	if state == State.DOWNLOADING:
		var downloaded := _http.get_downloaded_bytes()
		var total := _http.get_body_size()
		if downloaded > int(release.get("apk_size_bytes", 0)):
			_http.cancel_request()
			_http.download_file = ""
			_http.body_size_limit = MAX_MANIFEST_BYTES
			_remove_download()
			_fail("Application download exceeded the signed manifest size. The partial package was discarded.")
			return
		if downloaded != _downloaded_bytes or (total > 0 and total != _total_bytes):
			_on_download_progress(downloaded, total)

func is_configured() -> bool:
	return _is_https_url(manifest_url) and not publisher_public_key_pem.strip_edges().is_empty() and not expected_package_id.strip_edges().is_empty() and not expected_channel.strip_edges().is_empty()

func check_for_app_update() -> Error:
	if state in [State.CHECKING, State.DOWNLOADING, State.VERIFYING]:
		return ERR_BUSY
	release.clear()
	if OS.get_name() != "Android":
		_set_state(State.FAILED, "Native in-app APK updates are currently Android-only. Desktop releases use the signed desktop distribution channel.")
		return ERR_UNAVAILABLE
	if not _is_https_url(manifest_url):
		return _fail("App update manifest URL is not configured as a valid HTTPS endpoint.")
	if publisher_public_key_pem.strip_edges().is_empty():
		return _fail("Publisher public key is not provisioned. App updates remain safely disabled.")
	if not Engine.has_singleton(NATIVE_PLUGIN_NAME):
		return _fail("Android installer bridge is not packaged in this build. No APK will be downloaded or installed.")
	var bridge: Object = Engine.get_singleton(NATIVE_PLUGIN_NAME)
	for method_name in ["get_version_code", "get_package_name", "get_signing_cert_sha256", "inspect_apk", "can_install_packages", "open_install_permission_settings", "install_apk"]:
		if not bridge.has_method(method_name):
			return _fail("Android installer bridge is incompatible: missing %s()." % method_name)
	var package_name := str(bridge.call("get_package_name"))
	if package_name != expected_package_id:
		return _fail("Installed package identity does not match this release channel.")
	_installed_version_code = int(bridge.call("get_version_code"))
	if _installed_version_code <= 0:
		return _fail("Installed application version code could not be verified.")
	_set_state(State.CHECKING, "Checking the signed application release manifest.")
	var error := _http.request(manifest_url, PackedStringArray(["Accept: application/json"]), HTTPClient.METHOD_GET)
	if error != OK:
		if _load_verified_manifest_cache():
			return OK
		return _fail("Unable to start the application update check.")
	return OK

func download_update() -> Error:
	if state != State.AVAILABLE or release.is_empty():
		return ERR_UNAUTHORIZED
	var bridge: Object = Engine.get_singleton(NATIVE_PLUGIN_NAME)
	if bridge == null or not bridge.has_method("get_signing_cert_sha256"):
		return _fail("Native signing-certificate inspection is unavailable.")
	var free_bytes := _available_space_for_download()
	var required := int(release.get("apk_size_bytes", 0)) + MIN_FREE_SPACE_RESERVE_BYTES
	if free_bytes > 0 and free_bytes < required:
		return _fail("Not enough free storage to download this update safely.")
	var destination := ProjectSettings.globalize_path(DOWNLOAD_PATH)
	var parent_error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
	if parent_error != OK and parent_error != ERR_ALREADY_EXISTS:
		return _fail("Unable to prepare the application update download folder.")
	if FileAccess.file_exists(destination):
		var remove_error := DirAccess.remove_absolute(destination)
		if remove_error != OK:
			return _fail("Unable to replace an earlier incomplete application update.")
	_http.download_file = destination
	_http.body_size_limit = _download_body_limit_for_size(int(release["apk_size_bytes"]))
	_http.timeout = 0.0
	_downloaded_bytes = 0
	_total_bytes = int(release.get("apk_size_bytes", 0))
	_set_state(State.DOWNLOADING, "Downloading application update. Your current installation remains untouched.")
	var error := _http.request(str(release["apk_url"]), PackedStringArray(["Accept: application/vnd.android.package-archive"]), HTTPClient.METHOD_GET)
	if error != OK:
		_http.download_file = ""
		_http.body_size_limit = MAX_MANIFEST_BYTES
		_http.timeout = 45.0
		_remove_download()
		return _fail("Unable to start the application update download.")
	return OK

func request_install() -> Error:
	if state != State.READY_TO_INSTALL or release.is_empty():
		return ERR_UNAUTHORIZED
	var bridge: Object = Engine.get_singleton(NATIVE_PLUGIN_NAME)
	if bridge == null:
		return _fail("Android installer bridge is unavailable.")
	if not bool(bridge.call("can_install_packages")):
		var settings_opened := bool(bridge.call("open_install_permission_settings"))
		var settings_error := str(bridge.call("get_last_error")) if bridge.has_method("get_last_error") else ""
		var message := "Allow installation for GOOD & EVIL in Android settings, then return here."
		if not settings_opened:
			message = "Could not open Android install permission settings: %s" % settings_error
		_set_state(State.READY_TO_INSTALL, message)
		return ERR_UNAUTHORIZED
	var apk_path := ProjectSettings.globalize_path(DOWNLOAD_PATH)
	var launched := bool(bridge.call("install_apk", apk_path))
	if not launched:
		var install_error := str(bridge.call("get_last_error")) if bridge.has_method("get_last_error") else ""
		return _fail("Android did not open the package installer: %s. Your current app remains installed." % install_error)
	_set_state(State.INSTALLER_OPENED, "Android package installer opened. Complete its confirmation to install the update.")
	installation_requested.emit(int(release["version_code"]))
	return OK

func cancel_update() -> Error:
	if state not in [State.CHECKING, State.DOWNLOADING]:
		return ERR_UNAVAILABLE
	_http.cancel_request()
	_http.download_file = ""
	_http.body_size_limit = MAX_MANIFEST_BYTES
	_http.timeout = 45.0
	_remove_download()
	_set_state(State.IDLE, "Update cancelled. The installed application remains unchanged.")
	return OK

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if state == State.CHECKING:
		_handle_manifest(result, response_code, body)
	elif state == State.DOWNLOADING:
		_http.download_file = ""
		_http.body_size_limit = MAX_MANIFEST_BYTES
		_http.timeout = 45.0
		if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
			_remove_download()
			_fail("Application download failed. The current installation is unchanged.")
			return
		_verify_download()

func _handle_manifest(result: int, response_code: int, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or body.size() > MAX_MANIFEST_BYTES:
		if result != HTTPRequest.RESULT_SUCCESS or response_code == 0:
			if _load_verified_manifest_cache():
				return
		_fail("Application update manifest request failed or exceeded its size limit.")
		return
	var envelope: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not envelope is Dictionary or typeof(envelope.get("payload", null)) != TYPE_STRING or typeof(envelope.get("signature", null)) != TYPE_STRING:
		_fail("Application update manifest envelope is malformed.")
		return
	var payload_text := str(envelope["payload"])
	if not ContentManifestSignatureVerifier.verify_payload(payload_text, str(envelope["signature"]), publisher_public_key_pem):
		_fail("Application release signature is invalid. Update rejected.")
		return
	var parsed: Variant = JSON.parse_string(payload_text)
	if not parsed is Dictionary:
		_fail("Signed application release payload is not a JSON object.")
		return
	var errors := _validate_release(parsed)
	if not errors.is_empty():
		_fail("Signed application release failed validation: %s" % "; ".join(errors))
		return
	release = parsed.duplicate(true)
	_save_verified_manifest_cache(envelope)
	# A manifest may mark an update optional only for installations at or above
	# its declared minimum. Older installations must be routed through the
	# mandatory-update path even if the publisher flag was accidentally false.
	release["mandatory"] = is_update_mandatory(release, _installed_version_code)
	if int(release["version_code"]) <= _installed_version_code:
		_set_state(State.UP_TO_DATE, "GOOD & EVIL is already up to date.")
		return
	_set_state(State.AVAILABLE, "GOOD & EVIL %s is available (%s bytes)." % [str(release["app_version"]), str(release["apk_size_bytes"])])
	update_available.emit(release)

func _validate_release(candidate: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var required := ["schema_version", "channel", "package_id", "app_version", "version_code", "minimum_supported_version_code", "release_notes", "published_at", "expires_at", "apk_url", "apk_size_bytes", "apk_sha256", "signing_cert_sha256", "mandatory"]
	for key in required:
		if not candidate.has(key):
			errors.append("Missing field: %s" % key)
	if not errors.is_empty():
		return errors
	if int(candidate["schema_version"]) != MANIFEST_SCHEMA_VERSION:
		errors.append("Unsupported schema version.")
	if str(candidate["channel"]) != expected_channel:
		errors.append("Release channel mismatch.")
	if str(candidate["package_id"]) != expected_package_id:
		errors.append("Package identity mismatch.")
	if not _is_positive_integer(candidate["version_code"]) or not _is_positive_integer(candidate["minimum_supported_version_code"]) or not _is_positive_integer(candidate["apk_size_bytes"]):
		errors.append("Version codes and APK size must be positive integers.")
	elif int(candidate["apk_size_bytes"]) > MAX_APK_BYTES:
		errors.append("APK size exceeds the supported safety limit.")
	else:
		if int(candidate["minimum_supported_version_code"]) > int(candidate["version_code"]):
			errors.append("Minimum supported version exceeds release version.")
	if not _is_https_url(str(candidate["apk_url"])):
		errors.append("APK URL must use HTTPS without embedded credentials.")
	if not _is_sha256(str(candidate["apk_sha256"])) or not _is_sha256(str(candidate["signing_cert_sha256"])):
		errors.append("APK or signing-certificate SHA-256 is malformed.")
	if typeof(candidate["mandatory"]) != TYPE_BOOL or typeof(candidate["release_notes"]) != TYPE_STRING or typeof(candidate["app_version"]) != TYPE_STRING or typeof(candidate["published_at"]) != TYPE_STRING or typeof(candidate["expires_at"]) != TYPE_STRING:
		errors.append("Release metadata types are invalid.")
	if str(candidate["app_version"]).strip_edges().is_empty() or str(candidate["release_notes"]).strip_edges().is_empty() or str(candidate["published_at"]).strip_edges().is_empty() or str(candidate["expires_at"]).strip_edges().is_empty():
		errors.append("Release version, notes and manifest timestamps must not be empty.")
	else:
		var published := _parse_utc_timestamp(str(candidate["published_at"]))
		var expires := _parse_utc_timestamp(str(candidate["expires_at"]))
		var now := int(Time.get_unix_time_from_system())
		if published <= 0 or expires <= published:
			errors.append("Manifest publication or expiry timestamp is invalid.")
		elif expires - published > MAX_MANIFEST_LIFETIME_SECONDS:
			errors.append("Manifest validity period exceeds seven days.")
		elif now < published - 300:
			errors.append("Manifest publication time is in the future.")
		elif now > expires:
			errors.append("Signed application manifest has expired.")
	return errors


func _save_verified_manifest_cache(envelope: Dictionary) -> void:
	# Persist the original signed envelope, never a trusted parsed payload.
	var cache_dir := ProjectSettings.globalize_path("user://cache/app_updates")
	var mkdir_error := DirAccess.make_dir_recursive_absolute(cache_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		return
	var cache := {"envelope": envelope.duplicate(true), "verified_at_unix": int(Time.get_unix_time_from_system())}
	var file := FileAccess.open(VERIFIED_MANIFEST_CACHE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(cache))
	file.close()

func _load_verified_manifest_cache() -> bool:
	if not FileAccess.file_exists(VERIFIED_MANIFEST_CACHE_PATH):
		return false
	var file := FileAccess.open(VERIFIED_MANIFEST_CACHE_PATH, FileAccess.READ)
	if file == null:
		return false
	var cache: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not cache is Dictionary or not cache.get("envelope", null) is Dictionary:
		return false
	var verified_at := int(cache.get("verified_at_unix", 0))
	var now := int(Time.get_unix_time_from_system())
	var age := now - verified_at
	if verified_at <= 0 or age < 0 or age > MAX_OFFLINE_CACHE_AGE_SECONDS:
		return false
	var envelope: Dictionary = cache["envelope"]
	if typeof(envelope.get("payload", null)) != TYPE_STRING or typeof(envelope.get("signature", null)) != TYPE_STRING:
		return false
	var payload_text := str(envelope["payload"])
	if not ContentManifestSignatureVerifier.verify_payload(payload_text, str(envelope["signature"]), publisher_public_key_pem):
		return false
	var payload: Variant = JSON.parse_string(payload_text)
	if not payload is Dictionary or not _validate_release(payload).is_empty():
		return false
	release = payload.duplicate(true)
	release["mandatory"] = is_update_mandatory(release, _installed_version_code)
	if int(release["version_code"]) <= _installed_version_code:
		_set_state(State.UP_TO_DATE, "Offline mode: last verified signed manifest confirms this installation is current.")
	else:
		_set_state(State.AVAILABLE, "Offline mode: using a recently verified signed manifest. Connect to check for newer releases.")
		update_available.emit(release)
	return true

static func _parse_utc_timestamp(value: String) -> int:
	if not value.ends_with("Z"):
		return 0
	return int(Time.get_unix_time_from_datetime_string(value.trim_suffix("Z").replace("T", " ")))

func _verify_download() -> void:
	_set_state(State.VERIFYING, "Verifying application package size, SHA-256 and Android package identity.")
	var path := ProjectSettings.globalize_path(DOWNLOAD_PATH)
	if not FileAccess.file_exists(path):
		_fail("Downloaded APK is missing.")
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_fail("Downloaded APK cannot be opened.")
		return
	if file.get_length() != int(release["apk_size_bytes"]):
		file.close()
		_remove_download()
		_fail("Downloaded APK size does not match the signed release manifest.")
		return
	var hash := HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256) != OK:
		file.close()
		_remove_download()
		_fail("Unable to initialise APK integrity verification.")
		return
	while file.get_position() < file.get_length():
		var chunk := file.get_buffer(65536)
		if chunk.is_empty() or hash.update(chunk) != OK:
			file.close()
			_remove_download()
			_fail("APK read or integrity verification failed.")
			return
	file.close()
	if hash.finish().hex_encode().to_lower() != str(release["apk_sha256"]).to_lower():
		_remove_download()
		_fail("Downloaded APK SHA-256 does not match the signed release manifest.")
		return
	var bridge: Object = Engine.get_singleton(NATIVE_PLUGIN_NAME)
	var inspection: Variant = bridge.call("inspect_apk", path)
	if not inspection is Dictionary:
		_remove_download()
		_fail("Android could not inspect the downloaded package.")
		return
	if str(inspection.get("package_name", "")) != expected_package_id or int(inspection.get("version_code", 0)) != int(release["version_code"]) or str(inspection.get("signing_cert_sha256", "")).to_lower() != str(release["signing_cert_sha256"]).to_lower():
		_remove_download()
		_fail("Downloaded APK identity, version or signing certificate does not match the signed release.")
		return
	var installed_cert := str(bridge.call("get_signing_cert_sha256")).to_lower()
	if installed_cert != str(release["signing_cert_sha256"]).to_lower():
		_remove_download()
		_fail("Update signer does not match the installed application signer.")
		return
	_set_state(State.READY_TO_INSTALL, "Update downloaded and verified. Android will ask you to confirm installation.")

func _on_download_progress(downloaded: int, total: int) -> void:
	_downloaded_bytes = downloaded
	if total > 0:
		_total_bytes = total
	download_progress.emit(_downloaded_bytes, _total_bytes)

func _available_space_for_download() -> int:
	var destination := ProjectSettings.globalize_path("user://cache/app_updates")
	var error := DirAccess.make_dir_recursive_absolute(destination)
	if error != OK and error != ERR_ALREADY_EXISTS:
		return 0
	var directory := DirAccess.open(destination)
	return directory.get_space_left() if directory != null else 0

func _remove_download() -> void:
	var path := ProjectSettings.globalize_path(DOWNLOAD_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func _fail(message: String) -> Error:
	_set_state(State.FAILED, message)
	update_error.emit(message)
	return ERR_UNAVAILABLE

func _set_state(next_state: State, message: String) -> void:
	state = next_state
	state_changed.emit(state, message)

static func is_update_mandatory(candidate: Dictionary, installed_version_code: int) -> bool:
	return bool(candidate.get("mandatory", false)) or installed_version_code < int(candidate.get("minimum_supported_version_code", 1))

static func _download_body_limit_for_size(expected_size: int) -> int:
	# HTTPRequest applies this limit to file downloads too. One extra byte
	# makes any response larger than the signed manifest size fail closed.
	return expected_size + 1 if expected_size > 0 and expected_size <= MAX_APK_BYTES else MAX_MANIFEST_BYTES

static func _is_positive_integer(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return int(value) > 0
	if typeof(value) == TYPE_FLOAT:
		var number := float(value)
		return is_finite(number) and number > 0.0 and floor(number) == number
	return false

static func _is_sha256(value: String) -> bool:
	var regex := RegEx.new()
	if regex.compile("^[0-9a-fA-F]{64}$") != OK:
		return false
	return regex.search(value) != null

static func _is_https_url(value: String) -> bool:
	if value.contains("@") or value.contains("\\") or value.contains(" "):
		return false
	var regex := RegEx.new()
	if regex.compile("^https://[A-Za-z0-9][A-Za-z0-9.-]*(?::[0-9]{1,5})?(?:/[^\\s]*)?$") != OK:
		return false
	return regex.search(value) != null
