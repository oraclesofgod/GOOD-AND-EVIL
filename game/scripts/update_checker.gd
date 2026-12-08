extends Node
class_name GoodAndEvilUpdateChecker

## Mandatory Android updater. The game world is not created until access is granted.
signal access_granted

const MANIFEST_URL := "https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/main/game/update/update_manifest.json"
const RELEASE_URL_PREFIX := "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/"
const REQUEST_TIMEOUT := 60.0
const DOWNLOAD_PATH := "user://updates/GOOD_AND_EVIL.apk"

var _manifest_request: HTTPRequest
var _download_request: HTTPRequest
var _progress_timer: Timer
var _panel_layer: CanvasLayer
var _status_label: Label
var _details_label: Label
var _progress: ProgressBar
var _speed_label: Label
var _data_label: Label
var _network_label: Label
var _action_button: Button
var _latest_code := 0
var _latest_name := ""
var _download_url := ""
var _expected_sha256 := ""
var _expected_size := 0
var _mandatory := false
var _download_started_at := 0
var _last_sample_bytes := 0
var _last_sample_msec := 0
var _downloaded_bytes := 0
var _download_size := 0
var _downloading := false
var _access_resolved := false
var _install_launch_pending := false
var _install_poll_timer: Timer

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and _install_launch_pending:
		_install_launch_pending = false
		if _install_poll_timer:
			_install_poll_timer.stop()
		_action_button.disabled = false
		_action_button.text = "CHECK INSTALLATION / RETRY"
		_status_label.text = "RETURNED FROM ANDROID INSTALLER"
		_details_label.text = "If Android completed the update, the game will restart with the new version. If you cancelled installation, you can retry."

func _ready() -> void:
	if OS.get_name() != "Android":
		_grant_access()
		return

	_manifest_request = HTTPRequest.new()
	_manifest_request.timeout = REQUEST_TIMEOUT
	_manifest_request.use_threads = true
	add_child(_manifest_request)
	_manifest_request.request_completed.connect(_on_manifest_received)
	_show_panel("Checking for updates", "Checking whether this version is still supported.")
	_status_label.text = "CHECKING FOR UPDATES"
	var err := _manifest_request.request(
		MANIFEST_URL,
		PackedStringArray(["Cache-Control: no-cache", "Pragma: no-cache"]),
		HTTPClient.METHOD_GET
	)
	if err != OK:
		_manifest_unavailable("Could not start the update check.")

func _on_manifest_received(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_manifest_unavailable("Update service is temporarily unreachable. Check your connection and retry.")
		return
	var data: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY:
		_manifest_unavailable("The update information could not be read.")
		return
	_latest_code = int(data.get("version_code", 0))
	_latest_name = str(data.get("version_name", ""))
	_download_url = str(data.get("download_url", ""))
	_expected_sha256 = str(data.get("sha256", "")).to_lower()
	_expected_size = int(data.get("file_size_bytes", 0))
	_mandatory = bool(data.get("mandatory", false))

	if _latest_code <= 0 or _latest_name.is_empty():
		_manifest_unavailable("The update information is incomplete.")
		return
	var installed_code := int(ProjectSettings.get_setting("application/config/update_version_code", 0))
	if _latest_code <= installed_code:
		_grant_access()
		return
	if not _download_url.begins_with(RELEASE_URL_PREFIX):
		_manifest_unavailable("The update source failed security validation.")
		return
	if _expected_sha256.length() != 64 or _expected_size <= 0:
		_manifest_unavailable("The update package is missing its integrity information.")
		return
	# A successful retry must replace the RETRY action, not leave both handlers connected.
	if _action_button.pressed.is_connected(_retry_manifest):
		_action_button.pressed.disconnect(_retry_manifest)
	_show_panel("Update required", "Version %s is available. You must install this update before continuing." % _latest_name)
	_status_label.text = "UPDATE REQUIRED"
	_action_button.disabled = false
	_action_button.text = "UPDATE NOW"
	_action_button.pressed.connect(_begin_download)

func _manifest_unavailable(message: String) -> void:
	_show_panel("Unable to check for updates", message)
	_status_label.text = "CONNECTION REQUIRED"
	_action_button.disabled = false
	_action_button.text = "RETRY"
	if not _action_button.pressed.is_connected(_retry_manifest):
		_action_button.pressed.connect(_retry_manifest)
	# Fail closed on Android: an old client cannot bypass a mandatory version gate.

func _retry_manifest() -> void:
	_action_button.disabled = true
	_status_label.text = "CHECKING..."
	var err := _manifest_request.request(MANIFEST_URL, PackedStringArray(["Cache-Control: no-cache", "Pragma: no-cache"]), HTTPClient.METHOD_GET)
	if err != OK:
		_action_button.disabled = false
		_manifest_unavailable("Could not start the update check.")

func _begin_download() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://updates"))
	if FileAccess.file_exists(DOWNLOAD_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DOWNLOAD_PATH))
	_download_request = HTTPRequest.new()
	_download_request.timeout = 0.0
	_download_request.use_threads = true
	_download_request.download_file = DOWNLOAD_PATH
	add_child(_download_request)
	_download_request.request_completed.connect(_on_download_completed)
	_downloading = true
	_downloaded_bytes = 0
	_download_size = _expected_size
	_last_sample_bytes = 0
	_last_sample_msec = Time.get_ticks_msec()
	_status_label.text = "DOWNLOADING UPDATE"
	_details_label.text = "Downloading version %s. Keep the app open." % _latest_name
	_action_button.disabled = true
	_action_button.text = "DOWNLOADING..."
	_progress.value = 0
	_progress_timer = Timer.new()
	_progress_timer.wait_time = 0.5
	_progress_timer.timeout.connect(_refresh_download_progress)
	add_child(_progress_timer)
	_progress_timer.start()
	var err := _download_request.request(_download_url, PackedStringArray(["Cache-Control: no-cache"]), HTTPClient.METHOD_GET)
	if err != OK:
		_download_failed("The download could not be started.")

func _refresh_download_progress() -> void:
	if not _downloading or _download_request == null:
		return
	_downloaded_bytes = _download_request.get_downloaded_bytes()
	var body_size := _download_request.get_body_size()
	if body_size > 0:
		_download_size = body_size
	var now := Time.get_ticks_msec()
	var elapsed := maxf(0.001, float(now - _last_sample_msec) / 1000.0)
	var speed := maxf(0.0, float(_downloaded_bytes - _last_sample_bytes) / elapsed)
	_last_sample_bytes = _downloaded_bytes
	_last_sample_msec = now
	if _download_size > 0:
		_progress.value = clampf(float(_downloaded_bytes) / float(_download_size) * 100.0, 0.0, 100.0)
	_details_label.text = "%s of %s downloaded" % [_format_bytes(_downloaded_bytes), _format_bytes(_expected_size)]
	var remaining := maxi(0, _expected_size - _downloaded_bytes)
	_data_label.text = "Data used: %s    Required: %s    Remaining: %s" % [_format_bytes(_downloaded_bytes), _format_bytes(_expected_size), _format_bytes(remaining)]
	_speed_label.text = "Download speed: %s/s" % _format_bytes(int(speed))
	var network_status := "Checking connection"
	if Engine.has_singleton("GoodAndEvilInstaller"):
		network_status = str(Engine.get_singleton("GoodAndEvilInstaller").getNetworkStatus())
	_network_label.text = "Network: %s" % network_status

func _on_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_downloading = false
	if _progress_timer:
		_progress_timer.stop()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_download_failed("Download interrupted (HTTP %d). Please retry." % response_code)
		return
	var path := ProjectSettings.globalize_path(DOWNLOAD_PATH)
	if not FileAccess.file_exists(DOWNLOAD_PATH):
		_download_failed("The downloaded package was not saved.")
		return
	var file := FileAccess.open(DOWNLOAD_PATH, FileAccess.READ)
	if file == null or file.get_length() != _expected_size:
		_download_failed("Package size verification failed.")
		return
	file.close()
	_status_label.text = "VERIFYING UPDATE"
	_details_label.text = "Checking package integrity..."
	var actual_hash := FileAccess.get_sha256(path).to_lower()
	if actual_hash != _expected_sha256:
		_download_failed("Security check failed. The package hash does not match.")
		return
	_progress.value = 100
	_status_label.text = "READY TO INSTALL"
	_details_label.text = "Download complete. Android will now request permission to install version %s." % _latest_name
	_speed_label.text = "Integrity: Verified"
	_network_label.text = "Download complete"
	_action_button.disabled = false
	_action_button.text = "CONTINUE TO INSTALL"
	if _action_button.pressed.is_connected(_begin_download):
		_action_button.pressed.disconnect(_begin_download)
	if not _action_button.pressed.is_connected(_launch_android_installer):
		_action_button.pressed.connect(_launch_android_installer)

func _launch_android_installer() -> void:
	if not Engine.has_singleton("GoodAndEvilInstaller"):
		_status_label.text = "INSTALLER COMPONENT MISSING"
		_details_label.text = "The native Android installer bridge is not included in this build yet. The game remains locked until the update is installed."
		_action_button.text = "QUIT GAME"
		_action_button.pressed.disconnect(_launch_android_installer)
		_action_button.pressed.connect(func() -> void: get_tree().quit())
		return
	var installer: Object = Engine.get_singleton("GoodAndEvilInstaller")
	if not bool(installer.canInstallPackages()):
		installer.openInstallPermissionSettings()
		_status_label.text = "ALLOW ANDROID INSTALLATION"
		_details_label.text = "Android needs permission to install updates from GOOD AND EVIL. Allow it in Settings, return here, then continue."
		_action_button.disabled = false
		_action_button.text = "CONTINUE TO INSTALL"
		return
	_status_label.text = "OPENING ANDROID INSTALLER"
	_details_label.text = "Approve the Android installation request. Return to the game when Android finishes."
	_action_button.disabled = true
	var accepted: bool = bool(installer.installApk(ProjectSettings.globalize_path(DOWNLOAD_PATH)))
	if not accepted:
		_action_button.disabled = false
		_status_label.text = "INSTALLATION COULD NOT START"
		var install_error := ""
		if installer.has_method("getLastInstallError"):
			install_error = str(installer.getLastInstallError())
		_details_label.text = "Android could not open the installer. %s" % (install_error if not install_error.is_empty() else "Check installation permission and retry.")
		_action_button.text = "RETRY INSTALLATION"
		return
	# installApk posts startActivity to Android UI thread, so true means queued,
	# not that the system installer has definitely opened. Watch for async errors
	# and restore the retry action if the player returns from Android installer.
	_install_launch_pending = true
	if _install_poll_timer == null:
		_install_poll_timer = Timer.new()
		_install_poll_timer.wait_time = 0.5
		_install_poll_timer.timeout.connect(_poll_installer_error)
		add_child(_install_poll_timer)
	_install_poll_timer.start()

func _poll_installer_error() -> void:
	if not _install_launch_pending or not Engine.has_singleton("GoodAndEvilInstaller"):
		return
	var installer: Object = Engine.get_singleton("GoodAndEvilInstaller")
	if not installer.has_method("getLastInstallError"):
		return
	var install_error := str(installer.getLastInstallError())
	if install_error.is_empty():
		return
	_install_launch_pending = false
	_install_poll_timer.stop()
	_action_button.disabled = false
	_action_button.text = "RETRY INSTALLATION"
	_status_label.text = "INSTALLATION COULD NOT START"
	_details_label.text = "Android could not open the installer. %s" % install_error

func _download_failed(message: String) -> void:
	_downloading = false
	if _progress_timer:
		_progress_timer.stop()
	_status_label.text = "UPDATE DOWNLOAD FAILED"
	_details_label.text = message
	_action_button.disabled = false
	_action_button.text = "RETRY DOWNLOAD"
	if not _action_button.pressed.is_connected(_begin_download):
		_action_button.pressed.connect(_begin_download)

func _show_panel(title_text: String, message: String) -> void:
	if _panel_layer:
		_panel_layer.queue_free()
	_panel_layer = CanvasLayer.new()
	_panel_layer.layer = 100
	add_child(_panel_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.035, 0.05, 0.98)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(minf(620.0, get_viewport().get_visible_rect().size.x - 36.0), 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)
	var brand := Label.new()
	brand.text = "GOOD AND EVIL  /  SYSTEM UPDATE"
	brand.add_theme_font_size_override("font_size", 12)
	brand.add_theme_color_override("font_color", Color(0.72, 0.78, 0.86))
	column.add_child(brand)
	var heading := Label.new()
	heading.text = title_text
	heading.add_theme_font_size_override("font_size", 26)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	_status_label = Label.new()
	_status_label.text = "PLEASE WAIT"
	_status_label.add_theme_color_override("font_color", Color(0.82, 0.67, 0.40))
	column.add_child(_status_label)
	_details_label = Label.new()
	_details_label.text = message
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_details_label)
	_progress = ProgressBar.new()
	_progress.min_value = 0
	_progress.max_value = 100
	_progress.value = 0
	_progress.show_percentage = true
	column.add_child(_progress)
	_data_label = Label.new()
	_data_label.text = "Data used: 0 B    Required: —"
	column.add_child(_data_label)
	_speed_label = Label.new()
	_speed_label.text = "Download speed: —"
	column.add_child(_speed_label)
	_network_label = Label.new()
	_network_label.text = "Network: Checking"
	column.add_child(_network_label)
	_action_button = Button.new()
	_action_button.custom_minimum_size = Vector2(0, 54)
	_action_button.text = "PLEASE WAIT"
	_action_button.disabled = true
	column.add_child(_action_button)
	var quit_button := Button.new()
	quit_button.text = "QUIT GAME"
	quit_button.flat = true
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit_button)

func _grant_access() -> void:
	if _access_resolved:
		return
	_access_resolved = true
	access_granted.emit()
	if _panel_layer:
		_panel_layer.queue_free()

func _format_bytes(value: int) -> String:
	if value < 1024:
		return "%d B" % value
	if value < 1024 * 1024:
		return "%.1f KB" % (float(value) / 1024.0)
	return "%.1f MB" % (float(value) / (1024.0 * 1024.0))
