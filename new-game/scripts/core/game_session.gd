extends Node
class_name GameSession

signal pause_changed(is_paused: bool)

var is_paused := false

func set_paused(value: bool) -> void:
	is_paused = value
	get_tree().paused = value
	pause_changed.emit(value)

func toggle_pause() -> void:
	set_paused(not is_paused)
