class_name CharacterFoundationDefinition
extends Resource
## Metadata for an independently authored human body/rig foundation.
## Male and female foundations must reference distinct authored base scenes.

const CURRENT_SCHEMA_VERSION := 1
const VALID_BODY_FRAMES := [&"male", &"female"]

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var foundation_id: StringName
@export var body_frame: StringName
@export var base_scene_path: String
@export var skeleton_profile_id: StringName
@export var rig_family_id: StringName
@export var provenance_id: StringName

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported character foundation schema.")
	if foundation_id.is_empty():
		errors.append("Foundation ID is required.")
	if body_frame not in VALID_BODY_FRAMES:
		errors.append("Foundation body frame must be male or female.")
	if base_scene_path.strip_edges().is_empty():
		errors.append("An authored base scene path is required.")
	elif not base_scene_path.begins_with("res://"):
		errors.append("Base scene path must be project-relative.")
	if skeleton_profile_id.is_empty():
		errors.append("Skeleton profile ID is required.")
	if rig_family_id.is_empty():
		errors.append("Rig family ID is required.")
	if provenance_id.is_empty():
		errors.append("Asset provenance ID is required.")
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()

static func validate_pair(male: CharacterFoundationDefinition, female: CharacterFoundationDefinition) -> PackedStringArray:
	var errors := PackedStringArray()
	if male == null or female == null:
		errors.append("Both independently authored foundations are required.")
		return errors
	errors.append_array(male.validation_errors())
	errors.append_array(female.validation_errors())
	if male.body_frame != &"male":
		errors.append("Male foundation must declare the male body frame.")
	if female.body_frame != &"female":
		errors.append("Female foundation must declare the female body frame.")
	if male.foundation_id == female.foundation_id:
		errors.append("Male and female foundation IDs must be distinct.")
	if male.base_scene_path == female.base_scene_path:
		errors.append("Male and female foundations must use distinct authored base scenes.")
	return errors
