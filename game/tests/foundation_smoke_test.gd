extends SceneTree

## Candidate-project import test.
## This test deliberately does not require a hero or district asset to exist:
## those assets are currently blocked pending visual and licence approval.
## The test verifies that authored project scenes and scripts parse/load.


const HERO_ASSETS := [
	"res://assets/hero/good_and_evil_hero.glb",
	"res://assets/hero/good_and_evil_hero_mobile.glb",
]
const DISTRICT_ASSETS := [
	"res://assets/world/golden_hour_district/district.glb",
	"res://assets/world/golden_hour_district/district_mobile.glb",
]

func _find_nodes_of_type(node: Node, type_name: String) -> Array[Node]:
	var found: Array[Node] = []
	if node.is_class(type_name):
		found.append(node)
	for child in node.get_children():
		found.append_array(_find_nodes_of_type(child, type_name))
	return found

func _validate_candidate_asset(path: String, require_rig: bool, errors: Array[String]) -> void:
	if not ResourceLoader.exists(path):
		errors.append("Candidate asset is missing: %s" % path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		errors.append("Candidate GLB did not import as PackedScene: %s" % path)
		return
	var instance := packed.instantiate()
	if instance == null or not instance is Node3D:
		errors.append("Candidate GLB root is not a Node3D: %s" % path)
		return
	var meshes := _find_nodes_of_type(instance, "MeshInstance3D")
	if meshes.is_empty():
		errors.append("Candidate GLB contains no MeshInstance3D: %s" % path)
	if require_rig:
		var skeletons := _find_nodes_of_type(instance, "Skeleton3D")
		var players := _find_nodes_of_type(instance, "AnimationPlayer")
		if skeletons.is_empty():
			errors.append("Hero candidate has no Skeleton3D: %s" % path)
		if players.is_empty():
			errors.append("Hero candidate has no AnimationPlayer: %s" % path)
		else:
			var player := players[0] as AnimationPlayer
			var names := PackedStringArray()
			for clip in player.get_animation_list():
				names.append(String(clip).to_lower().replace("-", "_").replace(" ", "_"))
			for required_clip in ["idle", "walk", "run", "wave"]:
				var found_clip := false
				for clip_name in names:
					if clip_name.contains(required_clip):
						found_clip = true
						break
				if not found_clip:
					errors.append("Hero candidate lacks required '%s' animation: %s" % [required_clip, path])
		instance.free()
	else:
		instance.free()

const REQUIRED_SCENES := [
	"res://scenes/game_root.tscn",
	"res://scenes/hero.tscn",
	"res://scenes/world.tscn",
	"res://scenes/mobile_controls.tscn",
]

const REQUIRED_SCRIPTS := [
	"res://scripts/game_root.gd",
	"res://scripts/hero_controller.gd",
	"res://scripts/hero_visual.gd",
	"res://scripts/interaction_prompt.gd",
	"res://scripts/mission_director.gd",
	"res://scripts/mobile_camera_pad.gd",
	"res://scripts/mobile_controls.gd",
	"res://scripts/mobile_joystick.gd",
	"res://scripts/objective_hud.gd",
	"res://scripts/save_service.gd",
	"res://scripts/world_checkpoint.gd",
	"res://scripts/world_collectible.gd",
	"res://scripts/world_interactable.gd",
	"res://scripts/world_runtime.gd",
	"res://scripts/world_door.gd",
	"res://scripts/vehicle_controller.gd",
]

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var errors: Array[String] = []

	for asset_path in HERO_ASSETS:
		_validate_candidate_asset(asset_path, true, errors)
	for asset_path in DISTRICT_ASSETS:
		_validate_candidate_asset(asset_path, false, errors)

	for scene_path in REQUIRED_SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			errors.append("Could not load scene: %s" % scene_path)

	for script_path in REQUIRED_SCRIPTS:
		var script := load(script_path) as Script
		if script == null:
			errors.append("Could not parse/load script: %s" % script_path)

	# Verify lockable door interaction exposes correct state and refuses locked use.
	var door := Node3D.new()
	door.set_script(load("res://scripts/world_door.gd"))
	var hinge := Node3D.new()
	hinge.name = "Hinge"
	door.add_child(hinge)
	door.set("persistent_lock_flag", "smoke_test_door_lock")
	root.add_child(door)
	await process_frame
	door.call("set_locked", false)
	if String(door.call("get_interaction_label")) != "Open door":
		errors.append("Unlocked door did not expose its open action")
	door.call("set_locked", true)
	if String(door.call("get_interaction_label")) != "Locked":
		errors.append("Locked door did not expose locked state")
	var actor := Node3D.new()
	root.add_child(actor)
	if bool(door.call("interact", actor)):
		errors.append("Locked door accepted an interaction")
	door.call("set_locked", false)
	if not bool(door.call("interact", actor)):
		errors.append("Unlocked door refused to open")
	if String(door.call("get_interaction_label")) != "Close door":
		errors.append("Door did not transition to open state")
	door.call("set_locked", false)
	door.queue_free()
	actor.queue_free()

	# Verify durable story state: first decision wins, flags can change independently.
	var decision_id := "smoke_test_first_choice"
	var existing_choice := GoodAndEvilSaveService.story_decision(decision_id)
	if existing_choice.is_empty():
		if not GoodAndEvilSaveService.record_story_decision(decision_id, "show_mercy"):
			errors.append("Could not persist a new story decision")
	elif existing_choice != "show_mercy":
		errors.append("Persisted story decision changed unexpectedly: %s" % existing_choice)
	if GoodAndEvilSaveService.story_decision(decision_id) != "show_mercy":
		errors.append("Story decision could not be read back")
	if GoodAndEvilSaveService.record_story_decision(decision_id, "seek_revenge"):
		errors.append("Story decision was overwritten; first choice must remain immutable")
	GoodAndEvilSaveService.set_story_flag("smoke_test_world_state", true)
	if not GoodAndEvilSaveService.story_flag("smoke_test_world_state"):
		errors.append("Story consequence flag could not be enabled")
	GoodAndEvilSaveService.set_story_flag("smoke_test_world_state", false)
	if GoodAndEvilSaveService.story_flag("smoke_test_world_state"):
		errors.append("Story consequence flag could not be reversed")

	if errors.size() > 0:
		for error in errors:
			push_error(error)
		quit(1)
		return

	print("GOOD AND EVIL | scene/script and candidate GLB structural import: PASS")
	print("Asset visual quality, licensing acceptance and Android profiling remain separate approval gates.")
	quit(0)
