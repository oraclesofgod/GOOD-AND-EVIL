class_name EntityDefinition
extends Resource
## Data-only definition shared by humans, animals and future entity families.

const CURRENT_SCHEMA_VERSION := 1

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var definition_id: StringName
@export var entity_kind: StringName
@export var species_id: StringName
@export var capability_ids: PackedStringArray = PackedStringArray()
@export var tags: PackedStringArray = PackedStringArray()

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported entity definition schema.")
	if definition_id.is_empty():
		errors.append("Definition ID is required.")
	if entity_kind.is_empty():
		errors.append("Entity kind is required.")
	if species_id.is_empty():
		errors.append("Species ID is required.")
	var seen := {}
	for capability_id in capability_ids:
		if capability_id.strip_edges().is_empty():
			errors.append("Capability IDs cannot be empty.")
		elif seen.has(capability_id):
			errors.append("Capability IDs must be unique.")
		seen[capability_id] = true
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()
