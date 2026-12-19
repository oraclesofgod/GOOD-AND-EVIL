extends CharacterBody3D
class_name GoodAndEvilNPCAgent

## Attach to an authored NPC CharacterBody3D scene. The agent owns behaviour,
## not appearance: visual identity must come from a separately authored rig.
signal activity_changed(npc_id: StringName, activity: StringName)
signal player_proximity_changed(npc_id: StringName, nearby: bool)

@export var npc_id: StringName
@export var life_profile: Dictionary = {}
@export var navigation_agent_path: NodePath = ^"NavigationAgent3D"
@export var movement_speed: float = 2.4
@export var acceleration: float = 8.0
@export var gravity: float = 18.0
@export var arrival_distance: float = 1.1

var current_activity: StringName = &"idle"
var current_destination: StringName = &""
var _navigation: NavigationAgent3D
var _active_schedule_entry: Dictionary = {}
var _active_household_entry: Dictionary = {}
var _player_nearby := false
var _registered := false

func _ready() -> void:
	_navigation = get_node_or_null(navigation_agent_path) as NavigationAgent3D
	if npc_id == &"":
		push_error("Authored NPC requires a stable npc_id.")
		set_physics_process(false)
		return
	if life_profile.is_empty():
		push_error("NPC %s requires an authored life_profile." % npc_id)
		set_physics_process(false)
		return
	var profile := life_profile.duplicate(true)
	profile["id"] = npc_id
	if not NPCLifeDirector.register_profile(profile):
		push_error("NPC %s has an invalid or duplicate life profile." % npc_id)
		set_physics_process(false)
		return
	if not NPCRegistry.register_npc(npc_id, self):
		NPCLifeDirector.unregister_profile(npc_id)
		push_error("NPC %s could not register with NPCRegistry." % npc_id)
		set_physics_process(false)
		return
	_registered = true
	_refresh_schedule()

func _exit_tree() -> void:
	if _registered:
		NPCRegistry.unregister_npc(npc_id)
		NPCLifeDirector.unregister_profile(npc_id)
		_registered = false

func _physics_process(delta: float) -> void:
	if not _registered:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var distance := global_position.distance_to(player.global_position) if player != null else INF
	var tier := NPCLifeDirector.simulation_tier(npc_id, distance)
	if NPCLifeDirector.should_simulate(npc_id, delta, tier):
		_update_player_proximity(distance)
		NPCSocialDirector.observe_agent(npc_id, global_position, current_activity)
		var scheduled := NPCLifeDirector.resolve_activity(npc_id, WorldClock.hour)
		var household_scheduled := NPCHouseholdDirector.routine_for(npc_id, WorldClock.hour)
		if scheduled != _active_schedule_entry or household_scheduled != _active_household_entry:
			_active_schedule_entry = scheduled
			_active_household_entry = household_scheduled
			_apply_schedule_entry()
	_update_navigation(delta)

func _refresh_schedule() -> void:
	_active_schedule_entry = NPCLifeDirector.resolve_activity(npc_id, WorldClock.hour)
	_active_household_entry = NPCHouseholdDirector.routine_for(npc_id, WorldClock.hour)
	_apply_schedule_entry()

func _apply_schedule_entry() -> void:
	var resolved_entry := _active_schedule_entry.duplicate(true)
	if not _active_household_entry.is_empty():
		resolved_entry = _active_household_entry
	current_activity = StringName(resolved_entry.get("activity", &"idle"))
	current_destination = StringName(resolved_entry.get("destination", resolved_entry.get("location", &"")))
	if current_destination == &"" and current_activity == &"resting":
		var household_id := NPCHouseholdDirector.household_of(npc_id)
		if household_id != &"":
			current_destination = NPCHouseholdDirector.home_destination(household_id)
	if current_destination == &"" and current_activity == &"working":
		current_destination = NPCWorkDirector.workplace_for(npc_id)
	activity_changed.emit(npc_id, current_activity)
	if _navigation == null or current_destination == &"":
		return
	var destination := _find_destination(current_destination)
	if destination != null:
		_navigation.target_position = destination.global_position

func _find_destination(destination_id: StringName) -> Node3D:
	for candidate in get_tree().get_nodes_in_group("npc_destinations"):
		if candidate is Node3D and StringName(candidate.name) == destination_id:
			return candidate as Node3D
	return null

func _update_navigation(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	if _navigation == null or current_destination == &"" or _navigation.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return
	var next_position := _navigation.get_next_path_position()
	var direction := next_position - global_position
	direction.y = 0.0
	if direction.length() <= arrival_distance:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	else:
		direction = direction.normalized()
		velocity.x = move_toward(velocity.x, direction.x * movement_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * movement_speed, acceleration * delta)
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()

func _update_player_proximity(distance: float) -> void:
	var nearby := distance <= 8.0
	if nearby == _player_nearby:
		return
	_player_nearby = nearby
	player_proximity_changed.emit(npc_id, nearby)
