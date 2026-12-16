class_name CharacterAssetDefinition
extends Resource
## Metadata contract for one authored modular character asset.
## A definition is not proof that its referenced production asset exists.

enum AssetType {
	BODY,
	HEAD,
	HAIR,
	OUTFIT,
}

@export var asset_id: StringName
@export_enum("Male", "Female") var foundation_id: StringName = &"male"
@export var asset_type: AssetType = AssetType.HEAD
@export var rig_family: StringName
@export var skeleton_profile: StringName
@export var compatible_body_frames: Array[int] = [0, 1, 2]
@export var scene_path: String
@export var provenance_id: StringName
@export var lod_group: StringName = &"character_default"


func metadata_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if asset_id.is_empty():
		errors.append("Asset ID is required.")
	if foundation_id not in [&"male", &"female"]:
		errors.append("Foundation ID must be male or female.")
	if rig_family.is_empty():
		errors.append("Rig family is required.")
	if skeleton_profile.is_empty():
		errors.append("Skeleton profile is required.")
	if compatible_body_frames.is_empty():
		errors.append("At least one compatible body frame is required.")
	for frame in compatible_body_frames:
		if frame < 0 or frame > 2:
			errors.append("Compatible body frame is invalid.")
			break
	if scene_path.is_empty():
		errors.append("Production scene path is required.")
	if provenance_id.is_empty():
		errors.append("Asset provenance record is required.")
	if lod_group.is_empty():
		errors.append("LOD group is required.")
	return errors


func supports_body_frame(frame: int) -> bool:
	return compatible_body_frames.has(frame)


func supports_foundation(expected_foundation: StringName) -> bool:
	return foundation_id == expected_foundation


func resource_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if scene_path.is_empty():
		errors.append("Production scene path is required.")
		return errors
	if not ResourceLoader.exists(scene_path):
		errors.append("Referenced character asset scene does not exist: %s" % scene_path)
		return errors
	if not ResourceLoader.load(scene_path) is PackedScene:
		errors.append("Referenced character asset must be a PackedScene: %s" % scene_path)
	return errors
