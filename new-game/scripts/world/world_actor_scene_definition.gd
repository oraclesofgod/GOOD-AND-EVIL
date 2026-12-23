class_name WorldActorSceneDefinition
extends Resource
## Approved scene and runtime data required to instantiate one population profile.

@export var population_profile: PopulationProfile
@export var actor_scene: PackedScene
@export var identity_template: EntityIdentity
@export var entity_definition: EntityDefinition
@export var behaviour_profile: NPCBehaviourProfile
@export var species_definition: SpeciesDefinition
@export var context_tags: PackedStringArray = PackedStringArray()
@export var asset_provenance_id: StringName

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if population_profile == null or not population_profile.is_valid():
		errors.append("A valid population profile is required.")
	if actor_scene == null or not actor_scene.can_instantiate():
		errors.append("An instantiable authored actor scene is required.")
	if identity_template == null or not identity_template.is_valid():
		errors.append("A valid reusable identity template is required.")
	if entity_definition == null or not entity_definition.is_valid():
		errors.append("A valid entity definition is required.")
	if population_profile != null and entity_definition != null:
		if population_profile.entity_kind != entity_definition.entity_kind or population_profile.species_id != entity_definition.species_id:
			errors.append("Population profile and entity definition do not match.")
	if identity_template != null and entity_definition != null:
		if identity_template.entity_kind != entity_definition.entity_kind or identity_template.definition_id != entity_definition.definition_id:
			errors.append("Identity template and entity definition do not match.")
	if asset_provenance_id.is_empty():
		errors.append("Approved asset provenance ID is required.")
	if population_profile != null and population_profile.entity_kind == &"human":
		if behaviour_profile == null or not behaviour_profile.is_valid():
			errors.append("Human actor scenes require a valid NPC behaviour profile.")
		if species_definition != null:
			errors.append("Human actor scenes must not use an animal species definition.")
	elif population_profile != null and population_profile.entity_kind == &"animal":
		if species_definition == null or not species_definition.is_valid():
			errors.append("Animal actor scenes require a valid species definition.")
		if behaviour_profile != null:
			errors.append("Animal actor scenes must not use an NPC behaviour profile.")
	return errors
