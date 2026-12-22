class_name EntityRegistry
extends Node
## Runtime index for living entities. The registry never owns entity lifetime.

signal entity_registered(entity_id: StringName, entity: Node)
signal entity_unregistered(entity_id: StringName)

var _entities: Dictionary = {}
var _definitions: Dictionary = {}

func register_entity(identity: EntityIdentity, definition: EntityDefinition, entity: Node) -> bool:
	if identity == null or definition == null or not is_instance_valid(entity):
		return false
	if not identity.is_valid() or not definition.is_valid():
		return false
	if identity.definition_id != definition.definition_id or identity.entity_kind != definition.entity_kind:
		return false
	var entity_id := identity.entity_id
	if _entities.has(entity_id):
		var existing_ref: WeakRef = _entities[entity_id]
		if is_instance_valid(existing_ref.get_ref()):
			return false
		_entities.erase(entity_id)
		_definitions.erase(entity_id)
	_entities[entity_id] = weakref(entity)
	_definitions[entity_id] = definition
	entity.tree_exited.connect(_on_entity_tree_exited.bind(entity_id, entity.get_instance_id()), CONNECT_ONE_SHOT)
	entity_registered.emit(entity_id, entity)
	return true

func unregister_entity(entity_id: StringName) -> bool:
	if not _entities.has(entity_id):
		return false
	_entities.erase(entity_id)
	_definitions.erase(entity_id)
	entity_unregistered.emit(entity_id)
	return true

func get_entity(entity_id: StringName) -> Node:
	if not _entities.has(entity_id):
		return null
	var reference: WeakRef = _entities[entity_id]
	var entity: Object = reference.get_ref()
	if not is_instance_valid(entity):
		_entities.erase(entity_id)
		_definitions.erase(entity_id)
		return null
	return entity as Node

func get_definition(entity_id: StringName) -> EntityDefinition:
	if get_entity(entity_id) == null:
		return null
	return _definitions.get(entity_id) as EntityDefinition

func get_registered_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for entity_id in _entities.keys():
		if get_entity(entity_id) != null:
			ids.append(entity_id)
	ids.sort()
	return ids

func get_entity_count() -> int:
	return get_registered_ids().size()

func _on_entity_tree_exited(entity_id: StringName, exiting_instance_id: int) -> void:
	if not _entities.has(entity_id):
		return
	var current_ref: WeakRef = _entities[entity_id]
	var current_entity: Object = current_ref.get_ref()
	if is_instance_valid(current_entity) and current_entity.get_instance_id() == exiting_instance_id:
		unregister_entity(entity_id)
