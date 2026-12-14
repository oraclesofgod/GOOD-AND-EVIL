extends Node
class_name ContentUpdateCoordinator
## Coordinates authenticated manifest checks and verified archive downloads.
## It intentionally does not activate or mount content; that remains a separate
## reviewed step after archive format/memory behavior is production-tested.

signal state_changed(new_state: int, message: String)
signal manifest_verified(manifest: Dictionary)
signal pack_download_verified(pack_id: String, file_path: String)

enum State {
	IDLE,
	FETCHING_MANIFEST,
	READY,
	DOWNLOADING_PACK,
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

@onready var _request: HTTPRequest = HTTPRequest.new()

func _ready() -> void:
	_request.timeout = request_timeout_seconds
	_request.use_threads = true
	_request.body_size_limit = 1024 * 1024
	_request.request_completed.connect(_on_request_completed)
	add_child(_request)

func check_for_updates(manifest_url: String, installed_app_version_code: int, installed_content_version: int) -> Error:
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
	var absolute_destination := ProjectSettings.globalize_path(destination_path)
	var parent_error := DirAccess.make_dir_recursive_absolute(absolute_destination.get_base_dir())
	if parent_error != OK and parent_error != ERR_ALREADY_EXISTS:
		_set_state(State.FAILED, "Unable to create the content download directory.")
		return parent_error
	if FileAccess.file_exists(absolute_destination):
		var remove_error := DirAccess.remove_absolute(absolute_destination)
		if remove_error != OK:
			_set_state(State.FAILED, "Unable to prepare the content download destination.")
			return remove_error
	_download_destination = absolute_destination
	_request.download_file = _download_destination
	_set_state(State.DOWNLOADING_PACK, "Downloading authenticated content pack: %s." % pack_id)
	var error := _request.request(str(_active_pack["url"]), PackedStringArray(["Accept: application/octet-stream"]), HTTPClient.METHOD_GET)
	if error != OK:
		_request.download_file = ""
		_set_state(State.FAILED, "Unable to start the content download.")
	return error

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
	_set_state(State.READY, "Content pack downloaded and hash-verified; activation is still a separate step.")
	pack_download_verified.emit(pack_id, _download_destination)
	_active_pack.clear()
	_download_destination = ""

func _remove_download_file() -> void:
	if not _download_destination.is_empty() and FileAccess.file_exists(_download_destination):
		DirAccess.remove_absolute(_download_destination)
	_download_destination = ""
	_active_pack.clear()

func _set_state(next_state: State, message: String) -> void:
	state = next_state
	state_changed.emit(state, message)

func _is_https_url(value: String) -> bool:
	if value.contains("@") or value.contains("\\") or value.contains(" "):
		return false
	var regex := RegEx.new()
	if regex.compile("^https://[A-Za-z0-9][A-Za-z0-9.-]*(?::[0-9]{1,5})?(?:/[^\\s]*)?$") != OK:
		return false
	return regex.search(value) != null
