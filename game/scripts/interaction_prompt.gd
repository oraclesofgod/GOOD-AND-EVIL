extends CanvasLayer
class_name GoodAndEvilInteractionPrompt

var _label: Label
var _hero: GoodAndEvilHeroController

func _ready() -> void:
	_hero = get_tree().get_first_node_in_group("player") as GoodAndEvilHeroController
	if _hero != null:
		_hero.interaction_target_changed.connect(_on_target_changed)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_label = Label.new()
	_label.visible = false
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("shadow_offset_x", 2)
	_label.add_theme_constant_override("shadow_offset_y", 2)
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_label.position = Vector2(-150, -150)
	_label.size = Vector2(300, 44)
	root.add_child(_label)

func _on_target_changed(label: String) -> void:
	if label.is_empty():
		hide_target()
	else:
		show_target(label)

func show_target(label: String) -> void:
	if _label != null:
		_label.text = "[ E ]  " + label
		_label.visible = true

func hide_target() -> void:
	if _label != null:
		_label.visible = false
