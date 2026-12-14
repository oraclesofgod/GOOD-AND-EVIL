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

	print("Character appearance schema tests passed.")
	quit()
