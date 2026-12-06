extends Node3D
class_name GoodAndEvilHeroVisual

## Loads the rigged production GLB and drives its imported locomotion clips.
## Android/iOS use a separately generated low-detail model; desktop keeps the
## high-detail model. No fallback capsule or generic visible mesh is created.

@export_file("*.glb") var model_path: String = "res://assets/hero/good_and_evil_hero.glb"
@export_file("*.glb") var mobile_model_path: String = "res://assets/hero/good_and_evil_hero_mobile.glb"
@export_range(0.0, 1.0) var animation_blend_seconds: float = 0.18

var _model: Node3D
var _animation_player: AnimationPlayer
var _clips: Dictionary = {}
var _active_action: String = ""
var _social_action_locked: bool = false

func _ready() -> void:
	if OS.has_feature("android") or OS.has_feature("ios"):
		model_path = mobile_model_path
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
	_attach_back_cross(_model)
	_animation_player = _find_animation_player(_model)
	if _animation_player == null:
		push_error("Hero GLB contains no AnimationPlayer. Export a rigged character with animations.")
		return

	_index_clips()
	_animation_player.animation_finished.connect(_on_animation_finished)
	if _clips.is_empty():
		push_error("Hero GLB has no recognized core clips. Required: idle, walk, run and wave.")
		return
	if not _clips.has("idle") or not _clips.has("walk") or not _clips.has("run") or not _clips.has("wave"):
		push_warning("Hero GLB is missing one or more core clips (idle, walk, run, wave). Review the asset before acceptance.")
	_play_action("idle")

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _attach_back_cross(node: Node) -> void:
	var skeleton := _find_skeleton(node)
	if skeleton == null:
		push_warning("Hero skeleton not found; the back emblem cannot be attached.")
		return
	var bone_index := skeleton.find_bone("Spine2")
	if bone_index < 0:
		bone_index = skeleton.find_bone("Spine1")
	if bone_index < 0:
		push_warning("Hero upper-spine bone not found; review the exported rig before accepting the emblem.")
		return

	var attachment := BoneAttachment3D.new()
	attachment.name = "BackCrossAttachment"
	attachment.bone_name = skeleton.get_bone_name(bone_index)
	skeleton.add_child(attachment)
	attachment.position = Vector3(0.0, 0.10, -0.14)

	var white_material := StandardMaterial3D.new()
	white_material.albedo_color = Color(0.96, 0.96, 0.93)
	white_material.roughness = 0.62

	var vertical := MeshInstance3D.new()
	vertical.name = "CrossVertical"
	var vertical_mesh := BoxMesh.new()
	vertical_mesh.size = Vector3(0.105, 0.31, 0.018)
	vertical.mesh = vertical_mesh
	vertical.material_override = white_material
	attachment.add_child(vertical)

	var horizontal := MeshInstance3D.new()
	horizontal.name = "CrossHorizontal"
	var horizontal_mesh := BoxMesh.new()
	horizontal_mesh.size = Vector3(0.27, 0.065, 0.022)
	horizontal.mesh = horizontal_mesh
	horizontal.position = Vector3(0.0, 0.045, -0.002)
	horizontal.material_override = white_material
	attachment.add_child(horizontal)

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
		elif normalized.contains("wave") and not _clips.has("wave"):
			_clips["wave"] = clip_name

func set_motion_state(planar_speed: float, grounded: bool, vertical_speed: float, running: bool) -> void:
	if _animation_player == null or _social_action_locked:
		return
	if not grounded:
		if vertical_speed > 0.15 and _clips.has("jump"):
			_play_action("jump")
		elif _clips.has("fall"):
			_play_action("fall")
		elif _clips.has("jump"):
			_play_action("jump")
		else:
			_play_action("idle")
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


## Plays an authored social animation without allowing locomotion to interrupt it.
## The movement state resumes automatically when the clip finishes.
func play_social_action(action_id: String = "wave") -> bool:
	if _animation_player == null or not _clips.has(action_id):
		return false
	if action_id != "wave":
		return false
	_social_action_locked = true
	_active_action = action_id
	var animation := _animation_player.get_animation(_clips[action_id])
	if animation != null:
		animation.loop_mode = Animation.LOOP_NONE
	_animation_player.play(_clips[action_id], animation_blend_seconds)
	return true

func _on_animation_finished(animation_name: StringName) -> void:
	if _social_action_locked and String(_clips.get("wave", "")) == String(animation_name):
		_social_action_locked = false
		_active_action = ""
