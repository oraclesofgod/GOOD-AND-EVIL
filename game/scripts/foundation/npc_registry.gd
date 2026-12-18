extends Node
class_name GoodAndEvilNPCRegistry

## Runtime directory for NPCs. NPC scenes register with a stable identifier;
## systems query by ID or group without maintaining fragile scene references.
var _npcs: Dictionary = {}

func register_npc(npc_id: StringName, npc: Node3D) -> bool:
	if npc_id == &"" or npc == null or not is_instance_valid(npc) or _npcs.has(npc_id):
		return false
	_npcs[npc_id] = weakref(npc)
	npc.tree_exiting.connect(_on_npc_exiting.bind(npc_id), CONNECT_ONE_SHOT)
	GoodAndEvilWorldEventBus.npc_registered.emit(npc_id)
	return true

func unregister_npc(npc_id: StringName) -> void:
	if not _npcs.has(npc_id):
		return
	_npcs.erase(npc_id)
	GoodAndEvilWorldEventBus.npc_unregistered.emit(npc_id)

func get_npc(npc_id: StringName) -> Node3D:
	if not _npcs.has(npc_id):
		return null
	var reference: WeakRef = _npcs[npc_id]
	var npc := reference.get_ref() as Node3D
	if npc == null:
		_npcs.erase(npc_id)
	return npc

func all_npcs() -> Array[Node3D]:
	var result: Array[Node3D] = []
	for key in _npcs.keys():
		var npc := get_npc(key)
		if npc != null:
			result.append(npc)
	return result

func count() -> int:
	return all_npcs().size()

func _on_npc_exiting(npc_id: StringName) -> void:
	unregister_npc(npc_id)
