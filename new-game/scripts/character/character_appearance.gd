class_name CharacterAppearance
extends Resource
## Versioned, serialisable appearance data. Mesh assembly is handled by the character runtime.

enum BodyFrame {
	MASCULINE,
	FEMININE,
	NEUTRAL,
}

@export var schema_version: int = 1
@export var body_frame: BodyFrame = BodyFrame.NEUTRAL
@export_range(0.90, 1.10, 0.01) var stature_scale: float = 1.0
@export var head_preset: StringName = &"head_base_a"
@export var skin_tone: Color = Color(0.55, 0.36, 0.27)
@export var hair_style: StringName = &"short_classic"
@export var hair_color: Color = Color(0.12, 0.08, 0.05)
@export var outfit_id: StringName = &"starter_traveler"


func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()

	if schema_version != 1:
		errors.append("Unsupported appearance schema version.")
	if body_frame < BodyFrame.MASCULINE or body_frame > BodyFrame.NEUTRAL:
		errors.append("Body frame selection is invalid.")
	if not is_finite(stature_scale) or stature_scale < 0.90 or stature_scale > 1.10:
		errors.append("Stature scale is outside the supported rig-safe range.")
	if head_preset.is_empty():
		errors.append("A head preset must be selected.")
	if hair_style.is_empty():
		errors.append("A hair style must be selected.")
	if outfit_id.is_empty():
		errors.append("An outfit must be selected.")

	return errors


func to_profile_dictionary() -> Dictionary:
	return {
		"schema_version": schema_version,
		"body_frame": body_frame,
		"stature_scale": stature_scale,
		"head_preset": String(head_preset),
		"skin_tone": skin_tone.to_html(true),
		"hair_style": String(hair_style),
		"hair_color": hair_color.to_html(true),
		"outfit_id": String(outfit_id),
	}
