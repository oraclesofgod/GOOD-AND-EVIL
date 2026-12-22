extends SceneTree

const HERO_PATHS := [
	"res://assets/recovered_candidate/hero/good_and_evil_hero.glb",
	"res://assets/recovered_candidate/hero/good_and_evil_hero_mobile.glb"
]
const DISTRICT_PATHS := [
	"res://assets/recovered_candidate/world/golden_hour_district/district.glb",
	"res://assets/recovered_candidate/world/golden_hour_district/district_mobile.glb"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for path in HERO_PATHS:
		if not await _inspect_hero(path):
			quit(1)
			return
	for path in DISTRICT_PATHS:
		if not await _inspect_district(path):
			quit(1)
			return
	print("PASS: all recovered hero and district desktop/mobile GLBs import from the clean project review package.")
	quit(0)

func _inspect_hero(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return _fail("Recovered hero asset is missing: " + path)
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		return _fail("Recovered hero GLB did not import as PackedScene: " + path)
	var instance := packed.instantiate()
	if instance == null:
		return _fail("Recovered hero GLB could not instantiate: " + path)
	root.add_child(instance)
	await process_frame
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	var skeletons := instance.find_children("*", "Skeleton3D", true, false)
	var animation_players := instance.find_children("*", "AnimationPlayer", true, false)
	var clips: Array[String] = []
	for node in animation_players:
		for clip in (node as AnimationPlayer).get_animation_list():
			clips.append(String(clip).to_lower())
	var valid := not meshes.is_empty() and not skeletons.is_empty() and not clips.is_empty()
	instance.queue_free()
	await process_frame
	if not valid:
		return _fail("Hero candidate is missing mesh, skeleton or animation data: " + path)
	print("HERO CANDIDATE: %s | meshes=%d skeletons=%d animation_players=%d clips=%d" % [path, meshes.size(), skeletons.size(), animation_players.size(), clips.size()])
	return true

func _inspect_district(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return _fail("Recovered district asset is missing: " + path)
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		return _fail("Recovered district GLB did not import as PackedScene: " + path)
	var instance := packed.instantiate()
	if instance == null:
		return _fail("Recovered district GLB could not instantiate: " + path)
	root.add_child(instance)
	await process_frame
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	var valid := meshes.size() >= 1000
	instance.queue_free()
	await process_frame
	if not valid:
		return _fail("District candidate has fewer than 1,000 mesh-bearing nodes: %s (%d)" % [path, meshes.size()])
	print("DISTRICT CANDIDATE: %s | mesh_nodes=%d" % [path, meshes.size()])
	return true

func _fail(message: String) -> bool:
	push_error("RECOVERED ASSET IMPORT FAILURE: " + message)
	return false
