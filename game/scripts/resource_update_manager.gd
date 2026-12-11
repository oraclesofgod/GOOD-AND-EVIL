extends Node
class_name GoodAndEvilResourceUpdateManager

## Installs verified Godot resource packs without touching save data.
## The installed pack is mounted before the main game scene is loaded.

const MANIFEST_URL := "https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/milestone/01-city-environment/game/update/resource_pack_manifest.json"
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

func _enter_tree() -> void:
	_mount_installed_pack()

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	_request = HTTPRequest.new()
	_request.timeout = REQUEST_TIMEOUT
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	# The central UpdateManager owns all update checks; no autonomous polling here.

func _mount_installed_pack() -> void:
	if not FileAccess.file_exists(PACK_PATH):
		return
	var pack_path := ProjectSettings.globalize_path(PACK_PATH)
	if not ProjectSettings.load_resource_pack(pack_path, true):
		push_error("GOOD AND EVIL: installed district patch could not be mounted: " + pack_path)
	else:
		print("GOOD AND EVIL | mounted installed district resource patch")

func check_for_patch() -> void:
	if _request == null:
		_show_update_error("The update service could not start. Restart the game and try again.")
		return
	if _request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	print("GOOD AND EVIL | checking district update manifest")
	var error := _request.request(MANIFEST_URL, PackedStringArray(["Cache-Control: no-cache"]))
	if error != OK:
		_show_update_error("The update check could not start.\nGodot error: %s" % error_string(error))

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var detail := "Network result: %d\nHTTP status: %d" % [result, response_code]
		if _downloading:
			_fail_patch("The district update download failed.\n" + detail)
		else:
			_show_update_error("GOOD AND EVIL could not check for an update.\n" + detail)
		return

	if _downloading:
		_finish_pack_download()
		return

	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary:
		_show_update_error("The update server returned an invalid manifest.")
		return

	_manifest = parsed
	var remote_version := int(_manifest.get("patch_version", 0))
	var installed_version := _installed_patch_version()
	if remote_version <= 0:
		_show_update_error("The update manifest has an invalid patch version.")
		return
	if remote_version <= installed_version:
		print("GOOD AND EVIL | district patch is current (installed %d, remote %d)" % [installed_version, remote_version])
		return

	var url := str(_manifest.get("download_url", ""))
	var expected_hash := str(_manifest.get("sha256", "")).to_lower()
	if not url.begins_with("https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/"):
		_show_update_error("The update manifest contains an unapproved download address.")
		return
	if expected_hash.length() != 64 or not expected_hash.is_valid_hex_number(false):
		content_update_error.emit("The content update manifest contains an invalid SHA-256 checksum.")
		return

	print("GOOD AND EVIL | district patch %d is available" % remote_version)
	content_update_available.emit({"version": remote_version, "release_notes": str(_manifest.get("release_notes", "District content update.")), "download_url": url})

func _show_update_error(message: String) -> void:
	push_error("GOOD AND EVIL updater: " + message)
	content_update_error.emit(message)
	if is_instance_valid(_error_dialog):
		_error_dialog.queue_free()
	var dialog := ConfirmationDialog.new()
	_error_dialog = dialog
	dialog.title = "Update could not complete"
	dialog.dialog_text = message + "\n\nYour game and saved progress have not been changed. Check your connection and retry."
	dialog.get_ok_button().text = "Close"
	dialog.add_button("Retry", true, "retry")
	dialog.custom_action.connect(func(action: String) -> void:
		if action == "retry":
			dialog.queue_free()
			if _error_dialog == dialog:
				_error_dialog = null
			check_for_patch()
	)
	dialog.confirmed.connect(func() -> void:
		dialog.queue_free()
		if _error_dialog == dialog:
			_error_dialog = null
	)
	dialog.canceled.connect(func() -> void:
		dialog.queue_free()
		if _error_dialog == dialog:
			_error_dialog = null
	)
	add_child(dialog)
	dialog.popup_centered()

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
	var viewport_width := get_viewport().get_visible_rect().size.x
	panel.custom_minimum_size = Vector2(maxf(280.0, minf(520.0, viewport_width - 40.0)), 0.0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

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
	later.custom_minimum_size = Vector2(104, 48)
	later.pressed.connect(func() -> void: layer.queue_free())
	actions.add_child(later)

	var install := Button.new()
	install.text = "Download update"
	install.custom_minimum_size = Vector2(156, 48)
	install.pressed.connect(func() -> void:
		layer.queue_free()
		download_content_update()
	)
	actions.add_child(install)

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
	var error := _request.request(str(_manifest.get("download_url", "")))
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
	if file.get_length() <= 0:
		file.close()
		_fail_patch("The downloaded district patch is empty.")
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
	state.set_value("patch", "version", int(_manifest.get("patch_version", 0)))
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

func _show_restart_notice() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Update downloaded"
	dialog.dialog_text = "The district update is verified and installed. Restart GOOD AND EVIL to load the new environment. Your saved progress is untouched."
	add_child(dialog)
	dialog.confirmed.connect(func() -> void: dialog.queue_free())
	dialog.popup_centered()
