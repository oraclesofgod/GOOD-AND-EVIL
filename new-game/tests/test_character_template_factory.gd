extends SceneTree

const Factory = preload("res://scripts/character/character_template_factory.gd")
const Appearance = preload("res://scripts/character/npc_appearance_profile.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var ids: Array[StringName] = Factory.list_template_ids()
	if not _expect(ids.size() == 12, "The curated character template catalog must expose all twelve approved role presets."):
		_finish()
		return
	var profiles: Array[Dictionary] = []
	for template_id in ids:
		if not _expect(Factory.validate_template(template_id).is_empty(), "Every curated character template must pass its schema checks: %s" % template_id):
			_finish()
			return
		var profile: Dictionary = Factory.create(template_id, "template_test_%s" % template_id, [], 17)
		if not _expect(not profile.is_empty() and profile.get("template_id") == template_id, "Every character template must create a stable appearance profile: %s" % template_id):
			_finish()
			return
		if not _expect(profile.get("role") != null and profile.get("age_band") in Appearance.AGE_BANDS and profile.get("body_frame") in Appearance.BODY_FRAMES, "Generated profile must have valid role, age and body-foundation metadata."):
			_finish()
			return
		profiles.append(profile)
		var repeated: Dictionary = Factory.create(template_id, "template_test_%s" % template_id, [], 17)
		if not _expect(profile == repeated, "The same identity and variation salt must produce a deterministic appearance profile."):
			_finish()
			return
	var base := Factory.create(&"neighbour", "crowd_base_001", [], 0)
	var distinct := Factory.create(&"neighbour", "crowd_neighbour_002", [base], 0)
	if not _expect(not distinct.is_empty() and Appearance.profile_distance(base, distinct) > 0, "Crowd-aware profile generation must create a distinct resident appearance."):
		_finish()
		return
	if not _expect(Factory.create(&"unknown_role", "bad_identity").is_empty() and Factory.create(&"neighbour", "").is_empty(), "Unknown templates and empty identities must be rejected."):
		_finish()
		return
	print("PASS: all twelve reusable character role presets, deterministic appearance profiles, crowd variation and invalid input rejection.")
	_finish(0)

func _finish(exit_code: int = 1) -> void:
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("CHARACTER TEMPLATE FACTORY TEST FAILURE: " + message)
	return false
