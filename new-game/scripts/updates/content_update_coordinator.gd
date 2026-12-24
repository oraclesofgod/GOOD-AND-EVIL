extends Node
class_name ContentUpdateCoordinator
## Coordinates authenticated manifest checks, verified downloads and transactional data-pack activation.
## It never installs native code or executes downloaded scripts. Activated data is
## indexed by ContentRuntime immediately after recovery and transactional activation.

signal state_changed(new_state: int, message: String)
signal manifest_verified(manifest: Dictionary)
signal pack_download_verified(pack_id: String, file_path: String)
signal pack_installed(pack_id: String, active_path: String)

enum State {
	IDLE,
	FETCHING_MANIFEST,
	READY,
	DOWNLOADING_PACK,
	INSTALLING_PACK,
	FAILED
}

@export_multiline var publisher_public_key_pem := ""
@export var expected_channel := "stable"
@export var request_timeout_seconds := 30.0

var state: State = State.IDLE
var verified_manifest: Dictionary = {}
var _installed_app_version_code := 0
var _installed_content_version := 0
var _active_pack: Dictionary = {}
var _download_destination := ""
var _auto_install_after_download := false
var _verified_downloads: Dictionary = {}
const MINIMUM_FREE_SPACE_RESERVE_BYTES := 32 * 1024 * 1024
const MAX_CONTENT_PACK_BYTES := 1500 * 1024 * 1024
const MANIFEST_BODY_LIMIT_BYTES := 1024 * 1024
const DOWNLOAD_REDIRECT_LIMIT := 8

@onready var _request: HTTPRequest = HTTPRequest.new()

const CONTENT_ROOT := "user://content"
const STAGING_ROOT := "user://content_staging"
const BACKUP_ROOT := "user://content_backups"

func _ready() -> void:
	UpdateBuildConfig.configure_content_updater(self)
	# Recover interrupted transactional activation before exposing content updates.
	# Fail closed: ambiguous journals and their files are preserved for review.
	var recovery_errors := ContentPackInstaller.recover_all_pending_activations(
		CONTENT_ROOT,
		STAGING_ROOT,
		BACKUP_ROOT
	)
	if not recovery_errors.is_empty():
		_set_state(State.FAILED, "Previous content activation needs recovery review: %s" % "; ".join(recovery_errors))
		push_error("Content activation recovery failed; existing files were preserved.")
		return
	var runtime_registry := get_node_or_null("/root/ContentRuntime")
	if runtime_registry != null and runtime_registry.refresh().size() > 0:
		push_warning("One or more activated content files were excluded from the runtime registry.")
	_request.timeout = request_timeout_seconds
	_request.max_redirects = DOWNLOAD_REDIRECT_LIMIT
	_request.use_threads = true
	_request.body_size_limit = MANIFEST_BODY_LIMIT_BYTES
	_request.request_completed.connect(_on_request_completed)
	add_child(_request)

func _process(_delta: float) -> void:
	if state == State.DOWNLOADING_PACK and not _active_pack.is_empty():
		if _request.get_downloaded_bytes() > int(_active_pack.get("size_bytes", 0)):
			_request.cancel_request()
			_request.download_file = ""
			_request.body_size_limit = MANIFEST_BODY_LIMIT_BYTES
			_remove_download_file()
			_set_state(State.FAILED, "Content download exceeded its authenticated manifest size; partial data was discarded.")

func check_for_updates(manifest_url: String = "", installed_app_version_code: int = 0, installed_content_version: int = 0) -> Error:
	if manifest_url.strip_edges().is_empty():
		manifest_url = UpdateBuildConfig.content_manifest_url()
	if state in [State.FETCHING_MANIFEST, State.DOWNLOADING_PACK]:
		return ERR_BUSY
	if not _is_https_url(manifest_url):
		_set_state(State.FAILED, "Manifest URL must use HTTPS and contain no embedded credentials.")
		return ERR_INVALID_PARAMETER
	if publisher_public_key_pem.strip_edges().is_empty():
		_set_state(State.FAILED, "Publisher public key is not configured; update checks are disabled.")
		return ERR_UNCONFIGURED
	_installed_app_version_code = installed_app_version_code
	_installed_content_version = installed_content_version
	verified_manifest.clear()
	_active_pack.clear()
	_set_state(State.FETCHING_MANIFEST, "Checking for an authenticated content manifest.")
	var error := _request.request(manifest_url, PackedStringArray(["Accept: application/json"]), HTTPClient.METHOD_GET)
	if error != OK:
		_set_state(State.FAILED, "Unable to start the manifest request.")
	return error

func download_verified_pack(pack_id: String, destination_path: String) -> Error:
	if state != State.READY or verified_manifest.is_empty():
		return ERR_UNAUTHORIZED
	if destination_path.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	for candidate in verified_manifest.get("content_packs", []):
		if candidate is Dictionary and str(candidate.get("id", "")) == pack_id:
			_active_pack = candidate.duplicate(true)
			break
	if _active_pack.is_empty():
		return ERR_DOES_NOT_EXIST
	var selected_version := int(_active_pack.get("version", 0))
	if not _is_expected_download_destination(pack_id, selected_version, destination_path):
		_active_pack.clear()
		return ERR_INVALID_PARAMETER
	var absolute_destination := ProjectSettings.globalize_path(destination_path).simplify_path()
	var parent_error := DirAccess.make_dir_recursive_absolute(absolute_destination.get_base_dir())
	if parent_error != OK and parent_error != ERR_ALREADY_EXISTS:
		_active_pack.clear()
		_set_state(State.FAILED, "Unable to create the content download directory.")
		return parent_error
	var download_directory := DirAccess.open(absolute_destination.get_base_dir())
	if download_directory == null:
		_active_pack.clear()
		_set_state(State.FAILED, "Unable to inspect available storage before downloading.")
		return ERR_CANT_OPEN
	var available_bytes := download_directory.get_space_left()
	var required_bytes := int(_active_pack.get("size_bytes", 0)) + MINIMUM_FREE_SPACE_RESERVE_BYTES
	if available_bytes > 0 and available_bytes < required_bytes:
		_active_pack.clear()
		_set_state(State.FAILED, "Not enough free storage for this download while preserving a 32 MiB safety reserve.")
		return ERR_OUT_OF_MEMORY
	if FileAccess.file_exists(absolute_destination):
		var remove_error := DirAccess.remove_absolute(absolute_destination)
		if remove_error != OK:
			_set_state(State.FAILED, "Unable to prepare the content download destination.")
			return remove_error
	_download_destination = absolute_destination
	_request.download_file = _download_destination
	_request.body_size_limit = _download_body_limit_for_size(int(_active_pack["size_bytes"]))
	_request.timeout = 0.0
	_set_state(State.DOWNLOADING_PACK, "Downloading authenticated content pack: %s." % pack_id)
	var error := _request.request(str(_active_pack["url"]), PackedStringArray(["Accept: application/octet-stream"]), HTTPClient.METHOD_GET)
	if error != OK:
		_request.download_file = ""
		_request.body_size_limit = MANIFEST_BODY_LIMIT_BYTES
		_request.timeout = request_timeout_seconds
		_remove_download_file()
		_set_state(State.FAILED, "Unable to start the content download.")
	return error


func cancel_update_request() -> Error:
	if state not in [State.FETCHING_MANIFEST, State.DOWNLOADING_PACK]:
		return ERR_UNAVAILABLE
	_request.cancel_request()
	_request.download_file = ""
	_request.body_size_limit = MANIFEST_BODY_LIMIT_BYTES
	_request.timeout = request_timeout_seconds
	_remove_download_file()
	_set_state(State.READY if not verified_manifest.is_empty() else State.IDLE, "Update request cancelled; active content remains unchanged.")
	return OK

func download_and_install_pack(pack_id: String) -> Error:
	if state != State.READY:
		return ERR_UNAUTHORIZED
	var selected: Dictionary = {}
	for candidate in verified_manifest.get("content_packs", []):
		if candidate is Dictionary and str(candidate.get("id", "")) == pack_id:
			selected = candidate
			break
	if selected.is_empty():
		return ERR_DOES_NOT_EXIST
	var cache_dir := "user://cache/downloads"
	var file_name := "%s_%d.gae" % [pack_id, int(selected["version"])]
	var destination := cache_dir.path_join(file_name)
	_auto_install_after_download = true
	var error := download_verified_pack(pack_id, destination)
	if error != OK:
		_auto_install_after_download = false
	return error

func install_verified_pack(pack_id: String) -> Error:
	if state != State.READY or not _verified_downloads.has(pack_id):
		return ERR_UNAUTHORIZED
	var package_path := str(_verified_downloads[pack_id])
	if not FileAccess.file_exists(package_path):
		_verified_downloads.erase(pack_id)
		return ERR_FILE_NOT_FOUND
	var selected: Dictionary = {}
	for candidate in verified_manifest.get("content_packs", []):
		if candidate is Dictionary and str(candidate.get("id", "")) == pack_id:
			selected = candidate
			break
	if selected.is_empty():
		return ERR_DOES_NOT_EXIST
	var integrity_errors := ContentPackInstaller.verify_file(
		package_path,
		int(selected["size_bytes"]),
		str(selected["sha256"])
	)
	if not integrity_errors.is_empty():
		_verified_downloads.erase(pack_id)
		_set_state(State.FAILED, "Previously verified package changed before installation; refusing activation.")
		return ERR_FILE_CORRUPT
	var runtime_registry := get_node_or_null("/root/ContentRuntime")
	if runtime_registry == null:
		_set_state(State.FAILED, "Content runtime registry is unavailable; refusing to activate a pack that cannot be indexed.")
		return ERR_UNCONFIGURED
	var version := int(selected["version"])
	var staging_path := "user://content_staging".path_join("%s_%d" % [pack_id, version])
	var active_path := "user://content".path_join(pack_id)
	var backup_path := "user://content_backups".path_join("%s_%d" % [pack_id, version])
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(staging_path)):
		_set_state(State.FAILED, "A previous staging directory exists; preserving it for recovery review.")
		return ERR_ALREADY_EXISTS
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(backup_path)):
		_set_state(State.FAILED, "A backup for this pack version already exists; refusing to overwrite it.")
		return ERR_ALREADY_EXISTS
	_set_state(State.INSTALLING_PACK, "Extracting and activating verified content pack: %s." % pack_id)
	var extraction_errors := ContentPackInstaller.extract_archive(package_path, staging_path)
	if not extraction_errors.is_empty():
		_set_state(State.FAILED, "Content extraction failed: %s" % "; ".join(extraction_errors))
		return ERR_INVALID_DATA
	var metadata_error := ContentPackInstaller.write_pack_metadata(staging_path, pack_id, version, str(selected["sha256"]))
	if metadata_error != OK:
		_set_state(State.FAILED, "Unable to write authenticated installed-pack metadata; previous content remains active.")
		return metadata_error
	var activation_errors := ContentPackInstaller.activate_staged_pack(staging_path, active_path, backup_path)
	if not activation_errors.is_empty():
		_set_state(State.FAILED, "Content activation failed: %s" % "; ".join(activation_errors))
		return ERR_CANT_CREATE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(package_path))
	_verified_downloads.erase(pack_id)
	_set_state(State.READY, "Content pack installed and activated; previous content remains in its backup.")
	pack_installed.emit(pack_id, active_path)
	var registry_errors: PackedStringArray = runtime_registry.refresh()
	if not registry_errors.is_empty():
		_set_state(State.FAILED, "Pack activated, but runtime indexing reported rejected files: %s" % "; ".join(registry_errors))
		return ERR_INVALID_DATA
	var catalog_service := get_node_or_null("/root/ContentCatalogs")
	if catalog_service != null and catalog_service.has_method("refresh"):
		var catalog_errors: PackedStringArray = catalog_service.refresh()
		if not catalog_errors.is_empty():
			_set_state(State.FAILED, "Pack activated and indexed, but one or more optional catalogs were rejected: %s" % "; ".join(catalog_errors))
			return ERR_INVALID_DATA
	get_tree().call_group("district_content_layout_consumers", "on_content_pack_activated", pack_id)
	return OK

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if state == State.FETCHING_MANIFEST:
		_handle_manifest_response(result, response_code, body)
		return
	if state == State.DOWNLOADING_PACK:
		_handle_pack_response(result, response_code)
		return

func _handle_manifest_response(result: int, response_code: int, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_set_state(State.FAILED, "Manifest request failed; installed content remains unchanged.")
		return
	var envelope_variant: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not envelope_variant is Dictionary:
		_set_state(State.FAILED, "Manifest response envelope is invalid.")
		return
	var envelope: Dictionary = envelope_variant
	if typeof(envelope.get("payload", null)) != TYPE_STRING or typeof(envelope.get("signature", null)) != TYPE_STRING:
		_set_state(State.FAILED, "Manifest envelope must contain a string payload and signature.")
		return
	var payload_text: String = envelope["payload"]
	if not ContentManifestSignatureVerifier.verify_payload(payload_text, str(envelope["signature"]), publisher_public_key_pem):
		_set_state(State.FAILED, "Publisher signature verification failed; no content will be downloaded.")
		return
	var parsed_payload: Variant = JSON.parse_string(payload_text)
	if not parsed_payload is Dictionary:
		_set_state(State.FAILED, "Authenticated manifest payload is not a JSON object.")
		return
	var candidate: Dictionary = parsed_payload
	var errors := ContentManifestValidator.validate(candidate, _installed_app_version_code, _installed_content_version)
	if not errors.is_empty():
		_set_state(State.FAILED, "Authenticated manifest failed validation: %s" % "; ".join(errors))
		return
	if str(candidate.get("channel", "")) != expected_channel:
		_set_state(State.FAILED, "Manifest release channel does not match this installation.")
		return
	verified_manifest = candidate.duplicate(true)
	_set_state(State.READY, "Publisher-authenticated manifest verified. No content has been activated yet.")
	manifest_verified.emit(verified_manifest)

func _handle_pack_response(result: int, response_code: int) -> void:
	_request.download_file = ""
	_request.body_size_limit = MANIFEST_BODY_LIMIT_BYTES
	_request.timeout = request_timeout_seconds
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_remove_download_file()
		_set_state(State.FAILED, "Content download failed; active content remains unchanged.")
		return
	var errors := ContentPackInstaller.verify_file(
		_download_destination,
		int(_active_pack["size_bytes"]),
		str(_active_pack["sha256"])
	)
	if not errors.is_empty():
		_remove_download_file()
		_set_state(State.FAILED, "Downloaded content failed integrity verification.")
		return
	var pack_id := str(_active_pack["id"])
	var verified_path := _download_destination
	_verified_downloads[pack_id] = verified_path
	_set_state(State.READY, "Content pack downloaded and hash-verified.")
	pack_download_verified.emit(pack_id, verified_path)
	_active_pack.clear()
	_download_destination = ""
	if _auto_install_after_download:
		_auto_install_after_download = false
		var install_error := install_verified_pack(pack_id)
		if install_error != OK:
			push_error("Verified content pack could not be activated: %d" % install_error)

static func _download_body_limit_for_size(expected_size: int) -> int:
	return expected_size + 1 if expected_size > 0 and expected_size <= MAX_CONTENT_PACK_BYTES else MANIFEST_BODY_LIMIT_BYTES

func _remove_download_file() -> void:
	if not _download_destination.is_empty() and FileAccess.file_exists(_download_destination):
		DirAccess.remove_absolute(_download_destination)
	_download_destination = ""
	_active_pack.clear()
	_auto_install_after_download = false

func _set_state(next_state: State, message: String) -> void:
	state = next_state
	state_changed.emit(state, message)

static func _is_expected_download_destination(pack_id: String, version: int, destination_path: String) -> bool:
	var id_regex := RegEx.new()
	if id_regex.compile("^[a-z0-9][a-z0-9_-]{0,63}$") != OK or id_regex.search(pack_id) == null or version <= 0:
		return false
	var expected := ProjectSettings.globalize_path("user://cache/downloads").path_join("%s_%d.gae" % [pack_id, version]).simplify_path()
	var supplied := ProjectSettings.globalize_path(destination_path).simplify_path()
	return supplied == expected

func _is_https_url(value: String) -> bool:
	if value.contains("@") or value.contains("\\") or value.contains(" "):
		return false
	var regex := RegEx.new()
	if regex.compile("^https://[A-Za-z0-9][A-Za-z0-9.-]*(?::[0-9]{1,5})?(?:/[^\\s]*)?$") != OK:
		return false
	return regex.search(value) != null
