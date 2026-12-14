extends SceneTree

const Appearance = preload("res://scripts/character/character_appearance.gd")
const AssetDefinition = preload("res://scripts/character/character_asset_definition.gd")
const AssetCatalog = preload("res://scripts/character/character_asset_catalog.gd")
const Assembler = preload("res://scripts/character/character_assembler.gd")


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

	_test_asset_catalog(appearance)
	print("Character appearance and asset catalog tests passed.")
	quit()


func _test_asset_catalog(appearance: Resource) -> void:
	var catalog = AssetCatalog.new()
	var head = _make_asset(&"head_base_a", AssetDefinition.AssetType.HEAD)
	var hair = _make_asset(&"short_classic", AssetDefinition.AssetType.HAIR)
	var outfit = _make_asset(&"starter_traveler", AssetDefinition.AssetType.OUTFIT)

	assert(catalog.register_asset(head).is_empty(), "Valid head metadata must register.")
	assert(catalog.register_asset(hair).is_empty(), "Valid hair metadata must register.")
	assert(catalog.register_asset(outfit).is_empty(), "Valid outfit metadata must register.")
	assert(catalog.validate_appearance(appearance).is_empty(), "Registered compatible assets must validate.")

	assert(not catalog.register_asset(head).is_empty(), "Duplicate asset IDs must be rejected.")

	var incompatible_catalog = AssetCatalog.new()
	var incompatible_head = _make_asset(&"head_base_a", AssetDefinition.AssetType.HEAD)
	incompatible_head.compatible_body_frames = [0]
	incompatible_catalog.register_asset(incompatible_head)
	incompatible_catalog.register_asset(hair)
	incompatible_catalog.register_asset(outfit)
	assert(not incompatible_catalog.validate_appearance(appearance).is_empty(),
		"Assets incompatible with the selected body frame must be rejected.")

	var wrong_type_catalog = AssetCatalog.new()
	wrong_type_catalog.register_asset(_make_asset(&"head_base_a", AssetDefinition.AssetType.HAIR))
	wrong_type_catalog.register_asset(hair)
	wrong_type_catalog.register_asset(outfit)
	assert(not wrong_type_catalog.validate_appearance(appearance).is_empty(),
		"An asset registered under the wrong type must be rejected.")

	var invalid = _make_asset(&"", AssetDefinition.AssetType.HEAD)
	assert(not invalid.metadata_errors().is_empty(), "Missing asset IDs must be rejected.")

	var assembler = Assembler.new()
	var assembly_errors: PackedStringArray = assembler.assemble(
		null, null, null, [], 2, &"hero_rig_v1", &"hero_skeleton_v1"
	)
	assert(not assembly_errors.is_empty(), "Assembler must fail safely when required runtime nodes are missing.")


func _make_asset(asset_id: StringName, asset_type: int) -> Resource:
	var definition = AssetDefinition.new()
	definition.asset_id = asset_id
	definition.asset_type = asset_type
	definition.rig_family = &"hero_rig_v1"
	definition.skeleton_profile = &"hero_skeleton_v1"
	definition.compatible_body_frames = [0, 1, 2]
	definition.scene_path = "res://assets/characters/UNBUILT_ASSET.tscn"
	definition.provenance_id = &"provenance_pending"
	definition.lod_group = &"hero_default"
	return definition
