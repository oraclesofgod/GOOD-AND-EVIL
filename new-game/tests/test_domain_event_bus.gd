extends SceneTree

const EventBus = preload("res://scripts/core/domain_event_bus.gd")

func _initialize() -> void:
	var bus := EventBus.new()
	root.add_child(bus)
	var received: Array[Dictionary] = []
	bus.event_published.connect(func(_name: String, envelope: Dictionary): received.append(envelope))

	if not bus.publish(EventBus.EVENT_INTERACTION_TARGET_ACTIVATED, {
		"target_id": "district_marker",
		"actor_kind": "player"
	}):
		_fail("A valid interaction event must publish.")
		return
	if received.size() != 1:
		_fail("A valid event must be delivered exactly once.")
		return
	var envelope: Dictionary = received[0]
	if envelope.get("schema_version") != EventBus.ENVELOPE_SCHEMA_VERSION:
		_fail("Event envelope schema version must be present.")
		return
	if envelope.get("sequence") != 1 or envelope.get("event_name") != EventBus.EVENT_INTERACTION_TARGET_ACTIVATED:
		_fail("Event sequence and stable event name must be correct.")
		return

	if bus.publish("unknown.event", {}):
		_fail("Unknown event names must fail closed.")
		return
	if bus.publish(EventBus.EVENT_INTERACTION_TARGET_ACTIVATED, {"target_id": ""}):
		_fail("Missing/empty required payload fields must fail closed.")
		return
	if bus.current_sequence() != 1:
		_fail("Rejected events must not advance the sequence.")
		return

	var caller_payload := {"target_id": "district_marker", "actor_kind": "player"}
	if not bus.publish(EventBus.EVENT_INTERACTION_TARGET_ACTIVATED, caller_payload):
		_fail("Second valid event must publish.")
		return
	caller_payload["target_id"] = "mutated_after_publish"
	if received[1]["payload"]["target_id"] != "district_marker":
		_fail("Published payload must be isolated from later caller mutation.")
		return

	print("PASS: domain event schemas, stable names, sequence, fail-closed validation and payload isolation.")
	quit(0)

func _fail(message: String) -> void:
	push_error("DOMAIN EVENT TEST FAILURE: " + message)
	quit(1)
