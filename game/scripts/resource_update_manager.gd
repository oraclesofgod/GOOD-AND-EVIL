extends Node
class_name GoodAndEvilResourceUpdateManager

## Installs verified Godot resource packs without touching save data.
## The installed pack is mounted before the main game scene is loaded.

const UPDATE_DIR := "user://updates"
const PACK_PATH := UPDATE_DIR + "/district_patch.pck"
const TEMP_PACK_PATH := UPDATE_DIR + "/district_patch.download"
const STATE_PATH := UPDATE_DIR + "/installed_patch.cfg"
const REQUEST_TIMEOUT := 600.0
const BASE_PATCH_VERSION := 1

var _request: HTTPRequest
var _manifest: Dictionary = {}
var _downloading := false
signal content_update_available(details: Dictionary)
signal content_update_error(message: String)
signal content_update_installed(version: int)
signal content_update_current()
signal content_download_progress(downloaded: int, total: int)

func _enter_tree() -> void:
	_mount_installed_pack()

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	_request = HTTPRequest.new()
	_request.timeout = REQUEST_TIMEOUT
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	_request.request_progress.connect(func(downloaded: int, total: int) -> void:
		if _downloading:
			content_download_progress.emit(downloaded, total)
	)
	# The central UpdateManager owns all update checks; no autonomous polling here.

func _mount_installed_pack() -> void:
	if not FileAccess.file_exists(PACK_PATH):
		return
	var pack_path := ProjectSettings.globalize_path(PACK_PATH)
	if not ProjectSettings.load_resource_pack(pack_path, true):
		push_error("GOOD AND EVIL: installed district patch could not be mounted: " + pack_path)
	else:
		print("GOOD AND EVIL | mounted installed district resource patch")

func check_for_patch(pack_manifest: Dictionary) -> void:
	if pack_manifest.is_empty():
		content_update_current.emit()
		return
	if _request == null:
		_show_update_error("The content update service is unavailable on this platform.")
		return
	if _request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_show_update_error("The update service is busy. Wait a moment and retry.")
		return
	_manifest = pack_manifest.duplicate(true)
	var remote_version := int(_manifest.get("version", 0))
	if remote_version <= 0:
		_show_update_error("The unified manifest contains an invalid content version.")
		return
	if remote_version <= _installed_patch_version():
		content_update_current.emit()
		return
	var url := str(_manifest.get("url", ""))
	var expected_hash := str(_manifest.get("sha256", "")).to_lower()
	if not url.begins_with("https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/"):
		_show_update_error("The content manifest contains an unapproved download address.")
		return
	if expected_hash.length() != 64 or not expected_hash.is_valid_hex_number(false):
		_show_update_error("The content update manifest contains an invalid SHA-256 checksum.")
		return
	var expected_size := int(_manifest.get("size_bytes", 0))
	if expected_size <= 0:
		_show_update_error("The content update manifest contains an invalid download size.")
		return
	content_update_available.emit({"version": remote_version, "release_notes": str(_manifest.get("release_notes", "World content update.")), "size_bytes": expected_size, "download_url": url})

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_fail_patch("The content update download failed. Network result: %d, HTTP status: %d" % [result, response_code])
		return
	_finish_pack_download()

func _show_update_error(message: String) -> void:
	push_error("GOOD AND EVIL update service: " + message)
	content_update_error.emit(message)

func download_content_update() -> void:
	if _request == null or _request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_show_update_error("The update service is busy. Wait a moment and retry.")
		return

	var directory_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(UPDATE_DIR))
	if directory_error != OK:
		_show_update_error("GOOD AND EVIL could not create its private update folder.\n" + error_string(directory_error))
		return

	var temp_absolute := ProjectSettings.globalize_path(TEMP_PACK_PATH)
	if FileAccess.file_exists(TEMP_PACK_PATH):
		var remove_error := DirAccess.remove_absolute(temp_absolute)
		if remove_error != OK:
			_show_update_error("A previous incomplete download could not be cleared.\n" + error_string(remove_error))
			return

	_request.download_file = temp_absolute
	_downloading = true
	print("GOOD AND EVIL | downloading district patch")
	var error := _request.request(str(_manifest.get("url", "")))
	if error != OK:
		_fail_patch("The district download could not start.\nGodot error: %s" % error_string(error))

func _fail_patch(message: String) -> void:
	_downloading = false
	if _request != null:
		_request.download_file = ""
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PACK_PATH)
	if FileAccess.file_exists(TEMP_PACK_PATH):
		DirAccess.remove_absolute(temp_absolute)
	_show_update_error(message)

func _finish_pack_download() -> void:
	_downloading = false
	_request.download_file = ""

	var temp_absolute := ProjectSettings.globalize_path(TEMP_PACK_PATH)
	if not FileAccess.file_exists(TEMP_PACK_PATH):
		_fail_patch("The download finished without creating the district patch file.")
		return

	var file := FileAccess.open(TEMP_PACK_PATH, FileAccess.READ)
	if file == null:
		_fail_patch("The downloaded district patch could not be opened.\nGodot error: %s" % error_string(FileAccess.get_open_error()))
		return
	var expected_size := int(_manifest.get("size_bytes", 0))
	if expected_size <= 0 or file.get_length() != expected_size:
		file.close()
		_fail_patch("The content pack size does not match the unified manifest. The incomplete file was discarded.")
		return

	var hashing := HashingContext.new()
	var hash_error := hashing.start(HashingContext.HASH_SHA256)
	if hash_error != OK:
		file.close()
		_fail_patch("SHA-256 verification could not start.\nGodot error: %s" % error_string(hash_error))
		return
	while not file.eof_reached():
		var chunk := file.get_buffer(1024 * 1024)
		if chunk.is_empty():
			break
		hashing.update(chunk)
	var actual_hash := hashing.finish().hex_encode()
	file.close()

	if actual_hash != str(_manifest.get("sha256", "")).to_lower():
		_fail_patch("The district patch failed its SHA-256 integrity check. The existing game files were preserved.")
		return

	# Mount the verified temporary PCK before replacing any existing installed pack.
	if not ProjectSettings.load_resource_pack(temp_absolute, true):
		_fail_patch("Godot could not mount the verified district patch. The existing game files were preserved.")
		return

	var final_absolute := ProjectSettings.globalize_path(PACK_PATH)
	var backup_absolute := final_absolute + ".previous"
	var had_previous := FileAccess.file_exists(PACK_PATH)

	if FileAccess.file_exists(backup_absolute):
		var remove_backup_error := DirAccess.remove_absolute(backup_absolute)
		if remove_backup_error != OK:
			_fail_patch("The previous update backup could not be cleared.\n" + error_string(remove_backup_error))
			return

	if had_previous:
		var backup_error := DirAccess.rename_absolute(final_absolute, backup_absolute)
		if backup_error != OK:
			_fail_patch("The installed district patch could not be backed up safely.\n" + error_string(backup_error))
			return

	var install_error := DirAccess.rename_absolute(temp_absolute, final_absolute)
	if install_error != OK:
		if had_previous:
			DirAccess.rename_absolute(backup_absolute, final_absolute)
		_fail_patch("The verified patch could not be installed. The previous patch was restored.\n" + error_string(install_error))
		return

	if had_previous and FileAccess.file_exists(backup_absolute):
		DirAccess.remove_absolute(backup_absolute)

	var state := ConfigFile.new()
	state.set_value("patch", "version", int(_manifest.get("version", 0)))
	state.set_value("patch", "sha256", actual_hash)
	var state_error := state.save(STATE_PATH)
	if state_error != OK:
		_show_update_error("The district patch was installed, but its version record could not be saved. It may be offered again after restart.\n" + error_string(state_error))
		return

	print("GOOD AND EVIL | district patch %d installed and verified" % int(_manifest.get("patch_version", 0)))
	content_update_installed.emit(int(_manifest.get("patch_version", 0)))

func _installed_patch_version() -> int:
	var state := ConfigFile.new()
	if state.load(STATE_PATH) != OK:
		# The current base APK already contains district patch v1.
		return BASE_PATCH_VERSION
	return maxi(BASE_PATCH_VERSION, int(state.get_value("patch", "version", BASE_PATCH_VERSION)))

