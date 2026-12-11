extends SceneTree

func _initialize() -> void:
	call_deferred("_run_landing_test")

func _run_landing_test() -> void:
	var packed := load("res://scenes/landing_page.tscn") as PackedScene
	assert(packed != null, "Landing page scene failed to load")
	var page := packed.instantiate()
	root.add_child(page)
	await process_frame
	assert(page is Control, "Landing page root must be a Control")
	assert(page.get_node_or_null("Background") != null or page.get_child_count() > 0, "Landing page shell was not constructed")
	var story_button := _find_button(page, "STORY MODE")
	assert(story_button != null, "Main menu is missing STORY MODE")
	assert(_find_button(page, "MULTIPLAYER") != null, "Main menu is missing MULTIPLAYER")
	assert(_find_button(page, "SETTINGS") != null, "Main menu is missing SETTINGS")
	story_button.pressed.emit()
	await process_frame
	assert(_find_button(page, "NEW GAME") != null, "Story Mode did not open its own menu")
	assert(_find_button(page, "CHAPTER SELECT") != null, "Story Mode is missing Chapter Select")
	assert(_find_button(page, "BACK TO MAIN MENU") != null, "Story Mode is missing a return path")
	print("PASS: landing page loads; Story Mode navigation and required menu actions are present")
	quit(0)

func _find_button(node: Node, label: String) -> Button:
	if node is Button:
		var text := (node as Button).text.split("     ·     ")[0]
		if text == label:
			return node as Button
	for child in node.get_children():
		var found := _find_button(child, label)
		if found != null:
			return found
	return null
