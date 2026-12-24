extends SceneTree
const ActorScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const ProfileScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const ActionTargetScript = preload("res://scripts/behaviour/npc_action_target.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var region := NavigationRegion3D.new()
	var navigation_mesh := NavigationMesh.new()
	navigation_mesh.vertices = PackedVector3Array([
		Vector3(-5.0, 0.0, -5.0), Vector3(5.0, 0.0, -5.0),
		Vector3(5.0, 0.0, 5.0), Vector3(-5.0, 0.0, 5.0)
	])
	navigation_mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	region.navigation_mesh = navigation_mesh
	root.add_child(region)
	var target = ActionTargetScript.new()
	target.name = "DistantFoodTarget"
	target.position = Vector3(0.0, 0.0, -3.0)
	target.action_id = &"seek_food"
	target.need_effects = {"hunger": 0.7}
	root.add_child(target)
	var actor = ActorScene.instantiate()
	var life = actor.get_node("LifeRuntime")
	var executor = actor.get_node("GoalExecutor")
	var completed := [false]
	var blocked_reason := [""]
	executor.action_completed.connect(func(_npc_id, _goal_id, _action_id): completed[0] = true)
	executor.goal_blocked.connect(func(_npc_id, _goal_id, reason): blocked_reason[0] = reason)
	var identity = IdentityScript.new()
	identity.entity_id = &"navigation_path_test"
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	definition.capability_ids = PackedStringArray(["walk", "speak"])
	var profile = ProfileScript.new()
	profile.profile_id = &"navigation_path_profile"
	var needs: Array[Dictionary] = [{"id": "hunger", "initial_value": 0.2, "decay_per_game_hour": 0.0}]
	var goals: Array[Dictionary] = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.5, "weight": 1.0, "required_context_tags": []}]
	profile.need_definitions = needs
	profile.goal_definitions = goals
	if not _expect(profile.is_valid(), "Navigation test NPC profile must validate before scene startup."):
		await _finish(actor, target, region)
		return
	life.identity = identity
	life.definition = definition
	life.behaviour_profile = profile
	root.add_child(actor)
	for _frame in range(8):
		await physics_frame
	for _frame in range(240):
		if completed[0]:
			break
		await physics_frame
	if not completed[0]:
		var map := region.get_navigation_map()
		var map_iteration := NavigationServer3D.map_get_iteration_id(map) if map.is_valid() else -1
		var agent := actor.get_node("NavigationAgent3D") as NavigationAgent3D
		var path_points: int = agent.get_current_navigation_path().size()
		var executor_state := {
			"goal": executor.get("_goal"),
			"target": executor.get("_target"),
			"path_wait_frames": executor.get("_path_wait_frames"),
			"navigation_finished": agent.is_navigation_finished(),
			"agent_target": agent.target_position,
			"region_enabled": region.enabled,
			"polygon_count": navigation_mesh.get_polygon_count(),
			"map_regions": NavigationServer3D.map_get_regions(map).size() if map.is_valid() else -1
		}
		push_error("NPC navigation diagnostics: blocked_reason=%s map_valid=%s map_iteration=%d path_points=%d actor_position=%s target_position=%s executor=%s" % [blocked_reason[0], map.is_valid(), map_iteration, path_points, actor.global_position, target.global_position, executor_state])
	if not _expect(completed[0], "An NPC must navigate across a valid NavigationRegion3D to reach a compatible action target."):
		await _finish(actor, target, region)
		return
	if not _expect(actor.global_position.distance_to(target.global_position) <= 0.8, "NPC must physically approach the target before dispatching the action."):
		await _finish(actor, target, region)
		return
	if not _expect(is_equal_approx(float(life.need_state.get("hunger", -1.0)), 0.9), "Navigation arrival must dispatch the action and apply its need effect."):
		await _finish(actor, target, region)
		return
	print("PASS: NavigationAgent3D path following, physical NPC movement, target arrival and action dispatch.")
	await _finish(actor, target, region, 0)
func _finish(actor: Node, target: Node, region: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	if is_instance_valid(target):
		target.queue_free()
	if is_instance_valid(region):
		region.queue_free()
	await process_frame
	quit(exit_code)
func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC NAVIGATION PATH TEST FAILURE: " + message)
	return false
