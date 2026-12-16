extends SceneTree

## Validates the actual first-production hero and Golden Hour District GLBs.
## This is a structural/import gate, not visual-quality or licensing approval.

const HERO_PATHS := [
	"res://assets/hero/good_and_evil_hero.glb",
	"res://assets/hero/good_and_evil_hero_mobile.glb",
]
const DISTRICT_PATHS := [
	"res://assets/world/golden_hour_district/district.glb",
	"res://assets/world/golden_hour_district/district_mobile.glb",
]

func _collect(node: Node, class_name: String, output: Array[Node]) -> void:
	if node.is_class(class_name):
		output.append(node)
	for child in node.get_children():
		_collect(child, class_name, output)

func _validate_model(path: String, is_hero: bool, errors: Array[String]) -> void:
	if not ResourceLoader.exists(path):
		errors.append("Missing production asset: %s" % path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		errors.append("Asset did not import as PackedScene: %s" % path)
		return
	var instance := packed.instantiate()
	if not instance is Node3D:
		errors.append("Asset root is not Node3D: %s" % path)
		instance.free()
		return

	var meshes: Array[Node] = []
	_collect(instance, "MeshInstance3D", meshes)
	if meshes.is_empty():
		errors.append("Asset contains no MeshInstance3D: %s" % path)

	if is_hero:
		var skeletons: Array[Node] = []
		var players: Array[Node] = []
		_collect(instance, "Skeleton3D", skeletons)
		_collect(instance, "AnimationPlayer", players)
		if skeletons.is_empty():
			errors.append("Hero has no Skeleton3D: %s" % path)
		if players.is_empty():
			errors.append("Hero has no AnimationPlayer: %s" % path)
		else:
			var player := players[0] as AnimationPlayer
			var clips: Array[String] = []
			for clip in player.get_animation_list():
				clips.append(String(clip))
			print("GOOD AND EVIL | %s animation clips: %s" % [path, str(clips)])
			var normalized: Array[String] = []
			for clip in clips:
				normalized.append(clip.to_lower().replace("-", "_").replace(" ", "_"))
			for required in ["idle", "walk", "run", "wave"]:
				var found := false
				for clip_name in normalized:
					if clip_name.contains(required) and (required != "idle" or not clip_name.contains("crouch")):
						found = true
						break
				if not found:
					errors.append("Hero lacks a suitable '%s' animation: %s" % [required, path])

	print("GOOD AND EVIL | %s | meshes=%d | structural import PASS" % [path, meshes.size()])
	instance.free()

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var errors: Array[String] = []
	for path in HERO_PATHS:
		_validate_model(path, true, errors)
	for path in DISTRICT_PATHS:
		_validate_model(path, false, errors)
	if not errors.is_empty():
		for message in errors:
			push_error(message)
		quit(1)
		return
	print("GOOD AND EVIL | first-production hero and district asset validation: PASS")
	print("Visual quality, platform performance and final asset approval remain separate gates.")
	quit(0)
