extends Area3D
class_name GoodAndEvilWorldInteractable

signal activated(actor: Node)

@export var interaction_label: String = "Interact"
@export var one_shot: bool = true
var _used: bool = false

func _ready() -> void:
	add_to_group("world_interactables")
	input_ray_pickable = true

func get_interaction_label() -> String:
	return interaction_label

func interact(actor: Node) -> bool:
	if _used and one_shot:
		return false
	_used = true
	activated.emit(actor)
	return true
