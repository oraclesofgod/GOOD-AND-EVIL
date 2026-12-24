extends Node
class_name EnvironmentEngine
## Owns environmental state and presentation-facing responses, never the world clock.

signal environment_changed(state: Dictionary)
signal weather_changed(weather_id: StringName, intensity: float)

const VALID_WEATHER := [&"clear", &"cloudy", &"rain", &"storm", &"fog"]
const VALID_PHASES := [&"night", &"dawn", &"morning", &"midday", &"afternoon", &"dusk", &"evening"]

var weather_id: StringName = &"clear"
var weather_intensity := 0.0
var day_phase: StringName = &"morning"

func _ready() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock != null:
		day_phase = clock.call("get_day_phase")
		clock.connect("phase_changed", Callable(self, "_on_phase_changed"))

func _exit_tree() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock != null and clock.is_connected("phase_changed", Callable(self, "_on_phase_changed")):
		clock.disconnect("phase_changed", Callable(self, "_on_phase_changed"))

func set_weather_state(next_weather: StringName, intensity: float = 1.0) -> bool:
	if next_weather not in VALID_WEATHER or not is_finite(intensity) or intensity < 0.0 or intensity > 1.0:
		return false
	if next_weather == &"clear":
		intensity = 0.0
	var changed := weather_id != next_weather or not is_equal_approx(weather_intensity, intensity)
	weather_id = next_weather
	weather_intensity = intensity
	if changed:
		weather_changed.emit(weather_id, weather_intensity)
		_emit_state()
	return true

func set_day_phase(next_phase: StringName) -> bool:
	if next_phase not in VALID_PHASES:
		return false
	if day_phase == next_phase:
		return true
	day_phase = next_phase
	_emit_state()
	return true

func get_presentation_state() -> Dictionary:
	var phase_light: float = float({
		&"night": 0.12, &"dawn": 0.42, &"morning": 0.78,
		&"midday": 1.0, &"afternoon": 0.88, &"dusk": 0.48, &"evening": 0.24
	}.get(day_phase, 0.7))
	var weather_light := 1.0
	var visibility := 1.0
	var wetness := 0.0
	match weather_id:
		&"cloudy":
			weather_light = 1.0 - 0.18 * weather_intensity
		&"rain":
			weather_light = 1.0 - 0.3 * weather_intensity
			visibility = 1.0 - 0.2 * weather_intensity
			wetness = weather_intensity
		&"storm":
			weather_light = 1.0 - 0.55 * weather_intensity
			visibility = 1.0 - 0.45 * weather_intensity
			wetness = weather_intensity
		&"fog":
			weather_light = 1.0 - 0.12 * weather_intensity
			visibility = 1.0 - 0.7 * weather_intensity
	return {
		"day_phase": String(day_phase),
		"weather_id": String(weather_id),
		"weather_intensity": weather_intensity,
		"lighting_intensity": clampf(phase_light * weather_light, 0.05, 1.0),
		"visibility": clampf(visibility, 0.1, 1.0),
		"wetness": clampf(wetness, 0.0, 1.0)
	}

func _on_phase_changed(next_phase: StringName) -> void:
	set_day_phase(next_phase)

func _emit_state() -> void:
	environment_changed.emit(get_presentation_state())
