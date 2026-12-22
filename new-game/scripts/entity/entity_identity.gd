class_name EntityIdentity
extends Resource
## Stable identity shared by human and non-human living entities.

const CURRENT_SCHEMA_VERSION := 1

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var entity_id: StringName
@export var entity_kind: StringName
@export var definition_id: StringName
@export var owner_region_id: StringName = &""

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported entity identity schema.")
	if entity_id.is_empty():
		errors.append("Entity ID is required.")
	if entity_kind.is_empty():
		errors.append("Entity kind is required.")
	if definition_id.is_empty():
		errors.append("Entity definition ID is required.")
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()
