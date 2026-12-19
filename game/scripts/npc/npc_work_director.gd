extends Node
class_name GoodAndEvilNPCWorkDirector

## Stable employment records. Workplace destinations are resolved by authored
## destination nodes in the active world; this service never creates visuals.
const SAVE_PATH := "user://npc_employment.cfg"

var _jobs: Dictionary = {}
var _npc_jobs: Dictionary = {}

signal employment_changed(npc_id: StringName, job_id: StringName)

func register_job(job_id: StringName, occupation: StringName, workplace: StringName, capacity: int = 1) -> bool:
	if job_id == &"" or occupation == &"" or workplace == &"" or capacity < 1 or _jobs.has(job_id):
		return false
	_jobs[job_id] = {"occupation": occupation, "workplace": workplace, "capacity": capacity, "employees": []}
	_save_state()
	return true

func assign_job(npc_id: StringName, job_id: StringName) -> bool:
	if not NPCLifeDirector.has_profile(npc_id) or not _jobs.has(job_id):
		return false
	var job: Dictionary = _jobs[job_id]
	var employees: Array = job.employees.duplicate()
	if _npc_jobs.has(npc_id):
		return false
	if employees.size() >= int(job.capacity):
		return false
	employees.append(npc_id)
	job["employees"] = employees
	_jobs[job_id] = job
	_npc_jobs[npc_id] = job_id
	_save_state()
	employment_changed.emit(npc_id, job_id)
	return true

func unassign_job(npc_id: StringName) -> bool:
	if not _npc_jobs.has(npc_id):
		return false
	var job_id: StringName = _npc_jobs[npc_id]
	if _jobs.has(job_id):
		var job: Dictionary = _jobs[job_id]
		var employees: Array = job.employees.duplicate()
		employees.erase(npc_id)
		job["employees"] = employees
		_jobs[job_id] = job
	_npc_jobs.erase(npc_id)
	_save_state()
	employment_changed.emit(npc_id, &"")
	return true

func job_for(npc_id: StringName) -> Dictionary:
	if not _npc_jobs.has(npc_id):
		return {}
	var job_id: StringName = _npc_jobs[npc_id]
	return (_jobs.get(job_id, {}) as Dictionary).duplicate(true)

func workplace_for(npc_id: StringName) -> StringName:
	return StringName(job_for(npc_id).get("workplace", &""))

func occupation_for(npc_id: StringName) -> StringName:
	return StringName(job_for(npc_id).get("occupation", &""))

func employee_count(job_id: StringName) -> int:
	return (_jobs.get(job_id, {}) as Dictionary).get("employees", []).size()

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("employment", "jobs", _jobs)
	config.set_value("employment", "npc_jobs", _npc_jobs)
	config.save(SAVE_PATH)

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var jobs: Variant = config.get_value("employment", "jobs", {})
	var npc_jobs: Variant = config.get_value("employment", "npc_jobs", {})
	if jobs is Dictionary and npc_jobs is Dictionary:
		_jobs = jobs
		_npc_jobs = npc_jobs
