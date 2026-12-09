extends Node3D
class_name GoodAndEvilHeroVisual

## Loads the rigged production GLB and drives its imported locomotion clips.
## Android/iOS use a separately generated low-detail model; desktop keeps the
## high-detail model. No fallback capsule or generic visible mesh is created.

@export_file("*.glb") var model_path: String = "res://assets/hero/good_and_evil_hero.glb"
@export_file("*.glb") var mobile_model_path: String = "res://assets/hero/good_and_evil_hero_mobile.glb"
@export_range(0.0, 1.0) var animation_blend_seconds: float = 0.18
@export_range(1.4, 2.2, 0.01) var target_character_height_m: float = 1.82

var _model: Node3D
var _animation_player: AnimationPlayer
var _clips: Dictionary = {}
var _active_action: String = ""
var _social_action_locked: bool = false
var _was_grounded: bool = true

func _ready() -> void:
	if OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web"):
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
	_align_model_feet_to_origin()
	_animation_player = _find_animation_player(_model)
	if _animation_player == null:
		push_error("Hero GLB contains no AnimationPlayer. Export a rigged character with animations.")
		return
	_index_clips()
	_configure_locomotion_loops()
	_animation_player.stop()
	_animation_player.animation_finished.connect(_on_animation_finished)
	if _clips.is_empty():
		push_error("Hero GLB has no recognized core clips. Required: idle, walk, run and wave.")
		return
	if not _clips.has("idle") or not _clips.has("walk") or not _clips.has("run") or not _clips.has("wave"):
		push_warning("Hero GLB is missing one or more core clips (idle, walk, run, wave). Review the asset before acceptance.")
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
		if normalized == "idle" and not _clips.has("idle"):
			_clips["idle"] = clip_name
		elif normalized.contains("crouch") and normalized.contains("idle") and not _clips.has("crouch_idle"):
			_clips["crouch_idle"] = clip_name
		elif normalized.contains("idle") and not _clips.has("idle"):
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
		elif (normalized.contains("greet") or normalized.contains("hello")) and not _clips.has("greet"):
			_clips["greet"] = clip_name
		elif normalized.contains("point") and not _clips.has("point"):
			_clips["point"] = clip_name
		elif normalized.contains("nod") and not _clips.has("nod"):
			_clips["nod"] = clip_name
		elif (normalized.contains("celebrat") or normalized.contains("victory")) and not _clips.has("celebrate"):
			_clips["celebrate"] = clip_name
		elif normalized.contains("clap") and not _clips.has("clap"):
			_clips["clap"] = clip_name
		elif normalized.contains("pickup") and not _clips.has("pickup"):
			_clips["pickup"] = clip_name
		elif normalized.contains("sit") and not _clips.has("sit"):
			_clips["sit"] = clip_name

func _configure_locomotion_loops() -> void:
	# Imported glTF clips do not reliably carry loop intent. Without explicit
	# looping, an idle/walk/run clip can stop on its final pose and leave the
	# character frozen in a bent or crouched posture.
	for action in ["idle", "crouch_idle", "walk", "run", "fall"]:
		if not _clips.has(action):
			continue
		var animation := _animation_player.get_animation(_clips[action])
		if animation != null:
			animation.loop_mode = Animation.LOOP_LINEAR
	if _clips.has("jump"):
		var jump_animation := _animation_player.get_animation(_clips["jump"])
		if jump_animation != null:
			jump_animation.loop_mode = Animation.LOOP_NONE


func set_motion_state(planar_speed: float, grounded: bool, vertical_speed: float, running: bool) -> void:
	if _animation_player == null or _social_action_locked:
		return
	if not grounded:
		_was_grounded = false
		if vertical_speed > 0.15 and _clips.has("jump"):
			_play_action("jump")
		elif _clips.has("fall"):
			_play_action("fall")
		elif _clips.has("jump"):
			_play_action("jump")
		else:
			_play_action("idle")
		_animation_player.speed_scale = 1.0
		return
	if not _was_grounded and _clips.has("land"):
		_was_grounded = true
		var landing := _animation_player.get_animation(_clips["land"])
		if landing != null:
			landing.loop_mode = Animation.LOOP_NONE
		_animation_player.speed_scale = 1.0
		_play_action("land")
		return
	_was_grounded = true
	if planar_speed < 0.15:
		_animation_player.speed_scale = 1.0
		_play_action("idle")
	elif running:
		_animation_player.speed_scale = clampf(planar_speed / 5.5, 0.82, 1.28)
		_play_action("run")
	else:
		_animation_player.speed_scale = clampf(planar_speed / 2.35, 0.82, 1.28)
		_play_action("walk")

func _play_action(action: String) -> void:
	if not _clips.has(action) or _active_action == action:
		return
	_active_action = action
	_animation_player.play(_clips[action], animation_blend_seconds)

func play_social_action(action_id: String = "wave") -> bool:
	if _animation_player == null or not _clips.has(action_id):
		return false
	var supported_actions := ["wave", "greet", "point", "nod", "celebrate", "clap", "pickup", "sit"]
	if not supported_actions.has(action_id):
		return false
	_social_action_locked = true
	_active_action = action_id
	var animation := _animation_player.get_animation(_clips[action_id])
	if animation != null:
		animation.loop_mode = Animation.LOOP_NONE
	_animation_player.play(_clips[action_id], animation_blend_seconds)
	return true

func _on_animation_finished(animation_name: StringName) -> void:
	if _social_action_locked and String(_clips.get(_active_action, "")) == String(animation_name):
		_social_action_locked = false
		_active_action = ""
	elif _active_action == "land" and String(_clips.get("land", "")) == String(animation_name):
		_active_action = ""

func _align_model_feet_to_origin() -> void:
	# The generator exports its character at a variable world scale. The
	# gameplay capsule is 1.82 m tall, so align the imported visual to that
	# physical height instead of allowing a ~2.9 m mesh to tower through it.
	var vertical_bounds := _model_vertical_bounds()
	if is_finite(vertical_bounds.x) and is_finite(vertical_bounds.y):
		var source_height := vertical_bounds.y - vertical_bounds.x
		if source_height > 0.01:
			var uniform_scale := target_character_height_m / source_height
			_model.scale *= Vector3.ONE * uniform_scale

	# Recalculate after scaling, then place the lowest shoe/foot vertex at y=0.
	vertical_bounds = _model_vertical_bounds()
	if is_finite(vertical_bounds.x):
		_model.position.y -= vertical_bounds.x

func _model_vertical_bounds() -> Vector2:
	var lowest_y := INF
	var highest_y := -INF
	var meshes := _model.find_children("*", "MeshInstance3D", true, false)
	for item in meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var bounds := mesh_instance.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for y in [bounds.position.y, bounds.end.y]:
				for z in [bounds.position.z, bounds.end.z]:
					var point_in_visual_space := to_local(mesh_instance.to_global(Vector3(x, y, z)))
					lowest_y = minf(lowest_y, point_in_visual_space.y)
					highest_y = maxf(highest_y, point_in_visual_space.y)
	return Vector2(lowest_y, highest_y)
