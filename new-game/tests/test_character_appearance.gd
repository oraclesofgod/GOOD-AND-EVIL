extends SceneTree

const Appearance = preload("res://scripts/character/character_appearance.gd")


func _initialize() -> void:
	var appearance = Appearance.new()
	assert(appearance.validation_errors().is_empty(), "Default appearance must be valid.")

	appearance.stature_scale = 2.0
	assert(not appearance.validation_errors().is_empty(), "Out-of-range stature must be rejected.")

	appearance.stature_scale = 1.0
	appearance.head_preset = &""
	assert(not appearance.validation_errors().is_empty(), "Missing head preset must be rejected.")

	appearance.head_preset = &"head_base_a"
	appearance.jaw_width = 1.2
	assert(not appearance.validation_errors().is_empty(), "Out-of-range facial features must be rejected.")

	appearance.jaw_width = 0.72
	appearance.cheek_fullness = 0.61
	appearance.eye_spacing = 0.43
	appearance.eye_size = 0.58
	appearance.nose_width = 0.47
	appearance.lip_fullness = 0.55
	assert(appearance.validation_errors().is_empty(), "Valid customised appearance must pass.")

	var profile: Dictionary = appearance.to_profile_dictionary()
	assert(profile["schema_version"] == 2, "Profile must use schema version 2.")
	assert(profile["facial_features"]["jaw_width"] == 0.72)
	assert(profile["facial_features"]["eye_spacing"] == 0.43)
	assert(profile["facial_features"]["nose_width"] == 0.47)
	assert(profile["facial_features"]["lip_fullness"] == 0.55)
	assert(profile["head_preset"] == "head_base_a")
	assert(profile.has("skin_tone") and profile.has("hair_color") and profile.has("outfit_id"))

	print("Character appearance schema tests passed.")
	quit()
