extends Node
class_name GoodAndEvilSaveService

const SAVE_PATH := "user://good_and_evil_save.cfg"
static var _depths: int = 0
static var _checkpoint: String = ""
static var _collected: Dictionary = {}
static var _story_flags: Dictionary = {}
static var _story_decisions: Dictionary = {}
static var _player_appearance_profile: Dictionary = {}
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
	var saved_flags: Variant = config.get_value("story", "flags", {})
	if saved_flags is Dictionary:
		for key in saved_flags:
			_story_flags[String(key)] = bool(saved_flags[key])
	var saved_decisions: Variant = config.get_value("story", "decisions", {})
	if saved_decisions is Dictionary:
		for key in saved_decisions:
			_story_decisions[String(key)] = String(saved_decisions[key])
	var saved_appearance: Variant = config.get_value("character", "appearance_profile", {})
	if saved_appearance is Dictionary:
		_player_appearance_profile = saved_appearance.duplicate(true)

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

## Story decisions are immutable once recorded: later chapters can read the
## player's original choice without silently rewriting their history.
static func record_story_decision(decision_id: String, option_id: String) -> bool:
	_ensure_loaded()
	var key := decision_id.strip_edges().to_lower()
	var option := option_id.strip_edges().to_lower()
	if not _valid_story_id(key) or not _valid_story_id(option) or _story_decisions.has(key):
		return false
	_story_decisions[key] = option
	_save()
	return true

static func story_decision(decision_id: String) -> String:
	_ensure_loaded()
	return String(_story_decisions.get(decision_id.strip_edges().to_lower(), ""))

static func has_story_decision(decision_id: String) -> bool:
	return not story_decision(decision_id).is_empty()

## Flags represent durable world-state consequences, not a moral score.
static func set_story_flag(flag_id: String, enabled: bool = true) -> void:
	_ensure_loaded()
	var key := flag_id.strip_edges().to_lower()
	if not _valid_story_id(key):
		return
	if bool(_story_flags.get(key, false)) == enabled and _story_flags.has(key):
		return
	_story_flags[key] = enabled
	_save()

static func story_flag(flag_id: String) -> bool:
	_ensure_loaded()
	return bool(_story_flags.get(flag_id.strip_edges().to_lower(), false))

static func story_decisions_snapshot() -> Dictionary:
	_ensure_loaded()
	return _story_decisions.duplicate(true)

static func story_flags_snapshot() -> Dictionary:
	_ensure_loaded()
	return _story_flags.duplicate(true)

static func _valid_story_id(value: String) -> bool:
	return not value.is_empty() and value.length() <= 80 and not value.contains(" ")


static func player_appearance_profile() -> Dictionary:
	_ensure_loaded()
	return _player_appearance_profile.duplicate(true)

static func set_player_appearance_profile(profile: Dictionary) -> bool:
	_ensure_loaded()
	if int(profile.get("schema_version", 0)) != 3:
		return false
	if not profile.has("foundation_id") or not profile.has("body_asset_id") or not profile.has("body_frame") or not profile.has("head_preset") or not profile.has("hair_style") or not profile.has("outfit_id"):
		return false
	if String(profile.get("foundation_id", "")) not in ["male", "female"]:
		return false
	_player_appearance_profile = profile.duplicate(true)
	_save()
	return true

static func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "depths", _depths)
	config.set_value("progress", "checkpoint", _checkpoint)
	config.set_value("progress", "collected", _collected.keys())
	config.set_value("progress", "spawn_transform", _spawn_transform)
	config.set_value("story", "flags", _story_flags)
	config.set_value("story", "decisions", _story_decisions)
	config.set_value("character", "appearance_profile", _player_appearance_profile)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Progress could not be saved (error %s)." % error)
