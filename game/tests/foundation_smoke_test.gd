extends SceneTree

## Candidate-project import test.
## This test verifies that the authored project scenes and production scripts
## parse and load. District geometry and collision are covered by a separate runtime test.

const REQUIRED_SCENES := [
	"res://scenes/landing_page.tscn",
	"res://scenes/game_root.tscn",
	"res://scenes/hero.tscn",
	"res://scenes/world.tscn",
	"res://scenes/mobile_controls.tscn",
	"res://scenes/npc.tscn",
]

const REQUIRED_SCRIPTS := [
	"res://scripts/landing_page.gd",
	"res://scripts/game_root.gd",
	"res://scripts/hero_controller.gd",
	"res://scripts/npc_controller.gd",
	"res://scripts/hero_visual.gd",
	"res://scripts/interaction_prompt.gd",
	"res://scripts/mission_director.gd",
	"res://scripts/mobile_camera_pad.gd",
	"res://scripts/mobile_controls.gd",
	"res://scripts/mobile_joystick.gd",
	"res://scripts/objective_hud.gd",
	"res://scripts/save_service.gd",
	"res://scripts/resource_update_manager.gd",
	"res://scripts/world_checkpoint.gd",
	"res://scripts/world_collectible.gd",
	"res://scripts/world_interactable.gd",
	"res://scripts/world_runtime.gd",
	"res://scripts/world_door.gd",
	"res://scripts/vehicle_controller.gd",
]

func _initialize() -> void:
	call_deferred("_run_test")

func _measure_visual_vertical_bounds(visual_root: Node3D) -> Vector2:
	var lowest_y := INF
	var highest_y := -INF
	for item in visual_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var bounds := mesh_instance.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for y in [bounds.position.y, bounds.end.y]:
				for z in [bounds.position.z, bounds.end.z]:
					var point := visual_root.to_local(mesh_instance.to_global(Vector3(x, y, z)))
					lowest_y = minf(lowest_y, point.y)
					highest_y = maxf(highest_y, point.y)
	return Vector2(lowest_y, highest_y)

func _run_test() -> void:
	var errors: Array[String] = []

	# The installed app must enter through the title/menu scene before gameplay.
	if str(ProjectSettings.get_setting("application/run/main_scene")) != "res://scenes/landing_page.tscn":
		errors.append("Application main scene does not point to the GOOD AND EVIL landing page")

	# The resource-pack updater is the single supported in-app update path.
	if not ProjectSettings.has_setting("autoload/ResourceUpdateManager"):
		errors.append("ResourceUpdateManager autoload is not registered")
	elif str(ProjectSettings.get_setting("autoload/ResourceUpdateManager")) != "*res://scripts/resource_update_manager.gd":
		errors.append("ResourceUpdateManager autoload points to an unexpected script")

	for scene_path in REQUIRED_SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			errors.append("Could not load scene: %s" % scene_path)

	for script_path in REQUIRED_SCRIPTS:
		var script := load(script_path) as Script
		if script == null:
			errors.append("Could not parse/load script: %s" % script_path)

	# Camera-relative movement must remain consistent through a full camera orbit.
	var forward_zero := GoodAndEvilHeroController.camera_relative_direction(Vector2(0.0, -1.0), 0.0)
	var right_zero := GoodAndEvilHeroController.camera_relative_direction(Vector2(1.0, 0.0), 0.0)
	var forward_quarter := GoodAndEvilHeroController.camera_relative_direction(Vector2(0.0, -1.0), PI * 0.5)
	var forward_half := GoodAndEvilHeroController.camera_relative_direction(Vector2(0.0, -1.0), PI)
	var forward_negative_quarter := GoodAndEvilHeroController.camera_relative_direction(Vector2(0.0, -1.0), -PI * 0.5)
	if not forward_zero.is_equal_approx(Vector3(0.0, 0.0, -1.0)):
		errors.append("Camera-relative forward at 0 degrees is incorrect")
	if not right_zero.is_equal_approx(Vector3(1.0, 0.0, 0.0)):
		errors.append("Camera-relative right at 0 degrees is incorrect")
	if not forward_quarter.is_equal_approx(Vector3(-1.0, 0.0, 0.0)):
		errors.append("Camera-relative forward at 90 degrees is inverted")
	if not forward_half.is_equal_approx(Vector3(0.0, 0.0, 1.0)):
		errors.append("Camera-relative forward at 180 degrees is incorrect")
	if not forward_negative_quarter.is_equal_approx(Vector3(1.0, 0.0, 0.0)):
		errors.append("Camera-relative forward at -90 degrees is incorrect")
	var diagonal := GoodAndEvilHeroController.camera_relative_direction(Vector2(1.0, -1.0), PI * 0.5)
	if not is_equal_approx(diagonal.length(), 1.0):
		errors.append("Camera-relative diagonal movement is not normalized")

	# The camera spring arm must collide with the world, but never with the player capsule.
	var hero_scene := load("res://scenes/hero.tscn") as PackedScene
	if hero_scene != null:
		var hero := hero_scene.instantiate() as CharacterBody3D
		if hero != null:
			root.add_child(hero)
			await process_frame
			if hero.collision_layer != 2 or hero.collision_mask != 5:
				errors.append("Hero collision layers do not separate world, player and NPC collision")
			var spring_arm := hero.get_node_or_null("CameraRig/ShoulderPivot/SpringArm3D") as SpringArm3D
			if spring_arm == null or spring_arm.collision_mask != 1:
				errors.append("Camera spring arm is not configured to collide with world geometry only")
			var visual_root := hero.get_node_or_null("VisualRoot") as Node3D
			if visual_root == null or visual_root.get_child_count() == 0:
				errors.append("Production protagonist GLB did not load into VisualRoot")
			else:
				var visual_bounds := _measure_visual_vertical_bounds(visual_root)
				var visual_height := visual_bounds.y - visual_bounds.x
				if absf(visual_height - 1.82) > 0.03:
					errors.append("Protagonist visual height %.3f m does not match 1.82 m gameplay capsule" % visual_height)
				if absf(visual_bounds.x) > 0.03:
					errors.append("Protagonist feet are not grounded at visual origin (min y %.3f m)" % visual_bounds.x)
			var npc_scene := load("res://scenes/npc.tscn") as PackedScene
			var npc := npc_scene.instantiate() as CharacterBody3D if npc_scene != null else null
			if npc == null or npc.collision_layer != 4 or npc.collision_mask != 5:
				errors.append("NPC collision layers do not support world and player collision")
			if npc != null:
				npc.free()
			hero.free()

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

	print("GOOD AND EVIL | candidate scene and script import: PASS")
	print("Hero and district assets are present; visual and physical-device acceptance remain pending.")
	quit(0)
