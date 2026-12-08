extends Node
class_name GoodAndEvilResourceUpdateManager

## Installs signed-by-hash Godot resource packs without touching save data.
## Existing packs are mounted in _enter_tree, before the main scene is loaded.

const MANIFEST_URL := "https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/milestone/01-city-environment/game/update/resource_pack_manifest.json"
const UPDATE_DIR := "user://updates"
const PACK_PATH := UPDATE_DIR + "/district_patch.pck"
const TEMP_PACK_PATH := UPDATE_DIR + "/district_patch.download"
const STATE_PATH := UPDATE_DIR + "/installed_patch.cfg"
const REQUEST_TIMEOUT := 1800.0

var _request: HTTPRequest
var _manifest: Dictionary = {}
var _downloading := false
var _error_dialog: ConfirmationDialog

func _enter_tree() -> void:
	_mount_installed_pack()

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	_request = HTTPRequest.new()
	_request.timeout = REQUEST_TIMEOUT
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	_check_for_patch.call_deferred()

func _mount_installed_pack() -> void:
	if not FileAccess.file_exists(PACK_PATH):
		return
	if not ProjectSettings.load_resource_pack(PACK_PATH, true):
		push_error("Installed district patch could not be mounted.")
	else:
		print("GOOD AND EVIL | mounted installed district resource patch")

func _check_for_patch() -> void:
	if _request == null or _request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	var error := _request.request(MANIFEST_URL, PackedStringArray(["Cache-Control: no-cache"]))
	if error != OK:
		_show_update_error("The update check could not start.\nGodot error: %s" % error_string(error))

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var detail := "Update request failed.\nNetwork result: %d\nHTTP status: %d" % [result, response_code]
		if _downloading:
			_downloading = false
			_request.download_file = ""
			_show_update_error("District patch download failed.\n" + detail)
		else:
			_show_update_error("Could not check for the district update.\n" + detail)
		return
	if _downloading:
		_finish_pack_download()
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary:
		_show_update_error("GitHub responded, but the update manifest is not valid JSON.")
		return
	_manifest = parsed
	var remote_version := int(_manifest.get("patch_version", 0))
	if remote_version <= _installed_patch_version():
		return
	var url := str(_manifest.get("download_url", ""))
	var expected_hash := str(_manifest.get("sha256", "")).to_lower()
	if not url.begins_with("https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/"):
		_show_update_error("The update manifest contains an unapproved patch URL.")
		return
	if expected_hash.length() != 64 or not expected_hash.is_valid_hex_number(false):
		_show_update_error("The update manifest contains an invalid SHA-256 checksum.")
		return
	_show_patch_notice(remote_version, str(_manifest.get("release_notes", "District content update.")))

func _show_update_error(message: String) -> void:
	push_error("GOOD AND EVIL updater: " + message)
	if is_instance_valid(_error_dialog):
		_error_dialog.queue_free()
	_error_dialog = ConfirmationDialog.new()
	_error_dialog.title = "Update check failed"
	_error_dialog.dialog_text = message + "\n\nCheck your connection and retry. Your game and saved progress are unchanged."
	_error_dialog.add_button("Retry", true, "retry")
	_error_dialog.custom_action.connect(func(action: String) -> void:
		if action == "retry":
			_error_dialog.queue_free()
			_error_dialog = null
			_check_for_patch()
	)
	_error_dialog.confirmed.connect(func() -> void:
		if is_instance_valid(_error_dialog):
			_error_dialog.queue_free()
			_error_dialog = null
	)
	_error_dialog.canceled.connect(func() -> void:
		if is_instance_valid(_error_dialog):
			_error_dialog.queue_free()
			_error_dialog = null
	)
	add_child(_error_dialog)
	_error_dialog.popup_centered()

func _show_patch_notice(version: int, notes: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 101
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.03, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 0)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	var title := Label.new()
	title.text = "District update available"
	title.add_theme_font_size_override("font_size", 22)
	content.add_child(title)
	var description := Label.new()
	description.text = "Resource pack %d\n%s\nYour saved progress will be preserved." % [version, notes]
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	content.add_child(actions)
	var later := Button.new()
	later.text = "Later"
	later.pressed.connect(layer.queue_free)
	actions.add_child(later)
	var install := Button.new()
	install.text = "Download update"
	install.pressed.connect(func() -> void:
		layer.queue_free()
		_download_patch()
	)
	actions.add_child(install)

func _download_patch() -> void:
	if _request == null or _request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(UPDATE_DIR))
	if FileAccess.file_exists(TEMP_PACK_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PACK_PATH))
	_request.download_file = ProjectSettings.globalize_path(TEMP_PACK_PATH)
	_downloading = true
	var error := _request.request(str(_manifest.get("download_url", "")))
	if error != OK:
		_downloading = false
		_request.download_file = ""
		push_error("District patch download could not start: %s" % error_string(error))

func _finish_pack_download() -> void:
	_downloading = false
	_request.download_file = ""
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PACK_PATH)
	if not FileAccess.file_exists(TEMP_PACK_PATH):
		push_error("District patch download produced no file.")
		return
	var file := FileAccess.open(TEMP_PACK_PATH, FileAccess.READ)
	if file == null:
		push_error("Downloaded district patch could not be read.")
		return
	var hashing := HashingContext.new()
	if not hashing.start(HashingContext.HASH_SHA256):
		file.close()
		push_error("Could not initialize patch integrity verification.")
		return
	while not file.eof_reached():
		hashing.update(file.get_buffer(1024 * 1024))
	var actual_hash := hashing.finish().hex_encode()
	file.close()
	if actual_hash != str(_manifest.get("sha256", "")).to_lower():
		DirAccess.remove_absolute(temp_absolute)
		push_error("District patch integrity check failed; existing game assets were left unchanged.")
		return
	# Validate the PCK before touching the currently installed pack.
	if not ProjectSettings.load_resource_pack(temp_absolute, true):
		DirAccess.remove_absolute(temp_absolute)
		push_error("Downloaded district patch is not a mountable Godot resource pack; existing assets were preserved.")
		return
	var final_absolute := ProjectSettings.globalize_path(PACK_PATH)
	var backup_absolute := final_absolute + ".previous"
	var had_previous := FileAccess.file_exists(PACK_PATH)
	if FileAccess.file_exists(backup_absolute):
		DirAccess.remove_absolute(backup_absolute)
	if had_previous:
		var backup_error := DirAccess.rename_absolute(final_absolute, backup_absolute)
		if backup_error != OK:
			DirAccess.remove_absolute(temp_absolute)
			push_error("Existing district patch could not be safely backed up: %s" % error_string(backup_error))
			return
	var install_error := DirAccess.rename_absolute(temp_absolute, final_absolute)
	if install_error != OK:
		if had_previous:
			DirAccess.rename_absolute(backup_absolute, final_absolute)
		push_error("Verified patch could not be installed; previous patch restored: %s" % error_string(install_error))
		return
	if had_previous and FileAccess.file_exists(backup_absolute):
		DirAccess.remove_absolute(backup_absolute)
	var state := ConfigFile.new()
	state.set_value("patch", "version", int(_manifest.get("patch_version", 0)))
	state.set_value("patch", "sha256", actual_hash)
	var state_error := state.save(STATE_PATH)
	if state_error != OK:
		push_error("Patch installed, but its version record could not be saved: %s" % error_string(state_error))
	_show_restart_notice()

func _installed_patch_version() -> int:
	var state := ConfigFile.new()
	if state.load(STATE_PATH) != OK:
		return 0
	return int(state.get_value("patch", "version", 0))

func _show_restart_notice() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Update downloaded"
	dialog.dialog_text = "The district update is verified and installed. Restart GOOD AND EVIL to load the new environment. Your saved progress is untouched."
	add_child(dialog)
	dialog.confirmed.connect(func() -> void: dialog.queue_free())
	dialog.popup_centered()
