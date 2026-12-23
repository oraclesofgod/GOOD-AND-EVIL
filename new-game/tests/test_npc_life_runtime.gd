extends SceneTree

const ActorScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const ProfileScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var actor = ActorScene.instantiate()
	var life = actor.get_node("LifeRuntime")
	var identity = IdentityScript.new()
	identity.entity_id = &"runtime_npc_test"
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	definition.capability_ids = PackedStringArray(["walk", "speak"])
	var profile = ProfileScript.new()
	profile.profile_id = &"runtime_resident"
	var needs: Array[Dictionary] = [{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.12}]
	var goals: Array[Dictionary] = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.35, "weight": 1.0, "required_context_tags": ["food_available"]}]
	profile.need_definitions = needs
	profile.goal_definitions = goals
	life.identity = identity
	life.definition = definition
	life.behaviour_profile = profile
	life.context_tags = PackedStringArray(["food_available"])
	var registry = root.get_node("EntityRegistryService")
	var clock = root.get_node("TimeEngine")
	clock.world_time_seconds = 7.0 * 3600.0
	clock._ready()
	root.add_child(actor)
	await process_frame
	if not _expect(actor.npc_id == "runtime_npc_test", "Dialogue actor identity must bind to the stable Entity Engine ID."):
		_finish(actor)
		return
	if not _expect(registry.call("get_entity", &"runtime_npc_test") == actor, "A configured live NPC must register with the shared entity registry."):
		_finish(actor)
		return
	if not _expect(is_equal_approx(float(life.need_state.get("hunger", -1.0)), 1.0), "NPC needs must initialise from the reusable profile."):
		_finish(actor)
		return
	clock.call("advance_real_seconds", 3600.0)
	if not _expect(is_equal_approx(float(life.need_state.get("hunger", -1.0)), 0.28), "NPC needs must progress from authoritative game time, not frame count."):
		_finish(actor)
		return
	if not _expect(life.active_goal.get("action_id") == "seek_food", "A newly eligible need must select its context-valid semantic goal."):
		_finish(actor)
		return
	if not _expect(life.call("apply_action_effects", {"hunger": 0.7}), "A completed semantic action must apply bounded effects to the live NPC's needs."):
		_finish(actor)
		return
	if not _expect(is_equal_approx(float(life.need_state.get("hunger", -1.0)), 0.98) and life.active_goal.is_empty(), "Restoring hunger must make the previous food goal ineligible."):
		_finish(actor)
		return
	if not _expect(life.call("apply_action_effects", {"hunger": -0.7}), "A validated negative need effect must also be supported."):
		_finish(actor)
		return
	if not _expect(life.active_goal.get("action_id") == "seek_food", "Need effects must immediately reevaluate and reactivate eligible goals."):
		_finish(actor)
		return
	if not _expect(life.call("save_life_state"), "The live NPC must be able to persist its profile-bound life state."):
		_finish(actor)
		return
	var saved_npc_state: Dictionary = root.get_node("SaveService").call("load_npc_state", "runtime_npc_test")
	if not _expect(not saved_npc_state.is_empty(), "The saved NPC checkpoint must be readable before simulating offline progression."):
		_finish(actor)
		return
	root.remove_child(actor)
	await process_frame
	if not _expect(registry.call("get_entity", &"runtime_npc_test") == null, "Removing an NPC actor must unregister its identity."):
		_finish(actor)
		return
	clock.world_time_seconds += 3600.0 # Simulate one game hour of bounded offline catch-up.
	var restored_actor = ActorScene.instantiate()
	var restored_life = restored_actor.get_node("LifeRuntime")
	restored_life.identity = identity
	restored_life.definition = definition
	restored_life.behaviour_profile = profile
	restored_life.context_tags = PackedStringArray(["food_available"])
	root.add_child(restored_actor)
	await process_frame
	var elapsed_offline_hours := maxf(float(clock.world_time_seconds) - float(saved_npc_state["saved_world_time_seconds"]), 0.0) / 3600.0
	var expected_hunger := float(saved_npc_state["needs"]["hunger"]) - 0.12 * elapsed_offline_hours
	if not _expect(is_equal_approx(float(restored_life.need_state.get("hunger", -1.0)), expected_hunger), "A returning NPC must restore its saved needs and apply elapsed authoritative offline game time."):
		push_error("NPC restore diagnostic: expected=%s actual=%s saved=%s current_world=%s" % [expected_hunger, restored_life.need_state.get("hunger", -1.0), saved_npc_state, clock.world_time_seconds])
		_finish(restored_actor)
		return
	if not _expect(restored_life.active_goal.get("action_id") == "seek_food", "Restored needs must be reevaluated into a valid current goal."):
		_finish(restored_actor)
		return
	root.remove_child(restored_actor)
	restored_actor.queue_free()
	await process_frame
	print("PASS: live NPC registration, authoritative time-based needs, bounded offline need decay, goal selection, save/restore and lifecycle cleanup.")
	_finish(actor, 0)

func _finish(actor: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC LIFE RUNTIME TEST FAILURE: " + message)
	return false
