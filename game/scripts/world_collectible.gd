extends Area3D
class_name GoodAndEvilWorldCollectible

signal collected(value: int)

@export_range(1, 10000) var value: int = 1
@export var persistent_id: String = ""
var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if not persistent_id.is_empty() and GoodAndEvilSaveService.is_collected(persistent_id):
		queue_free()

func _on_body_entered(body: Node3D) -> void:
	if _collected or not body is GoodAndEvilHeroController:
		return
	_collected = true
	GoodAndEvilSaveService.add_depths(value)
	if not persistent_id.is_empty():
		GoodAndEvilSaveService.mark_collected(persistent_id)
	collected.emit(value)
	var director := get_tree().get_first_node_in_group("mission_director") as GoodAndEvilMissionDirector
	if director != null:
		director.add_objective_progress()
	queue_free()
