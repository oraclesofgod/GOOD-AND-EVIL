extends Control

const CREATOR_SCENE := "res://scenes/character_creation/character_creator.tscn"
const WORLD_SCENE := "res://scenes/world/vertical_slice_world.tscn"
const SETTINGS_PATH := "user://good_and_evil_settings.cfg"

var status_label: Label
var continue_button: Button
var new_journey_button: Button
var creator_button: Button
var update_button: Button
var settings_panel: PanelContainer
var master_slider: HSlider
var _settings_open := false
var _production_update_gate_active := false

func _ready() -> void:
	# Lock gameplay controls synchronously, before the deferred network check can run.
	_production_update_gate_active = UpdateBuildConfig.is_production_build()
	_build_interface()
	_load_settings()
	_refresh_continue_state()
	if _production_update_gate_active:
		_set_gameplay_controls_locked(true)
		status_label.text = "CHECKING FOR REQUIRED UPDATES…"
	var updater := _updates()
	if updater != null:
		updater.state_changed.connect(_on_update_state_changed)
		updater.update_available.connect(_on_update_available)
		updater.download_progress.connect(_on_update_progress)
	call_deferred("_check_for_updates_on_launch")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#080d13")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var accent := ColorRect.new()
	accent.color = Color("#b99c68")
	accent.anchor_left = 0.0
	accent.anchor_right = 0.0
	accent.anchor_top = 0.0
	accent.anchor_bottom = 1.0
	accent.offset_left = 0.0
	accent.offset_right = 4.0
	add_child(accent)

	var layout := HBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 34
	layout.offset_right = -34
	layout.offset_top = 28
	layout.offset_bottom = -28
	layout.add_theme_constant_override("separation", 30)
	add_child(layout)

	var brand_column := VBoxContainer.new()
	brand_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	brand_column.alignment = BoxContainer.ALIGNMENT_CENTER
	brand_column.add_theme_constant_override("separation", 14)
	layout.add_child(brand_column)

	var brand := Label.new()
	brand.text = "E L O H I M S   /   INTERACTIVE"
	brand.add_theme_font_size_override("font_size", 11)
	brand.add_theme_color_override("font_color", Color("#b99c68"))
	brand_column.add_child(brand)

	var title := Label.new()
	title.text = "GOOD\n& EVIL"
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color("#f1eee7"))
	brand_column.add_child(title)

	var tagline := Label.new()
	tagline.text = "A WORLD SHAPED BY CHOICES."
	tagline.add_theme_font_size_override("font_size", 14)
	tagline.add_theme_color_override("font_color", Color("#a8b3bd"))
	brand_column.add_child(tagline)

	var rule := HSeparator.new()
	rule.custom_minimum_size.y = 2
	brand_column.add_child(rule)

	var edition := Label.new()
	edition.text = "OFFLINE STORY  •  CHAPTER 01\nYOUR JOURNEY BEGINS WITH A CHOICE."
	edition.add_theme_font_size_override("font_size", 11)
	edition.add_theme_color_override("font_color", Color("#788896"))
	brand_column.add_child(edition)

	var menu_card := PanelContainer.new()
	menu_card.custom_minimum_size = Vector2(310, 0)
	menu_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_card.add_theme_stylebox_override("panel", _panel_style())
	layout.add_child(menu_card)

	var card_stack := VBoxContainer.new()
	card_stack.add_theme_constant_override("separation", 10)
	menu_card.add_child(card_stack)
	var menu := VBoxContainer.new()
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 12)
	card_stack.add_child(menu)

	var menu_title := Label.new()
	menu_title.text = "MAIN MENU"
	menu_title.add_theme_font_size_override("font_size", 12)
	menu_title.add_theme_color_override("font_color", Color("#b99c68"))
	menu.add_child(menu_title)

	continue_button = _add_menu_button(menu, "CONTINUE JOURNEY", _continue_journey)
	new_journey_button = _add_menu_button(menu, "NEW JOURNEY", _start_new_journey)
	creator_button = _add_menu_button(menu, "CHARACTER CREATOR", _open_character_creator)
	_add_menu_button(menu, "SETTINGS", _toggle_settings)
	update_button = _add_menu_button(menu, "CHECK FOR UPDATES", _handle_update_action)
	_add_menu_button(menu, "EXIT GAME", _exit_game)

	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", _panel_style())
	card_stack.add_child(settings_panel)
	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation", 8)
	settings_panel.add_child(settings)
	var settings_title := Label.new()
	settings_title.text = "AUDIO SETTINGS"
	settings_title.add_theme_color_override("font_color", Color("#b99c68"))
	settings.add_child(settings_title)
	var volume_label := Label.new()
	volume_label.text = "MASTER VOLUME"
	settings.add_child(volume_label)
	master_slider = HSlider.new()
	master_slider.min_value = 0.0
	master_slider.max_value = 1.0
	master_slider.step = 0.01
	master_slider.value = 0.8
	settings.add_child(master_slider)
	master_slider.value_changed.connect(_on_master_volume_changed)
	var settings_note := Label.new()
	settings_note.text = "Changes are saved on this device."
	settings_note.add_theme_font_size_override("font_size", 10)
	settings_note.add_theme_color_override("font_color", Color("#8998a6"))
	settings.add_child(settings_note)
	var close_settings := _add_menu_button(settings, "CLOSE SETTINGS", _toggle_settings)

	status_label = Label.new()
	status_label.text = "READY  •  LOCAL STORY MODE"
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color("#8998a6"))
	menu.add_child(status_label)

	var footer := Label.new()
	footer.text = "GOOD & EVIL  •  " + ("PRODUCTION BUILD" if UpdateBuildConfig.is_production_build() else "DEVELOPMENT BUILD")
	footer.add_theme_font_size_override("font_size", 9)
	footer.add_theme_color_override("font_color", Color("#667482"))
	menu.add_child(footer)

func _add_menu_button(parent: VBoxContainer, text_value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(260, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_color_override("font_color", Color("#e8e4dc"))
	button.add_theme_color_override("font_hover_color", Color("#101820"))
	button.add_theme_stylebox_override("normal", _button_style(Color("#1a2631")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#b99c68")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#92784d")))
	parent.add_child(button)
	button.pressed.connect(action)
	return button

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111a23")
	style.border_color = Color("#33404b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	return style

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _refresh_continue_state() -> void:
	var has_profile := _has_saved_character()
	continue_button.disabled = not has_profile
	continue_button.text = "CONTINUE JOURNEY" if has_profile else "CONTINUE  •  CREATE A CHARACTER FIRST"

func _continue_journey() -> void:
	if _gameplay_is_blocked():
		return
	_change_scene(WORLD_SCENE)

func _start_new_journey() -> void:
	if _gameplay_is_blocked():
		return
	_change_scene(CREATOR_SCENE)

func _open_character_creator() -> void:
	if _gameplay_is_blocked():
		return
	_change_scene(CREATOR_SCENE)

func _change_scene(path: String) -> void:
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		status_label.text = "Unable to open the selected screen (%d)." % error

func _toggle_settings() -> void:
	_settings_open = not _settings_open
	settings_panel.visible = _settings_open

func _check_for_updates_on_launch() -> void:
	# Production builds fail closed: gameplay stays locked until a signed manifest
	# confirms the app is current or an optional update is available.
	if _updates() == null:
		if _production_update_gate_active:
			status_label.text = "UPDATE SERVICE UNAVAILABLE  •  GAMEPLAY LOCKED"
		return
	var updater := _updates()
	if updater == null:
		if _production_update_gate_active:
			status_label.text = "UPDATE SERVICE UNAVAILABLE  •  GAMEPLAY LOCKED"
			update_button.text = "RETRY UPDATE CHECK"
		return
	if updater.is_configured():
		updater.check_for_app_update()
	elif _production_update_gate_active:
		status_label.text = "UPDATE SERVICE NOT CONFIGURED  •  GAMEPLAY LOCKED"
		update_button.text = "RETRY UPDATE CHECK"

func _handle_update_action() -> void:
	var updater := _updates()
	if updater == null:
		status_label.text = "UPDATE SERVICE UNAVAILABLE  •  GAMEPLAY LOCKED"
		return
	var previous_state := updater.state
	var previous_status := status_label.text
	var error: Error = OK
	match updater.state:
		AppUpdateCoordinator.State.AVAILABLE:
			error = updater.download_update()
		AppUpdateCoordinator.State.READY_TO_INSTALL:
			error = updater.request_install()
		AppUpdateCoordinator.State.INSTALLER_OPENED:
			error = updater.check_for_app_update()
		_:
			error = updater.check_for_app_update()
	# State-change messages carry actionable native errors (for example, the
	# Android install-permission screen). Never overwrite those with enum text.
	if error != OK and updater.state == previous_state and status_label.text == previous_status:
		status_label.text = "UPDATE ACTION UNAVAILABLE  •  CHECK STATUS AND RETRY"

func _on_update_state_changed(update_state: int, message: String) -> void:
	status_label.text = message
	if _production_update_gate_active:
		var updater := _updates()
		var verified_release: Dictionary = updater.release if updater != null else {}
		_set_gameplay_controls_locked(should_block_gameplay(true, update_state, verified_release))
	match update_state:
		AppUpdateCoordinator.State.AVAILABLE:
			update_button.text = "DOWNLOAD UPDATE"
		AppUpdateCoordinator.State.READY_TO_INSTALL:
			update_button.text = "INSTALL UPDATE"
		AppUpdateCoordinator.State.DOWNLOADING:
			update_button.text = "DOWNLOADING UPDATE…"
		AppUpdateCoordinator.State.INSTALLER_OPENED:
			update_button.text = "CHECK INSTALL STATUS"
		AppUpdateCoordinator.State.FAILED:
			update_button.text = "RETRY UPDATE CHECK"
		_:
			update_button.text = "CHECK FOR UPDATES"

func _on_update_available(release: Dictionary) -> void:
	var mandatory := bool(release.get("mandatory", false))
	_set_gameplay_controls_locked(_production_update_gate_active and mandatory)
	continue_button.disabled = mandatory or not _has_saved_character()
	if mandatory:
		status_label.text = "REQUIRED UPDATE AVAILABLE  •  " + str(release.get("app_version", "")) + "\n" + str(release.get("release_notes", ""))
	else:
		status_label.text = "UPDATE AVAILABLE  •  " + str(release.get("app_version", "")) + "\n" + str(release.get("release_notes", ""))

func _on_update_progress(downloaded: int, total: int) -> void:
	var downloaded_mb := float(downloaded) / 1048576.0
	if total > 0:
		var percent := 100.0 * float(downloaded) / float(total)
		status_label.text = "DOWNLOADING UPDATE  •  %.1f / %.1f MB  •  %.0f%%" % [downloaded_mb, float(total) / 1048576.0, percent]
	else:
		status_label.text = "DOWNLOADING UPDATE  •  %.1f MB" % downloaded_mb

func _on_master_volume_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, -80.0 if value <= 0.001 else linear_to_db(value))
	_save_settings()

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		master_slider.value = float(config.get_value("audio", "master_volume", 0.8))
	_on_master_volume_changed(master_slider.value)

func _save_settings() -> void:
	var config := ConfigFile.new()
	if FileAccess.file_exists(SETTINGS_PATH):
		config.load(SETTINGS_PATH)
	config.set_value("audio", "master_volume", master_slider.value)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		status_label.text = "SETTINGS COULD NOT BE SAVED"

func _exit_game() -> void:
	get_tree().quit()


func _set_gameplay_controls_locked(locked: bool) -> void:
	if continue_button != null:
		continue_button.disabled = locked or not _has_saved_character()
	if new_journey_button != null:
		new_journey_button.disabled = locked
	if creator_button != null:
		creator_button.disabled = locked

static func should_block_gameplay(is_production_build: bool, update_state: int, release: Dictionary) -> bool:
	if not is_production_build:
		return false
	match update_state:
		AppUpdateCoordinator.State.IDLE, AppUpdateCoordinator.State.CHECKING:
			# No signed release decision has been verified yet.
			return true
		AppUpdateCoordinator.State.UP_TO_DATE:
			return false
		AppUpdateCoordinator.State.AVAILABLE, AppUpdateCoordinator.State.DOWNLOADING, AppUpdateCoordinator.State.VERIFYING, AppUpdateCoordinator.State.READY_TO_INSTALL, AppUpdateCoordinator.State.INSTALLER_OPENED, AppUpdateCoordinator.State.FAILED:
			# Once a signed manifest is verified, only mandatory updates block
			# gameplay. Optional updates remain optional through download/install.
			return release.is_empty() or bool(release.get("mandatory", false))
		_:
			return true

func _gameplay_is_blocked() -> bool:
	if not _production_update_gate_active:
		return false
	var updater := _updates()
	if updater == null:
		return true
	return should_block_gameplay(true, updater.state, updater.release)

func _has_saved_character() -> bool:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("load_character_appearance"):
		return false
	var profile: Variant = save_service.call("load_character_appearance")
	return profile is Dictionary and not profile.is_empty()

func _updates() -> AppUpdateCoordinator:
	return get_node_or_null("/root/AppUpdates") as AppUpdateCoordinator
