extends SceneTree

class LocomotionSource:
	extends Node
	signal locomotion_state_changed(is_moving: bool)

const BridgeScript = preload("res://scripts/behaviour/npc_animation_bridge.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var actor := CharacterBody3D.new()
	var source := Node.new()
	source.name = "GoalExecutor"
	source.set_script(LocomotionSource)
	actor.add_child(source)
	var visual_root := Node3D.new()
	visual_root.name = "VisualRoot"
	actor.add_child(visual_root)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	var library := AnimationLibrary.new()
	var idle := Animation.new()
	idle.length = 1.0
	idle.loop_mode = Animation.LOOP_LINEAR
	var walk := Animation.new()
	walk.length = 1.0
	walk.loop_mode = Animation.LOOP_LINEAR
	library.add_animation("Idle", idle)
	library.add_animation("Walk", walk)
	player.add_animation_library("", library)
	visual_root.add_child(player)
	var bridge := Node.new()
	bridge.set_script(BridgeScript)
	actor.add_child(bridge)
	root.add_child(actor)
	await process_frame
	source.locomotion_state_changed.emit(true)
	await process_frame
	if not _expect(player.current_animation == &"Walk", "Moving NPC state must select an authored Walk animation when available."):
		_finish(actor)
		return
	source.locomotion_state_changed.emit(false)
	await process_frame
	if not _expect(player.current_animation == &"Idle", "Stationary NPC state must select an authored Idle animation when available."):
		_finish(actor)
		return
	print("PASS: NPC locomotion state is connected to authored AnimationPlayer clips.")
	_finish(actor, 0)

func _finish(actor: Node, exit_code: int = 1) -> void:
	if is_instance_valid(actor):
		actor.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC ANIMATION BRIDGE TEST FAILURE: " + message)
	return false
