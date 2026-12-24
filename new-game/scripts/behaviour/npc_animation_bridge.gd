extends Node
class_name NPCAnimationBridge
## Connects semantic NPC locomotion state to authored animation resources when present.
## It never invents animations or substitutes missing character art.

signal animation_state_applied(state_id: StringName)

@export var locomotion_source_path: NodePath = ^"../GoalExecutor"
@export var idle_animation: StringName = &"Idle"
@export var walk_animation: StringName = &"Walk"

var _source: Node
var _animation_tree: AnimationTree
var _animation_player: AnimationPlayer
var _playback: AnimationNodeStateMachinePlayback

func _ready() -> void:
	var actor := get_parent()
	if actor == null:
		return
	_source = get_node_or_null(locomotion_source_path)
	if _source != null and _source.has_signal("locomotion_state_changed"):
		_source.connect("locomotion_state_changed", Callable(self, "_on_locomotion_state_changed"))
	_animation_tree = actor.find_child("AnimationTree", true, false) as AnimationTree
	_animation_player = actor.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _animation_tree != null and _animation_tree.tree_root is AnimationNodeStateMachine:
		_playback = _animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if _playback != null:
			_animation_tree.active = true
	call_deferred("_apply_locomotion", false)

func _exit_tree() -> void:
	if is_instance_valid(_source) and _source.is_connected("locomotion_state_changed", Callable(self, "_on_locomotion_state_changed")):
		_source.disconnect("locomotion_state_changed", Callable(self, "_on_locomotion_state_changed"))

func _on_locomotion_state_changed(is_moving: bool) -> void:
	_apply_locomotion(is_moving)

func _apply_locomotion(is_moving: bool) -> void:
	var animation_id := walk_animation if is_moving else idle_animation
	if _playback != null and _animation_tree != null and _animation_tree.tree_root is AnimationNodeStateMachine:
		var state_machine := _animation_tree.tree_root as AnimationNodeStateMachine
		if state_machine.has_node(animation_id):
			_playback.travel(animation_id)
			animation_state_applied.emit(animation_id)
			return
	if _animation_player != null and _animation_player.has_animation(animation_id):
		if _animation_player.current_animation != animation_id:
			_animation_player.play(animation_id)
		animation_state_applied.emit(animation_id)
