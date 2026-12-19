extends Node
class_name GoodAndEvilCharacterRuntime

## Persistent player-character identity and progression.
## Male and female profiles intentionally resolve to separate authored rig families;
## this service never duplicates one model to stand in for the other.

signal character_profile_changed(profile_id: StringName)
signal character_name_changed(display_name: String)
signal character_level_changed(level: int, unspent_attribute_points: int)
signal character_attribute_changed(attribute_id: StringName, value: int)

const SAVE_PATH := "user://character_runtime.cfg"
const PROFILE_DEFINITIONS := {
	&"male": {
		"label": "Male",
		"rig_family": &"male_authored_rig",
		"desktop_model_path": "res://assets/hero/good_and_evil_hero.glb",
		"mobile_model_path": "res://assets/hero/good_and_evil_hero_mobile.glb",
		"visual_asset_status": &"approved_existing_asset_pending_runtime_review"
	},
	&"female": {
		"label": "Female",
		"rig_family": &"female_authored_rig",
		"desktop_model_path": "",
		"mobile_model_path": "",
		"visual_asset_status": &"awaiting_separately_authored_approved_asset"
	}
}
const ATTRIBUTE_IDS: Array[StringName] = [
	&"strength", &"stamina", &"agility", &"focus", &"social"
]
const MAX_ATTRIBUTE := 100
const MAX_LEVEL := 100

var _profile_id: StringName = &"male"
var _display_name := "Player"
var _level := 1
var _experience := 0
var _unspent_attribute_points := 0
var _attributes: Dictionary = {
	&"strength": 10, &"stamina": 10, &"agility": 10,
	&"focus": 10, &"social": 10
}

func _ready() -> void:
	_load_state()

func profile_catalog() -> Dictionary:
	return PROFILE_DEFINITIONS.duplicate(true)

func selected_profile_id() -> StringName:
	return _profile_id

func selected_profile() -> Dictionary:
	return PROFILE_DEFINITIONS.get(_profile_id, {}).duplicate(true)

func select_profile(profile_id: StringName) -> bool:
	if not PROFILE_DEFINITIONS.has(profile_id):
		return false
	if _profile_id == profile_id:
		return true
	_profile_id = profile_id
	_save_state()
	character_profile_changed.emit(_profile_id)
	return true

func display_name() -> String:
	return _display_name

func set_display_name(value: String) -> bool:
	var clean_name := value.strip_edges()
	if clean_name.is_empty() or clean_name.length() > 24:
		return false
	if clean_name.contains("\n") or clean_name.contains("\r"):
		return false
	_display_name = clean_name
	_save_state()
	character_name_changed.emit(_display_name)
	return true

func level() -> int:
	return _level

func experience() -> int:
	return _experience

func experience_to_next_level() -> int:
	if _level >= MAX_LEVEL:
		return 0
	return _level * 100

func unspent_attribute_points() -> int:
	return _unspent_attribute_points

func attribute_value(attribute_id: StringName) -> int:
	return int(_attributes.get(attribute_id, 0))

func attributes_snapshot() -> Dictionary:
	return _attributes.duplicate(true)

func add_experience(amount: int) -> int:
	if amount <= 0 or _level >= MAX_LEVEL:
		return 0
	var previous_level := _level
	_experience += amount
	while _level < MAX_LEVEL and _experience >= _level * 100:
		_experience -= _level * 100
		_level += 1
		_unspent_attribute_points += 2
	if _level >= MAX_LEVEL:
		_experience = 0
	_save_state()
	if _level != previous_level:
		character_level_changed.emit(_level, _unspent_attribute_points)
	return _level - previous_level

func improve_attribute(attribute_id: StringName) -> bool:
	if not ATTRIBUTE_IDS.has(attribute_id) or _unspent_attribute_points <= 0:
		return false
	var current := attribute_value(attribute_id)
	if current >= MAX_ATTRIBUTE:
		return false
	_attributes[attribute_id] = current + 1
	_unspent_attribute_points -= 1
	_save_state()
	character_attribute_changed.emit(attribute_id, current + 1)
	return true

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var saved_profile := StringName(config.get_value("identity", "profile_id", "male"))
	if PROFILE_DEFINITIONS.has(saved_profile):
		_profile_id = saved_profile
	var saved_name := String(config.get_value("identity", "display_name", "Player")).strip_edges()
	if not saved_name.is_empty() and saved_name.length() <= 24:
		_display_name = saved_name
	_level = clampi(int(config.get_value("progress", "level", 1)), 1, MAX_LEVEL)
	_experience = maxi(0, int(config.get_value("progress", "experience", 0)))
	_unspent_attribute_points = maxi(0, int(config.get_value("progress", "attribute_points", 0)))
	var saved_attributes: Variant = config.get_value("progress", "attributes", {})
	if saved_attributes is Dictionary:
		for attribute_id in ATTRIBUTE_IDS:
			var value := int(saved_attributes.get(attribute_id, 10))
			_attributes[attribute_id] = clampi(value, 0, MAX_ATTRIBUTE)
	if _level >= MAX_LEVEL:
		_experience = 0
	else:
		_experience = mini(_experience, _level * 100 - 1)

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("identity", "profile_id", String(_profile_id))
	config.set_value("identity", "display_name", _display_name)
	config.set_value("progress", "level", _level)
	config.set_value("progress", "experience", _experience)
	config.set_value("progress", "attribute_points", _unspent_attribute_points)
	config.set_value("progress", "attributes", _attributes)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Character progress could not be saved (error %s)." % error)
