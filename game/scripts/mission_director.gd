extends Node
class_name GoodAndEvilMissionDirector

signal mission_changed(title: String, description: String)
signal objective_changed(text: String, current: int, target: int)
signal mission_completed(title: String)
signal mission_failed(title: String, reason: String)

var active_mission: Dictionary = {}
var objective_progress: int = 0
var mission_active: bool = false

func start_mission(title: String, description: String, objective: String, target: int = 1) -> void:
	if mission_active or title.strip_edges().is_empty() or target < 1:
		return
	active_mission = {"title": title, "description": description, "objective": objective, "target": target}
	objective_progress = 0
	mission_active = true
	mission_changed.emit(title, description)
	objective_changed.emit(objective, 0, target)

func add_objective_progress(amount: int = 1) -> void:
	if not mission_active or amount <= 0:
		return
	objective_progress = mini(objective_progress + amount, int(active_mission.target))
	objective_changed.emit(String(active_mission.objective), objective_progress, int(active_mission.target))
	if objective_progress >= int(active_mission.target):
		complete_mission()

func complete_mission() -> void:
	if not mission_active:
		return
	var title := String(active_mission.title)
	mission_active = false
	mission_completed.emit(title)

func fail_mission(reason: String) -> void:
	if not mission_active:
		return
	var title := String(active_mission.title)
	mission_active = false
	mission_failed.emit(title, reason)
