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
var _update_layer: CanvasLayer
var _update_heading: Label
var _update_description: Label
var _update_eyebrow: Label
var _update_progress: ProgressBar
var _update_progress_value := 0.0
var _update_check_is_manual := false

func _ready() -> void:
	_build_shell()
	_show_main()
	_fade_in()
	_connect_update_signals()
	call_deferred("_auto_check_updates")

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
	if not ResourceLoader.exists(GAME_SCENE):
		_show_notice("FULL GAME UPDATE REQUIRED", "Your saved journey is preserved. Download the full gameplay update from Settings to continue.", _show_story)
		return
	_enter_game()

func _start_new_game() -> void:
	if not ResourceLoader.exists(GAME_SCENE):
		_show_notice("FULL GAME UPDATE REQUIRED", "The title-menu bootstrap is ready. Download the full gameplay update from Settings to begin.", _show_story)
		return
	GoodAndEvilSaveService.reset_progress()
	_enter_game()

func _confirm_new_game() -> void:
	_start_new_game()

func _enter_game() -> void:
	if not ResourceLoader.exists(GAME_SCENE):
		_show_notice("FULL GAME UPDATE REQUIRED", "Download the full gameplay package from Settings to enter the city.", _show_story)
		return
	var error := get_tree().change_scene_to_file(GAME_SCENE)
	if error != OK:
		_show_notice("GAME COULD NOT START", "The game scene could not be loaded. Your saved progress remains intact.", _show_story)

func _exit_game() -> void:
	get_tree().quit()

func _fade_in() -> void:
	_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _connect_update_signals() -> void:
	if not UpdateManager.state_changed.is_connected(_on_update_state_changed):
		UpdateManager.state_changed.connect(_on_update_state_changed)
	if not UpdateManager.update_error.is_connected(_on_update_error):
		UpdateManager.update_error.connect(_on_update_error)
	if not UpdateManager.update_current.is_connected(_on_updates_current):
		UpdateManager.update_current.connect(_on_updates_current)

func _auto_check_updates() -> void:
	_update_check_is_manual = false
	UpdateManager.check_all_updates()

func _check_app_updates() -> void:
	_update_check_is_manual = true
	_connect_update_signals()
	_show_update_card("CHECKING FOR UPDATES", "The world is being checked for new improvements.", "CONNECTING SECURELY", false)
	UpdateManager.check_all_updates()

func _on_update_state_changed(state_name: String, details: Dictionary) -> void:
	match state_name:
		"checking_app":
			if _update_check_is_manual:
				_show_update_card("CHECKING GAME UPDATE", "Looking for improvements to the game engine and experience.", "APP CHANNEL", false)
		"checking_content":
			if _update_check_is_manual:
				_show_update_card("CHECKING WORLD CONTENT", "Checking for new districts, environments and world assets.", "CONTENT CHANNEL", false)
		"app_available":
			_show_update_card("A NEW CHAPTER FOR THE WORLD", "GOOD AND EVIL %s\n%s\nDownload size: %s\n\nYour saved journey stays on this device." % [
				str(details.get("version_name", "update")),
				str(details.get("release_notes", "Game improvements and refinements.")),
				_size_label(int(details.get("apk_size_bytes", 0)))
			], "GAME UPDATE AVAILABLE", true, "DOWNLOAD UPDATE", _download_app_update)
		"content_available":
			_show_update_card("THE WORLD HAS EVOLVED", "%s\n\nWorld content pack %s is available. Your saved journey is preserved." % [
				str(details.get("release_notes", "New world content is ready.")),
				str(details.get("version", ""))
			], "WORLD CONTENT AVAILABLE", true, "DOWNLOAD CONTENT", _download_content_update)
		"downloading_app":
			var total := int(details.get("total", 0))
			var downloaded := int(details.get("downloaded", 0))
			var percent := int(float(downloaded) / float(total) * 100.0) if total > 0 else 0
			_update_progress_value = float(percent)
			_show_update_card("PREPARING YOUR UPDATE", "Bringing the latest GOOD AND EVIL experience to your device.", "%d%%  ·  %s / %s" % [percent, _size_label(downloaded), _size_label(total)], false)
		"install_ready":
			_show_update_card("YOUR UPDATE IS VERIFIED", "GOOD AND EVIL %s is downloaded and verified. Your existing game data and saved journey remain in place. Android will ask you to confirm installation." % str(details.get("version_name", "update")), "READY TO INSTALL", true, "INSTALL UPDATE", _retry_or_check_update)
		"downloading_content":
			var total_content := int(details.get("total", 0))
			var downloaded_content := int(details.get("downloaded", 0))
			var content_percent := int(float(downloaded_content) / float(total_content) * 100.0) if total_content > 0 else 0
			_update_progress_value = float(content_percent)
			_show_update_card("RESTORING THE WORLD", "New environment resources are being downloaded and verified.\n%d%%  ·  %s / %s" % [content_percent, _size_label(downloaded_content), _size_label(total_content)], "DOWNLOADING CONTENT", false)
		"complete":
			_show_update_card("WORLD UPDATE INSTALLED", "The new content is verified and ready. Restart the game to experience the changes.", "COMPLETE", true, "BACK TO SETTINGS", _show_settings)
		"failed":
			if _update_check_is_manual:
				_show_update_card("UPDATE PAUSED", str(details.get("message", "The update could not be completed.")) + "\n\nYour current game and saved progress are safe.", "NO CHANGES APPLIED", true, "TRY AGAIN", _check_app_updates)

func _on_update_error(message: String) -> void:
	if not _update_check_is_manual and not AppUpdateService.has_verified_update():
		return
	var retry_label := "TRY AGAIN"
	if AppUpdateService.has_verified_update():
		retry_label = "INSTALL UPDATE"
	_show_update_card("UPDATE PAUSED", message + "\n\nYour current game and saved progress are safe.", "SECURE UPDATE SERVICE", true, retry_label, _retry_or_check_update)

func _retry_or_check_update() -> void:
	if AppUpdateService.has_verified_update():
		UpdateManager.install_ready_app()
	else:
		_check_app_updates()

func _on_updates_current() -> void:
	if not _update_check_is_manual:
		return
	_show_update_card("YOU ARE UP TO DATE", "Your GOOD AND EVIL game and world content are already current.", "ALL SYSTEMS CURRENT", true, "BACK TO SETTINGS", _show_settings)

func _download_app_update() -> void:
	_update_check_is_manual = true
	_update_progress_value = 0.0
	_show_update_card("PREPARING YOUR UPDATE", "The verified app package will download inside GOOD AND EVIL.", "GAME UPDATE", false)
	UpdateManager.download_app()

func _download_content_update() -> void:
	_update_check_is_manual = true
	_update_progress_value = 0.0
	_show_update_card("RESTORING THE WORLD", "Downloading and verifying the new world content.", "CONTENT UPDATE", false)
	UpdateManager.download_content()

func _show_update_card(title_text: String, body_text: String, eyebrow_text: String, show_action: bool, action_text: String = "", action: Callable = Callable()) -> void:
	var is_progress_card := title_text == "PREPARING YOUR UPDATE" or title_text == "RESTORING THE WORLD"
	if is_progress_card and _update_layer != null and is_instance_valid(_update_layer) and _update_progress != null:
		_update_heading.text = title_text
		_update_description.text = body_text
		_update_eyebrow.text = eyebrow_text
		_update_progress.value = _update_progress_value
		return
	var old := get_node_or_null("UpdateNotificationLayer")
	if old != null:
		old.queue_free()
	_update_layer = null
	_update_heading = null
	_update_description = null
	_update_eyebrow = null
	_update_progress = null
	var layer := CanvasLayer.new()
	layer.name = "UpdateNotificationLayer"
	layer.layer = 120
	add_child(layer)
	_update_layer = layer
	var shade := ColorRect.new()
	shade.color = Color(0.008, 0.012, 0.02, 0.84)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(minf(560.0, get_viewport_rect().size.x - 32.0), 0.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101722")
	panel_style.border_color = Color("#c99b4f")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 0
	panel_style.content_margin_right = 0
	panel_style.content_margin_top = 0
	panel_style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 0)
	panel.add_child(stack)
	var artwork := TextureRect.new()
	artwork.custom_minimum_size = Vector2(0, minf(190.0, get_viewport_rect().size.y * 0.23))
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(TITLE_ART):
		artwork.texture = load(TITLE_ART) as Texture2D
	stack.add_child(artwork)
	var accent := ColorRect.new()
	accent.custom_minimum_size.y = 3
	accent.color = GOLD
	stack.add_child(accent)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 0)
	stack.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 11)
	margin.add_child(content)
	var eyebrow := Label.new()
	eyebrow.text = eyebrow_text
	_update_eyebrow = eyebrow
	eyebrow.add_theme_font_size_override("font_size", 10)
	eyebrow.add_theme_color_override("font_color", GOLD)
	content.add_child(eyebrow)
	var heading := Label.new()
	heading.text = title_text
	_update_heading = heading
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", PALE_GOLD)
	content.add_child(heading)
	var description := Label.new()
	description.text = body_text
	_update_description = description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#e1e5eb"))
	content.add_child(description)
	if not show_action:
		var progress := ProgressBar.new()
		progress.custom_minimum_size.y = 5
		progress.show_percentage = false
		progress.value = _update_progress_value
		_update_progress = progress
		content.add_child(progress)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	content.add_child(buttons)
	var close := Button.new()
	close.text = "CLOSE"
	close.custom_minimum_size = Vector2(104, 46)
	close.pressed.connect(func() -> void: layer.queue_free())
	buttons.add_child(close)
	if show_action and not action_text.is_empty() and action.is_valid():
		var primary := Button.new()
		primary.text = action_text
		primary.custom_minimum_size = Vector2(176, 46)
		primary.pressed.connect(func() -> void:
			layer.queue_free()
			action.call()
		)
		buttons.add_child(primary)
	var fade: Color = layer.modulate
	fade.a = 0.0
	layer.modulate = fade
	var tween := create_tween()
	tween.tween_property(layer, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _size_label(bytes: int) -> String:
	if bytes <= 0:
		return "Size pending"
	return "%.1f MB" % (float(bytes) / 1048576.0)
