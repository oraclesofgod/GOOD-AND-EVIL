extends Node
class_name NPCGoalExecutor
## Resolves semantic goals to world targets, follows NavigationAgent3D paths and dispatches actions on arrival.
signal goal_started(npc_id: StringName, goal_id: StringName, target: Node3D)
signal goal_blocked(npc_id: StringName, goal_id: StringName, reason: String)
signal action_completed(npc_id: StringName, goal_id: StringName, action_id: StringName)
signal locomotion_state_changed(is_moving: bool)
@export_range(0.1, 8.0, 0.1) var movement_speed := 1.6
@export_range(0.1, 2.0, 0.05) var arrival_distance := 0.5
var _actor: CharacterBody3D
var _agent: NavigationAgent3D
var _life: NPCLifeRuntime
var _target: NPCActionTarget
var _goal: Dictionary = {}
var _blocked_goal_id := ""
var _path_wait_frames := 0
var _was_moving := false
func _ready() -> void:
	_actor = get_parent() as CharacterBody3D
	if _actor == null:
		push_warning("NPC goal executor must be a child of CharacterBody3D.")
		return
	_agent = _actor.get_node_or_null("NavigationAgent3D") as NavigationAgent3D
	_life = _actor.get_node_or_null("LifeRuntime") as NPCLifeRuntime
	if _agent == null or _life == null:
		push_warning("NPC goal executor requires NavigationAgent3D and LifeRuntime siblings.")
		return
	_life.goal_selected.connect(_on_goal_selected)
	call_deferred("_sync_current_goal")
func _exit_tree() -> void:
	if is_instance_valid(_life) and _life.goal_selected.is_connected(_on_goal_selected):
		_life.goal_selected.disconnect(_on_goal_selected)
	_set_moving(false)
func _physics_process(_delta: float) -> void:
	if _goal.is_empty() or not is_instance_valid(_target) or not is_instance_valid(_actor) or not is_instance_valid(_agent):
		return
	if _is_within_arrival_distance():
		_complete_goal()
		return
	var navigation_map := _agent.get_navigation_map()
	if not navigation_map.is_valid() or NavigationServer3D.map_get_iteration_id(navigation_map) == 0:
		_actor.velocity.x = 0.0
		_actor.velocity.z = 0.0
		_set_moving(false)
		return
	if _agent.get_current_navigation_path().is_empty():
		_agent.get_next_path_position()
		_path_wait_frames += 1
		if _path_wait_frames > 30:
			_block_current_goal("Navigation path could not be calculated on the active navigation map.")
		return
	_path_wait_frames = 0
	if _agent.is_navigation_finished():
		_actor.velocity.x = 0.0
		_actor.velocity.z = 0.0
		_set_moving(false)
		_block_current_goal("Navigation path is unavailable or finished before reaching the target.")
		return
	var next_position := _agent.get_next_path_position()
	var direction := _actor.global_position.direction_to(next_position)
	direction.y = 0.0
	if direction.length_squared() <= 0.0001:
		_set_moving(false)
		return
	direction = direction.normalized()
	_actor.velocity.x = direction.x * movement_speed
	_actor.velocity.z = direction.z * movement_speed
	_actor.move_and_slide()
	_actor.look_at(_actor.global_position + direction, Vector3.UP)
	_set_moving(true)
func _sync_current_goal() -> void:
	if is_instance_valid(_life):
		_on_goal_selected(_life.identity.entity_id if _life.identity != null else &"", _life.active_goal)
func _on_goal_selected(npc_id: StringName, goal: Dictionary) -> void:
	_goal = goal.duplicate(true)
	_target = null
	_blocked_goal_id = ""
	_path_wait_frames = 0
	_set_moving(false)
	if _goal.is_empty():
		return
	var requested_action := StringName(_goal.get("action_id", ""))
	var nearest_distance := INF
	for candidate in get_tree().get_nodes_in_group("npc_action_targets"):
		if not candidate is NPCActionTarget or not candidate.can_accept_action(requested_action):
			continue
		var distance := _actor.global_position.distance_squared_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			_target = candidate
	if _target == null:
		_block_current_goal("No available world target accepts action '%s'." % requested_action)
		return
	_agent.target_position = _target.global_position
	goal_started.emit(npc_id, StringName(_goal.get("id", "")), _target)
	if _is_within_arrival_distance():
		_complete_goal()
func _is_within_arrival_distance() -> bool:
	return is_instance_valid(_target) and _actor.global_position.distance_to(_target.global_position) <= maxf(arrival_distance, _agent.target_desired_distance)
func _complete_goal() -> void:
	if _goal.is_empty() or not is_instance_valid(_target):
		return
	var goal_id := StringName(_goal.get("id", ""))
	var action := StringName(_goal.get("action_id", ""))
	var effects := _target.request_action(_actor, _goal)
	if effects.is_empty():
		_block_current_goal("Target rejected the action or returned no valid effects.")
		return
	if not _life.apply_action_effects(effects):
		_block_current_goal("Action effects did not match the NPC's validated need state.")
		return
	var npc_id := _life.identity.entity_id if _life.identity != null else &""
	_goal = {}
	_target = null
	_set_moving(false)
	action_completed.emit(npc_id, goal_id, action)
func _block_current_goal(reason: String) -> void:
	var goal_id := str(_goal.get("id", ""))
	if goal_id.is_empty() or _blocked_goal_id == goal_id:
		return
	_blocked_goal_id = goal_id
	var npc_id := _life.identity.entity_id if is_instance_valid(_life) and _life.identity != null else &""
	goal_blocked.emit(npc_id, StringName(goal_id), reason)
	_actor.velocity.x = 0.0
	_actor.velocity.z = 0.0
	_set_moving(false)
func _set_moving(value: bool) -> void:
	if _was_moving == value:
		return
	_was_moving = value
	locomotion_state_changed.emit(value)
