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
@export_enum("Male", "Female") var foundation_id: StringName = &"male"
@export var body_asset_id: StringName = &"male_body_base"
@export var body_frame: BodyFrame = BodyFrame.MASCULINE
@export_range(0.90, 1.10, 0.01) var stature_scale: float = 1.0
@export_range(0.85, 1.15, 0.01) var shoulder_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var torso_scale: float = 1.0
@export_range(0.90, 1.10, 0.01) var leg_scale: float = 1.0

@export var head_preset: StringName = &"male_head_base_a"
@export_range(0.0, 1.0, 0.01) var jaw_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var cheek_fullness: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_spacing: float = 0.5
@export_range(0.0, 1.0, 0.01) var eye_size: float = 0.5
@export_range(0.0, 1.0, 0.01) var nose_width: float = 0.5
@export_range(0.0, 1.0, 0.01) var lip_fullness: float = 0.5

@export var skin_tone: Color = Color(0.55, 0.36, 0.27)
@export var hair_style: StringName = &"male_short_classic"
@export var hair_color: Color = Color(0.12, 0.08, 0.05)
@export var outfit_id: StringName = &"male_starter_traveler"


func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()

	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported appearance schema version.")
	if body_frame < BodyFrame.MASCULINE or body_frame > BodyFrame.NEUTRAL:
		errors.append("Body frame selection is invalid.")
	if body_asset_id.is_empty():
		errors.append("A foundation-specific body asset must be selected.")
	if foundation_id not in [&"male", &"female"]:
		errors.append("Character foundation must be male or female.")
	elif foundation_id == &"male" and body_frame != BodyFrame.MASCULINE:
		errors.append("Male foundation requires its compatible masculine body frame.")
	elif foundation_id == &"female" and body_frame != BodyFrame.FEMININE:
		errors.append("Female foundation requires its compatible feminine body frame.")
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
		"foundation_id": String(foundation_id),
		"body_asset_id": String(body_asset_id),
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


func select_foundation(value: StringName) -> bool:
	if value == &"male":
		foundation_id = &"male"
		body_asset_id = &"male_body_base"
		body_frame = BodyFrame.MASCULINE
		head_preset = &"male_head_base_a"
		hair_style = &"male_short_classic"
		outfit_id = &"male_starter_traveler"
	elif value == &"female":
		foundation_id = &"female"
		body_asset_id = &"female_body_base"
		body_frame = BodyFrame.FEMININE
		head_preset = &"female_head_base_a"
		hair_style = &"female_short_classic"
		outfit_id = &"female_starter_traveler"
	else:
		return false
	return true


func save_to_progress() -> bool:
	if not validation_errors().is_empty():
		return false
	return GoodAndEvilSaveService.set_player_appearance_profile(to_profile_dictionary())


func load_from_progress() -> bool:
	var profile := GoodAndEvilSaveService.player_appearance_profile()
	if profile.is_empty():
		return false
	var candidate := CharacterAppearance.new()
	var saved_schema := int(profile.get("schema_version", 0))
	if saved_schema != 2 and saved_schema != CURRENT_SCHEMA_VERSION:
		return false
	candidate.schema_version = CURRENT_SCHEMA_VERSION
	candidate.body_frame = int(profile.get("body_frame", BodyFrame.MASCULINE))
	if saved_schema == 2:
		# Version 2 had only a body-frame selector. Preserve explicit male/female
		# choices; map the old neutral default to the male foundation.
		if candidate.body_frame == BodyFrame.FEMININE:
			candidate.select_foundation(&"female")
		else:
			candidate.select_foundation(&"male")
			if candidate.body_frame == BodyFrame.NEUTRAL:
				candidate.body_frame = BodyFrame.MASCULINE
	else:
		candidate.foundation_id = StringName(profile.get("foundation_id", ""))
		candidate.body_asset_id = StringName(profile.get("body_asset_id", ""))
	candidate.stature_scale = float(profile.get("stature_scale", 1.0))
	candidate.shoulder_scale = float(profile.get("shoulder_scale", 1.0))
	candidate.torso_scale = float(profile.get("torso_scale", 1.0))
	candidate.leg_scale = float(profile.get("leg_scale", 1.0))
	if saved_schema == 2:
		candidate.head_preset = StringName(String(candidate.foundation_id) + "_" + String(profile.get("head_preset", "head_base_a")))
		candidate.hair_style = StringName(String(candidate.foundation_id) + "_" + String(profile.get("hair_style", "short_classic")))
		candidate.outfit_id = StringName(String(candidate.foundation_id) + "_" + String(profile.get("outfit_id", "starter_traveler")))
	else:
		candidate.head_preset = StringName(profile.get("head_preset", ""))
		candidate.hair_style = StringName(profile.get("hair_style", ""))
		candidate.outfit_id = StringName(profile.get("outfit_id", ""))
	var features: Dictionary = profile.get("facial_features", {})
	candidate.jaw_width = float(features.get("jaw_width", 0.5))
	candidate.cheek_fullness = float(features.get("cheek_fullness", 0.5))
	candidate.eye_spacing = float(features.get("eye_spacing", 0.5))
	candidate.eye_size = float(features.get("eye_size", 0.5))
	candidate.nose_width = float(features.get("nose_width", 0.5))
	candidate.lip_fullness = float(features.get("lip_fullness", 0.5))
	candidate.skin_tone = Color.from_string(String(profile.get("skin_tone", "")), candidate.skin_tone)
	candidate.hair_color = Color.from_string(String(profile.get("hair_color", "")), candidate.hair_color)
	if not candidate.validation_errors().is_empty():
		return false
	for property_name in [
		"schema_version", "foundation_id", "body_asset_id", "body_frame", "stature_scale", "shoulder_scale", "torso_scale", "leg_scale",
		"head_preset", "jaw_width", "cheek_fullness", "eye_spacing", "eye_size", "nose_width",
		"lip_fullness", "skin_tone", "hair_style", "hair_color", "outfit_id"
	]:
		set(property_name, candidate.get(property_name))
	return true


func _validate_range(
	errors: PackedStringArray,
	label: String,
	value: float,
	minimum: float,
	maximum: float
) -> void:
	if not is_finite(value) or value < minimum or value > maximum:
		errors.append("%s value is outside its supported range." % label)
