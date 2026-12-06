extends Node3D
class_name GoodAndEvilDoor

## Reusable authored door. Place the hinge at the physical hinge line and
## parent the visible leaf plus its collision under that hinge.
signal state_changed(is_open: bool)
signal feedback(message: String)

@export var hinge_path: NodePath = ^"Hinge"
@export var locked: bool = false
@export var persistent_lock_flag: String = ""
@export_range(45.0, 140.0, 1.0) var open_angle_degrees: float = 102.0
@export_range(0.1, 1.5, 0.05) var swing_duration: float = 0.42
@export var initially_open: bool = false
@export var interior_scene: PackedScene
@export var interior_anchor_path: NodePath

var _interior_instance: Node3D

var _hinge: Node3D
var _is_open: bool = false
var _swing: Tween

func _ready() -> void:
	_hinge = get_node_or_null(hinge_path) as Node3D
	if _hinge == null:
		push_error("Door requires an authored Hinge node at the hinge line.")
		return
	if not persistent_lock_flag.is_empty():
		var saved_flags := GoodAndEvilSaveService.story_flags_snapshot()
		if saved_flags.has(persistent_lock_flag):
			locked = GoodAndEvilSaveService.story_flag(persistent_lock_flag)
	_is_open = initially_open
	_hinge.rotation.y = deg_to_rad(open_angle_degrees) if _is_open else 0.0

func get_interaction_label() -> String:
	if locked:
		return "Locked"
	return "Close door" if _is_open else "Open door"

func set_locked(value: bool) -> void:
	locked = value
	if not persistent_lock_flag.is_empty():
		GoodAndEvilSaveService.set_story_flag(persistent_lock_flag, locked)
	feedback.emit("Door locked" if locked else "Door unlocked")

func interact(actor: Node) -> bool:
	if _hinge == null:
		return false
	if locked:
		feedback.emit("This door is locked")
		return false
	_set_open(not _is_open, actor)
	return true

func _set_open(value: bool, actor: Node) -> void:
	if _swing != null and _swing.is_running():
		_swing.kill()
	_is_open = value
	var target_angle := 0.0
	if value:
		var local_actor := _hinge.to_local(actor.global_position) if actor is Node3D else Vector3.FORWARD
		var swing_direction := -1.0 if local_actor.z > 0.0 else 1.0
		target_angle = deg_to_rad(open_angle_degrees * swing_direction)
	_swing = create_tween()
	_swing.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_swing.tween_property(_hinge, "rotation:y", target_angle, swing_duration)
	if value:
		_load_interior_if_configured()
	state_changed.emit(_is_open)

## Interiors are streamed only for doors that have an authored interior scene.
## The scene is placed at its matching interior anchor so the open doorway and
## interior geometry can be aligned as one continuous physical space.
func _load_interior_if_configured() -> void:
	if interior_scene == null or _interior_instance != null:
		return
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return
	_interior_instance = interior_scene.instantiate() as Node3D
	if _interior_instance == null:
		push_error("Door interior scene root must be Node3D.")
		return
	current_scene.add_child(_interior_instance)
	var anchor := get_node_or_null(interior_anchor_path) as Node3D if not interior_anchor_path.is_empty() else null
	_interior_instance.global_transform = anchor.global_transform if anchor != null else global_transform
