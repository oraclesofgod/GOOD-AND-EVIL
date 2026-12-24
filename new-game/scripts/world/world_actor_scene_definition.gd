class_name WorldActorSceneDefinition
extends Resource
## Approved scene and runtime data required to instantiate one population profile.

@export var population_profile: PopulationProfile
@export var actor_scene: PackedScene
@export var identity_template: EntityIdentity
@export var entity_definition: EntityDefinition
@export var behaviour_profile: NPCBehaviourProfile
@export var behaviour_preset_id: StringName
@export var species_definition: SpeciesDefinition
@export var context_tags: PackedStringArray = PackedStringArray()
@export var asset_provenance_id: StringName

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if population_profile == null or not population_profile.is_valid():
		errors.append("A valid population profile is required.")
	if actor_scene == null or not actor_scene.can_instantiate():
		errors.append("An instantiable authored actor scene is required.")
	else:
		var actor := actor_scene.instantiate()
		if actor == null:
			errors.append("Actor scene could not be instantiated.")
		elif not actor is Node3D:
			errors.append("Actor scene root must be Node3D.")
		else:
			var runtime_count := _count_life_runtimes(actor)
			if runtime_count != 1:
				errors.append("Actor scene must contain exactly one NPC or species life runtime.")
			elif population_profile != null:
				var expected_npc := population_profile.entity_kind == &"human"
				if expected_npc and not _contains_runtime(actor, true):
					errors.append("Human population scene must contain NPCLifeRuntime.")
				elif not expected_npc and not _contains_runtime(actor, false):
					errors.append("Animal population scene must contain SpeciesLifeRuntime.")
		if actor != null and is_instance_valid(actor):
			actor.free()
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
		if resolve_behaviour_profile() == null:
			errors.append("Human actor scenes require a valid NPC behaviour profile or registered behaviour preset.")
		if behaviour_profile != null and not behaviour_preset_id.is_empty():
			errors.append("Human actor scenes must choose an explicit behaviour profile or preset, not both.")
		if species_definition != null:
			errors.append("Human actor scenes must not use an animal species definition.")
	elif population_profile != null and population_profile.entity_kind == &"animal":
		if species_definition == null or not species_definition.is_valid():
			errors.append("Animal actor scenes require a valid species definition.")
		if behaviour_profile != null or not behaviour_preset_id.is_empty():
			errors.append("Animal actor scenes must not use an NPC behaviour profile or preset.")
	return errors

func _count_life_runtimes(node: Node) -> int:
	var count := 0
	for child in node.get_children():
		if child is NPCLifeRuntime or child is SpeciesLifeRuntime:
			count += 1
		count += _count_life_runtimes(child)
	return count

func _contains_runtime(node: Node, expect_npc: bool) -> bool:
	for child in node.get_children():
		if expect_npc and child is NPCLifeRuntime:
			return true
		if not expect_npc and child is SpeciesLifeRuntime:
			return true
		if _contains_runtime(child, expect_npc):
			return true
	return false

func resolve_context_tags() -> PackedStringArray:
	var resolved := context_tags.duplicate()
	if not behaviour_preset_id.is_empty():
		var preset_context := str(NPCBehaviourPresetFactory.get_context_tag(behaviour_preset_id))
		if not preset_context.is_empty() and not resolved.has(preset_context):
			resolved.append(preset_context)
	return resolved

func resolve_behaviour_profile() -> NPCBehaviourProfile:
	if behaviour_profile != null:
		return behaviour_profile if behaviour_profile.is_valid() else null
	if behaviour_preset_id.is_empty():
		return null
	return NPCBehaviourPresetFactory.create(behaviour_preset_id)
