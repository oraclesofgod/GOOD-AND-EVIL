extends StaticBody3D
class_name InteractionTarget

signal activated(target_id: String)

@export var target_id := "district_marker"
@export var prompt_text := "Inspect the district marker"
var has_activated := false

func interact(actor: Node) -> void:
	if has_activated or actor == null:
		return
	var event_bus := get_node_or_null("/root/DomainEvents")
	if event_bus == null or not event_bus.has_method("publish"):
		push_warning("Interaction rejected: domain event service is unavailable.")
		return
	var actor_kind := "player" if actor.is_in_group("player") else actor.get_class().to_snake_case()
	has_activated = true
	var accepted: bool = event_bus.call("publish", "interaction.target_activated", {
		"target_id": target_id,
		"actor_kind": actor_kind
	})
	if not accepted:
		has_activated = false
		return
	activated.emit(target_id)

func set_activated(value: bool) -> void:
	has_activated = value
