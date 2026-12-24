extends Node
class_name WorldEventEngine
## Owns scheduled world-event lifecycle. TimeEngine remains the sole clock authority.

signal event_scheduled(event_id: StringName, event_type: StringName, scheduled_world_seconds: float)
signal event_fired(event_id: StringName, event_type: StringName, payload: Dictionary, fired_world_seconds: float)

const MAX_PENDING_EVENTS := 512
const MAX_EVENT_HISTORY := 1024

var _pending: Array[Dictionary] = []
var _fired_ids: Dictionary = {}

func _ready() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock != null:
		clock.connect("time_advanced", Callable(self, "_on_time_advanced"))

func _exit_tree() -> void:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock != null and clock.is_connected("time_advanced", Callable(self, "_on_time_advanced")):
		clock.disconnect("time_advanced", Callable(self, "_on_time_advanced"))

func schedule_event(event_id: StringName, event_type: StringName, scheduled_world_seconds: float, payload: Dictionary = {}) -> bool:
	var clock := get_node_or_null("/root/TimeEngine")
	if clock == null or event_id.is_empty() or event_type.is_empty():
		return false
	if not is_finite(scheduled_world_seconds) or scheduled_world_seconds < float(clock.get("world_time_seconds")):
		return false
	if _pending.size() >= MAX_PENDING_EVENTS or _fired_ids.has(event_id) or _has_pending_id(event_id):
		return false
	if not _is_valid_event_payload(event_type, payload):
		return false
	var record := {
		"id": event_id,
		"type": event_type,
		"scheduled_at": scheduled_world_seconds,
		"payload": payload.duplicate(true)
	}
	_pending.append(record)
	_pending.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["scheduled_at"]), float(b["scheduled_at"])):
			return String(a["id"]) < String(b["id"])
		return float(a["scheduled_at"]) < float(b["scheduled_at"])
	)
	event_scheduled.emit(event_id, event_type, scheduled_world_seconds)
	return true

func get_pending_event_count() -> int:
	return _pending.size()

func has_fired(event_id: StringName) -> bool:
	return _fired_ids.has(event_id)

func _on_time_advanced(_previous: float, current: float, _delta: float) -> void:
	while not _pending.is_empty() and float(_pending[0]["scheduled_at"]) <= current:
		var event: Dictionary = _pending.pop_front()
		_fire_event(event, current)

func _fire_event(event: Dictionary, fired_at: float) -> void:
	var event_type: StringName = event["type"]
	var payload: Dictionary = event["payload"]
	var accepted := true
	if event_type == &"weather.change":
		var environment := get_node_or_null("/root/EnvironmentState")
		accepted = environment != null and bool(environment.call(
			"set_weather_state",
			StringName(payload["weather_id"]),
			float(payload["intensity"])
		))
	if not accepted:
		return
	var event_id: StringName = event["id"]
	_fired_ids[event_id] = fired_at
	if _fired_ids.size() > MAX_EVENT_HISTORY:
		_fired_ids.erase(_fired_ids.keys()[0])
	event_fired.emit(event_id, event_type, payload.duplicate(true), fired_at)

func _has_pending_id(event_id: StringName) -> bool:
	for event in _pending:
		if event["id"] == event_id:
			return true
	return false

func _is_valid_event_payload(event_type: StringName, payload: Dictionary) -> bool:
	if event_type == &"weather.change":
		var weather_id: Variant = payload.get("weather_id", null)
		var intensity: Variant = payload.get("intensity", null)
		if typeof(weather_id) != TYPE_STRING:
			return false
		if typeof(intensity) != TYPE_FLOAT and typeof(intensity) != TYPE_INT:
			return false
		if not is_finite(float(intensity)) or float(intensity) < 0.0 or float(intensity) > 1.0:
			return false
		return StringName(weather_id) in EnvironmentEngine.VALID_WEATHER
	return true
