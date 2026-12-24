extends Node
## Routes every launch through the branded main menu. Continue/new-game decisions
## are made there from the same persistent profile and progress services.

const MAIN_MENU_SCENE := "res://scenes/ui/main_menu.tscn"

func _ready() -> void:
	call_deferred("_open_main_menu")

func _open_main_menu() -> void:
	var tree := get_tree()
	if tree == null:
		push_error("Startup routing cannot continue because the SceneTree is unavailable.")
		return
	var error := tree.change_scene_to_file(MAIN_MENU_SCENE)
	if error != OK:
		push_error("Unable to open the main menu: %s" % error)
