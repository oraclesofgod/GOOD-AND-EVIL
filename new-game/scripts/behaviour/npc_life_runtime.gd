extends Node
class_name NPCLifeRuntime
## Connects one live NPC to entity identity, the shared registry and world time.
## Goal selection is semantic; navigation, animation and actions remain separate systems.

signal need_state_changed(npc_id: StringName, state: Dictionary)
signal goal_selected(npc_id: StringName, goal: Dictionary)

const BehaviourEngine = preload("res://scripts/behaviour/npc_behaviour_engine.gd")

@export var identity: EntityIdentity
@export var definition: EntityDefinition
@export var behaviour_profile: NPCBehaviourProfile
@export var context_tags: PackedStringArray = PackedStringArray()
@export var population_profile: PopulationProfile
@export var population_region_id: StringName = &""
@export var population_age_days := 0.0
@export var population_sex: StringName = &"none"
@export var household_id: StringName = &""
@export var inherited_traits: Dictionary = {}

var need_state: Dictionary = {}
var active_goal: Dictionary = {}
var _registered := false
var _population_registered := false
var defer_population_registration := false

func _ready() -> void:
	if identity == null or definition == null or behaviour_profile == null:
		return
	if not identity.is_valid() or not definition.is_valid() or not behaviour_profile.is_valid():
		push_warning("NPC life runtime rejected invalid identity, definition or behaviour profile.")
		return
	var actor := get_parent()
	var registry := get_node_or_null("/root/EntityRegistryService")
	var clock := get_node_or_null("/root/TimeEngine")
	if actor == null or registry == null or clock == null:
		push_warning("NPC life runtime requires an actor, EntityRegistry and TimeEngine.")
		return
	if actor.has_method("bind_entity_identity") and not bool(actor.call("bind_entity_identity", identity.entity_id)):
		push_warning("NPC dialogue identity conflicts with the shared entity identity.")
		return
	if not bool(registry.call("register_entity", identity, definition, actor)):
		push_warning("NPC life runtime could not register its actor identity.")
		return
	_registered = true
	if population_profile != null and not defer_population_registration:
		var population := get_node_or_null("/root/PopulationService")
		if population == null or not bool(population.call("register_member", identity, definition, actor, population_profile, population_region_id, population_age_days, population_sex, household_id, inherited_traits)):
			registry.call("unregister_entity", identity.entity_id)
			_registered = false
			push_warning("NPC life runtime could not register its configured population member.")
			return
		_population_registered = true
	need_state = BehaviourEngine.create_initial_need_state(behaviour_profile)
	_restore_saved_state()
	clock.connect("time_advanced", Callable(self, "_on_time_advanced"))
	_refresh_goal()

func adopt_population_registration() -> bool:
	if not _registered or population_profile == null:
		return false
	_population_registered = true
	return true

func save_life_state() -> bool:
	if not _registered:
		return false
	var save_service := get_node_or_null("/root/SaveService")
	var clock := get_node_or_null("/root/TimeEngine")
	if save_service == null or clock == null:
		return false
	var state := {
		"schema_version": 1,
		"profile_id": str(behaviour_profile.profile_id),
		"needs": need_state.duplicate(true),
		"active_goal_id": str(active_goal.get("id", "")),
		"saved_world_time_seconds": float(clock.get("world_time_seconds"))
	}
	return bool(save_service.call("save_npc_state", str(identity.entity_id), state))

func set_context_tags(next_tags: PackedStringArray) -> void:
	var unique_tags := PackedStringArray()
	for tag in next_tags:
		if not tag.strip_edges().is_empty() and not unique_tags.has(tag):
			unique_tags.append(tag)
	if context_tags == unique_tags:
		return
	context_tags = unique_tags
	_refresh_goal()

func apply_action_effects(effects: Dictionary) -> bool:
	if not _registered or effects.is_empty():
		return false
	var next_state := need_state.duplicate(true)
	for need_id in effects:
		if not next_state.has(str(need_id)):
			return false
		var amount: Variant = effects[need_id]
		if (typeof(amount) != TYPE_FLOAT and typeof(amount) != TYPE_INT) or not is_finite(float(amount)) or absf(float(amount)) > 1.0:
			return false
	for need_id in effects:
		next_state[str(need_id)] = clampf(float(next_state[str(need_id)]) + float(effects[need_id]), 0.0, 1.0)
	need_state = next_state
	need_state_changed.emit(identity.entity_id, need_state.duplicate(true))
	_refresh_goal()
	return true

func _restore_saved_state() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null:
		return
	var saved: Dictionary = save_service.call("load_npc_state", str(identity.entity_id))
	if saved.is_empty() or str(saved.get("profile_id", "")) != str(behaviour_profile.profile_id):
		return
	var clock := get_node_or_null("/root/TimeEngine")
	if clock == null:
		return
	var saved_world_time := float(saved.get("saved_world_time_seconds", -1.0))
	var current_world_time := float(clock.get("world_time_seconds"))
	if not is_finite(saved_world_time) or saved_world_time < 0.0 or not is_finite(current_world_time):
		return
	var elapsed_game_hours := maxf(current_world_time - saved_world_time, 0.0) / 3600.0
	var restored := BehaviourEngine.advance_need_state(behaviour_profile, saved.get("needs", {}), elapsed_game_hours)
	if restored.is_empty():
		return
	need_state = restored

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_life_state()

func _exit_tree() -> void:
	if _registered and _population_registered:
		save_life_state()
	var clock := get_node_or_null("/root/TimeEngine")
	if clock != null and clock.is_connected("time_advanced", Callable(self, "_on_time_advanced")):
		clock.disconnect("time_advanced", Callable(self, "_on_time_advanced"))
	if _population_registered:
		var population := get_node_or_null("/root/PopulationService")
		if population != null:
			population.call("unregister_member", identity.entity_id)
	_population_registered = false
	if _registered:
		var registry := get_node_or_null("/root/EntityRegistryService")
		if registry != null:
			registry.call("unregister_entity", identity.entity_id)
	_registered = false

func _on_time_advanced(_previous: float, _current: float, delta_game_seconds: float) -> void:
	if not _registered or delta_game_seconds <= 0.0:
		return
	var next_state := BehaviourEngine.advance_need_state(behaviour_profile, need_state, delta_game_seconds / 3600.0)
	if next_state.is_empty():
		return
	need_state = next_state
	need_state_changed.emit(identity.entity_id, need_state.duplicate(true))
	_refresh_goal()

func _refresh_goal() -> void:
	var next_goal := BehaviourEngine.choose_goal(behaviour_profile, need_state, context_tags)
	var previous_goal_id := str(active_goal.get("id", ""))
	var previous_action_id := str(active_goal.get("action_id", ""))
	var next_goal_id := str(next_goal.get("id", ""))
	var next_action_id := str(next_goal.get("action_id", ""))
	var semantic_goal_changed := previous_goal_id != next_goal_id or previous_action_id != next_action_id
	active_goal = next_goal
	if semantic_goal_changed:
		goal_selected.emit(identity.entity_id, active_goal.duplicate(true))
