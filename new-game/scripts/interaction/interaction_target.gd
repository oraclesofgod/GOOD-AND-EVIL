extends StaticBody3D
class_name InteractionTarget

signal activated(target_id: String)

@export var target_id := "district_marker"
@export var prompt_text := "Inspect the district marker"
var has_activated := false

func interact(_actor: Node) -> void:
	if has_activated:
		return
	has_activated = true
	activated.emit(target_id)
