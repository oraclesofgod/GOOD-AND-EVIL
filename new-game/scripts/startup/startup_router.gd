extends Node
## Routes first-time players through character creation before entering the world.
## Scene changes are deferred out of _ready to avoid mutating the SceneTree while
## its parent is still attaching the startup scene.

const CREATOR_SCENE := "res://scenes/character_creation/character_creator.tscn"
const WORLD_SCENE := "res://scenes/world/vertical_slice_world.tscn"
const LEGACY_RESOURCE_PATH := "user://player_appearance.tres"


func _ready() -> void:
	call_deferred("_route_to_entry_scene")


func _route_to_entry_scene() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	var has_saved_profile := false
	if save_service != null:
		var profile: Dictionary = save_service.call("load_character_appearance")
		has_saved_profile = not profile.is_empty()
	if not has_saved_profile and ResourceLoader.exists(LEGACY_RESOURCE_PATH):
		# Route through the creator once so an older Resource can be migrated to the main save.
		_change_scene_safely(CREATOR_SCENE)
		return
	var destination := WORLD_SCENE if has_saved_profile else CREATOR_SCENE
	_change_scene_safely(destination)


func _change_scene_safely(destination: String) -> void:
	var tree := get_tree()
	if tree == null:
		push_error("Startup routing cannot continue because the SceneTree is unavailable.")
		return
	var error := tree.change_scene_to_file(destination)
	if error != OK:
		push_error("Startup route failed for %s: %s" % [destination, error])
