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
	call_deferred("_verify_result", actor, target, life, executor)

func _verify_result(actor: Node, target: Node, life: Node, executor: Node) -> void:
	if not is_equal_approx(float(life.need_state.get("hunger", -1.0)), 0.9):
		push_error("NPC GOAL EXECUTOR TEST FAILURE: nearby action target did not apply its bounded need effect.")
		quit(1)
		return
	if not executor.get("_goal").is_empty():
		push_error("NPC GOAL EXECUTOR TEST FAILURE: completed goal did not leave the executor idle.")
		quit(1)
		return
	if target.is_queued_for_deletion():
		push_error("NPC GOAL EXECUTOR TEST FAILURE: reusable action target was unexpectedly consumed.")
		quit(1)
		return
	print("PASS: semantic goal resolution, nearby action dispatch, bounded need effects and executor completion.")
	quit(0)
