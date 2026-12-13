extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_scene")

func _capture_scene() -> void:
	var packed := load("res://scenes/game_root.tscn") as PackedScene
	if packed == null:
		push_error("Could not load the production game root scene.")
		quit(1)
		return

	var scene := packed.instantiate()
	root.add_child(scene)
	current_scene = scene

	var hero := scene.find_child("Hero", true, false)
	if hero != null:
		var players := hero.find_children("*", "AnimationPlayer", true, false)
		for player_node in players:
			var animation_player := player_node as AnimationPlayer
			print("GOOD AND EVIL | hero animation node: %s" % animation_player.get_path())
			print("GOOD AND EVIL | imported animation clips: %s" % str(animation_player.get_animation_list()))
			print("GOOD AND EVIL | current animation: %s" % animation_player.current_animation)

	for _frame in range(120):
		await process_frame

	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Rendered viewport capture is empty.")
		quit(1)
		return

	var output_path := "/tmp/good-and-evil-godot-capture.png"
	var error := image.save_png(output_path)
	if error != OK:
		push_error("Could not save rendered viewport capture: %s" % error)
		quit(1)
		return

	print("GOOD AND EVIL | real-renderer viewport capture: %s (%dx%d)" % [output_path, image.get_width(), image.get_height()])
	quit()
