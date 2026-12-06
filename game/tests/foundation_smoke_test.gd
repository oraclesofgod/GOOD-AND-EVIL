extends SceneTree

## Candidate-project import test.
## This test deliberately does not require a hero or district asset to exist:
## those assets are currently blocked pending visual and licence approval.
## The test verifies that authored project scenes and scripts parse/load.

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
]

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var errors: Array[String] = []

	for scene_path in REQUIRED_SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			errors.append("Could not load scene: %s" % scene_path)

	for script_path in REQUIRED_SCRIPTS:
		var script := load(script_path) as Script
		if script == null:
			errors.append("Could not parse/load script: %s" % script_path)

	if errors.size() > 0:
		for error in errors:
			push_error(error)
		quit(1)
		return

	print("GOOD AND EVIL | candidate scene and script import: PASS")
	print("Visual hero/district assets remain blocked and are not falsely tested as approved.")
	quit(0)
