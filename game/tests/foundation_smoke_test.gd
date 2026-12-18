extends SceneTree

## Candidate-project import test.
## Visual hero/district assets remain gated pending review and licence approval.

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
	"res://scripts/foundation/world_event_bus.gd",
	"res://scripts/foundation/world_clock.gd",
	"res://scripts/foundation/location_registry.gd",
	"res://scripts/foundation/npc_registry.gd",
	"res://scripts/world_door.gd",
	"res://scripts/vehicle_controller.gd",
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

	# Autoloads are children of the SceneTree root, not Engine singletons.
	for service_name in ["GoodAndEvilWorldEventBus", "WorldClock", "LocationRegistry", "NPCRegistry"]:
		if root.get_node_or_null(service_name) == null:
			errors.append("Missing foundation autoload: %s" % service_name)

	var npc := Node3D.new()
	npc.name = "SmokeTestNPC"
	root.add_child(npc)
	var npc_registry := root.get_node("NPCRegistry")
	if not npc_registry.register_npc(&"smoke_test_npc", npc):
		errors.append("NPC registry rejected a valid NPC")
	if npc_registry.get_npc(&"smoke_test_npc") != npc:
		errors.append("NPC registry did not return the registered NPC")
	npc_registry.unregister_npc(&"smoke_test_npc")
	if npc_registry.get_npc(&"smoke_test_npc") != null:
		errors.append("NPC registry did not unregister the NPC")
	npc.queue_free()

	var world_clock := root.get_node("WorldClock")
	var clock_hour: float = world_clock.hour
	var clock_day: int = world_clock.day
	world_clock.advance_hours(0.25)
	if absf(world_clock.hour - fposmod(clock_hour + 0.25, 24.0)) > 0.01:
		errors.append("World clock failed to advance")
	world_clock.hour = clock_hour
	world_clock.day = clock_day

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

	print("GOOD AND EVIL | candidate scene and script import: PASS")
	print("Visual hero/district assets remain blocked and are not falsely tested as approved.")
	quit(0)
