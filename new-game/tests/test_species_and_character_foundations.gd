extends SceneTree

const SpeciesScript = preload("res://scripts/entity/species_definition.gd")
const FoundationScript = preload("res://scripts/character/character_foundation_definition.gd")

func _initialize() -> void:
	var species = SpeciesScript.new()
	species.species_id = &"goat"
	species.display_name = "Goat"
	species.capability_ids = PackedStringArray(["walk", "run", "graze"])
	species.need_ids = PackedStringArray(["hunger", "thirst", "rest"])
	species.locomotion_modes = PackedStringArray(["walk", "run", "climb"])
	species.visual_definition_id = &"goat_visual_set"
	species.audio_definition_id = &"goat_audio_set"
	if not _expect(species.is_valid(), "A complete species definition must validate."):
		quit(1)
		return
	species.capability_ids = PackedStringArray(["walk", "walk"])
	if not _expect(not species.is_valid(), "Duplicate species capabilities must be rejected."):
		quit(1)
		return

	var male = FoundationScript.new()
	male.foundation_id = &"human_male_foundation"
	male.body_frame = &"male"
	male.base_scene_path = "res://assets/characters/foundations/male_base.tscn"
	male.skeleton_profile_id = &"human_male_skeleton"
	male.rig_family_id = &"human_biped"
	male.provenance_id = &"authored_male_source"
	var female = FoundationScript.new()
	female.foundation_id = &"human_female_foundation"
	female.body_frame = &"female"
	female.base_scene_path = "res://assets/characters/foundations/female_base.tscn"
	female.skeleton_profile_id = &"human_female_skeleton"
	female.rig_family_id = &"human_biped"
	female.provenance_id = &"authored_female_source"
	if not _expect(FoundationScript.validate_pair(male, female).is_empty(), "Distinct male/female authored foundation metadata must validate."):
		quit(1)
		return
	female.base_scene_path = male.base_scene_path
	if not _expect(not FoundationScript.validate_pair(male, female).is_empty(), "A shared base scene must be rejected for the male/female pair."):
		quit(1)
		return
	print("PASS: species-specific definition contract and independently authored male/female foundation metadata.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("SPECIES/CHARACTER FOUNDATION TEST FAILURE: " + message)
	return false
