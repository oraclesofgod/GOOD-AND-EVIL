class_name NPCBehaviourPresetFactory
extends RefCounted
## Reusable role-linked behaviour presets for the curated human character templates.
## Presets provide semantic goals; authored action targets still perform the world actions.

const CharacterFactory = preload("res://scripts/character/character_template_factory.gd")

const PRESETS := {
	&"busy": {"context": &"market", "role_action": &"serve_customers", "work_weight": 1.45, "social_weight": 0.9, "safety_weight": 1.0},
	&"experienced": {"context": &"market", "role_action": &"manage_market_stall", "work_weight": 1.35, "social_weight": 0.8, "safety_weight": 1.15},
	&"purposeful": {"context": &"commercial", "role_action": &"complete_office_tasks", "work_weight": 1.5, "social_weight": 0.7, "safety_weight": 1.0},
	&"alert": {"context": &"public_safety", "role_action": &"patrol_public_area", "work_weight": 1.2, "social_weight": 0.6, "safety_weight": 1.6},
	&"focused": {"context": &"industrial", "role_action": &"repair_equipment", "work_weight": 1.5, "social_weight": 0.55, "safety_weight": 1.1},
	&"observant": {"context": &"transport", "role_action": &"drive_route", "work_weight": 1.25, "social_weight": 0.7, "safety_weight": 1.3},
	&"social": {"context": &"education", "role_action": &"attend_class", "work_weight": 1.15, "social_weight": 1.5, "safety_weight": 0.9},
	&"relaxed": {"context": &"residential", "role_action": &"household_tasks", "work_weight": 0.85, "social_weight": 1.1, "safety_weight": 1.0},
	&"measured": {"context": &"residential", "role_action": &"community_errand", "work_weight": 0.9, "social_weight": 1.0, "safety_weight": 1.15},
	&"guarded": {"context": &"street", "role_action": &"leave_crowded_area", "work_weight": 0.7, "social_weight": 0.55, "safety_weight": 1.55}
}

static func list_preset_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for preset_id in PRESETS:
		ids.append(preset_id)
	ids.sort()
	return ids

static func validate_preset(preset_id: StringName) -> PackedStringArray:
	var errors := PackedStringArray()
	if not PRESETS.has(preset_id):
		errors.append("Unknown NPC behaviour preset: %s" % preset_id)
		return errors
	var preset: Dictionary = PRESETS[preset_id]
	for key in ["context", "role_action", "work_weight", "social_weight", "safety_weight"]:
		if not preset.has(key):
			errors.append("NPC behaviour preset %s is missing %s." % [preset_id, key])
	if StringName(preset.get("context", &"")).is_empty() or StringName(preset.get("role_action", &"")).is_empty():
		errors.append("NPC behaviour preset %s requires context and semantic role action IDs." % preset_id)
	for key in ["work_weight", "social_weight", "safety_weight"]:
		var weight: Variant = preset.get(key, null)
		if (typeof(weight) != TYPE_FLOAT and typeof(weight) != TYPE_INT) or not is_finite(float(weight)) or float(weight) <= 0.0 or float(weight) > 100.0:
			errors.append("NPC behaviour preset %s has an invalid %s." % [preset_id, key])
	return errors

static func get_context_tag(preset_id: StringName) -> StringName:
	if not PRESETS.has(preset_id):
		return &""
	return StringName(PRESETS[preset_id].get("context", &""))

static func create(preset_id: StringName) -> NPCBehaviourProfile:
	if not validate_preset(preset_id).is_empty():
		return null
	var preset: Dictionary = PRESETS[preset_id]
	var profile := NPCBehaviourProfile.new()
	profile.profile_id = StringName("npc_behaviour_%s" % preset_id)
	profile.need_definitions = [
		{"id": "hunger", "initial_value": 1.0, "decay_per_game_hour": 0.012},
		{"id": "energy", "initial_value": 0.92, "decay_per_game_hour": 0.009},
		{"id": "social", "initial_value": 0.78, "decay_per_game_hour": 0.006},
		{"id": "safety", "initial_value": 0.95, "decay_per_game_hour": 0.002},
		{"id": "work", "initial_value": 0.82, "decay_per_game_hour": 0.018}
	]
	profile.goal_definitions = [
		{"id": "satisfy_hunger", "need_id": "hunger", "action_id": "seek_food", "threshold": 0.38, "weight": 1.25},
		{"id": "recover_energy", "need_id": "energy", "action_id": "seek_rest", "threshold": 0.28, "weight": 1.35},
		{"id": "maintain_social_links", "need_id": "social", "action_id": "socialise", "threshold": 0.32, "weight": float(preset["social_weight"])},
		{"id": "role_activity", "need_id": "work", "action_id": String(preset["role_action"]), "threshold": 0.42, "weight": float(preset["work_weight"]), "required_context_tags": [str(preset["context"])]},
		{"id": "seek_weather_shelter", "need_id": "safety", "action_id": "seek_shelter", "threshold": 0.55, "weight": float(preset["safety_weight"]), "any_context_tags": ["weather_rain", "weather_storm", "weather_heavy"]}
	]
	if not profile.is_valid():
		return null
	return profile

static func create_for_character_template(template_id: StringName) -> NPCBehaviourProfile:
	if not CharacterFactory.TEMPLATES.has(template_id):
		return null
	var template: Dictionary = CharacterFactory.TEMPLATES[template_id]
	return create(StringName(template.get("behaviour", &"")))
