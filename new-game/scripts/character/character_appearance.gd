class_name CharacterAppearance
extends Resource
## Versioned, serialisable player appearance data.
## This resource contains choices only; mesh assembly belongs to the character runtime.

enum BodyFrame {
	MASCULINE,
	FEMININE,
	NEUTRAL,
}

const CURRENT_SCHEMA_VERSION := 3

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var body_frame: BodyFrame = BodyFrame.NEUTRAL
@export var foundation_id: StringName = &"neutral"
@export_range(0.90, 1.10, 0.01) var stature_scale: float = 1.0
@export_range(0.85, 1.15, 0.01) var shoulder_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var torso_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var leg_scale: float = 1.0
@export_range(0.85, 1.15, 0.01) var hip_scale: float = 1.0
@export_range(0.85, 1.15, 0.01) var arm_scale: float = 1.0

@export var head_preset: StringName = &"head_base_a"
@export_range(0.0, 1.0, 0.01) var jaw_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var cheek_fullness: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_spacing: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_size: float = 0.5
@export_range(0.0, 1.0, 0.01) var nose_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var lip_fullness: float = 0.5

@export var skin_tone: Color = Color(0.55, 0.36, 0.27)
@export var eye_color: Color = Color(0.16, 0.11, 0.08)
@export var hair_style: StringName = &"short_classic"
@export var hair_color: Color = Color(0.12, 0.08, 0.05)
@export var outfit_id: StringName = &"starter_traveler"


func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()

	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported appearance schema version.")
	if body_frame < BodyFrame.MASCULINE or body_frame > BodyFrame.NEUTRAL:
		errors.append("Body frame selection is invalid.")
	if body_frame >= BodyFrame.MASCULINE and body_frame <= BodyFrame.NEUTRAL:
		var expected_foundation: StringName = [&"male", &"female", &"neutral"][body_frame]
		if foundation_id != expected_foundation:
			errors.append("Character foundation ID must match the selected body frame.")
	_validate_range(errors, "Stature", stature_scale, 0.90, 1.10)
	_validate_range(errors, "Shoulder", shoulder_scale, 0.85, 1.15)
	_validate_range(errors, "Torso", torso_scale, 0.90, 1.10)
	_validate_range(errors, "Leg", leg_scale, 0.90, 1.10)
	_validate_range(errors, "Hip", hip_scale, 0.85, 1.15)
	_validate_range(errors, "Arm", arm_scale, 0.85, 1.15)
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
		"foundation_id": String(foundation_id),
		"stature_scale": stature_scale,
		"shoulder_scale": shoulder_scale,
		"torso_scale": torso_scale,
		"leg_scale": leg_scale,
		"hip_scale": hip_scale,
		"arm_scale": arm_scale,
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
		"eye_color": eye_color.to_html(true),
		"hair_style": String(hair_style),
		"hair_color": hair_color.to_html(true),
		"outfit_id": String(outfit_id),
	}

 
func apply_profile_dictionary(profile: Dictionary) -> bool:
	var migrated := profile.duplicate(true)
	var version := int(migrated.get("schema_version", -1))
	if version == 2:
		var old_frame := int(migrated.get("body_frame", BodyFrame.NEUTRAL))
		if old_frame < BodyFrame.MASCULINE or old_frame > BodyFrame.NEUTRAL:
			return false
		migrated["schema_version"] = CURRENT_SCHEMA_VERSION
		migrated["foundation_id"] = ["male", "female", "neutral"][old_frame]
		migrated["hip_scale"] = 1.0
		migrated["arm_scale"] = 1.0
		migrated["eye_color"] = "#291c14"
	if int(migrated.get("schema_version", -1)) != CURRENT_SCHEMA_VERSION:
		return false
	var frame: Variant = migrated.get("body_frame", null)
	var features: Variant = migrated.get("facial_features", null)
	if typeof(frame) != TYPE_INT or int(frame) < 0 or int(frame) > 2 or typeof(features) != TYPE_DICTIONARY:
		return false
	body_frame = int(frame) as BodyFrame
	foundation_id = StringName(str(migrated.get("foundation_id", "")))
	stature_scale = float(migrated.get("stature_scale", 1.0))
	shoulder_scale = float(migrated.get("shoulder_scale", 1.0))
	torso_scale = float(migrated.get("torso_scale", 1.0))
	leg_scale = float(migrated.get("leg_scale", 1.0))
	hip_scale = float(migrated.get("hip_scale", 1.0))
	arm_scale = float(migrated.get("arm_scale", 1.0))
	head_preset = StringName(str(migrated.get("head_preset", "")))
	jaw_width = float(features.get("jaw_width", 0.5))
	cheek_fullness = float(features.get("cheek_fullness", 0.5))
	eye_spacing = float(features.get("eye_spacing", 0.5))
	eye_size = float(features.get("eye_size", 0.5))
	nose_width = float(features.get("nose_width", 0.5))
	lip_fullness = float(features.get("lip_fullness", 0.5))
	skin_tone = Color.from_string(str(migrated.get("skin_tone", "")), skin_tone)
	eye_color = Color.from_string(str(migrated.get("eye_color", "")), eye_color)
	hair_style = StringName(str(migrated.get("hair_style", "")))
	hair_color = Color.from_string(str(migrated.get("hair_color", "")), hair_color)
	outfit_id = StringName(str(migrated.get("outfit_id", "")))
	schema_version = CURRENT_SCHEMA_VERSION
	return validation_errors().is_empty()


func _validate_range(
	errors: PackedStringArray,
	label: String,
	value: float,
	minimum: float,
	maximum: float
) -> void:
	if not is_finite(value) or value < minimum or value > maximum:
		errors.append("%s value is outside its supported range." % label)
