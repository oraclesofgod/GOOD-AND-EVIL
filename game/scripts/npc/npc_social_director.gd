extends Node
class_name GoodAndEvilNPCSocialDirector

## Lightweight NPC-to-NPC social simulation. Agents report their current
## positions/activity; nearby compatible residents form short social encounters.
signal interaction_started(first_id: StringName, second_id: StringName, interaction: StringName)
signal interaction_completed(first_id: StringName, second_id: StringName, interaction: StringName)
signal social_relationship_changed(first_id: StringName, second_id: StringName, trust: int, friendship: int)

const SOCIAL_RADIUS := 3.2
const INTERACTION_DURATION := 5.0
const PAIR_COOLDOWN := 18.0
const SOCIAL_ACTIVITIES := [&"socialise", &"shop", &"eat", &"rest", &"work", &"talk"]

var _active: Dictionary = {}
var _cooldowns: Dictionary = {}
var _relationships: Dictionary = {}
var _family_links: Dictionary = {}
const SAVE_PATH := "user://npc_social_state.cfg"

func _ready() -> void:
	_load_state()

func _exit_tree() -> void:
	_save_state()

func _process(delta: float) -> void:
	for pair_key in _active.keys():
		var session: Dictionary = _active[pair_key]
		session.elapsed = float(session.elapsed) + delta
		if float(session.elapsed) >= INTERACTION_DURATION:
			_finish_pair(String(pair_key), session)

	for pair_key in _cooldowns.keys():
		_cooldowns[pair_key] = maxf(0.0, float(_cooldowns[pair_key]) - delta)
		if float(_cooldowns[pair_key]) <= 0.0:
			_cooldowns.erase(pair_key)

func observe_agent(npc_id: StringName, position: Vector3, activity: StringName) -> void:
	if npc_id == &"" or not SOCIAL_ACTIVITIES.has(activity):
		return
	var candidates := NPCRegistry.all_npcs()
	for candidate in candidates:
		if not candidate is GoodAndEvilNPCAgent or candidate == NPCRegistry.get_npc(npc_id):
			continue
		var other := candidate as GoodAndEvilNPCAgent
		var other_id := other.npc_id
		if other_id == &"" or not NPCLifeDirector.has_profile(other_id):
			continue
		var other_activity := other.current_activity
		if not SOCIAL_ACTIVITIES.has(other_activity):
			continue
		if position.distance_to(other.global_position) > SOCIAL_RADIUS:
			continue
		_start_pair(npc_id, other_id, _interaction_for(activity, other_activity))

func start_interaction(first_id: StringName, second_id: StringName, interaction: StringName) -> bool:
	if first_id == second_id or not NPCLifeDirector.has_profile(first_id) or not NPCLifeDirector.has_profile(second_id) or interaction == &"":
		return false
	var key := _pair_key(first_id, second_id)
	if _active.has(key) or _cooldowns.has(key):
		return false
	_start_pair(first_id, second_id, interaction)
	return true

func _start_pair(first_id: StringName, second_id: StringName, interaction: StringName) -> void:
	var key := _pair_key(first_id, second_id)
	if _active.has(key) or _cooldowns.has(key):
		return
	_active[key] = {"first": first_id, "second": second_id, "kind": interaction, "elapsed": 0.0}
	interaction_started.emit(first_id, second_id, interaction)

func _finish_pair(key: String, session: Dictionary) -> void:
	_active.erase(key)
	_cooldowns[key] = PAIR_COOLDOWN
	var first_id := StringName(session.first)
	var second_id := StringName(session.second)
	var state := _relationships.get(key, {"trust": 0, "friendship": 0}) as Dictionary
	state = state.duplicate(true)
	var empathy_bonus := int(round(float(NPCLifeDirector.personality_trait(first_id, &"empathy") + NPCLifeDirector.personality_trait(second_id, &"empathy")) / 200.0))
	var sociability_bonus := int(round(float(NPCLifeDirector.personality_trait(first_id, &"sociability") + NPCLifeDirector.personality_trait(second_id, &"sociability")) / 200.0))
	state.trust = clampi(int(state.trust) + 1 + empathy_bonus, -100, 100)
	state.friendship = clampi(int(state.friendship) + 2 + sociability_bonus, -100, 100)
	_relationships[key] = state
	_save_state()
	social_relationship_changed.emit(first_id, second_id, int(state.trust), int(state.friendship))
	interaction_completed.emit(first_id, second_id, StringName(session.kind))
	NPCLifeDirector.remember_event(first_id, StringName("npc_%s_%s" % [second_id, session.kind]), {"other_npc": second_id, "interaction": session.kind})
	NPCLifeDirector.remember_event(second_id, StringName("npc_%s_%s" % [first_id, session.kind]), {"other_npc": first_id, "interaction": session.kind})

func relationship(first_id: StringName, second_id: StringName) -> Dictionary:
	if first_id == second_id or first_id == &"" or second_id == &"":
		return {"trust": 0, "friendship": 0}
	return (_relationships.get(_pair_key(first_id, second_id), {"trust": 0, "friendship": 0}) as Dictionary).duplicate(true)

func active_interaction_count() -> int:
	return _active.size()


func set_family_relation(first_id: StringName, second_id: StringName, relation: StringName) -> bool:
	if first_id == second_id or not NPCLifeDirector.has_profile(first_id) or not NPCLifeDirector.has_profile(second_id):
		return false
	if relation == &"":
		return false
	_family_links[_pair_key(first_id, second_id)] = {"first": String(first_id), "second": String(second_id), "relation": String(relation)}
	_save_state()
	return true

func family_relation(first_id: StringName, second_id: StringName) -> StringName:
	if first_id == second_id:
		return &""
	var link: Dictionary = _family_links.get(_pair_key(first_id, second_id), {})
	if link.is_empty():
		return &""
	return StringName(link.get("relation", ""))

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("social", "relationships", _relationships)
	config.set_value("social", "family_links", _family_links)
	config.save(SAVE_PATH)

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var saved_relationships: Variant = config.get_value("social", "relationships", {})
	var saved_family: Variant = config.get_value("social", "family_links", {})
	if saved_relationships is Dictionary:
		_relationships = saved_relationships
	if saved_family is Dictionary:
		_family_links = saved_family

func _pair_key(first_id: StringName, second_id: StringName) -> String:
	var first := String(first_id)
	var second := String(second_id)
	return first + "|" + second if first < second else second + "|" + first

func _interaction_for(first_activity: StringName, second_activity: StringName) -> StringName:
	if first_activity == &"work" and second_activity == &"work":
		return &"cooperate"
	if first_activity == &"shop" or second_activity == &"shop":
		return &"neighbourly_exchange"
	if first_activity == &"eat" and second_activity == &"eat":
		return &"shared_meal"
	return &"conversation"
