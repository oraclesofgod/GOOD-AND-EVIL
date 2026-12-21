class_name NPCAppearanceAssemblyPlan
extends RefCounted
## Resolves an NPC identity profile into a validated modular asset selection.
## This is a preflight contract; CharacterAssembler performs the actual scene assembly.

const REQUIRED_SLOTS := {
	"body": CharacterAssetDefinition.AssetType.BODY,
	"head": CharacterAssetDefinition.AssetType.HEAD,
	"hair": CharacterAssetDefinition.AssetType.HAIR,
	"outfit": CharacterAssetDefinition.AssetType.OUTFIT,
}


static func build(
	profile: Dictionary,
	asset_map: Dictionary,
	catalog: CharacterAssetCatalog,
	expected_rig_family: StringName,
	expected_skeleton_profile: StringName
) -> Dictionary:
	var errors := PackedStringArray()
	if profile.is_empty() or str(profile.get("identity_id", "")).strip_edges().is_empty():
		errors.append("NPC identity profile is missing or has no stable identity.")
	if catalog == null:
		errors.append("NPC appearance asset catalog is required.")
	if expected_rig_family.is_empty() or expected_skeleton_profile.is_empty():
		errors.append("NPC rig family and skeleton profile must be explicit.")
	if not errors.is_empty():
		return {"errors": errors, "asset_ids": PackedStringArray()}

	var body_frame_id := str(profile.get("body_frame", ""))
	var body_frame := 0 if body_frame_id == "male" else 1 if body_frame_id == "female" else -1
	if body_frame < 0:
		errors.append("NPC body frame must resolve to an authored male or female foundation.")
	var asset_ids := PackedStringArray()
	var seen_ids: Dictionary = {}
	for slot in REQUIRED_SLOTS:
		var asset_id := StringName(str(asset_map.get(slot, "")))
		if asset_id.is_empty():
			errors.append("NPC appearance mapping is missing required slot: %s." % slot)
			continue
		if seen_ids.has(asset_id):
			errors.append("NPC appearance maps multiple slots to the same asset ID: %s." % asset_id)
			continue
		seen_ids[asset_id] = true
		var definition := catalog.get_asset(asset_id)
		if definition == null:
			errors.append("NPC appearance references an unregistered asset: %s." % asset_id)
			continue
		if definition.asset_type != REQUIRED_SLOTS[slot]:
			errors.append("NPC asset %s does not match the required %s slot." % [asset_id, slot])
		if body_frame >= 0 and not definition.supports_body_frame(body_frame):
			errors.append("NPC asset %s does not support the selected body foundation." % asset_id)
		if definition.rig_family != expected_rig_family:
			errors.append("NPC asset %s uses an incompatible rig family." % asset_id)
		if definition.skeleton_profile != expected_skeleton_profile:
			errors.append("NPC asset %s uses an incompatible skeleton profile." % asset_id)
		var resource_issues := definition.resource_errors()
		for issue in resource_issues:
			errors.append("%s: %s" % [asset_id, issue])
		asset_ids.append(asset_id)
	if not errors.is_empty():
		return {"errors": errors, "asset_ids": PackedStringArray()}
	return {
		"errors": PackedStringArray(),
		"asset_ids": asset_ids,
		"body_frame": body_frame,
		"identity_id": profile["identity_id"],
		"role": profile.get("role", &"resident"),
		"age_band": profile.get("age_band", &"adult")
	}


static func validate_and_assemble(
	character_root: Node3D,
	skeleton: Skeleton3D,
	profile: Dictionary,
	asset_map: Dictionary,
	catalog: CharacterAssetCatalog,
	assembler: CharacterAssembler,
	expected_rig_family: StringName,
	expected_skeleton_profile: StringName
) -> PackedStringArray:
	var errors := PackedStringArray()
	if assembler == null:
		errors.append("NPC character assembler is required.")
		return errors
	var plan := build(profile, asset_map, catalog, expected_rig_family, expected_skeleton_profile)
	errors.append_array(plan.get("errors", PackedStringArray()))
	if not errors.is_empty():
		return errors
	return assembler.assemble(
		character_root,
		skeleton,
		catalog,
		plan["asset_ids"],
		plan["body_frame"],
		expected_rig_family,
		expected_skeleton_profile
	)
