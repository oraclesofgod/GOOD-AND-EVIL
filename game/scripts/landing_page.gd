extends Control

const BG := Color("#080D18")
const PANEL := Color("#111B2D")
const MUTED := Color("#9AA9BE")
const GOLD := Color("#D9B46A")
const WHITE := Color("#F5F2EA")

func _ready() -> void:
	_build_interface()

func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var glow := ColorRect.new()
	glow.color = Color("#15243B")
	glow.position = Vector2(-180, -230)
	glow.size = Vector2(520, 520)
	glow.rotation = deg_to_rad(18)
	var glow_style := StyleBoxFlat.new()
	glow_style.bg_color = Color("#15243B")
	glow_style.corner_radius_top_left = 260
	glow_style.corner_radius_top_right = 260
	glow_style.corner_radius_bottom_left = 260
	glow_style.corner_radius_bottom_right = 260
	glow.add_theme_stylebox_override("panel", glow_style)
	background.add_child(glow)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 28)
	safe.add_theme_constant_override("margin_right", 28)
	safe.add_theme_constant_override("margin_top", 30)
	safe.add_theme_constant_override("margin_bottom", 30)
	add_child(safe)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 18)
	safe.add_child(layout)

	var brand := Label.new()
	brand.text = "E L O H I M ' S   S T U D I O"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_color", GOLD)
	brand.add_theme_font_size_override("font_size", 12)
	layout.add_child(brand)

	var title := Label.new()
	title.text = "GOOD  AND  EVIL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_font_size_override("font_size", 34)
	layout.add_child(title)

	var rule := ColorRect.new()
	rule.color = GOLD
	rule.custom_minimum_size = Vector2(54, 2)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(rule)

	var subtitle := Label.new()
	subtitle.text = "A world shaped by every choice."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", MUTED)
	subtitle.add_theme_font_size_override("font_size", 16)
	layout.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 28
	layout.add_child(spacer)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 154)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL
	panel_style.border_color = Color("#293750")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", panel_style)
	layout.add_child(panel)

	var panel_content := VBoxContainer.new()
	panel_content.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_content.add_theme_constant_override("separation", 10)
	panel.add_child(panel_content)

	var status := Label.new()
	status.text = "THE JOURNEY BEGINS"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_color_override("font_color", GOLD)
	status.add_theme_font_size_override("font_size", 13)
	panel_content.add_child(status)

	var description := Label.new()
	description.text = "Your world is being prepared. This update confirms the new game entry experience."
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", WHITE)
	description.add_theme_font_size_override("font_size", 15)
	panel_content.add_child(description)

	var spacer_bottom := Control.new()
	spacer_bottom.custom_minimum_size.y = 8
	layout.add_child(spacer_bottom)

	var confirm := Button.new()
	confirm.text = "VERIFY UPDATE"
	confirm.custom_minimum_size = Vector2(0, 54)
	confirm.focus_mode = Control.FOCUS_NONE
	var button_style := StyleBoxFlat.new()
	button_style.bg_color = GOLD
	button_style.set_corner_radius_all(12)
	button_style.content_margin_top = 12
	button_style.content_margin_bottom = 12
	confirm.add_theme_stylebox_override("normal", button_style)
	var hover_style := button_style.duplicate()
	hover_style.bg_color = Color("#E7C982")
	confirm.add_theme_stylebox_override("hover", hover_style)
	var pressed_style := button_style.duplicate()
	pressed_style.bg_color = Color("#B99450")
	confirm.add_theme_stylebox_override("pressed", pressed_style)
	confirm.add_theme_color_override("font_color", Color("#101522"))
	confirm.add_theme_font_size_override("font_size", 14)
	confirm.pressed.connect(_on_verify_pressed)
	layout.add_child(confirm)

	var footer := Label.new()
	footer.text = "A NEW CHAPTER  •  ANDROID UPDATE PREVIEW"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color", MUTED)
	footer.add_theme_font_size_override("font_size", 10)
	layout.add_child(footer)

func _on_verify_pressed() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Update installed"
	dialog.dialog_text = "The GOOD AND EVIL landing page is running. You can now install the full game update (version 0.1.9) over this app."
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()
