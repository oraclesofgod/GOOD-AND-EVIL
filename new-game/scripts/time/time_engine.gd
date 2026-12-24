extends Node
## Authoritative accelerated world clock. Offline reconciliation is explicit and bounded.

signal time_advanced(previous_seconds: float, current_seconds: float, delta_game_seconds: float)
signal day_changed(day_index: int)
signal phase_changed(phase_id: StringName)

const DEFAULT_GAME_SECONDS_PER_REAL_SECOND := 6.0
const MIN_TIME_SCALE := 0.25
const MAX_TIME_SCALE := 24.0
const SECONDS_PER_GAME_DAY := 86400.0
const MAX_OFFLINE_REAL_SECONDS := 14400.0 # Four real hours; at default scale, at most one game day.

@export_range(0.25, 24.0, 0.25) var game_seconds_per_real_second := DEFAULT_GAME_SECONDS_PER_REAL_SECOND
@export var world_time_seconds := 7.0 * 3600.0
@export var offline_progression_enabled := true

var _last_day_index := 0
var _last_phase: StringName = &""

func _ready() -> void:
	_last_day_index = get_day_index()
	_last_phase = get_day_phase()
	if not is_inside_tree():
		return
	if get_parent() == get_tree().root and name == "TimeEngine":
		call_deferred("_restore_persisted_clock")

func _process(delta: float) -> void:
	if delta > 0.0 and is_finite(delta):
		advance_real_seconds(delta)

func set_time_scale(value: float) -> bool:
	if not is_finite(value) or value < MIN_TIME_SCALE or value > MAX_TIME_SCALE:
		return false
	game_seconds_per_real_second = value
	return true

func advance_real_seconds(real_seconds: float) -> bool:
	if not is_finite(real_seconds) or real_seconds < 0.0:
		return false
	if real_seconds == 0.0:
		return true
	var previous := world_time_seconds
	world_time_seconds += real_seconds * game_seconds_per_real_second
	_emit_clock_changes(previous)
	return true

func apply_offline_elapsed(real_seconds: float) -> float:
	if not offline_progression_enabled or not is_finite(real_seconds) or real_seconds <= 0.0:
		return 0.0
	var one_day_real_seconds := SECONDS_PER_GAME_DAY / game_seconds_per_real_second
	var bounded_real_seconds := minf(real_seconds, minf(MAX_OFFLINE_REAL_SECONDS, one_day_real_seconds))
	var previous := world_time_seconds
	world_time_seconds += bounded_real_seconds * game_seconds_per_real_second
	_emit_clock_changes(previous)
	return bounded_real_seconds

func get_max_offline_game_seconds() -> float:
	return minf(MAX_OFFLINE_REAL_SECONDS * game_seconds_per_real_second, SECONDS_PER_GAME_DAY)

func _restore_persisted_clock() -> void:
	if get_parent() != get_tree().root or name != "TimeEngine":
		return
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("load_world_clock_state"):
		return
	var saved: Dictionary = save_service.call("load_world_clock_state")
	if saved.is_empty():
		return
	var saved_world_time := float(saved.get("world_time_seconds", -1.0))
	var saved_unix_time := float(saved.get("saved_unix_time", -1.0))
	if not is_finite(saved_world_time) or saved_world_time < 0.0 or not is_finite(saved_unix_time) or saved_unix_time <= 0.0:
		return
	restore_from_snapshot(saved_world_time, saved_unix_time, Time.get_unix_time_from_system())

func restore_from_snapshot(saved_world_time: float, saved_unix_time: float, current_unix_time: float) -> bool:
	if not is_finite(saved_world_time) or saved_world_time < 0.0:
		return false
	if not is_finite(saved_unix_time) or saved_unix_time <= 0.0 or not is_finite(current_unix_time):
		return false
	var previous := world_time_seconds
	world_time_seconds = saved_world_time
	if offline_progression_enabled:
		var elapsed_real_seconds := maxf(current_unix_time - saved_unix_time, 0.0)
		var bounded_real_seconds := minf(elapsed_real_seconds, minf(MAX_OFFLINE_REAL_SECONDS, SECONDS_PER_GAME_DAY / game_seconds_per_real_second))
		world_time_seconds += bounded_real_seconds * game_seconds_per_real_second
	_emit_clock_changes(previous)
	return true

func save_persisted_clock() -> bool:
	if get_parent() != get_tree().root or name != "TimeEngine":
		return false
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("save_world_clock_state"):
		return false
	return bool(save_service.call("save_world_clock_state", world_time_seconds, Time.get_unix_time_from_system()))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_persisted_clock()

func get_day_index() -> int:
	return maxi(0, int(floor(world_time_seconds / SECONDS_PER_GAME_DAY)))

func get_seconds_in_day() -> float:
	return fposmod(world_time_seconds, SECONDS_PER_GAME_DAY)

func get_hour() -> int:
	return int(floor(get_seconds_in_day() / 3600.0))

func get_minute() -> int:
	return int(floor(fposmod(get_seconds_in_day(), 3600.0) / 60.0))

func get_day_phase() -> StringName:
	var hour := get_hour()
	if hour < 5:
		return &"night"
	if hour < 7:
		return &"dawn"
	if hour < 11:
		return &"morning"
	if hour < 14:
		return &"midday"
	if hour < 17:
		return &"afternoon"
	if hour < 19:
		return &"dusk"
	if hour < 21:
		return &"evening"
	return &"night"

func _emit_clock_changes(previous_seconds: float) -> void:
	var current_day := get_day_index()
	var current_phase := get_day_phase()
	time_advanced.emit(previous_seconds, world_time_seconds, world_time_seconds - previous_seconds)
	if current_day != _last_day_index:
		_last_day_index = current_day
		day_changed.emit(current_day)
	if current_phase != _last_phase:
		_last_phase = current_phase
		phase_changed.emit(current_phase)
