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
	var labels: Array[String] = []
	_collect_button_labels(page, labels)
	assert(labels.has("STORY MODE"), "Main menu is missing STORY MODE")
	assert(labels.has("MULTIPLAYER"), "Main menu is missing MULTIPLAYER")
	assert(labels.has("SETTINGS"), "Main menu is missing SETTINGS")
	page.call("_show_story")
	await process_frame
	labels.clear()
	_collect_button_labels(page, labels)
	assert(labels.has("CONTINUE JOURNEY"), "Story menu is missing CONTINUE JOURNEY")
	assert(labels.has("NEW GAME"), "Story menu is missing NEW GAME")
	assert(labels.has("CHAPTER SELECT"), "Story menu is missing CHAPTER SELECT")
	page.queue_free()
	await process_frame
	print("PASS: title screen and story menu load with expected navigation actions")
	quit(0)

func _collect_button_labels(node: Node, labels: Array[String]) -> void:
	if node is Button:
		labels.append((node as Button).text.split("    ·    ")[0])
	for child in node.get_children():
		_collect_button_labels(child, labels)
