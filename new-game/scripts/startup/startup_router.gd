extends Node
## Routes first-time players through character creation before entering the world.

const CREATOR_SCENE := "res://scenes/character_creation/character_creator.tscn"
const WORLD_SCENE := "res://scenes/world/vertical_slice_world.tscn"
const LEGACY_RESOURCE_PATH := "user://player_appearance.tres"

func _ready() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	var has_saved_profile := false
	if save_service != null:
		var profile: Dictionary = save_service.call("load_character_appearance")
		has_saved_profile = not profile.is_empty()
	if not has_saved_profile and ResourceLoader.exists(LEGACY_RESOURCE_PATH):
		# Route through the creator once so an older Resource can be migrated to the main save.
		get_tree().change_scene_to_file(CREATOR_SCENE)
		return
	var destination := WORLD_SCENE if has_saved_profile else CREATOR_SCENE
	var error := get_tree().change_scene_to_file(destination)
	if error != OK:
		push_error("Startup route failed for %s: %s" % [destination, error])
