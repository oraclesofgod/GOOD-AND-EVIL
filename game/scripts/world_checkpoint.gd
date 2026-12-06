extends Area3D
class_name GoodAndEvilWorldCheckpoint

signal checkpoint_reached(identifier: String)

@export var checkpoint_id: String = ""
@export var spawn_marker: Node3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body is GoodAndEvilHeroController or checkpoint_id.is_empty():
		return
	if GoodAndEvilSaveService.checkpoint() == checkpoint_id:
		return
	GoodAndEvilSaveService.set_checkpoint(checkpoint_id)
	if spawn_marker != null:
		GoodAndEvilSaveService.set_spawn_transform(spawn_marker.global_transform)
	checkpoint_reached.emit(checkpoint_id)
