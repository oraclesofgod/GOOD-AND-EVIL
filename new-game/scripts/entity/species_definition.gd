class_name SpeciesDefinition
extends Resource
## Data contract for species-specific biology and capabilities.
## It describes a species; it does not generate or substitute production art.

const CURRENT_SCHEMA_VERSION := 1
const VALID_REPRODUCTION_MODES := [&"none", &"sexual", &"asexual"]

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var species_id: StringName
@export var display_name: String
@export var entity_kind: StringName = &"animal"
@export var capability_ids: PackedStringArray = PackedStringArray()
@export var need_ids: PackedStringArray = PackedStringArray()
@export var locomotion_modes: PackedStringArray = PackedStringArray()
@export var reproduction_mode: StringName = &"sexual"
@export_range(0.0, 200.0, 0.1) var typical_lifespan_years: float = 12.0
@export var visual_definition_id: StringName
@export var audio_definition_id: StringName

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported species schema version.")
	if species_id.is_empty():
		errors.append("Species ID is required.")
	if display_name.strip_edges().is_empty():
		errors.append("Species display name is required.")
	if entity_kind != &"animal":
		errors.append("Species definitions must use the animal entity kind.")
	if reproduction_mode not in VALID_REPRODUCTION_MODES:
		errors.append("Reproduction mode is invalid.")
	if not is_finite(typical_lifespan_years) or typical_lifespan_years <= 0.0:
		errors.append("Typical lifespan must be finite and greater than zero.")
	if visual_definition_id.is_empty():
		errors.append("A visual definition reference is required.")
	if audio_definition_id.is_empty():
		errors.append("An audio definition reference is required.")
	_validate_unique_ids(errors, "capability", capability_ids)
	_validate_unique_ids(errors, "need", need_ids)
	_validate_unique_ids(errors, "locomotion mode", locomotion_modes)
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()

func _validate_unique_ids(errors: PackedStringArray, label: String, values: PackedStringArray) -> void:
	var seen := {}
	for value in values:
		if value.strip_edges().is_empty():
			errors.append("%s IDs cannot be empty." % label.capitalize())
		elif seen.has(value):
			errors.append("%s IDs must be unique." % label.capitalize())
		seen[value] = true
