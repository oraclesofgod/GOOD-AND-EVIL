extends SceneTree
const ActorScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")
const IdentityScript = preload("res://scripts/entity/entity_identity.gd")
const DefinitionScript = preload("res://scripts/entity/entity_definition.gd")
const ProfileScript = preload("res://scripts/behaviour/npc_behaviour_profile.gd")
const ActionTargetScript = preload("res://scripts/behaviour/npc_action_target.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var target = ActionTargetScript.new()
	target.name = "FoodTarget"
	target.action_id = &"seek_food"
	target.need_effects = {"hunger": 0.7}
	root.add_child(target)
	var actor = ActorScene.instantiate()
	var life = actor.get_node("LifeRuntime")
	var executor = actor.get_node("GoalExecutor")
	var identity = IdentityScript.new()
	identity.entity_id = &"goal_executor_test"
	identity.entity_kind = &"human"
	identity.definition_id = &"human_resident"
	var definition = DefinitionScript.new()
	definition.definition_id = &"human_resident"
	definition.entity_kind = &"human"
	definition.species_id = &"human"
	definition.capability_ids = PackedStringArray(["walk", "speak"])
	var profile = ProfileScript.new()
	profile.profile_id = &"goal_executor_profile"
	profile.need_definitions = [{"id": "hunger", "initial_value": 0.2, "decay_per_game_hour": 0.0}]
	profile.goal_definitions = [{"id": "eat", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.5, "weight": 1.0, "required_context_tags": []}]
	life.identity = identity
	life.definition = definition
	life.behaviour_profile = profile
	root.add_child(actor)
	await process_frame
	await process_frame
	if not _expect(is_equal_approx(float(life.need_state.get("hunger", -1.0)), 0.9), "A nearby semantic action target must apply its validated need effect."):
		await _finish(actor, target)
		return
	if not _expect(executor.get("_goal").is_empty(), "A completed goal must leave the executor idle until a new eligible goal appears."):
		await _finish(actor, target)
		return
	if not _expect(not target.is_queued_for_deletion(), "Action target must remain available unless its own world rules consume it."):
		await _finish(actor, target)
		return
	print("PASS: semantic goal resolution, nearby action dispatch, bounded need effects and executor completion.")
	await _finish(actor, target, 0)
func _finish(actor: Node, target: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	if is_instance_valid(target):
		target.queue_free()
	await process_frame
	quit(exit_code)
func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC GOAL EXECUTOR TEST FAILURE: " + message)
	return false
