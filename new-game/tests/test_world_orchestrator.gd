extends SceneTree

const WorldScene = preload("res://scenes/world/vertical_slice_world.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := WorldScene.instantiate()
	root.add_child(world)
	await process_frame
	var orchestrator := world.get_node_or_null("WorldRuntime")
	if not _expect(orchestrator != null, "Vertical slice must mount its world orchestrator."):
		_finish(world)
		return
	var status: Dictionary = orchestrator.call("get_runtime_status")
	if not _expect(bool(status.get("ready", false)), "World orchestrator must resolve all required autoload services and actor root."):
		_finish(world)
		return
	var services: Dictionary = status.get("services", {})
	for service_id in ["time", "environment", "events", "entities", "population"]:
		if not _expect(bool(services.get(service_id, false)), "Required runtime service must be connected: %s" % service_id):
			_finish(world)
			return
	var light := world.get_node("DirectionalLight3D") as DirectionalLight3D
	var base_energy := light.light_energy
	var environment := root.get_node("EnvironmentState")
	environment.call("set_weather_state", &"storm", 1.0)
	await process_frame
	if not _expect(light.light_energy < base_energy, "Environment engine weather state must affect the loaded world's key light."):
		_finish(world)
		return
	environment.call("set_weather_state", &"clear", 0.0)
	await process_frame
	if not _expect(is_equal_approx(light.light_energy, base_energy), "Clearing weather must restore the world's baseline key-light energy."):
		_finish(world)
		return
	print("PASS: vertical-slice world orchestrator, engine service composition, entity/population readiness and live environment-to-world presentation.")
	_finish(world, 0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("WORLD ORCHESTRATOR TEST FAILURE: " + message)
	return false

func _finish(world: Node, exit_code: int = 1) -> void:
	if is_instance_valid(world):
		world.queue_free()
	await process_frame
	quit(exit_code)
