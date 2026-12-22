extends SceneTree

const EventBus = preload("res://scripts/core/domain_event_bus.gd")
const SaveService = preload("res://scripts/save/local_save_service.gd")
const InteractionTarget = preload("res://scripts/interaction/interaction_target.gd")
const MissionDirector = preload("res://scripts/missions/mission_director.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup_save_files()
	var corrupt := FileAccess.open(SaveService.SAVE_PATH, FileAccess.WRITE)
	if not _expect(corrupt != null, "Failure fixture must be writable."):
		quit(1)
		return
	corrupt.store_string("[invalid save")
	corrupt.close()

	var bus: Node = root.get_node_or_null("DomainEvents")
	if bus == null:
		bus = EventBus.new()
		bus.name = "DomainEvents"
		root.add_child(bus)
	var saves: Node = root.get_node_or_null("SaveService")
	if saves == null:
		saves = SaveService.new()
		saves.name = "SaveService"
		root.add_child(saves)
	var sequence_before := int(bus.call("current_sequence"))

	var world := Node3D.new()
	world.name = "TestWorld"
	root.add_child(world)
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.add_to_group("player")
	player.position = Vector3(4.0, 0.0, -7.0)
	world.add_child(player)
	var target = InteractionTarget.new()
	target.add_to_group("mission_interactables")
	world.add_child(target)
	var mission = MissionDirector.new()
	world.add_child(mission)
	await process_frame

	target.interact(player)
	if not _expect(not mission.objective_complete, "A failed save must not complete the objective."):
		_finish()
		return
	if not _expect(not target.has_activated, "A failed save must release the target for retry."):
		_finish()
		return

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveService.SAVE_PATH))
	target.interact(player)
	if not _expect(mission.objective_complete, "A successful retry must complete the objective."):
		_finish()
		return
	if not _expect(target.has_activated, "A committed objective must keep its target activated."):
		_finish()
		return
	var saved: Dictionary = saves.load_progress()
	if not _expect(MissionDirector.is_saved_objective_complete(saved), "The objective must be persisted before completion is reported."):
		_finish()
		return
	if not _expect(saved.get("checkpoint", Vector3.ZERO).is_equal_approx(player.global_position), "The committed checkpoint must match the interacting player."):
		_finish()
		return
	if not _expect(int(bus.call("current_sequence")) - sequence_before == 4, "The failed interaction and successful interaction/save/mission events must each publish exactly once."):
		_finish()
		return

	var restarted_world := Node3D.new()
	restarted_world.name = "RestartedWorld"
	root.add_child(restarted_world)
	var restarted_target = InteractionTarget.new()
	restarted_target.add_to_group("mission_interactables")
	restarted_world.add_child(restarted_target)
	var restarted_player := CharacterBody3D.new()
	restarted_player.name = "Player"
	restarted_world.add_child(restarted_player)
	var restarted_mission = MissionDirector.new()
	restarted_world.add_child(restarted_mission)
	await process_frame
	if not _expect(restarted_mission.objective_complete and restarted_target.has_activated, "A restarted mission must restore completion and target state."):
		_finish()
		return

	print("PASS: event-driven interaction, save-failure retry, committed mission completion and restart restoration.")
	_finish(0)

func _finish(exit_code: int = 1) -> void:
	_cleanup_save_files()
	quit(exit_code)

func _cleanup_save_files() -> void:
	for path in [SaveService.SAVE_PATH, SaveService.TEMP_PATH, SaveService.BACKUP_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("GAMEPLAY INTEGRATION TEST FAILURE: " + message)
	return false
