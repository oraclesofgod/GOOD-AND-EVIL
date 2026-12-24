extends SceneTree

const Router = preload("res://scripts/input/input_intent_router.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var router := Router.new()
	root.add_child(router)
	await process_frame
	router.set_touch_move_vector(Vector2(0.0, -1.0))
	if not _expect(router.get_move_vector().is_equal_approx(Vector2(0.0, -1.0)), "Touch movement must reach the shared input router."):
		_finish(router)
		return
	router.set_touch_action("jump", true)
	if not _expect(router.is_action_pressed("jump"), "A held touch action must be active."):
		_finish(router)
		return
	if not _expect(router.consume_action_just_pressed("jump"), "A new touch press must create one consumable press edge."):
		_finish(router)
		return
	if not _expect(not router.consume_action_just_pressed("jump"), "A consumed touch press edge must not repeat."):
		_finish(router)
		return
	router.set_touch_action("jump", false)
	router.set_touch_action("interact", true)
	router.clear_touch_state()
	if not _expect(router.get_move_vector().is_zero_approx(), "Focus-loss reset must clear touch movement."):
		_finish(router)
		return
	if not _expect(not router.is_action_pressed("interact"), "Focus-loss reset must release held touch actions."):
		_finish(router)
		return
	if not _expect(not router.consume_action_just_pressed("interact"), "Focus-loss reset must clear stale press edges."):
		_finish(router)
		return
	print("PASS: touch movement, held actions, one-shot press edges, and complete focus-loss reset.")
	_finish(router, 0)

func _finish(router: Node, exit_code: int = 1) -> void:
	router.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	return false
