extends SceneTree

func _initialize() -> void:
	var packed := load("res://scenes/game_root.tscn") as PackedScene
	var hero_packed := load("res://scenes/hero.tscn") as PackedScene
	var mobile_packed := load("res://scenes/mobile_controls.tscn") as PackedScene
	if packed == null or hero_packed == null or mobile_packed == null:
		push_error("Clean game root or production hero scene could not be loaded.")
		quit(1)
		return

	var root := packed.instantiate()
	var hero := hero_packed.instantiate()
	var mobile := mobile_packed.instantiate()
	if not root is Node3D or not hero is CharacterBody3D or not mobile is CanvasLayer:
		push_error("Production root or hero scene has an invalid root type.")
		quit(1)
		return

	var hero_visual := hero.get_node_or_null("VisualRoot")
	var camera := hero.get_node_or_null("CameraRig/ShoulderPivot/SpringArm3D/Camera3D")
	var world_anchor := root.get_node_or_null("World/HeroAnchor")
	var district_anchor := root.get_node_or_null("World/WorldAnchor")
	var presentation_anchor := root.get_node_or_null("PresentationAnchor")
	if hero_visual == null or camera == null or world_anchor == null or district_anchor == null or presentation_anchor == null:
		push_error("Production hero rig or clean scene composition anchors are missing.")
		root.free()
		hero.free()
		mobile.free()
		quit(1)
		return

	if hero.find_child("MeshInstance3D", true, false) != null:
		push_error("Do not insert a primitive or placeholder hero mesh; attach the approved authored character asset.")
		root.free()
		hero.free()
		quit(1)
		return

	if root.find_child("PlayerController", true, false) != null or root.find_child("WorldBuilder", true, false) != null:
		push_error("Legacy prototype controller or world builder must not enter the clean project.")
		root.free()
		hero.free()
		quit(1)
		return

	var controller_script := load("res://scripts/hero_controller.gd")
	var joystick_script := load("res://scripts/mobile_joystick.gd")
	var camera_script := load("res://scripts/mobile_camera_pad.gd")
	if controller_script == null or joystick_script == null or camera_script == null:
		push_error("A production controller or mobile input script failed to load.")
		root.free()
		hero.free()
		mobile.free()
		quit(1)
		return

	print("GOOD AND EVIL | clean project, hero controller, shoulder camera, native touch scene, input scripts and no legacy prototype systems: PASS")
	root.free()
	hero.free()
	mobile.free()
	quit(0)
