extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var clock = root.get_node("TimeEngine")
	var environment = root.get_node("EnvironmentState")
	var events = root.get_node_or_null("WorldEvents")
	if clock == null or environment == null or events == null:
		push_error("TIME/EVENT/ENVIRONMENT TEST FAILURE: required autoload services are unavailable.")
		quit(1)
		return
	clock.world_time_seconds = 6.0 * 3600.0
	clock._ready()
	environment.call("set_day_phase", clock.call("get_day_phase"))
	environment.call("set_weather_state", &"clear", 0.0)
	if not _expect(not events.call("schedule_event", &"past_event", &"weather.change", 1.0, {"weather_id": "rain", "intensity": 0.8}), "Events scheduled in the past must be rejected."):
		quit(1)
		return
	if not _expect(not events.call("schedule_event", &"bad_weather", &"weather.change", 6.0 * 3600.0 + 60.0, {"weather_id": "lava", "intensity": 0.8}), "Unknown weather states must be rejected at scheduling time."):
		quit(1)
		return
	var rain_at := float(clock.get("world_time_seconds")) + 1800.0
	if not _expect(events.call("schedule_event", &"morning_rain", &"weather.change", rain_at, {"weather_id": "rain", "intensity": 0.75}), "A valid future weather event must schedule."):
		quit(1)
		return
	clock.call("advance_real_seconds", 300.0)
	if not _expect(events.call("has_fired", &"morning_rain"), "Scheduled event must fire when authoritative world time reaches it."):
		quit(1)
		return
	if not _expect(environment.get("weather_id") == &"rain" and is_equal_approx(float(environment.get("weather_intensity")), 0.75), "Environment must apply the event's weather state."):
		quit(1)
		return
	if not _expect(float(environment.call("get_presentation_state").get("wetness", 0.0)) == 0.75, "Rain intensity must feed presentation-facing wetness state."):
		quit(1)
		return
	if not _expect(not events.call("schedule_event", &"morning_rain", &"weather.change", float(clock.get("world_time_seconds")), {"weather_id": "clear", "intensity": 0.0}), "Fired event IDs must not be reused."):
		quit(1)
		return
	var clear_at := float(clock.get("world_time_seconds")) + 1800.0
	if not _expect(events.call("schedule_event", &"rain_clears", &"weather.change", clear_at, {"weather_id": "clear", "intensity": 0.0}), "A later clear-weather event must schedule."):
		quit(1)
		return
	clock.call("advance_real_seconds", 300.0)
	if not _expect(environment.get("weather_id") == &"clear" and is_equal_approx(float(environment.get("weather_intensity")), 0.0), "A later event must restore clear weather."):
		quit(1)
		return
	if not _expect(environment.get("day_phase") == &"morning", "Environment day phase must follow the Time Engine's authoritative phase transitions."):
		quit(1)
	print("PASS: authoritative time, event scheduling/lifecycle, weather state changes and environment presentation response.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TIME/EVENT/ENVIRONMENT TEST FAILURE: " + message)
	return false
