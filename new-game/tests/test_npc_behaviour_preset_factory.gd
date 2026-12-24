extends SceneTree

const Factory = preload("res://scripts/behaviour/npc_behaviour_preset_factory.gd")
const BehaviourEngineScript = preload("res://scripts/behaviour/npc_behaviour_engine.gd")
const CharacterFactory = preload("res://scripts/character/character_template_factory.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var preset_ids: Array[StringName] = Factory.list_preset_ids()
	if not _expect(preset_ids.size() == 10, "The reusable behaviour factory must expose all ten curated role presets."):
		_finish()
		return
	for preset_id in preset_ids:
		if not _expect(Factory.validate_preset(preset_id).is_empty(), "Behaviour preset metadata must validate: %s" % preset_id):
			_finish()
			return
		var profile := Factory.create(preset_id)
		if not _expect(profile != null and profile.is_valid() and profile.need_definitions.size() == 5, "Each behaviour preset must create a valid five-need profile: %s" % preset_id):
			_finish()
			return
		var preset: Dictionary = Factory.PRESETS[preset_id]
		var work_state := {"hunger": 1.0, "energy": 1.0, "social": 1.0, "safety": 1.0, "work": 0.1}
		var role_goal := BehaviourEngineScript.choose_goal(profile, work_state, PackedStringArray([str(preset["context"])]))
		if not _expect(role_goal.get("action_id") == str(preset["role_action"]), "Role-specific context must unlock the intended semantic work action: %s" % preset_id):
			_finish()
			return
		var shelter_state := {"hunger": 1.0, "energy": 1.0, "social": 1.0, "safety": 0.1, "work": 1.0}
		var shelter_goal := BehaviourEngineScript.choose_goal(profile, shelter_state, PackedStringArray(["weather_storm"]))
		if not _expect(shelter_goal.get("action_id") == "seek_shelter", "Weather context must unlock the shared shelter reaction: %s" % preset_id):
			_finish()
			return
	for template_id in CharacterFactory.list_template_ids():
		var template_profile := Factory.create_for_character_template(template_id)
		if not _expect(template_profile != null and template_profile.is_valid(), "Every character archetype must resolve to a valid NPC behaviour preset: %s" % template_id):
			_finish()
			return
	if not _expect(Factory.create(&"unknown_preset") == null and Factory.create_for_character_template(&"unknown_template") == null, "Unknown behaviour and character templates must fail closed."):
		_finish()
		return
	print("PASS: ten role-linked NPC behaviour presets, character-template mapping, contextual work goals and weather shelter reactions.")
	_finish(0)

func _finish(exit_code: int = 1) -> void:
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC BEHAVIOUR PRESET TEST FAILURE: " + message)
	return false
