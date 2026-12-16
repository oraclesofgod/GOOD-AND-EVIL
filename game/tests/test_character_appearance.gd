extends SceneTree

const Appearance = preload("res://scripts/character/character_appearance.gd")
const AssetDefinition = preload("res://scripts/character/character_asset_definition.gd")
const AssetCatalog = preload("res://scripts/character/character_asset_catalog.gd")
const Assembler = preload("res://scripts/character/character_assembler.gd")


func _initialize() -> void:
	var appearance = Appearance.new()
	if not _expect(appearance.validation_errors().is_empty(), "Default appearance must be valid."):
		return
	appearance.stature_scale = 2.0
	if not _expect(not appearance.validation_errors().is_empty(), "Out-of-range stature must be rejected."):
		return
	appearance.stature_scale = 1.0
	appearance.head_preset = &""
	if not _expect(not appearance.validation_errors().is_empty(), "Missing head preset must be rejected."):
		return
	appearance.head_preset = &"male_head_base_a"
	appearance.jaw_width = 1.2
	if not _expect(not appearance.validation_errors().is_empty(), "Out-of-range facial features must be rejected."):
		return
	appearance.jaw_width = 0.72
	appearance.cheek_fullness = 0.61
	appearance.eye_spacing = 0.43
	appearance.eye_size = 0.58
	appearance.nose_width = 0.47
	appearance.lip_fullness = 0.55
	if not _expect(appearance.validation_errors().is_empty(), "Valid customised appearance must pass."):
		return

	var profile: Dictionary = appearance.to_profile_dictionary()
	if not _expect(GoodAndEvilSaveService.set_player_appearance_profile(profile), "Valid appearance profile must persist through the existing save service."):
		return
	var restored = Appearance.new()
	if not _expect(restored.load_from_progress(), "Saved appearance profile must load through the existing save service."):
		return
	if not _expect(restored.to_profile_dictionary() == profile, "Saved appearance profile must round-trip without losing selections."):
		return
	if not _expect(profile["schema_version"] == 3, "Profile must use schema version 3."):
		return
	if not _expect(profile["foundation_id"] == "male", "Male foundation identity must serialize."):
		return
	if not _expect(profile["body_asset_id"] == "male_body_base", "Male foundation must select its own body asset."):
		return
	if not _expect(profile["facial_features"]["jaw_width"] == 0.72, "Jaw width must serialize."):
		return
	if not _expect(profile["facial_features"]["eye_spacing"] == 0.43, "Eye spacing must serialize."):
		return
	if not _expect(profile["facial_features"]["nose_width"] == 0.47, "Nose width must serialize."):
		return
	if not _expect(profile["facial_features"]["lip_fullness"] == 0.55, "Lip fullness must serialize."):
		return
	if not _expect(profile["head_preset"] == "male_head_base_a", "Head preset must serialize."):
		return
	if not _expect(profile.has("skin_tone") and profile.has("hair_color") and profile.has("outfit_id"), "Appearance colours and outfit must serialize."):
		return
	if not _test_asset_catalog(appearance):
		return
	print("PASS: character appearance, asset catalog, and fail-closed assembly tests.")
	quit(0)


func _test_asset_catalog(appearance: Resource) -> bool:
	var catalog = AssetCatalog.new()
	var body = _make_asset(&"male_body_base", AssetDefinition.AssetType.BODY)
	var head = _make_asset(&"male_head_base_a", AssetDefinition.AssetType.HEAD)
	var hair = _make_asset(&"male_short_classic", AssetDefinition.AssetType.HAIR)
	var outfit = _make_asset(&"male_starter_traveler", AssetDefinition.AssetType.OUTFIT)
	if not _expect(catalog.register_asset(body).is_empty(), "Valid male body foundation metadata must register."):
		return false
	if not _expect(catalog.register_asset(head).is_empty(), "Valid head metadata must register."):
		return false
	if not _expect(catalog.register_asset(hair).is_empty(), "Valid hair metadata must register."):
		return false
	if not _expect(catalog.register_asset(outfit).is_empty(), "Valid outfit metadata must register."):
		return false
	if not _expect(catalog.validate_appearance(appearance).is_empty(), "Registered compatible assets must validate."):
		return false
	if not _expect(not catalog.register_asset(head).is_empty(), "Duplicate asset IDs must be rejected."):
		return false

	var female_appearance = Appearance.new()
	if not _expect(female_appearance.select_foundation(&"female"), "Female foundation selection must choose its distinct body asset."):
		return false
	var female_catalog = AssetCatalog.new()
	female_catalog.register_asset(_make_asset(&"female_body_base", AssetDefinition.AssetType.BODY, &"female"))
	female_catalog.register_asset(_make_asset(&"female_head_base_a", AssetDefinition.AssetType.HEAD, &"female"))
	female_catalog.register_asset(_make_asset(&"female_short_classic", AssetDefinition.AssetType.HAIR, &"female"))
	female_catalog.register_asset(_make_asset(&"female_starter_traveler", AssetDefinition.AssetType.OUTFIT, &"female"))
	if not _expect(female_catalog.validate_appearance(female_appearance).is_empty(), "Female foundation must accept only its matching catalog assets."):
		return false
	if not _expect(not catalog.validate_appearance(female_appearance).is_empty(), "Male catalog assets must be rejected for the female foundation."):
		return false

	var incompatible_catalog = AssetCatalog.new()
	incompatible_catalog.register_asset(body)
	var incompatible_head = _make_asset(&"male_head_base_a", AssetDefinition.AssetType.HEAD)
	incompatible_head.compatible_body_frames.assign([1])
	incompatible_catalog.register_asset(incompatible_head)
	incompatible_catalog.register_asset(hair)
	incompatible_catalog.register_asset(outfit)
	if not _expect(not incompatible_catalog.validate_appearance(appearance).is_empty(), "Incompatible body frames must be rejected."):
		return false

	var wrong_type_catalog = AssetCatalog.new()
	wrong_type_catalog.register_asset(body)
	wrong_type_catalog.register_asset(_make_asset(&"male_head_base_a", AssetDefinition.AssetType.HAIR))
	wrong_type_catalog.register_asset(hair)
	wrong_type_catalog.register_asset(outfit)
	if not _expect(not wrong_type_catalog.validate_appearance(appearance).is_empty(), "Wrong asset types must be rejected."):
		return false

	var invalid = _make_asset(&"", AssetDefinition.AssetType.HEAD)
	if not _expect(not invalid.metadata_errors().is_empty(), "Missing asset IDs must be rejected."):
		return false
	var assembler = Assembler.new()
	var assembly_errors: PackedStringArray = assembler.assemble(null, null, null, [], 2, &"hero_rig_v1", &"hero_skeleton_v1")
	if not _expect(not assembly_errors.is_empty(), "Assembler must fail safely when runtime nodes are missing."):
		return false
	return true


func _make_asset(asset_id: StringName, asset_type: int, foundation_id: StringName = &"male") -> Resource:
	var definition = AssetDefinition.new()
	definition.asset_id = asset_id
	definition.foundation_id = foundation_id
	definition.asset_type = asset_type
	definition.rig_family = &"hero_rig_v1"
	definition.skeleton_profile = &"hero_skeleton_v1"
	definition.compatible_body_frames.assign([0, 1, 2])
	definition.scene_path = "res://assets/characters/UNBUILT_ASSET.tscn"
	definition.provenance_id = &"provenance_pending"
	definition.lod_group = &"hero_default"
	return definition


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
