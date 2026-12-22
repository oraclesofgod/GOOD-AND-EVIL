extends SceneTree

const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const RegistryScript = preload("res://scripts/entity/entity_registry.gd")

func _initialize() -> void:
	var registry = RegistryScript.new()
	root.add_child(registry)
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_civilian"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	definition.capability_ids = PackedStringArray(["move", "speak"])
	var identity = IdentityScript.new()
	identity.entity_id = &"npc_test_001"
	identity.entity_kind = &"human"
	identity.definition_id = &"human_civilian"
	var actor := Node3D.new()
	root.add_child(actor)
	var registered: Array[StringName] = []
	var unregistered: Array[StringName] = []
	registry.entity_registered.connect(func(entity_id: StringName, _entity: Node): registered.append(entity_id))
	registry.entity_unregistered.connect(func(entity_id: StringName): unregistered.append(entity_id))

	if not _expect(identity.is_valid() and definition.is_valid(), "Valid identity and definition must pass validation."):
		_finish(registry, actor)
		return
	if not _expect(registry.register_entity(identity, definition, actor), "Matching entity must register."):
		_finish(registry, actor)
		return
	if not _expect(registry.get_entity(&"npc_test_001") == actor and registry.get_definition(&"npc_test_001") == definition, "Registry must resolve actor and definition."):
		_finish(registry, actor)
		return
	if not _expect(not registry.register_entity(identity, definition, actor), "Duplicate live identity must be rejected."):
		_finish(registry, actor)
		return
	var mismatch = DefinitionScript.new()
	mismatch.definition_id = &"goat"
	mismatch.entity_kind = &"animal"
	mismatch.species_id = &"goat"
	var mismatch_actor := Node.new()
	if not _expect(not registry.register_entity(identity, mismatch, mismatch_actor), "Identity/definition mismatch must be rejected."):
		mismatch_actor.free()
		_finish(registry, actor)
		return
	mismatch_actor.free()
	if not _expect(registry.get_entity_count() == 1 and registered.size() == 1, "Registry count and registration signal must agree."):
		_finish(registry, actor)
		return
	if not _expect(registry.unregister_entity(&"npc_test_001") and registry.get_entity_count() == 0, "Explicit unregister must remove entity and definition."):
		_finish(registry, actor)
		return
	if not _expect(unregistered.size() == 1, "Unregister signal must emit once."):
		_finish(registry, actor)
		return
	var replacement_identity = IdentityScript.new()
	replacement_identity.entity_id = &"npc_test_001"
	replacement_identity.entity_kind = &"human"
	replacement_identity.definition_id = &"human_civilian"
	var replacement_actor := Node3D.new()
	root.add_child(replacement_actor)
	if not _expect(registry.register_entity(replacement_identity, definition, replacement_actor), "A replacement actor must be able to reuse an explicitly unregistered identity."):
		_finish(registry, actor)
		return
	root.remove_child(actor)
	if not _expect(registry.get_entity(&"npc_test_001") == replacement_actor, "A delayed tree-exit from the old actor must not unregister its replacement."):
		_finish(registry, actor)
		replacement_actor.queue_free()
		return
	print("PASS: entity identity validation, definition matching, duplicate rejection and replacement-safe registry lifecycle.")
	_finish(registry, actor, 0)
	replacement_actor.queue_free()

func _finish(registry: Node, actor: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	registry.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("ENTITY REGISTRY TEST FAILURE: " + message)
	return false
