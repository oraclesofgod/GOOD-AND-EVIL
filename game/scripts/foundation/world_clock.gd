extends Node
class_name GoodAndEvilWorldClock

## Hybrid clock: deterministic in-session time with bounded offline catch-up.
signal time_changed(day: int, hour: float)
signal period_changed(period: StringName)

@export_range(0.1, 120.0, 0.1) var game_minutes_per_real_minute: float = 2.0
@export_range(0.0, 24.0, 0.25) var starting_hour: float = 8.0
@export_range(0.0, 72.0, 0.25) var max_offline_real_hours: float = 8.0

var day: int = 1
var hour: float = 8.0
var _last_period: StringName = &"morning"
var _save_path := "user://world_clock.cfg"

func _ready() -> void:
	hour = clampf(starting_hour, 0.0, 23.999)
	_last_period = period()
	_load_clock()

func _process(delta: float) -> void:
	_advance_hours(delta * game_minutes_per_real_minute / 3600.0)

func advance_hours(amount: float) -> void:
	if amount > 0.0:
		_advance_hours(amount)

## seconds is real elapsed time; the configured cap is also measured in real hours.
func apply_offline_seconds(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var bounded_real_seconds := minf(seconds, max_offline_real_hours * 3600.0)
	_advance_hours(bounded_real_seconds * game_minutes_per_real_minute / 3600.0)

func _advance_hours(amount: float) -> void:
	if amount <= 0.0:
		return
	var total := hour + amount
	day += int(floor(total / 24.0))
	hour = fposmod(total, 24.0)
	var next_period := period()
	if next_period != _last_period:
		_last_period = next_period
		period_changed.emit(next_period)
	time_changed.emit(day, hour)
	GoodAndEvilWorldEventBus.world_time_changed.emit(day, hour)
	GoodAndEvilWorldEventBus.publish(&"world_time_advanced", {"day": day, "hour": hour})

func period() -> StringName:
	if hour >= 5.0 and hour < 11.0:
		return &"morning"
	if hour >= 11.0 and hour < 16.0:
		return &"afternoon"
	if hour >= 16.0 and hour < 19.0:
		return &"evening"
	return &"night"

func _load_clock() -> void:
	var config := ConfigFile.new()
	if config.load(_save_path) != OK:
		return
	day = maxi(1, int(config.get_value("clock", "day", 1)))
	hour = clampf(float(config.get_value("clock", "hour", starting_hour)), 0.0, 23.999)
	_last_period = period()
	var saved_unix := int(config.get_value("clock", "saved_unix", 0))
	if saved_unix > 0:
		apply_offline_seconds(maxi(0, int(Time.get_unix_time_from_system()) - saved_unix))

func save_clock() -> void:
	var config := ConfigFile.new()
	config.set_value("clock", "day", day)
	config.set_value("clock", "hour", hour)
	config.set_value("clock", "saved_unix", int(Time.get_unix_time_from_system()))
	var error := config.save(_save_path)
	if error != OK:
		push_warning("World clock could not save (error %s)." % error)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_PREDELETE:
		save_clock()
