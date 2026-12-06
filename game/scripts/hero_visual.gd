extends Node3D
class_name GoodAndEvilHeroVisual

## Loads the approved, authored GLB under VisualRoot and drives its imported clips.
## No primitive mesh or substitute character is generated when the file is absent.

@export_file("*.glb") var model_path: String = "res://assets/hero/good_and_evil_hero.glb"
@export_range(0.0, 1.0) var animation_blend_seconds: float = 0.18

var _model: Node3D
var _animation_player: AnimationPlayer
var _clips: Dictionary = {}
var _active_action: String = ""

func _ready() -> void:
	_load_approved_model()

func _load_approved_model() -> void:
	if not ResourceLoader.exists(model_path):
		push_warning("Approved hero GLB is not installed yet: %s. VisualRoot remains empty by design." % model_path)
		return

	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Hero asset exists but did not import as a PackedScene: %s" % model_path)
		return

	_model = packed.instantiate() as Node3D
	if _model == null:
		push_error("Hero GLB root must instantiate as Node3D.")
		return

	add_child(_model)
	_animation_player = _find_animation_player(_model)
	if _animation_player == null:
		push_error("Hero GLB contains no AnimationPlayer. Export a rigged character with animations.")
		return

	_index_clips()
	if _clips.is_empty():
		push_error("Hero GLB has no recognized locomotion clips. Required: idle, walk, run and jump.")
		return
	if not _clips.has("idle") or not _clips.has("walk") or not _clips.has("run") or not _clips.has("jump"):
		push_warning("Hero GLB is missing one or more core clips (idle, walk, run, jump). Review the asset before acceptance.")
	_play_action("idle")

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _index_clips() -> void:
	_clips.clear()
	for clip_name in _animation_player.get_animation_list():
		var normalized := String(clip_name).to_lower().replace("-", "_").replace(" ", "_")
		if normalized.contains("idle") and not _clips.has("idle"):
			_clips["idle"] = clip_name
		elif normalized.contains("walk") and not _clips.has("walk"):
			_clips["walk"] = clip_name
		elif normalized.contains("run") and not _clips.has("run"):
			_clips["run"] = clip_name
		elif normalized.contains("jump") and not _clips.has("jump"):
			_clips["jump"] = clip_name
		elif normalized.contains("fall") and not _clips.has("fall"):
			_clips["fall"] = clip_name
		elif normalized.contains("land") and not _clips.has("land"):
			_clips["land"] = clip_name

func set_motion_state(planar_speed: float, grounded: bool, vertical_speed: float, running: bool) -> void:
	if _animation_player == null:
		return
	if not grounded:
		if vertical_speed > 0.15:
			_play_action("jump")
		elif _clips.has("fall"):
			_play_action("fall")
		else:
			_play_action("jump")
	elif planar_speed < 0.15:
		_play_action("idle")
	elif running:
		_play_action("run")
	else:
		_play_action("walk")

func _play_action(action: String) -> void:
	if not _clips.has(action) or _active_action == action:
		return
	_active_action = action
	_animation_player.play(_clips[action], animation_blend_seconds)
