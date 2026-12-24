class_name WorldActorSceneCatalog
extends Resource
## Explicit allow-list of authored actor scenes. Empty until approved production assets are registered.

@export var definitions: Array[WorldActorSceneDefinition] = []

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	var seen: Dictionary = {}
	for definition in definitions:
		if definition == null:
			errors.append("Actor scene catalog cannot contain null entries.")
			continue
		errors.append_array(definition.validation_errors())
		if definition.population_profile == null:
			continue
		var profile_id: StringName = definition.population_profile.profile_id
		if seen.has(profile_id):
			errors.append("Duplicate actor scene catalog profile: %s" % profile_id)
		seen[profile_id] = true
	return errors

func resolve(profile_id: StringName) -> WorldActorSceneDefinition:
	var matched_definition: WorldActorSceneDefinition
	for definition in definitions:
		if definition == null or definition.population_profile == null or definition.population_profile.profile_id != profile_id:
			continue
		if matched_definition != null:
			return null
		matched_definition = definition
	if matched_definition == null or not matched_definition.validation_errors().is_empty():
		return null
	return matched_definition
