extends Control
class_name GoodAndEvilLandingPage

const GAME_SCENE := "res://scenes/game_root.tscn"
const GOLD := Color("#d8ad62")
const PALE_GOLD := Color("#f0d69b")
const INK := Color("#090d13")
const MUTED := Color("#b9b4a8")

var _content: VBoxContainer
var _screen := "main"

func _ready() -> void:
	_build_shell()
	_show_main()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = INK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var glow := ColorRect.new()
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var gradient := Gradient.new()
	gradient.set_color(0, Color("#18202b"))
	gradient.set_color(1, Color("#090d13"))
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0.0, 0.0)
	gradient_texture.fill_to = Vector2(1.0, 1.0)
	var material := CanvasItemMaterial.new()
	glow.material = material
	glow.color = Color(0.12, 0.16, 0.21, 0.22)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 42)
	safe.add_theme_constant_override("margin_right", 42)
	safe.add_theme_constant_override("margin_top", 18)
	safe.add_theme_constant_override("margin_bottom", 18)
	add_child(safe)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(layout)

	var top := HBoxContainer.new()
	layout.add_child(top)
	var brand := Label.new()
	brand.text = "GOOD AND EVIL"
	brand.add_theme_font_size_override("font_size", 20)
	brand.add_theme_color_override("font_color", PALE_GOLD)
	top.add_child(brand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var status := Label.new()
	status.text = "A WORLD OF CHOICES"
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", MUTED)
	top.add_child(status)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.78, 0.60, 0.34, 0.55)
	layout.add_child(rule)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(center)
	_content = VBoxContainer.new()
	_content.custom_minimum_size = Vector2(360, 0)
	_content.add_theme_constant_override("separation", 8)
	center.add_child(_content)

	var footer := Label.new()
	footer.text = "CHOICES HAVE CONSEQUENCES"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color(0.9, 0.84, 0.72, 0.7))
	layout.add_child(footer)

func _clear_content() -> void:
	for child in _content.get_children():
		child.queue_free()

func _heading(title: String, subtitle: String) -> void:
	var eyebrow := Label.new()
	eyebrow.text = "GOOD AND EVIL  /  " + _screen.to_upper()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 10)
	eyebrow.add_theme_color_override("font_color", GOLD)
	_content.add_child(eyebrow)

	var heading := Label.new()
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", PALE_GOLD)
	_content.add_child(heading)

	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color("#d6d0c4"))
	_content.add_child(sub)

	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	_content.add_child(gap)

func _button(label_text: String, action: Callable, primary := false, note := "", disabled := false) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(360, 46)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = label_text + ("    ·    " + note if not note.is_empty() else "")
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#17130e") if primary else PALE_GOLD)
	button.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.47, 0.7))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#c99b4f") if primary else Color(0.025, 0.035, 0.05, 0.72)
	normal.border_color = Color("#e5c27e") if primary else Color(0.72, 0.57, 0.34, 0.72)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#e0b967") if primary else Color(0.12, 0.10, 0.075, 0.94)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("disabled", normal)
	button.pressed.connect(action)
	_content.add_child(button)

func _show_main() -> void:
	_screen = "main"
	_clear_content()
	_heading("CHOOSE YOUR PATH", "The city remembers every choice.")
	_button("STORY MODE", _show_story, true)
	_button("MULTIPLAYER", _show_multiplayer, false, "COMING SOON")
	_button("SETTINGS", _show_settings)
	_button("EXIT", _exit_game)

func _show_story() -> void:
	_screen = "story"
	_clear_content()
	_heading("STORY MODE", "Your journey. Your choices. Your destiny.")
	var has_save := not GoodAndEvilSaveService.checkpoint().is_empty()
	_button("CONTINUE JOURNEY", _enter_game, true, "" if has_save else "NO SAVED JOURNEY", not has_save)
	_button("NEW GAME", _start_new_game)
	_button("CHAPTER SELECT", _show_chapters)
	_button("BACK TO MAIN MENU", _show_main)

func _show_chapters() -> void:
	_screen = "chapters"
	_clear_content()
	_heading("CHAPTER SELECT", "The story unfolds one choice at a time.")
	_button("CHAPTER 01  ·  FIRST LIGHT", _start_new_game, true)
	_button("MORE CHAPTERS", _show_chapter_notice, false, "LOCKED", true)
	_button("BACK", _show_story)

func _show_multiplayer() -> void:
	_notice("MULTIPLAYER", "Online play is in development and is not available yet.", _show_main)

func _show_chapter_notice() -> void:
	_notice("MORE CHAPTERS", "Additional chapters will appear as the story expands.", _show_chapters)

func _show_settings() -> void:
	_screen = "settings"
	_clear_content()
	_heading("SETTINGS", "Configure your experience.")
	_button("AUDIO", _show_audio)
	_button("DISPLAY", _show_display)
	_button("CONTROLS", _show_controls)
	_button("BACK", _show_main)

func _show_audio() -> void:
	_notice("AUDIO", "Audio configuration is not connected yet. It will appear in a later game update.", _show_settings)

func _show_display() -> void:
	_notice("DISPLAY", "Graphics and display quality options are not connected yet. They will appear in a later game update.", _show_settings)

func _show_controls() -> void:
	_screen = "controls"
	_clear_content()
	_heading("CONTROLS", "The current control layout.")
	var info := Label.new()
	info.text = "MOBILE\nLeft joystick — move\nDrag the right side — rotate camera\nRUN · JUMP · USE · WAVE\n\nKEYBOARD\nWASD / Arrow keys — move\nShift — run · Space — jump\nE — interact · Q — wave\n\nGAMEPAD\nLeft stick — move\nRight stick — rotate camera\nA — jump · X — interact\nY — wave · L3 — run"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 14)
	info.add_theme_color_override("font_color", Color("#e5e0d6"))
	_content.add_child(info)
	_button("BACK", _show_settings)

func _notice(title: String, message: String, back_action: Callable) -> void:
	_screen = title.to_lower()
	_clear_content()
	_heading(title, message)
	_button("BACK", back_action, true)

func _start_new_game() -> void:
	_screen = "confirm_new_game"
	_clear_content()
	_heading("START A NEW JOURNEY?", "Starting a new journey will reset this device’s saved story progress.")
	_button("START NEW JOURNEY", _confirm_new_game, true)
	_button("KEEP EXISTING PROGRESS", _show_story)

func _confirm_new_game() -> void:
	GoodAndEvilSaveService.reset_progress()
	_enter_game()

func _enter_game() -> void:
	var error := get_tree().change_scene_to_file(GAME_SCENE)
	if error != OK:
		push_error("Could not open the game scene: %s" % error)

func _exit_game() -> void:
	get_tree().quit()
