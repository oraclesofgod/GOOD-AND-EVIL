extends Node
class_name GoodAndEvilNPCLifeDirector

## Data-driven daily-life scheduler. It resolves what an NPC should be doing;
## authored NPC scenes and navigation are integrated separately, never replaced
## with primitive placeholder people.

enum SimulationTier { STORY, RESIDENT, CROWD }

const STORY_RADIUS := 45.0
const RESIDENT_RADIUS := 140.0
const STORY_TICK := 0.20
const RESIDENT_TICK := 1.0
const CROWD_TICK := 4.0

var _profiles: Dictionary = {}
var _elapsed: Dictionary = {}
var _relationships: Dictionary = {}
var _memories: Dictionary = {}
const SOCIAL_STATE_PATH := "user://npc_player_social.cfg"
const PERSONALITY_TRAITS := [&"sociability", &"empathy", &"diligence", &"courage", &"curiosity", &"patience"]

signal relationship_changed(npc_id: StringName, trust: int, friendship: int)
signal memory_recorded(npc_id: StringName, memory_id: StringName)

func _ready() -> void:
	_load_social_state()

func _load_social_state() -> void:
	var config := ConfigFile.new()
	if config.load(SOCIAL_STATE_PATH) != OK:
		return
	var relationships: Variant = config.get_value("social", "relationships", {})
	var memories: Variant = config.get_value("social", "memories", {})
	if relationships is Dictionary:
		_relationships = relationships.duplicate(true)
	if memories is Dictionary:
		_memories = memories.duplicate(true)

func _save_social_state() -> void:
	var config := ConfigFile.new()
	config.set_value("social", "relationships", _relationships)
	config.set_value("social", "memories", _memories)
	var error := config.save(SOCIAL_STATE_PATH)
	if error != OK:
		push_warning("Could not persist NPC social state: %s" % error_string(error))

func register_profile(profile: Dictionary) -> bool:
	var npc_id := StringName(profile.get("id", ""))
	if npc_id == &"" or _profiles.has(npc_id):
		return false
	var role := StringName(profile.get("role", &"resident"))
	if not [&"story", &"mission", &"resident", &"crowd"].has(role):
		return false
	var schedule: Variant = profile.get("schedule", [])
	if not schedule is Array or schedule.is_empty():
		return false
	for entry in schedule:
		if not entry is Dictionary:
			return false
		if not entry.has("start") or not entry.has("end") or not entry.has("activity"):
			return false
		if float(entry.start) < 0.0 or float(entry.start) >= 24.0:
			return false
		if float(entry.end) < 0.0 or float(entry.end) > 24.0 or is_equal_approx(float(entry.start), float(entry.end)):
			return false
	var normalized_profile := profile.duplicate(true)
	var traits: Variant = normalized_profile.get("personality", {})
	if not traits is Dictionary:
		return false
	var normalized_traits: Dictionary = {}
	for trait_id in PERSONALITY_TRAITS:
		var trait_value := int(traits.get(trait_id, 0))
		if trait_value < -100 or trait_value > 100:
			return false
		normalized_traits[trait_id] = trait_value
	for trait_key in traits.keys():
		if not PERSONALITY_TRAITS.has(StringName(trait_key)):
			return false
	normalized_profile["personality"] = normalized_traits
	var identity: Variant = normalized_profile.get("identity", {})
	if not identity is Dictionary:
		return false
	for field in ["display_name", "background_id", "dialogue_id", "visual_scene"]:
		if identity.has(field) and not identity[field] is String and not identity[field] is StringName:
			return false
		if identity.has(field) and String(identity[field]).strip_edges().is_empty():
			return false
	if identity.has("display_name") and String(identity.display_name).length() > 48:
		return false
	if identity.has("visual_scene") and not ResourceLoader.exists(String(identity.visual_scene)):
		return false
	normalized_profile["identity"] = identity.duplicate(true)
	_profiles[npc_id] = normalized_profile
	return true

func unregister_profile(npc_id: StringName) -> void:
	_profiles.erase(npc_id)
	_elapsed.erase(npc_id)

func has_profile(npc_id: StringName) -> bool:
	return _profiles.has(npc_id)

func profile(npc_id: StringName) -> Dictionary:
	return (_profiles.get(npc_id, {}) as Dictionary).duplicate(true)

func resolve_activity(npc_id: StringName, hour: float) -> Dictionary:
	if not _profiles.has(npc_id):
		return {}
	var normalized_hour := fposmod(hour, 24.0)
	var schedule: Array = _profiles[npc_id].schedule
	for entry in schedule:
		var start := float(entry.start)
		var finish := float(entry.end)
		var active := normalized_hour >= start and normalized_hour < finish
		if finish < start:
			active = normalized_hour >= start or normalized_hour < finish
		if active:
			return entry.duplicate(true)
	return {}

func simulation_tier(npc_id: StringName, distance_to_player: float) -> int:
	if not _profiles.has(npc_id):
		return SimulationTier.CROWD
	var role := StringName(_profiles[npc_id].role)
	if role == &"story" or role == &"mission":
		return SimulationTier.STORY
	if distance_to_player <= STORY_RADIUS:
		return SimulationTier.RESIDENT
	if distance_to_player <= RESIDENT_RADIUS:
		return SimulationTier.RESIDENT
	return SimulationTier.CROWD

func simulation_interval(tier: int) -> float:
	match tier:
		SimulationTier.STORY:
			return STORY_TICK
		SimulationTier.RESIDENT:
			return RESIDENT_TICK
		_:
			return CROWD_TICK

func should_simulate(npc_id: StringName, delta: float, tier: int) -> bool:
	if not _profiles.has(npc_id) or delta <= 0.0:
		return false
	var elapsed := float(_elapsed.get(npc_id, 0.0)) + delta
	var interval := simulation_interval(tier)
	if elapsed < interval:
		_elapsed[npc_id] = elapsed
		return false
	_elapsed[npc_id] = fmod(elapsed, interval)
	return true

func profile_count() -> int:
	return _profiles.size()

## Social state is keyed by stable NPC identity and survives agent scene unloads
## for the lifetime of the director. Story persistence is handled by save service.
func relationship(npc_id: StringName) -> Dictionary:
	return (_relationships.get(npc_id, {"trust": 0, "friendship": 0}) as Dictionary).duplicate(true)

func adjust_relationship(npc_id: StringName, trust_delta: int, friendship_delta: int) -> bool:
	if not _profiles.has(npc_id):
		return false
	var state := relationship(npc_id)
	state["trust"] = clampi(int(state.trust) + trust_delta, -100, 100)
	state["friendship"] = clampi(int(state.friendship) + friendship_delta, -100, 100)
	_relationships[npc_id] = state
	_save_social_state()
	relationship_changed.emit(npc_id, int(state.trust), int(state.friendship))
	return true

func remember_event(npc_id: StringName, memory_id: StringName, details: Dictionary = {}) -> bool:
	if not _profiles.has(npc_id) or memory_id == &"":
		return false
	if not _memories.has(npc_id):
		_memories[npc_id] = {}
	var npc_memories: Dictionary = _memories[npc_id]
	if npc_memories.has(memory_id):
		return false
	npc_memories[memory_id] = details.duplicate(true)
	_memories[npc_id] = npc_memories
	_save_social_state()
	memory_recorded.emit(npc_id, memory_id)
	return true

func has_memory(npc_id: StringName, memory_id: StringName) -> bool:
	return _memories.has(npc_id) and (_memories[npc_id] as Dictionary).has(memory_id)

func memory(npc_id: StringName, memory_id: StringName) -> Dictionary:
	if not has_memory(npc_id, memory_id):
		return {}
	return ((_memories[npc_id] as Dictionary)[memory_id] as Dictionary).duplicate(true)

func identity(npc_id: StringName) -> Dictionary:
	if not _profiles.has(npc_id):
		return {}
	return (_profiles[npc_id].get("identity", {}) as Dictionary).duplicate(true)

func display_name(npc_id: StringName) -> String:
	var data := identity(npc_id)
	return String(data.get("display_name", ""))

func personality(npc_id: StringName) -> Dictionary:
	if not _profiles.has(npc_id):
		return {}
	return (_profiles[npc_id].get("personality", {}) as Dictionary).duplicate(true)

func personality_trait(npc_id: StringName, trait_id: StringName) -> int:
	if not PERSONALITY_TRAITS.has(trait_id) or not _profiles.has(npc_id):
		return 0
	var traits: Dictionary = _profiles[npc_id].get("personality", {})
	return int(traits.get(trait_id, 0))
