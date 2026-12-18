extends Node
class_name GoodAndEvilLocationRegistry

signal location_loaded(location_id: StringName, instance: Node)
signal location_unloaded(location_id: StringName)

var _definitions: Dictionary = {}
var _active_id: StringName = &""
var _active_instance: Node

func register_location(location_id: StringName, scene: PackedScene, tags: PackedStringArray = PackedStringArray()) -> bool:
	if location_id == &"" or scene == null or _definitions.has(location_id):
		return false
	_definitions[location_id] = {"scene": scene, "tags": tags.duplicate()}
	return true

func has_location(location_id: StringName) -> bool:
	return _definitions.has(location_id)

func location_tags(location_id: StringName) -> PackedStringArray:
	if not _definitions.has(location_id):
		return PackedStringArray()
	return _definitions[location_id].tags.duplicate()

func load_location(location_id: StringName, parent: Node) -> Node:
	if not _definitions.has(location_id) or parent == null:
		return null
	if location_id == _active_id and is_instance_valid(_active_instance):
		return _active_instance

	var packed: PackedScene = _definitions[location_id].scene
	var next_instance := packed.instantiate()
	if next_instance == null:
		return null

	var previous_id := _active_id
	var previous_instance := _active_instance
	parent.add_child(next_instance)
	_active_id = location_id
	_active_instance = next_instance
	next_instance.tree_exiting.connect(_on_active_location_exiting.bind(location_id, next_instance), CONNECT_ONE_SHOT)

	location_loaded.emit(location_id, next_instance)
	GoodAndEvilWorldEventBus.location_changed.emit(previous_id, location_id)
	GoodAndEvilWorldEventBus.publish(&"location_entered", {"location_id": String(location_id)})

	if is_instance_valid(previous_instance):
		previous_instance.queue_free()
	if previous_id != &"":
		location_unloaded.emit(previous_id)
	return next_instance

func unload_active_location() -> void:
	if _active_id == &"":
		return
	var previous_id := _active_id
	var previous_instance := _active_instance
	_active_id = &""
	_active_instance = null
	if is_instance_valid(previous_instance):
		previous_instance.queue_free()
	location_unloaded.emit(previous_id)
	GoodAndEvilWorldEventBus.location_changed.emit(previous_id, &"")
	GoodAndEvilWorldEventBus.publish(&"location_exited", {"location_id": String(previous_id)})

func active_location_id() -> StringName:
	return _active_id

func active_instance() -> Node:
	return _active_instance if is_instance_valid(_active_instance) else null

func _on_active_location_exiting(location_id: StringName, instance: Node) -> void:
	if _active_id != location_id or _active_instance != instance:
		return
	_active_id = &""
	_active_instance = null
	location_unloaded.emit(location_id)
	GoodAndEvilWorldEventBus.location_changed.emit(location_id, &"")
	GoodAndEvilWorldEventBus.publish(&"location_exited", {"location_id": String(location_id)})
