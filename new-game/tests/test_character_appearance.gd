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
	appearance.foundation_id = &"neutral"
	appearance.hip_scale = 1.12
	appearance.arm_scale = 0.94
	appearance.eye_color = Color("#466b52")
	appearance.head_preset = &""
	if not _expect(not appearance.validation_errors().is_empty(), "Missing head preset must be rejected."):
		return
	appearance.head_preset = &"head_base_a"
	appearance.jaw_width = 1.2
	if not _expect(not appearance.validation_errors().is_empty(), "Out-of-range facial features must be rejected."):
		return
	appearance.jaw_width = 0.72
	appearance.foundation_id = &"male"
	if not _expect(not appearance.validation_errors().is_empty(), "A mismatched foundation ID must be rejected."):
		return
	appearance.foundation_id = &"neutral"
	appearance.cheek_fullness = 0.61
	appearance.eye_spacing = 0.43
	appearance.eye_size = 0.58
	appearance.nose_width = 0.47
	appearance.lip_fullness = 0.55
	if not _expect(appearance.validation_errors().is_empty(), "Valid customised appearance must pass."):
		return

	var profile: Dictionary = appearance.to_profile_dictionary()
	if not _expect(profile["schema_version"] == 3, "Profile must use schema version 3."):
		return
	if not _expect(profile["foundation_id"] == "neutral", "Foundation ID must serialize explicitly."):
		return
	var legacy_profile := profile.duplicate(true)
	legacy_profile["schema_version"] = 2
	legacy_profile["body_frame"] = 1
	legacy_profile.erase("foundation_id")
	legacy_profile.erase("hip_scale")
	legacy_profile.erase("arm_scale")
	legacy_profile.erase("eye_color")
	var migrated_appearance = Appearance.new()
	if not _expect(migrated_appearance.apply_profile_dictionary(legacy_profile), "Schema v2 character profiles must migrate to v3."):
		return
	if not _expect(migrated_appearance.foundation_id == &"female" and migrated_appearance.schema_version == 3, "Legacy feminine frame must migrate to the female foundation ID."):
		return
	if not _expect(profile.has("hip_scale") and profile.has("arm_scale") and profile.has("eye_color"), "Body proportion and eye colour settings must serialize."):
		return
	if not _expect(profile["facial_features"]["jaw_width"] == 0.72, "Jaw width must serialize."):
		return
	if not _expect(profile["facial_features"]["eye_spacing"] == 0.43, "Eye spacing must serialize."):
		return
	if not _expect(profile["facial_features"]["nose_width"] == 0.47, "Nose width must serialize."):
		return
	if not _expect(profile["facial_features"]["lip_fullness"] == 0.55, "Lip fullness must serialize."):
		return
	if not _expect(profile["head_preset"] == "head_base_a", "Head preset must serialize."):
		return
	if not _expect(profile.has("skin_tone") and profile.has("hair_color") and profile.has("outfit_id"), "Appearance colours and outfit must serialize."):
		return
	if not _test_asset_catalog(appearance):
		return
	print("PASS: character appearance, asset catalog, and fail-closed assembly tests.")
	quit(0)


func _test_asset_catalog(appearance: Resource) -> bool:
	var catalog = AssetCatalog.new()
	var head = _make_asset(&"head_base_a", AssetDefinition.AssetType.HEAD)
	var hair = _make_asset(&"short_classic", AssetDefinition.AssetType.HAIR)
	var outfit = _make_asset(&"starter_traveler", AssetDefinition.AssetType.OUTFIT)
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

	var incompatible_catalog = AssetCatalog.new()
	var incompatible_head = _make_asset(&"head_base_a", AssetDefinition.AssetType.HEAD)
	incompatible_head.compatible_body_frames.assign([0])
	incompatible_catalog.register_asset(incompatible_head)
	incompatible_catalog.register_asset(hair)
	incompatible_catalog.register_asset(outfit)
	if not _expect(not incompatible_catalog.validate_appearance(appearance).is_empty(), "Incompatible body frames must be rejected."):
		return false

	var wrong_type_catalog = AssetCatalog.new()
	wrong_type_catalog.register_asset(_make_asset(&"head_base_a", AssetDefinition.AssetType.HAIR))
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


func _make_asset(asset_id: StringName, asset_type: int) -> Resource:
	var definition = AssetDefinition.new()
	definition.asset_id = asset_id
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
