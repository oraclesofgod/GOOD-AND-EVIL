extends CanvasLayer
class_name GoodAndEvilUpdateCenter

## Signed-release updater. The APK is downloaded and SHA-256 checked before
## Android's package installer is opened. Android still performs the final
## signature/package/version checks and asks the user to approve installation.

const CURRENT_APP_ID := "com.elohims.goodandevil"
const CURRENT_VERSION_CODE := 2
const MANIFEST_URL := "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/latest/download/android-update.json"
const TRUSTED_APK_PREFIX := "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/"
const UPDATE_DIRECTORY := "user://updates/"

var _manifest_request: HTTPRequest
var _download_request: HTTPRequest
var _manifest: Dictionary = {}
var _apk_path := ""
var _panel: Control
var _status_label: Label
var _details_label: Label
var _progress: ProgressBar
var _primary_button: Button
var _later_button: Button
var _check_button: Button
var _download_active := false

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_manifest_request = HTTPRequest.new()
	_manifest_request.timeout = 30.0
	_manifest_request.request_completed.connect(_on_manifest_completed)
	add_child(_manifest_request)
	_download_request = HTTPRequest.new()
	_download_request.timeout = 180.0
	_download_request.request_completed.connect(_on_download_completed)
	add_child(_download_request)
	_check_for_update()

func _process(_delta: float) -> void:
	if not _download_active or _download_request == null:
		return
	var total := _download_request.get_body_size()
	var received := _download_request.get_downloaded_bytes()
	if total > 0:
		_progress.value = clampf(float(received) / float(total) * 100.0, 0.0, 100.0)
		_status_label.text = "Downloading update… %d%%" % int(_progress.value)
	else:
		_status_label.text = "Downloading update… %s received" % String.humanize_size(received)

func _build_interface() -> void:
	var root := Control.new()
	root.name = "UpdateOverlay"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	add_child(root)
	_panel = root

	var shade := ColorRect.new()
	shade.color = Color(0.008, 0.014, 0.022, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -270.0
	panel.offset_top = -205.0
	panel.offset_right = 270.0
	panel.offset_bottom = 205.0
	root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	var brand := Label.new()
	brand.text = "GOOD AND EVIL"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_font_size_override("font_size", 25)
	layout.add_child(brand)

	var headline := Label.new()
	headline.text = "A GAME UPDATE IS AVAILABLE"
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_font_size_override("font_size", 19)
	layout.add_child(headline)

	_details_label = Label.new()
	_details_label.text = "Checking the latest verified release…"
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_label.custom_minimum_size = Vector2(0, 86)
	layout.add_child(_details_label)

	_progress = ProgressBar.new()
	_progress.min_value = 0.0
	_progress.max_value = 100.0
	_progress.value = 0.0
	_progress.show_percentage = true
	layout.add_child(_progress)

	_status_label = Label.new()
	_status_label.text = "Connecting securely…"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_status_label)

	_primary_button = Button.new()
	_primary_button.text = "DOWNLOAD UPDATE"
	_primary_button.custom_minimum_size = Vector2(0, 48)
	_primary_button.pressed.connect(_on_primary_pressed)
	layout.add_child(_primary_button)

	_later_button = Button.new()
	_later_button.text = "LATER"
	_later_button.custom_minimum_size = Vector2(0, 42)
	_later_button.pressed.connect(_on_later_pressed)
	layout.add_child(_later_button)

	_check_button = Button.new()
	_check_button.name = "CheckForUpdates"
	_check_button.text = "CHECK FOR UPDATES"
	_check_button.anchor_left = 1.0
	_check_button.anchor_right = 1.0
	_check_button.offset_left = -190.0
	_check_button.offset_right = -18.0
	_check_button.offset_top = 18.0
	_check_button.offset_bottom = 58.0
	_check_button.pressed.connect(_check_for_update)
	add_child(_check_button)

func _check_for_update() -> void:
	if _manifest_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	_check_button.disabled = true
	_check_button.text = "CHECKING…"
	var error := _manifest_request.request(MANIFEST_URL, ["User-Agent: GOOD-AND-EVIL-Updater/1"])
	if error != OK:
		_check_button.disabled = false
		_check_button.text = "CHECK FOR UPDATES"
		_status_label.text = "Could not start update check. Try again later."

func _on_manifest_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_check_button.disabled = false
	_check_button.text = "CHECK FOR UPDATES"
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_status_label.text = "Update service is unavailable. Your current game remains safe."
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary:
		_status_label.text = "Update information could not be verified."
		return
	var data: Dictionary = parsed
	if String(data.get("app_id", "")) != CURRENT_APP_ID:
		_status_label.text = "This update is for a different application. It was rejected."
		return
	var next_code := int(data.get("version_code", 0))
	var apk_url := String(data.get("apk_url", ""))
	var checksum := String(data.get("sha256", "")).to_lower()
	if next_code <= CURRENT_VERSION_CODE:
		_status_label.text = "You're running the latest published version."
		return
	if not apk_url.begins_with(TRUSTED_APK_PREFIX) or checksum.length() != 64 or not checksum.is_valid_hex_number():
		_status_label.text = "The update package information failed security checks."
		return
	_manifest = data
	_manifest["version_code"] = next_code
	_manifest["apk_url"] = apk_url
	_manifest["sha256"] = checksum
	_manifest["mandatory"] = bool(data.get("mandatory", false))
	var version_name := String(data.get("version_name", "New version"))
	var notes := String(data.get("release_notes", "Performance and gameplay improvements."))
	_details_label.text = "%s  •  Build %d\n\n%s" % [version_name, next_code, notes]
	_status_label.text = "Verified update found. Your game will not be replaced until you approve installation."
	_panel.visible = true
	_later_button.visible = not bool(_manifest["mandatory"])
	_primary_button.text = "DOWNLOAD UPDATE"
	_primary_button.disabled = false
	_progress.value = 0.0

func _on_primary_pressed() -> void:
	if _download_active:
		return
	if _apk_path.is_empty():
		_start_download()
	else:
		_open_android_installer()

func _start_download() -> void:
	var directory := ProjectSettings.globalize_path(UPDATE_DIRECTORY)
	var dir_error := DirAccess.make_dir_recursive_absolute(directory)
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		_status_label.text = "Could not prepare secure update storage."
		return
	var version := String(_manifest.get("version_name", "update")).validate_filename()
	_apk_path = UPDATE_DIRECTORY + "good_and_evil_" + version + ".apk"
	_download_request.download_file = _apk_path
	_download_active = true
	_primary_button.disabled = true
	_primary_button.text = "DOWNLOADING…"
	_status_label.text = "Starting secure download…"
	var error := _download_request.request(String(_manifest["apk_url"]))
	if error != OK:
		_download_active = false
		_primary_button.disabled = false
		_primary_button.text = "RETRY DOWNLOAD"
		_status_label.text = "Download could not start. Please retry."

func _on_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_download_active = false
	_primary_button.disabled = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or not FileAccess.file_exists(_apk_path):
		_primary_button.text = "RETRY DOWNLOAD"
		_status_label.text = "Download failed. Your installed game was not changed."
		return
	var actual_hash := FileAccess.get_sha256(_apk_path).to_lower()
	if actual_hash != String(_manifest.get("sha256", "")).to_lower():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_apk_path))
		_apk_path = ""
		_primary_button.text = "RETRY DOWNLOAD"
		_status_label.text = "The downloaded file failed its integrity check and was discarded."
		return
	_progress.value = 100.0
	_status_label.text = "Download verified. Android will now handle the installation."
	_primary_button.text = "INSTALL UPDATE"
	_primary_button.disabled = false

func _open_android_installer() -> void:
	if OS.get_name() != "Android":
		_status_label.text = "Installation is available from the Android app only."
		return
	if not Engine.has_singleton("AndroidRuntime"):
		_status_label.text = "Android runtime bridge is unavailable in this build."
		return
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	var activity: Object = runtime.getActivity()
	if not Engine.has_singleton("JavaClassWrapper"):
		_status_label.text = "Android Java bridge is unavailable in this build."
		return
	var java_wrapper: Object = Engine.get_singleton("JavaClassWrapper")
	var Intent = java_wrapper.call("wrap", "android.content.Intent")
	var Uri = java_wrapper.call("wrap", "android.net.Uri")
	var api_version = java_wrapper.call("wrap", "android.os.Build$VERSION")
	var package_manager: Object = activity.getPackageManager()
	if int(api_version.SDK_INT) >= 26 and not bool(package_manager.canRequestPackageInstalls()):
		var settings_intent = Intent.Intent(Intent.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:" + String(activity.getPackageName())))
		activity.startActivity(settings_intent)
		_status_label.text = "Allow this app to install its verified update, then return and tap INSTALL UPDATE."
		return
	var java_file = java_wrapper.call("wrap", "java.io.File")
	var file_object = java_file.File(ProjectSettings.globalize_path(_apk_path))
	var file_provider = java_wrapper.call("wrap", "androidx.core.content.FileProvider")
	var content_uri = file_provider.getUriForFile(activity, String(activity.getPackageName()) + ".fileprovider", file_object)
	var install_intent = Intent.Intent(Intent.ACTION_VIEW)
	install_intent.setDataAndType(content_uri, "application/vnd.android.package-archive")
	install_intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
	install_intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
	activity.startActivity(install_intent)
	_status_label.text = "Android's installer is open. Confirm the update there to complete installation."

func _on_later_pressed() -> void:
	if bool(_manifest.get("mandatory", false)):
		return
	_panel.visible = false
