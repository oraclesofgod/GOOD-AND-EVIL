extends Control

const PROFILE_PATH := "user://player_appearance.tres"
const PreviewScript := preload("res://scripts/character_creation/creator_preview.gd")

var appearance: CharacterAppearance
var preview: Control
var stature_value: Label
var stature_slider: HSlider
var status_label: Label
var body_select: OptionButton
var face_select: OptionButton
var hair_select: OptionButton
var outfit_select: OptionButton
var skin_buttons: Array[Button] = []
var hair_buttons: Array[Button] = []
var face_feature_sliders: Dictionary = {}
var proportion_sliders: Dictionary = {}
var eye_buttons: Array[Button] = []

const SKIN_TONES := [Color("#6b4435"), Color("#8a5942"), Color("#a97456"), Color("#c58e6b"), Color("#e0b18d")]
const HAIR_TONES := [Color("#171412"), Color("#38251c"), Color("#765039"), Color("#b18a55"), Color("#343b43")]
const OUTFIT_TONES := [Color("#263b4b"), Color("#4c3d35"), Color("#35493c"), Color("#51405b")]
const EYE_TONES := [Color("#24170f"), Color("#68462d"), Color("#466b52"), Color("#547c9b"), Color("#777777")]

func _ready() -> void:
	appearance = CharacterAppearance.new()
	_load_saved_profile()
	_build_interface()
	_sync_controls_from_profile()
	_sync_preview()
	get_viewport().size_changed.connect(_layout_refresh)

func _layout_refresh() -> void:
	queue_redraw()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#0b1118")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.offset_left = 22
	root.offset_right = -22
	root.offset_top = 18
	root.offset_bottom = -18
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var heading := VBoxContainer.new()
	header.add_child(heading)
	var title := Label.new()
	title.text = "GOOD & EVIL"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("#b9a27b"))
	heading.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "CREATE YOUR CHARACTER"
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color("#f0eee8"))
	heading.add_child(subtitle)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var back_button := Button.new()
	back_button.text = "MAIN MENU"
	back_button.custom_minimum_size = Vector2(112, 38)
	back_button.pressed.connect(_return_to_main_menu)
	header.add_child(back_button)
	var step := Label.new()
	step.text = "IDENTITY  /  01"
	step.add_theme_color_override("font_color", Color("#9aabbc"))
	header.add_child(step)

	var divider := HSeparator.new()
	root.add_child(divider)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 18)
	root.add_child(columns)

	var preview_card := PanelContainer.new()
	preview_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_card.size_flags_stretch_ratio = 1.1
	preview_card.add_theme_stylebox_override("panel", _panel_style("#111a24"))
	columns.add_child(preview_card)
	var preview_stack := VBoxContainer.new()
	preview_card.add_child(preview_stack)
	var preview_title := Label.new()
	preview_title.text = "APPEARANCE PREVIEW"
	preview_title.add_theme_color_override("font_color", Color("#b9a27b"))
	preview_title.add_theme_font_size_override("font_size", 11)
	preview_stack.add_child(preview_title)
	preview = Control.new()
	preview.set_script(PreviewScript)
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_stack.add_child(preview)
	var note := Label.new()
	note.text = "Live silhouette study • final 3D character asset pending"
	note.add_theme_font_size_override("font_size", 10)
	note.add_theme_color_override("font_color", Color("#9aabbc"))
	preview_stack.add_child(note)

	var options_card := PanelContainer.new()
	options_card.custom_minimum_size.x = 300
	options_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	options_card.add_theme_stylebox_override("panel", _panel_style("#111a24"))
	columns.add_child(options_card)
	var options_scroll := ScrollContainer.new()
	options_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	options_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_card.add_child(options_scroll)
	var options := VBoxContainer.new()
	options.add_theme_constant_override("separation", 10)
	options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_scroll.add_child(options)
	_add_section(options, "BODY")
	body_select = _add_select(options, ["Male", "Female"], 0)
	body_select.item_selected.connect(_on_body_changed)
	_add_section(options, "STATURE")
	var stature_row := HBoxContainer.new()
	options.add_child(stature_row)
	stature_slider = HSlider.new()
	stature_slider.min_value = 0.90
	stature_slider.max_value = 1.10
	stature_slider.step = 0.01
	stature_slider.value = 1.0
	stature_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stature_row.add_child(stature_slider)
	stature_value = Label.new()
	stature_value.custom_minimum_size.x = 44
	stature_value.text = "1.00"
	stature_row.add_child(stature_value)
	stature_slider.value_changed.connect(_on_stature_changed)
	_add_section(options, "BODY PROPORTIONS")
	_add_proportion_control(options, "Shoulders", &"shoulder_scale", 0.85, 1.15)
	_add_proportion_control(options, "Torso", &"torso_scale", 0.90, 1.10)
	_add_proportion_control(options, "Waist / hips", &"hip_scale", 0.85, 1.15)
	_add_proportion_control(options, "Leg proportion", &"leg_scale", 0.90, 1.10)
	_add_proportion_control(options, "Arm proportion", &"arm_scale", 0.85, 1.15)
	_add_section(options, "FACE PRESET")
	face_select = _add_select(options, ["Classic A", "Classic B", "Soft A", "Strong A"], 0)
	face_select.item_selected.connect(_on_face_changed)
	_add_section(options, "FACIAL DETAILS")
	_add_face_feature(options, "Jaw width", &"jaw_width")
	_add_face_feature(options, "Cheek fullness", &"cheek_fullness")
	_add_face_feature(options, "Eye spacing", &"eye_spacing")
	_add_face_feature(options, "Eye size", &"eye_size")
	_add_face_feature(options, "Nose width", &"nose_width")
	_add_face_feature(options, "Lip fullness", &"lip_fullness")
	_add_section(options, "EYE COLOUR")
	var eye_row := HBoxContainer.new()
	options.add_child(eye_row)
	for tone in EYE_TONES:
		var swatch := _swatch(tone)
		eye_row.add_child(swatch)
		swatch.pressed.connect(_on_eye_colour_selected.bind(tone))
		eye_buttons.append(swatch)
	_add_section(options, "SKIN TONE")
	var skin_row := HBoxContainer.new()
	options.add_child(skin_row)
	for tone in SKIN_TONES:
		var swatch := _swatch(tone)
		skin_row.add_child(swatch)
		swatch.pressed.connect(_on_skin_selected.bind(tone))
		skin_buttons.append(swatch)
	_add_section(options, "HAIR")
	hair_select = _add_select(options, ["Short classic", "Tapered", "Curly"], 0)
	hair_select.item_selected.connect(_on_hair_style_changed)
	var hair_row := HBoxContainer.new()
	options.add_child(hair_row)
	for tone in HAIR_TONES:
		var swatch := _swatch(tone)
		hair_row.add_child(swatch)
		swatch.pressed.connect(_on_hair_colour_selected.bind(tone))
		hair_buttons.append(swatch)
	_add_section(options, "OUTFIT")
	outfit_select = _add_select(options, ["Wayfarer", "Earthbound", "Field", "Evening"], 0)
	outfit_select.item_selected.connect(_on_outfit_changed)

	var footer := HBoxContainer.new()
	root.add_child(footer)
	status_label = Label.new()
	status_label.text = "UNSAVED APPEARANCE"
	status_label.add_theme_color_override("font_color", Color("#9aabbc"))
	footer.add_child(status_label)
	var footer_spacer := Control.new()
	footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	var load_button := Button.new()
	load_button.text = "LOAD"
	footer.add_child(load_button)
	load_button.pressed.connect(_load_profile)
	var random_button := Button.new()
	random_button.text = "RANDOMISE"
	footer.add_child(random_button)
	random_button.pressed.connect(_randomise)
	var save_button := Button.new()
	save_button.text = "SAVE APPEARANCE"
	save_button.add_theme_color_override("font_color", Color("#17202a"))
	save_button.add_theme_stylebox_override("normal", _button_style("#c4aa7a"))
	footer.add_child(save_button)
	save_button.pressed.connect(_save_profile)
	var enter_button := Button.new()
	enter_button.text = "ENTER WORLD"
	enter_button.add_theme_color_override("font_color", Color("#17202a"))
	enter_button.add_theme_stylebox_override("normal", _button_style("#c4aa7a"))
	footer.add_child(enter_button)
	enter_button.pressed.connect(_enter_world)

func _enter_world() -> void:
	_save_profile()
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or save_service.call("load_character_appearance").is_empty():
		status_label.text = "SAVE A VALID CHARACTER BEFORE ENTERING"
		return
	var error := get_tree().change_scene_to_file("res://scenes/world/vertical_slice_world.tscn")
	if error != OK:
		status_label.text = "WORLD COULD NOT BE LOADED"

func _panel_style(fill: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color("#263544")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _button_style(fill: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _add_section(parent: VBoxContainer, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("#b9a27b"))
	parent.add_child(label)

func _add_select(parent: VBoxContainer, choices: Array, selected: int) -> OptionButton:
	var control := OptionButton.new()
	for choice in choices:
		control.add_item(choice)
	control.select(selected)
	parent.add_child(control)
	return control

func _add_face_feature(parent: VBoxContainer, label_text: String, feature: StringName) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 11)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = float(appearance.get(feature))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	slider.value_changed.connect(_on_face_feature_changed.bind(feature))
	face_feature_sliders[feature] = slider

func _swatch(tone: Color) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(34, 30)
	var style := StyleBoxFlat.new()
	style.bg_color = tone
	style.set_corner_radius_all(6)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	return button

func _on_body_changed(index: int) -> void:
	appearance.body_frame = index
	appearance.foundation_id = [&"male", &"female"][index]
	_sync_preview()

func _on_stature_changed(value: float) -> void:
	appearance.stature_scale = value
	stature_value.text = "%.2f" % value
	_sync_preview()

func _on_face_changed(index: int) -> void:
	appearance.head_preset = [&"head_base_a", &"head_base_b", &"head_soft_a", &"head_strong_a"][index]
	_sync_preview()

func _add_proportion_control(parent: VBoxContainer, label_text: String, property_name: StringName, minimum: float, maximum: float) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 11)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01
	slider.value = float(appearance.get(property_name))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	slider.value_changed.connect(_on_proportion_changed.bind(property_name))
	proportion_sliders[property_name] = slider

func _on_proportion_changed(value: float, property_name: StringName) -> void:
	appearance.set(property_name, value)
	_sync_preview()

func _on_face_feature_changed(value: float, feature: StringName) -> void:
	appearance.set(feature, value)
	_sync_preview()

func _on_skin_selected(tone: Color) -> void:
	appearance.skin_tone = tone
	_sync_preview()

func _on_eye_colour_selected(tone: Color) -> void:
	appearance.eye_color = tone
	_sync_preview()

func _on_hair_style_changed(index: int) -> void:
	appearance.hair_style = [&"short_classic", &"tapered", &"curly"][index]
	preview.set("hair_style", index)
	_sync_preview()

func _on_hair_colour_selected(tone: Color) -> void:
	appearance.hair_color = tone
	_sync_preview()

func _on_outfit_changed(index: int) -> void:
	appearance.outfit_id = [&"wayfarer", &"earthbound", &"field", &"evening"][index]
	preview.set("outfit", OUTFIT_TONES[index])
	_sync_preview()

func _sync_preview() -> void:
	if is_instance_valid(preview):
		preview.call("apply_profile", appearance)
		preview.set("hair_style", hair_select.selected if is_instance_valid(hair_select) else 0)
		preview.set("outfit", OUTFIT_TONES[outfit_select.selected] if is_instance_valid(outfit_select) else OUTFIT_TONES[0])
		preview.queue_redraw()

func _randomise() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	body_select.select(rng.randi_range(0, 1))
	_on_body_changed(body_select.selected)
	face_select.select(rng.randi_range(0, 3))
	_on_face_changed(face_select.selected)
	hair_select.select(rng.randi_range(0, 2))
	_on_hair_style_changed(hair_select.selected)
	outfit_select.select(rng.randi_range(0, 3))
	_on_outfit_changed(outfit_select.selected)
	_on_stature_changed(rng.randf_range(0.94, 1.06))
	_on_skin_selected(SKIN_TONES[rng.randi_range(0, SKIN_TONES.size() - 1)])
	_on_hair_colour_selected(HAIR_TONES[rng.randi_range(0, HAIR_TONES.size() - 1)])
	_on_eye_colour_selected(EYE_TONES[rng.randi_range(0, EYE_TONES.size() - 1)])
	for property_name in proportion_sliders:
		var slider: HSlider = proportion_sliders[property_name]
		_on_proportion_changed(rng.randf_range(slider.min_value, slider.max_value), property_name)
	status_label.text = "RANDOMISED • NOT SAVED"

func _load_saved_profile() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		var saved_profile: Dictionary = save_service.call("load_character_appearance")
		if not saved_profile.is_empty():
			var from_save := CharacterAppearance.new()
			if from_save.apply_profile_dictionary(saved_profile):
				appearance = from_save
				return
	if not ResourceLoader.exists(PROFILE_PATH):
		return
	var loaded := ResourceLoader.load(PROFILE_PATH) as CharacterAppearance
	if loaded != null:
		if loaded.schema_version == 2:
			loaded.schema_version = CharacterAppearance.CURRENT_SCHEMA_VERSION
			loaded.foundation_id = [&"male", &"female", &"male"][clampi(loaded.body_frame, 0, 2)]
		if loaded.validation_errors().is_empty():
			appearance = loaded

func _sync_controls_from_profile() -> void:
	if appearance.body_frame == CharacterAppearance.BodyFrame.NEUTRAL:
		appearance.body_frame = CharacterAppearance.BodyFrame.MASCULINE
		appearance.foundation_id = &"male"
	body_select.select(clampi(appearance.body_frame, 0, 1))
	face_select.select(maxi(0, [&"head_base_a", &"head_base_b", &"head_soft_a", &"head_strong_a"].find(appearance.head_preset)))
	hair_select.select(maxi(0, [&"short_classic", &"tapered", &"curly"].find(appearance.hair_style)))
	outfit_select.select(maxi(0, [&"wayfarer", &"earthbound", &"field", &"evening"].find(appearance.outfit_id)))
	stature_value.text = "%.2f" % appearance.stature_scale
	stature_slider.value = appearance.stature_scale
	for feature in face_feature_sliders:
		face_feature_sliders[feature].value = float(appearance.get(feature))
	for property_name in proportion_sliders:
		proportion_sliders[property_name].value = float(appearance.get(property_name))

func _load_profile() -> void:
	_load_saved_profile()
	_sync_controls_from_profile()
	_sync_preview()
	status_label.text = "APPEARANCE LOADED" if ResourceLoader.exists(PROFILE_PATH) else "NO SAVED APPEARANCE"

func _save_profile() -> void:
	var errors := appearance.validation_errors()
	if not errors.is_empty():
		status_label.text = "CHECK APPEARANCE OPTIONS"
		return
	var save_service := get_node_or_null("/root/SaveService")
	var service_saved := true
	if save_service != null:
		service_saved = bool(save_service.call("save_character_appearance", appearance.to_profile_dictionary()))
	var resource_result := ResourceSaver.save(appearance, PROFILE_PATH)
	status_label.text = "SAVED LOCALLY" if service_saved and resource_result == OK else "SAVE FAILED"


func _return_to_main_menu() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/startup/startup_router.tscn")
	if error != OK:
		status_label.text = "MAIN MENU COULD NOT BE OPENED"
