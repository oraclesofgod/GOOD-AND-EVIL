extends Control
class_name GoodAndEvilLandingPage

const GAME_SCENE := "res://scenes/game_root.tscn"
const TITLE_ART := "res://assets/branding/good_and_evil_title_art.jpg"
const GOLD := Color("#d8ad62")
const PALE_GOLD := Color("#f0d69b")
const INK := Color("#090d13")

var _screen: String = "main"
var _root: Control
var _content: VBoxContainer
var _background: TextureRect
var _overlay: ColorRect
var _settings_return: Callable

func _ready() -> void:
	_build_shell()
	_show_main()
	_fade_in()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	_background = TextureRect.new()
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_background)
	if ResourceLoader.exists(TITLE_ART):
		_background.texture = load(TITLE_ART) as Texture2D

	_overlay = ColorRect.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.015, 0.022, 0.035, 0.48)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.02, 0.03, 0.20)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 48)
	safe.add_theme_constant_override("margin_right", 48)
	safe.add_theme_constant_override("margin_top", 30)
	safe.add_theme_constant_override("margin_bottom", 30)
	_root.add_child(safe)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(layout)

	var top := HBoxContainer.new()
	layout.add_child(top)
	var brand := Label.new()
	brand.text = "GOOD AND EVIL"
	brand.add_theme_font_size_override("font_size", 19)
	brand.add_theme_color_override("font_color", PALE_GOLD)
	brand.add_theme_constant_override("outline_size", 2)
	brand.add_theme_color_override("font_outline_color", Color(0,0,0,0.65))
	top.add_child(brand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var status := Label.new()
	status.text = "A WORLD OF CHOICES"
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", Color(0.91,0.86,0.75,0.9))
	top.add_child(status)

	var flexible := Control.new()
	flexible.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(flexible)

	_content = VBoxContainer.new()
	_content.custom_minimum_size = Vector2(340, 0)
	_content.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_content.add_theme_constant_override("separation", 12)
	layout.add_child(_content)

	var bottom_flex := Control.new()
	bottom_flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(bottom_flex)
	var footer := Label.new()
	footer.text = "CHOICES HAVE CONSEQUENCES"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color(0.9,0.84,0.72,0.72))
	layout.add_child(footer)

func _show_main() -> void:
	_screen = "main"
	_clear_content()
	_add_heading("CHOOSE YOUR PATH", "The city remembers every choice.")
	_add_button("STORY MODE", _show_story, true)
	_add_button("MULTIPLAYER", _show_multiplayer, false, "COMING SOON")
	_add_button("SETTINGS", _show_settings)
	_add_button("EXIT", _exit_game)

func _show_story() -> void:
	_screen = "story"
	_clear_content()
	_add_heading("STORY MODE", "Your journey. Your choices. Your destiny.")
	var has_save := not GoodAndEvilSaveService.checkpoint().is_empty()
	_add_button("CONTINUE JOURNEY", _continue_game, true, "" if has_save else "NO SAVED JOURNEY", not has_save)
	_add_button("NEW GAME", _start_new_game)
	_add_button("CHAPTER SELECT", _show_chapters)
	_add_button("SETTINGS", _show_settings)
	_add_button("BACK TO MAIN MENU", _show_main)

func _show_chapters() -> void:
	_screen = "chapters"
	_clear_content()
	_add_heading("CHAPTER SELECT", "The story unfolds one choice at a time.")
	_add_button("CHAPTER 01  ·  FIRST LIGHT", _start_new_game, true)
	_add_button("MORE CHAPTERS", _show_chapter_coming, false, "LOCKED")
	_add_button("BACK", _show_story)

func _show_chapter_coming() -> void:
	_show_notice("MORE CHAPTERS", "Additional chapters will appear as the story expands.", _show_chapters)

func _show_multiplayer() -> void:
	_show_notice("MULTIPLAYER", "Online play is in development. This mode is not available yet.", _show_main)

func _show_settings() -> void:
	_settings_return = _show_main if _screen == "main" else _show_story
	_screen = "settings"
	_clear_content()
	_add_heading("SETTINGS", "Configure your experience.")
	_add_button("AUDIO", _show_audio_settings)
	_add_button("DISPLAY", _show_display_settings)
	_add_button("CONTROLS", _show_control_settings)
	_add_button("CHECK FOR UPDATES", _check_app_updates, true)
	_add_button("BACK", _settings_return)

func _show_audio_settings() -> void:
	_show_notice("AUDIO SETTINGS", "Audio controls will be available here when the game audio mix is connected.", _show_settings)

func _show_display_settings() -> void:
	_show_notice("DISPLAY SETTINGS", "Display options will be added with the graphics configuration.", _show_settings)

func _show_control_settings() -> void:
	_show_notice("CONTROL SETTINGS", "Control layout options will be added with the mobile control profiles.", _show_settings)

func _show_notice(title: String, message: String, back_action: Callable) -> void:
	_clear_content()
	_add_heading(title, message)
	_add_button("BACK", back_action, true)

func _add_heading(title: String, subtitle: String) -> void:
	var heading := Label.new()
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", PALE_GOLD)
	_content.add_child(heading)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.94,0.91,0.84,0.92))
	_content.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	_content.add_child(gap)

func _add_button(label_text: String, action: Callable, primary: bool = false, note: String = "", disabled: bool = false) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(340, 54)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = label_text + (("     ·     " + note) if not note.is_empty() else "")
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#17130e") if primary else PALE_GOLD)
	button.add_theme_color_override("font_hover_color", Color("#17130e") if primary else Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(0.68,0.62,0.52,0.65))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#c99b4f") if primary else Color(0.025,0.035,0.05,0.72)
	normal.border_color = Color("#e5c27e") if primary else Color(0.72,0.57,0.34,0.78)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#e0b967") if primary else Color(0.12,0.10,0.075,0.94)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("disabled", normal)
	button.pressed.connect(action)
	_content.add_child(button)

func _clear_content() -> void:
	for child in _content.get_children():
		child.queue_free()

func _continue_game() -> void:
	_show_notice("GAME INSTALL REQUIRED", "Your saved journey is preserved. Install the full game update to continue playing.", _show_story)

func _start_new_game() -> void:
	_show_notice("FULL GAME UPDATE REQUIRED", "The title-menu preview is ready. Install the full game update to begin a new journey.", _show_story)

func _confirm_new_game() -> void:
	_show_notice("FULL GAME UPDATE REQUIRED", "The full gameplay package is required to start a new journey.", _show_story)

func _enter_game() -> void:
	_show_notice("FULL GAME UPDATE REQUIRED", "Install the full gameplay package to enter the city.", _show_story)

func _exit_game() -> void:
	get_tree().quit()

func _fade_in() -> void:
	_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _check_app_updates() -> void:
	_show_notice("CHECKING FOR UPDATES", "Connecting to the GOOD AND EVIL update service…", _show_settings)
	if not AppUpdateManager.update_available.is_connected(_on_app_update_available):
		AppUpdateManager.update_available.connect(_on_app_update_available)
	if not AppUpdateManager.update_current.is_connected(_on_app_update_current):
		AppUpdateManager.update_current.connect(_on_app_update_current)
	if not AppUpdateManager.update_error.is_connected(_on_app_update_error):
		AppUpdateManager.update_error.connect(_on_app_update_error)
	AppUpdateManager.check_for_updates()

func _on_app_update_current() -> void:
	_show_notice("GAME IS UP TO DATE", "You are running the latest available GOOD AND EVIL app version.", _show_settings)

func _on_app_update_error(message: String) -> void:
	_show_notice("UPDATE SERVICE", message, _show_settings)

func _on_app_update_available(details: Dictionary) -> void:
	_clear_content()
	_add_heading("UPDATE AVAILABLE", "Version %s\nDownload: %s\n%s\nYour saved progress remains on this device." % [
		str(details.get("version_name", "New version")),
		_size_label(int(details.get("apk_size_bytes", 0))),
		str(details.get("release_notes", "GOOD AND EVIL update."))
	])
	_add_button("DOWNLOAD UPDATE", _download_app_update, true)
	_add_button("BACK", _show_settings)

func _download_app_update() -> void:
	_show_notice("DOWNLOADING UPDATE", "The verified app package is downloading inside GOOD AND EVIL. Keep the game open.", _show_settings)
	AppUpdateManager.download_progress.connect(_on_app_update_progress)
	AppUpdateManager.download_app_update()

func _on_app_update_progress(downloaded: int, total: int) -> void:
	if _screen != "settings":
		return
	var percent := int(float(downloaded) / float(total) * 100.0) if total > 0 else 0
	_clear_content()
	_add_heading("DOWNLOADING UPDATE", "%d%%  ·  %s / %s" % [percent, _size_label(downloaded), _size_label(total)])
	_add_button("BACK", _show_settings)

func _size_label(bytes: int) -> String:
	if bytes <= 0:
		return "Size pending"
	return "%.1f MB" % (float(bytes) / 1048576.0)
