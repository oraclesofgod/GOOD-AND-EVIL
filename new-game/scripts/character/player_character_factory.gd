class_name PlayerCharacterFactory
extends RefCounted
## Converts the saved player CharacterAppearance resource into the original 3D body foundation.
## Neutral/unselected body frames fail closed rather than silently selecting a sexed model.

const HumanFactory = preload("res://scripts/character/human_foundation_factory.gd")
const Appearance = preload("res://scripts/character/character_appearance.gd")

static func create_from_appearance(appearance: CharacterAppearance) -> Node3D:
	if appearance == null or not appearance.validation_errors().is_empty():
		return null
	var body_frame: StringName
	match appearance.body_frame:
		Appearance.BodyFrame.MASCULINE:
			body_frame = HumanFactory.MALE
		Appearance.BodyFrame.FEMININE:
			body_frame = HumanFactory.FEMALE
		_:
			return null
	var actor := HumanFactory.create_foundation(body_frame, {
		"height_scale": appearance.stature_scale,
		"shoulder_scale": appearance.shoulder_scale,
		"torso_scale": appearance.torso_scale,
		"leg_scale": appearance.leg_scale,
		"arm_scale": appearance.arm_scale,
		"hip_scale": appearance.hip_scale,
		"skin_tone": appearance.skin_tone.to_html(true),
		"hair_color": appearance.hair_color.to_html(true),
		"outfit_color": _outfit_color(appearance.outfit_id).to_html(true),
	})
	if actor == null:
		return null
	actor.name = "PlayerCharacter_" + String(body_frame).capitalize()
	actor.set_meta("player_character", true)
	actor.set_meta("appearance_profile", appearance.to_profile_dictionary())
	actor.set_meta("head_preset", appearance.head_preset)
	actor.set_meta("hair_style", appearance.hair_style)
	actor.set_meta("eye_color", appearance.eye_color.to_html(true))
	actor.set_meta("facial_features", {
		"jaw_width": appearance.jaw_width,
		"cheek_fullness": appearance.cheek_fullness,
		"eye_spacing": appearance.eye_spacing,
		"eye_size": appearance.eye_size,
		"nose_width": appearance.nose_width,
		"lip_fullness": appearance.lip_fullness,
	})
	return actor


static func _outfit_color(outfit_id: StringName) -> Color:
	var colors := {
		&"starter_traveler": Color("#263b4b"),
		&"business_formal": Color("#202a38"),
		&"business_casual": Color("#34475a"),
		&"urban_streetwear": Color("#34313e"),
		&"everyday_casual": Color("#58624b"),
		&"traditional_casual": Color("#6a5945"),
		&"workwear": Color("#48515b"),
	}
	return colors.get(outfit_id, Color("#263b4b"))
