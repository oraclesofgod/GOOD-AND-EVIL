extends Node
class_name GoodAndEvilNPCHouseholdDirector

## Stable household membership and shared home identity for authored residents.
## Individual schedules remain authored by NPCLifeDirector; this service binds
## residents to a household and its home destination without inventing NPC assets.
signal household_registered(household_id: StringName)
signal member_joined(household_id: StringName, npc_id: StringName)
signal member_left(household_id: StringName, npc_id: StringName)
signal household_home_changed(household_id: StringName, destination_id: StringName)
signal household_routine_changed(household_id: StringName)

const SAVE_PATH := "user://npc_households.cfg"
var _households: Dictionary = {}
var _membership: Dictionary = {}

func _ready() -> void:
	_load_state()

func _exit_tree() -> void:
	_save_state()

func register_household(household_id: StringName, home_destination: StringName) -> bool:
	if household_id == &"" or home_destination == &"" or _households.has(household_id):
		return false
	_households[household_id] = {"home": String(home_destination), "members": []}
	household_registered.emit(household_id)
	_save_state()
	return true

func set_routine(household_id: StringName, routine: Array) -> bool:
	if not _households.has(household_id) or routine.is_empty():
		return false
	var validated: Array[Dictionary] = []
	for entry in routine:
		if not entry is Dictionary or not entry.has("start") or not entry.has("end") or not entry.has("activity"):
			return false
		var start := float(entry.start)
		var finish := float(entry.end)
		if start < 0.0 or start >= 24.0 or finish < 0.0 or finish > 24.0 or is_equal_approx(start, finish):
			return false
		validated.append(entry.duplicate(true))
	var household: Dictionary = _households[household_id]
	household["routine"] = validated
	_households[household_id] = household
	household_routine_changed.emit(household_id)
	_save_state()
	return true

func routine_for(npc_id: StringName, hour: float) -> Dictionary:
	var household_id := household_of(npc_id)
	if household_id == &"" or not _households.has(household_id):
		return {}
	var routine: Array = (_households[household_id] as Dictionary).get("routine", [])
	var normalized_hour := fposmod(hour, 24.0)
	for entry in routine:
		var start := float(entry.start)
		var finish := float(entry.end)
		var active := normalized_hour >= start and normalized_hour < finish
		if finish < start:
			active = normalized_hour >= start or normalized_hour < finish
		if active:
			return entry.duplicate(true)
	return {}

func set_home_destination(household_id: StringName, destination_id: StringName) -> bool:
	if not _households.has(household_id) or destination_id == &"":
		return false
	var household: Dictionary = _households[household_id]
	household["home"] = String(destination_id)
	_households[household_id] = household
	household_home_changed.emit(household_id, destination_id)
	_save_state()
	return true

func home_destination(household_id: StringName) -> StringName:
	if not _households.has(household_id):
		return &""
	return StringName((_households[household_id] as Dictionary).get("home", ""))

func add_member(household_id: StringName, npc_id: StringName) -> bool:
	if not _households.has(household_id) or not NPCLifeDirector.has_profile(npc_id) or _membership.has(npc_id):
		return false
	var household: Dictionary = _households[household_id]
	var members: Array = household.get("members", [])
	members.append(String(npc_id))
	household["members"] = members
	_households[household_id] = household
	_membership[npc_id] = String(household_id)
	member_joined.emit(household_id, npc_id)
	_save_state()
	return true

func remove_member(npc_id: StringName) -> bool:
	if not _membership.has(npc_id):
		return false
	var household_id := StringName(_membership[npc_id])
	var household: Dictionary = _households.get(household_id, {})
	var members: Array = household.get("members", [])
	members.erase(String(npc_id))
	household["members"] = members
	_households[household_id] = household
	_membership.erase(npc_id)
	member_left.emit(household_id, npc_id)
	_save_state()
	return true

func household_of(npc_id: StringName) -> StringName:
	return StringName(_membership.get(npc_id, ""))

func members(household_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	if not _households.has(household_id):
		return result
	for member in (_households[household_id] as Dictionary).get("members", []):
		result.append(StringName(member))
	return result

func household_count() -> int:
	return _households.size()

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("households", "records", _households)
	config.set_value("households", "membership", _membership)
	config.save(SAVE_PATH)

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var records: Variant = config.get_value("households", "records", {})
	var membership: Variant = config.get_value("households", "membership", {})
	if records is Dictionary and membership is Dictionary:
		_households = records
		_membership = membership
