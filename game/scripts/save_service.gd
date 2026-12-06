extends Node
class_name GoodAndEvilSaveService

const SAVE_PATH := "user://good_and_evil_save.cfg"
static var _depths: int = 0
static var _checkpoint: String = ""
static var _collected: Dictionary = {}
static var _loaded := false
static var _spawn_transform: Transform3D = Transform3D.IDENTITY

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	_depths = maxi(0, int(config.get_value("progress", "depths", 0)))
	_checkpoint = String(config.get_value("progress", "checkpoint", ""))
	var saved_transform: Variant = config.get_value("progress", "spawn_transform", Transform3D.IDENTITY)
	if saved_transform is Transform3D:
		_spawn_transform = saved_transform
	var ids: Variant = config.get_value("progress", "collected", [])
	if ids is Array:
		for item in ids:
			_collected[String(item)] = true

static func depths() -> int:
	_ensure_loaded()
	return _depths

static func add_depths(amount: int) -> void:
	_ensure_loaded()
	if amount <= 0:
		return
	_depths += amount
	_save()

static func checkpoint() -> String:
	_ensure_loaded()
	return _checkpoint

static func set_checkpoint(identifier: String) -> void:
	_ensure_loaded()
	if identifier.strip_edges().is_empty():
		return
	_checkpoint = identifier
	_save()

static func set_spawn_transform(value: Transform3D) -> void:
	_ensure_loaded()
	_spawn_transform = value
	_save()

static func spawn_transform() -> Transform3D:
	_ensure_loaded()
	return _spawn_transform

static func is_collected(identifier: String) -> bool:
	_ensure_loaded()
	return _collected.has(identifier)

static func mark_collected(identifier: String) -> void:
	_ensure_loaded()
	if identifier.is_empty():
		return
	_collected[identifier] = true
	_save()

static func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "depths", _depths)
	config.set_value("progress", "checkpoint", _checkpoint)
	config.set_value("progress", "collected", _collected.keys())
	config.set_value("progress", "spawn_transform", _spawn_transform)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Progress could not be saved (error %s)." % error)
