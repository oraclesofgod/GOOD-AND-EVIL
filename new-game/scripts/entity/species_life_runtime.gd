extends Node
class_name SpeciesLifeRuntime
## Registers a live animal against shared entity identity and species-specific data.
## Locomotion, feeding, reproduction, animation and audio execution remain separate systems.

signal species_registered(entity_id: StringName, species_id: StringName)

@export var identity: EntityIdentity
@export var definition: EntityDefinition
@export var species: SpeciesDefinition

var _registered := false

func _ready() -> void:
	if identity == null or definition == null or species == null:
		return
	if not identity.is_valid() or not definition.is_valid() or not species.is_valid():
		push_warning("Species life runtime rejected invalid entity or species definitions.")
		return
	if identity.entity_kind != &"animal" or definition.entity_kind != &"animal":
		push_warning("Species life runtime accepts animal entities only.")
		return
	if definition.species_id != species.species_id or identity.definition_id != definition.definition_id:
		push_warning("Animal identity, entity definition and species definition do not match.")
		return
	for capability_id in species.capability_ids:
		if not definition.capability_ids.has(capability_id):
			push_warning("Entity definition is missing species capability: %s" % capability_id)
			return
	var actor := get_parent()
	var registry := get_node_or_null("/root/EntityRegistryService")
	if actor == null or registry == null:
		push_warning("Species life runtime requires an actor and EntityRegistryService.")
		return
	if not bool(registry.call("register_entity", identity, definition, actor)):
		push_warning("Species life runtime could not register its entity identity.")
		return
	_registered = true
	species_registered.emit(identity.entity_id, species.species_id)

func get_capabilities() -> PackedStringArray:
	return species.capability_ids.duplicate() if species != null else PackedStringArray()

func get_need_ids() -> PackedStringArray:
	return species.need_ids.duplicate() if species != null else PackedStringArray()

func get_locomotion_modes() -> PackedStringArray:
	return species.locomotion_modes.duplicate() if species != null else PackedStringArray()

func _exit_tree() -> void:
	if not _registered:
		return
	var registry := get_node_or_null("/root/EntityRegistryService")
	if registry != null:
		registry.call("unregister_entity", identity.entity_id)
	_registered = false
