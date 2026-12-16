class_name CharacterAppearance
extends Resource
## Versioned, serialisable player appearance data.
## This resource contains choices only; mesh assembly belongs to the character runtime.

enum BodyFrame {
	MASCULINE,
	FEMININE,
	NEUTRAL,
}

const CURRENT_SCHEMA_VERSION := 2

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var body_frame: BodyFrame = BodyFrame.NEUTRAL
@export_range(0.90, 1.10, 0.01) var stature_scale: float = 1.0
@export_range(0.85, 1.15, 0.01) var shoulder_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var torso_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var leg_scale: float = 1.0

@export var head_preset: StringName = &"head_base_a"
@export_range(0.0, 1.0, 0.01) var jaw_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var cheek_fullness: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_spacing: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_size: float = 0.5
@export_range(0.0, 1.0, 0.01) var nose_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var lip_fullness: float = 0.5

@export var skin_tone: Color = Color(0.55, 0.36, 0.27)
@export var hair_style: StringName = &"short_classic"
@export var hair_color: Color = Color(0.12, 0.08, 0.05)
@export var outfit_id: StringName = &"starter_traveler"


func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()

	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported appearance schema version.")
	if body_frame < BodyFrame.MASCULINE or body_frame > BodyFrame.NEUTRAL:
		errors.append("Body frame selection is invalid.")
	_validate_range(errors, "Stature", stature_scale, 0.90, 1.10)
	_validate_range(errors, "Shoulder", shoulder_scale, 0.85, 1.15)
	_validate_range(errors, "Torso", torso_scale, 0.90, 1.10)
	_validate_range(errors, "Leg", leg_scale, 0.90, 1.10)
	_validate_range(errors, "Jaw width", jaw_width, 0.0, 1.0)
	_validate_range(errors, "Cheek fullness", cheek_fullness, 0.0, 1.0)
	_validate_range(errors, "Eye spacing", eye_spacing, 0.0, 1.0)
	_validate_range(errors, "Eye size", eye_size, 0.0, 1.0)
	_validate_range(errors, "Nose width", nose_width, 0.0, 1.0)
	_validate_range(errors, "Lip fullness", lip_fullness, 0.0, 1.0)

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
		"shoulder_scale": shoulder_scale,
		"torso_scale": torso_scale,
		"leg_scale": leg_scale,
		"head_preset": String(head_preset),
		"facial_features": {
			"jaw_width": jaw_width,
			"cheek_fullness": cheek_fullness,
			"eye_spacing": eye_spacing,
			"eye_size": eye_size,
			"nose_width": nose_width,
			"lip_fullness": lip_fullness,
		},
		"skin_tone": skin_tone.to_html(true),
		"hair_style": String(hair_style),
		"hair_color": hair_color.to_html(true),
		"outfit_id": String(outfit_id),
	}


func _validate_range(
	errors: PackedStringArray,
	label: String,
	value: float,
	minimum: float,
	maximum: float
) -> void:
	if not is_finite(value) or value < minimum or value > maximum:
		errors.append("%s value is outside its supported range." % label)
