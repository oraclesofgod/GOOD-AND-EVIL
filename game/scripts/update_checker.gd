extends Node
class_name GoodAndEvilUpdateChecker

## Checks a public release manifest and presents a user-controlled update prompt.
## Android itself remains responsible for confirming and installing the downloaded APK.

const MANIFEST_URL := "https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/fix/in-app-update-detector-integration/game/update/update_manifest.json"
const STARTUP_DELAY_SECONDS := 12.0
const CHECK_INTERVAL_SECONDS := 21600.0
const REQUEST_TIMEOUT_SECONDS := 15.0

var _http: HTTPRequest
var _timer: Timer
var _notice_shown := false
var _current_version_code: int = int(ProjectSettings.get_setting("application/config/update_version_code", 2))

func _ready() -> void:
	if OS.get_name() != "Android":
		return

	_http = HTTPRequest.new()
	_http.timeout = REQUEST_TIMEOUT_SECONDS
	add_child(_http)
	_http.request_completed.connect(_on_manifest_received)

	_timer = Timer.new()
	_timer.wait_time = CHECK_INTERVAL_SECONDS
	_timer.one_shot = false
	add_child(_timer)
	_timer.timeout.connect(_check_for_update)

	get_tree().create_timer(STARTUP_DELAY_SECONDS).timeout.connect(_check_for_update)
	_timer.start()

func _check_for_update() -> void:
	if _http == null or _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return

	var error := _http.request(
		MANIFEST_URL,
		PackedStringArray(["Cache-Control: no-cache"]),
		HTTPClient.METHOD_GET
	)
	if error != OK:
		push_warning("GOOD AND EVIL update check could not start: %s" % error_string(error))

func _on_manifest_received(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return

	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var latest_code := int(parsed.get("version_code", 0))
	if latest_code <= _current_version_code or _notice_shown:
		return

	var version_name := str(parsed.get("version_name", "New version"))
	var release_notes := str(parsed.get("release_notes", "Performance and gameplay improvements."))
	var download_url := str(parsed.get("download_url", ""))
	if not download_url.begins_with("https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/"):
		return

	_notice_shown = true
	_show_update_notice(version_name, release_notes, download_url)

func _show_update_notice(version_name: String, release_notes: String, download_url: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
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
	panel.custom_minimum_size = Vector2(maxf(280.0, minf(560.0, viewport_width - 40.0)), 0.0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	var eyebrow := Label.new()
	eyebrow.text = "GOOD AND EVIL  /  UPDATE AVAILABLE"
	eyebrow.add_theme_color_override("font_color", Color(0.72, 0.78, 0.86))
	eyebrow.add_theme_font_size_override("font_size", 12)
	content.add_child(eyebrow)

	var title := Label.new()
	title.text = "A new version is ready"
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color(0.96, 0.95, 0.91))
	content.add_child(title)

	var version := Label.new()
	version.text = "Version " + version_name
	version.add_theme_color_override("font_color", Color(0.82, 0.68, 0.43))
	content.add_child(version)

	var notes := Label.new()
	notes.text = release_notes
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes.add_theme_color_override("font_color", Color(0.82, 0.84, 0.87))
	content.add_child(notes)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 10)
	content.add_child(actions)

	var later := Button.new()
	later.text = "Later"
	later.custom_minimum_size = Vector2(104, 48)
	later.pressed.connect(layer.queue_free)
	actions.add_child(later)

	var update := Button.new()
	update.text = "Get update"
	update.custom_minimum_size = Vector2(144, 48)
	update.pressed.connect(func() -> void:
		OS.shell_open(download_url)
		layer.queue_free()
	)
	actions.add_child(update)
