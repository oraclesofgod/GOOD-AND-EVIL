extends SceneTree

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var packed := load("res://scenes/game_root.tscn") as PackedScene
	var hero_packed := load("res://scenes/hero.tscn") as PackedScene
	var mobile_packed := load("res://scenes/mobile_controls.tscn") as PackedScene
	if packed == null or hero_packed == null or mobile_packed == null:
		push_error("A clean production scene failed to load.")
		quit(1)
		return

	var root := packed.instantiate() as Node3D
	if root == null:
		push_error("Production root is not a Node3D.")
		quit(1)
		return
	get_root().add_child(root)
	await process_frame

	var world_instance := root.get_node_or_null("World/WorldAnchor/World") as GoodAndEvilDistrictRuntime
	var hero := root.get_node_or_null("World/HeroAnchor/Hero") as GoodAndEvilHeroController
	var mobile := root.get_node_or_null("PresentationAnchor/Presentation") as GoodAndEvilMobileControls
	var camera := root.get_node_or_null("World/HeroAnchor/Hero/CameraRig/ShoulderPivot/SpringArm3D/Camera3D")
	var touch_layer := mobile.get_node_or_null("TouchLayer") if mobile != null else null
	if world_instance == null or hero == null or camera == null or mobile == null or touch_layer == null:
		push_error("Foundation init diagnostics | world_runtime=%s hero=%s camera=%s mobile=%s touch_layer=%s mobile_hero=%s" % [world_instance != null, hero != null, camera != null, mobile != null, touch_layer != null, mobile._hero != null if mobile != null else false])
		root.queue_free()
		await process_frame
		quit(1)
		return

	var hero_visual := hero.get_node_or_null("VisualRoot") as GoodAndEvilHeroVisual
	if hero_visual == null or hero_visual.model_path != "res://assets/hero/good_and_evil_hero.glb":
		push_error("The hero scene is not wired to the approved GLB asset intake path.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	var desktop_model := load("res://assets/hero/good_and_evil_hero.glb") as PackedScene
	var mobile_model := load("res://assets/hero/good_and_evil_hero_mobile.glb") as PackedScene
	var imported_skeleton := _find_skeleton(hero_visual)
	var imported_player := _find_animation_player(hero_visual)
	if desktop_model == null or mobile_model == null or imported_skeleton == null or imported_player == null:
		push_error("Generated desktop/mobile hero GLBs did not import with a rig and animation player.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	if not hero_visual._clips.has("idle") or not hero_visual._clips.has("walk") or not hero_visual._clips.has("run") or not hero_visual._clips.has("jump"):
		push_error("Generated hero is missing a required gameplay animation.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	if hero_visual.find_child("BackCrossAttachment", true, false) == null:
		push_error("The hero's back emblem did not attach to the rig.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	if touch_layer.get_node_or_null("MovementJoystick") == null or touch_layer.get_node_or_null("CameraLookArea") == null or touch_layer.get_node_or_null("RUN") == null or touch_layer.get_node_or_null("JUMP") == null:
		push_error("A required mobile control is missing.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	mobile._on_move_vector(Vector2(0.0, -1.0))
	hero.set_mobile_run(true)
	hero.request_mobile_jump()
	hero.add_mobile_camera_delta(Vector2(12.0, -6.0))
	if hero.move_input != Vector2(0.0, -1.0):
		push_error("An upward mobile joystick drag must map to forward movement.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	if not hero.is_running or not hero.mobile_jump_requested or hero.camera_look_delta != Vector2(12.0, -6.0):
		push_error("Mobile run, jump or camera commands are not reaching the hero controller.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	if root.find_child("PlayerController", true, false) != null or root.find_child("WorldBuilder", true, false) != null:
		push_error("Legacy prototype controller or world builder entered the clean runtime.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	var prompt := root.get_node_or_null("InteractionPrompt") as GoodAndEvilInteractionPrompt
	var director := root.get_node_or_null("MissionDirector") as GoodAndEvilMissionDirector
	var hud := root.get_node_or_null("ObjectiveHUD") as GoodAndEvilObjectiveHUD
	if director == null or hud == null or prompt == null:
		push_error("Mission director or objective HUD failed to initialize.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	if not director.mission_active or String(director.active_mission.get("title","")) != "FIRST LIGHT":
		push_error("The first district mission did not start.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	world_instance._on_landmark_body_entered(hero)
	if director.mission_active or GoodAndEvilSaveService.checkpoint() != "church_landmark":
		push_error("The church landmark mission or checkpoint did not complete.")
		root.queue_free()
		await process_frame
		quit(1)
		return
	if GoodAndEvilSaveService.depths() < 25:
		push_error("The first mission reward was not recorded.")
		root.queue_free()
		await process_frame
		quit(1)
		return

	print("GOOD AND EVIL | foundation runtime: hero, shoulder camera, mobile touch controls, rig, animations, emblem and mission HUD PASS")
	root.queue_free()
	await process_frame
	quit(0)
