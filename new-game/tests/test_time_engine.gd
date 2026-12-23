extends SceneTree

const TimeEngineScript = preload("res://scripts/time/time_engine.gd")

func _initialize() -> void:
	var clock = TimeEngineScript.new()
	root.add_child(clock)
	clock.world_time_seconds = 0.0
	clock._ready()
	var day_events: Array[int] = []
	var phases: Array[StringName] = []
	clock.day_changed.connect(func(day_index: int): day_events.append(day_index))
	clock.phase_changed.connect(func(phase_id: StringName): phases.append(phase_id))

	if not _expect(is_equal_approx(clock.game_seconds_per_real_second, 6.0), "Default clock must run at 6 game seconds per real second."):
		_finish(clock)
		return
	if not _expect(clock.advance_real_seconds(600.0), "A 10-minute real-time advance must be accepted."):
		_finish(clock)
		return
	if not _expect(clock.get_hour() == 1 and clock.get_minute() == 0, "10 real minutes must equal one game hour."):
		_finish(clock)
		return
	if not _expect(clock.advance_real_seconds(3.0 * 3600.0 + 50.0 * 60.0), "Remaining 3 real hours must advance."):
		_finish(clock)
		return
	if not _expect(clock.get_day_index() == 1 and clock.get_hour() == 0, "Four real hours must equal exactly one 24-hour game day."):
		_finish(clock)
		return
	if not _expect(day_events.size() == 1 and day_events[0] == 1, "Day rollover must emit exactly once."):
		_finish(clock)
		return
	if not _expect(not clock.advance_real_seconds(-1.0), "Negative time must be rejected."):
		_finish(clock)
		return
	if not _expect(not clock.set_time_scale(0.0) and not clock.set_time_scale(100.0), "Invalid time scales must be rejected."):
		_finish(clock)
		return
	if not _expect(clock.set_time_scale(6.0), "The configured baseline scale must be accepted."):
		_finish(clock)
		return
	clock.world_time_seconds = 0.0
	clock._ready()
	var applied := clock.apply_offline_elapsed(999999.0)
	if not _expect(is_equal_approx(applied, TimeEngineScript.MAX_OFFLINE_REAL_SECONDS), "Offline catch-up must be capped at four real hours."):
		_finish(clock)
		return
	if not _expect(clock.get_day_index() == 1, "Bounded offline catch-up must advance no more than one game day at the default rate."):
		_finish(clock)
		return
	clock.world_time_seconds = 0.0
	clock._ready()
	clock.set_time_scale(24.0)
	var high_rate_applied := clock.apply_offline_elapsed(999999.0)
	if not _expect(is_equal_approx(high_rate_applied, 3600.0), "Offline catch-up at the maximum clock rate must be capped to one game day."):
		_finish(clock)
		return
	if not _expect(clock.get_day_index() == 1, "Offline catch-up must never exceed one game day at any supported time scale."):
		_finish(clock)
		return
	clock.offline_progression_enabled = false
	clock.world_time_seconds = 0.0
	if not _expect(is_equal_approx(clock.apply_offline_elapsed(600.0), 0.0) and is_zero_approx(clock.world_time_seconds), "Disabled offline progression must not advance the clock."):
		_finish(clock)
		return
	if not _expect(clock.restore_from_snapshot(43200.0, 1000.0, 999999.0) and is_equal_approx(clock.world_time_seconds, 43200.0), "Restoring a saved clock with offline progression disabled must restore time without catch-up."):
		_finish(clock)
		return
	clock.offline_progression_enabled = true
	if not _expect(clock.restore_from_snapshot(43200.0, 1000.0, 999999.0), "A valid saved clock snapshot must restore."):
		_finish(clock)
		return
	if not _expect(is_equal_approx(clock.world_time_seconds, 43200.0 + TimeEngineScript.SECONDS_PER_GAME_DAY), "Snapshot restoration must cap offline progression to one game day."):
		_finish(clock)
		return
	if not _expect(clock.restore_from_snapshot(72000.0, 2000.0, 1000.0) and is_equal_approx(clock.world_time_seconds, 72000.0), "A backwards system clock must never subtract or add offline world time."):
		_finish(clock)
		return
	print("PASS: accelerated clock, rollover, bounded offline catch-up, persisted snapshot restoration and clock-anomaly handling.")
	_finish(clock, 0)

func _finish(clock: Node, exit_code: int = 1) -> void:
	clock.queue_free()
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TIME ENGINE TEST FAILURE: " + message)
	return false
