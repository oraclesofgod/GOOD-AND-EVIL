extends Node
class_name GoodAndEvilWorldEventBusService

## Central event channel. Gameplay systems publish facts; listeners react without
## holding direct references to every other system.
signal world_event(event_id: StringName, payload: Dictionary)
signal location_changed(previous_id: StringName, current_id: StringName)
signal world_time_changed(day: int, hour: float)
signal npc_registered(npc_id: StringName)
signal npc_unregistered(npc_id: StringName)

func publish(event_id: StringName, payload: Dictionary = {}) -> void:
	if event_id == &"":
		push_warning("World events require a non-empty identifier.")
		return
	world_event.emit(event_id, payload.duplicate(true))
