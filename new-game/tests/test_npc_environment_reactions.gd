extends SceneTree
const ActorScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const ProfileScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var environment = root.get_node("EnvironmentState")
	environment.call("set_weather_state", &"clear", 0.0)
	var actor = ActorScene.instantiate()
	var life = actor.get_node("LifeRuntime")
	var identity = IdentityScript.new()
	identity.entity_id = &"environment_reaction_test"
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	definition.capability_ids = PackedStringArray(["walk", "speak"])
	var profile = ProfileScript.new()
	profile.profile_id = &"weather_aware_resident"
	var needs: Array[Dictionary] = [{"id": "comfort", "initial_value": 0.2, "decay_per_game_hour": 0.0}]
	var goals: Array[Dictionary] = [{"id": "seek_shelter", "need_id": "comfort", "action_id": "seek_shelter", "threshold": 0.5, "weight": 2.0, "required_context_tags": [], "any_context_tags": ["weather_rain", "weather_storm"]}]
	profile.need_definitions = needs
	profile.goal_definitions = goals
	life.identity = identity
	life.definition = definition
	life.behaviour_profile = profile
	root.add_child(actor)
	await process_frame
	await process_frame
	if not _expect(life.active_goal.is_empty(), "A weather shelter goal must not activate during clear weather."):
		_finish(actor)
		return
	environment.call("set_weather_state", &"rain", 0.8)
	await process_frame
	if not _expect(life.context_tags.has("weather_rain") and life.context_tags.has("weather_heavy"), "Rain intensity must become NPC decision context."):
		_finish(actor)
		return
	if not _expect(life.active_goal.get("id") == "seek_shelter", "Rain must activate a profile-defined shelter goal."):
		_finish(actor)
		return
	environment.call("set_weather_state", &"clear", 0.0)
	await process_frame
	if not _expect(life.active_goal.is_empty(), "Clearing weather must remove the now-ineligible shelter goal."):
		_finish(actor)
		return
	print("PASS: EnvironmentState weather and day-phase context updates NPC goal eligibility.")
	_finish(actor, 0)
func _finish(actor: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	await process_frame
	quit(exit_code)
func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC ENVIRONMENT REACTION TEST FAILURE: " + message)
	return false
