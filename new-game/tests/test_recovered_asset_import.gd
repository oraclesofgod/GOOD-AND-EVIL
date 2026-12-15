extends SceneTree

const HERO_DESKTOP := "res://assets/recovered_candidate/hero/good_and_evil_hero.glb"
const HERO_MOBILE := "res://assets/recovered_candidate/hero/good_and_evil_hero_mobile.glb"
const DISTRICT_DESKTOP := "res://assets/recovered_candidate/world/golden_hour_district/district.glb"
const DISTRICT_MOBILE := "res://assets/recovered_candidate/world/golden_hour_district/district_mobile.glb"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failed := false
	failed = not _inspect_hero(HERO_DESKTOP, "desktop") or failed
	failed = not _inspect_hero(HERO_MOBILE, "mobile") or failed
	failed = not _inspect_district(DISTRICT_DESKTOP, "desktop") or failed
	failed = not _inspect_district(DISTRICT_MOBILE, "mobile") or failed
	if failed:
		push_error("Recovered candidate asset import contract failed.")
		quit(1)
		return
	print("RECOVERED_ASSET_IMPORT_CONTRACT=PASS")
	print("APPROVAL_STATUS=REVIEW_ONLY_NOT_PRODUCTION_APPROVED")
	quit(0)

func _inspect_hero(path: String, variant: String) -> bool:
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_error("Hero candidate did not import as PackedScene: " + path)
		return false
	var instance := packed.instantiate()
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	var skeletons := instance.find_children("*", "Skeleton3D", true, false)
	var players := instance.find_children("*", "AnimationPlayer", true, false)
	var animations: Array[StringName] = []
	for player in players:
		for animation_name in player.get_animation_list():
			animations.append(animation_name)
	var required := ["Idle", "Walk", "Run", "Jump"]
	var missing: Array[String] = []
	for animation_name in required:
		if not animations.has(StringName(animation_name)):
			missing.append(animation_name)
	var valid := not meshes.is_empty() and not skeletons.is_empty() and not players.is_empty() and missing.is_empty()
	print("HERO_VARIANT=", variant, " MESHES=", meshes.size(), " SKELETONS=", skeletons.size(), " ANIMATION_PLAYERS=", players.size(), " CLIPS=", animations.size(), " REQUIRED_MISSING=", missing)
	instance.free()
	if not valid:
		push_error("Hero candidate failed rig/animation checks: " + path)
	return valid

func _inspect_district(path: String, variant: String) -> bool:
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_error("District candidate did not import as PackedScene: " + path)
		return false
	var instance := packed.instantiate()
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	var valid := meshes.size() >= 500
	print("DISTRICT_VARIANT=", variant, " MESH_INSTANCES=", meshes.size(), " STATUS=", "PASS" if valid else "FAIL")
	instance.free()
	if not valid:
		push_error("District candidate mesh inventory is unexpectedly incomplete: " + path)
	return valid
