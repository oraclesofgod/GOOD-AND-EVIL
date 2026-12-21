extends Node

## Instantiates only separately authored NPC scenes with a real rig.
## No primitive, capsule, or generated stand-in is accepted as a resident.
signal npc_spawned(npc_id: StringName, agent: GoodAndEvilNPCAgent)
signal npc_rejected(npc_id: StringName, reason: String)

var _agents: Dictionary = {}

func validate_definition(definition: Dictionary) -> Dictionary:
	var npc_id := StringName(definition.get("id", ""))
	if npc_id == &"":
		return {"valid": false, "reason": "missing_stable_id"}
	var scene_path := String(definition.get("scene_path", "")).strip_edges()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return {"valid": false, "reason": "authored_scene_missing"}
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return {"valid": false, "reason": "scene_not_packed"}
	var profile: Variant = definition.get("profile", {})
	if not profile is Dictionary or profile.is_empty():
		return {"valid": false, "reason": "life_profile_missing"}
	var identity: Variant = profile.get("identity", {})
	if not identity is Dictionary or String(identity.get("visual_scene", "")) != scene_path:
		return {"valid": false, "reason": "visual_identity_scene_mismatch"}
	if String(identity.get("display_name", "")).strip_edges().is_empty():
		return {"valid": false, "reason": "display_name_missing"}
	var probe := packed.instantiate()
	if not probe is GoodAndEvilNPCAgent:
		probe.free()
		return {"valid": false, "reason": "scene_root_must_be_npc_agent"}
	var has_skeleton := _contains_node_type(probe, Skeleton3D)
	var has_mesh := _contains_node_type(probe, MeshInstance3D)
	probe.free()
	if not has_skeleton or not has_mesh:
		return {"valid": false, "reason": "authored_skeleton_and_mesh_required"}
	return {"valid": true, "reason": ""}

func spawn_npc(definition: Dictionary, parent: Node3D) -> GoodAndEvilNPCAgent:
	if parent == null or not is_instance_valid(parent):
		return null
	var npc_id := StringName(definition.get("id", ""))
	var validation := validate_definition(definition)
	if not bool(validation.valid):
		npc_rejected.emit(npc_id, String(validation.reason))
		return null
	if _agents.has(npc_id) and is_instance_valid(_agents[npc_id]):
		npc_rejected.emit(npc_id, "duplicate_population_id")
		return null
	var packed := load(String(definition.scene_path)) as PackedScene
	var agent := packed.instantiate() as GoodAndEvilNPCAgent
	agent.npc_id = npc_id
	agent.life_profile = definition.profile.duplicate(true)
	if definition.has("transform") and definition.transform is Transform3D:
		agent.transform = definition.transform
	parent.add_child(agent)
	if NPCRegistry.get_npc(npc_id) != agent:
		agent.queue_free()
		npc_rejected.emit(npc_id, "agent_registration_failed")
		return null
	_agents[npc_id] = agent
	agent.tree_exited.connect(_on_agent_exited.bind(npc_id), CONNECT_ONE_SHOT)
	npc_spawned.emit(npc_id, agent)
	return agent

func spawn_population(definitions: Array, parent: Node3D) -> Dictionary:
	var spawned: Array[StringName] = []
	var rejected: Dictionary = {}
	for definition in definitions:
		if not definition is Dictionary:
			rejected[&"invalid_entry_%d" % rejected.size()] = "entry_must_be_dictionary"
			continue
		var npc_id := StringName(definition.get("id", ""))
		var agent := spawn_npc(definition, parent)
		if agent == null:
			rejected[npc_id] = "see_npc_rejected_signal_or_definition_validation"
		else:
			spawned.append(npc_id)
	return {"spawned": spawned, "rejected": rejected}

func despawn_npc(npc_id: StringName) -> bool:
	if not _agents.has(npc_id):
		return false
	var agent: Node = _agents[npc_id]
	_agents.erase(npc_id)
	if is_instance_valid(agent):
		agent.queue_free()
	return true

func active_count() -> int:
	for npc_id in _agents.keys():
		if not is_instance_valid(_agents[npc_id]):
			_agents.erase(npc_id)
	return _agents.size()

func _on_agent_exited(npc_id: StringName) -> void:
	_agents.erase(npc_id)

func _contains_node_type(node: Node, type: Variant) -> bool:
	if is_instance_of(node, type):
		return true
	for child in node.get_children():
		if _contains_node_type(child, type):
			return true
	return false
