extends SceneTree

func _initialize() -> void:
	var packed := load("res://scenes/game_root.tscn") as PackedScene
	if packed == null:
		push_error("Clean game root scene could not be loaded.")
		quit(1)
		return

	var root := packed.instantiate()
	if not root is Node3D:
		push_error("Game root must be a Node3D composition root.")
		quit(1)
		return

	var world_anchor := root.get_node_or_null("World/HeroAnchor")
	var district_anchor := root.get_node_or_null("World/WorldAnchor")
	var presentation_anchor := root.get_node_or_null("PresentationAnchor")
	if world_anchor == null or district_anchor == null or presentation_anchor == null:
		push_error("Clean scene composition anchors are missing.")
		root.free()
		quit(1)
		return

	if root.find_child("PlayerController", true, false) != null:
		push_error("Legacy prototype player controller must not enter the clean project.")
		root.free()
		quit(1)
		return

	if root.find_child("WorldBuilder", true, false) != null:
		push_error("Legacy procedural world builder must not enter the clean project.")
		root.free()
		quit(1)
		return

	print("GOOD AND EVIL | clean production project loads; authored-scene boundaries present; no legacy prototype controller or world builder: PASS")
	root.free()
	quit(0)
