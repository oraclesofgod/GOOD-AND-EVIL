extends SceneTree

const Profile = preload("res://scripts/character/npc_appearance_profile.gd")
const Definition = preload("res://scripts/character/character_asset_definition.gd")
const Catalog = preload("res://scripts/character/character_asset_catalog.gd")
const AssemblyPlan = preload("res://scripts/character/npc_appearance_assembly_plan.gd")


func _initialize() -> void:
	var catalog := Catalog.new()
	var slots := {
		"body": [ &"body_male_base", Definition.AssetType.BODY ],
		"head": [ &"head_adult_a", Definition.AssetType.HEAD ],
		"hair": [ &"hair_short_a", Definition.AssetType.HAIR ],
		"outfit": [ &"outfit_resident_a", Definition.AssetType.OUTFIT ],
	}
	for slot in slots:
		var definition := Definition.new()
		definition.asset_id = slots[slot][0]
		definition.asset_type = slots[slot][1]
		definition.rig_family = &"npc_rig_v1"
		definition.skeleton_profile = &"npc_skeleton_v1"
		definition.compatible_body_frames.assign([0])
		definition.scene_path = "res://assets/characters/not_yet_authored.tscn"
		definition.provenance_id = &"test_fixture"
		if not _expect(catalog.register_asset(definition).is_empty(), "Valid NPC asset metadata should register for preflight tests."):
			return

	var profile := Profile.create("resident_test_001", &"trader", &"adult")
	var asset_map := {
		"body": &"body_male_base",
		"head": &"head_adult_a",
		"hair": &"hair_short_a",
		"outfit": &"outfit_resident_a",
	}
	var plan := AssemblyPlan.build(profile, asset_map, catalog, &"npc_rig_v1", &"npc_skeleton_v1")
	if not _expect(not plan.get("errors", PackedStringArray()).is_empty(), "Unbuilt modular scenes must fail closed rather than producing a fake NPC assembly."):
		return
	if not _expect(plan.get("asset_ids", PackedStringArray()).is_empty(), "A failed NPC asset preflight must not return a partial assembly list."):
		return

	var missing_slot_map := asset_map.duplicate()
	missing_slot_map.erase("hair")
	var missing_slot := AssemblyPlan.build(profile, missing_slot_map, catalog, &"npc_rig_v1", &"npc_skeleton_v1")
	if not _expect(not missing_slot.get("errors", PackedStringArray()).is_empty(), "A missing NPC hair slot must be rejected."):
		return

	var wrong_rig := AssemblyPlan.build(profile, asset_map, catalog, &"wrong_rig", &"npc_skeleton_v1")
	if not _expect(not wrong_rig.get("errors", PackedStringArray()).is_empty(), "An NPC rig-family mismatch must be rejected."):
		return

	var female_profile := profile.duplicate(true)
	female_profile["body_frame"] = &"female"
	var incompatible_frame := AssemblyPlan.build(female_profile, asset_map, catalog, &"npc_rig_v1", &"npc_skeleton_v1")
	if not _expect(not incompatible_frame.get("errors", PackedStringArray()).is_empty(), "A male-only asset set must not assemble onto the female foundation."):
		return

	var unknown_identity := profile.duplicate(true)
	unknown_identity["identity_id"] = ""
	var invalid_identity := AssemblyPlan.build(unknown_identity, asset_map, catalog, &"npc_rig_v1", &"npc_skeleton_v1")
	if not _expect(not invalid_identity.get("errors", PackedStringArray()).is_empty(), "An NPC without a stable identity must not assemble."):
		return

	print("PASS: NPC profile-to-modular-assembly preflight and fail-closed tests.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC ASSEMBLY TEST FAILURE: " + message)
	quit(1)
	return false
