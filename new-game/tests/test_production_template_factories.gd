extends SceneTree

const CharacterFactory = preload("res://scripts/character/character_template_factory.gd")
const DistrictCatalog = preload("res://scripts/world/district_template_catalog.gd")
const Appearance = preload("res://scripts/character/npc_appearance_profile.gd")


func _initialize() -> void:
	var character_ids := CharacterFactory.list_template_ids()
	if not _expect(character_ids.size() == 12, "Character factory should expose a useful starter library."):
		return
	for template_id in character_ids:
		if not _expect(CharacterFactory.validate_template(template_id).is_empty(), "Character template failed validation: %s" % template_id):
			return
		var generated := CharacterFactory.create(template_id, "npc_template_%s" % template_id, [], 31)
		var repeated_generated := CharacterFactory.create(template_id, "npc_template_%s" % template_id, [], 31)
		if not _expect(not generated.is_empty() and generated == repeated_generated, "Every role preset must generate a deterministic appearance profile: %s" % template_id):
			return
		if not _expect(generated.get("body_frame") in Appearance.BODY_FRAMES and generated.get("age_band") in Appearance.AGE_BANDS, "Generated profile must use a supported body foundation and age band: %s" % template_id):
			return
	var first := CharacterFactory.create(&"market_trader", "npc_market_001")
	var repeated := CharacterFactory.create(&"market_trader", "npc_market_001")
	var second := CharacterFactory.create(&"market_trader", "npc_market_002")
	if not _expect(not first.is_empty() and first == repeated, "Character template output must be deterministic for a stable identity."):
		return
	if not _expect(first.get("template_id") == &"market_trader" and first.get("social_context") == &"market", "Character template metadata must be retained in the profile."):
		return
	if not _expect(first.get("identity_id") != second.get("identity_id"), "Generated characters must retain separate stable identities."):
		return

	var male_foundation_profile := CharacterFactory.create(&"neighbour", "npc_male_foundation_001", [], 4, &"male")
	var female_foundation_profile := CharacterFactory.create(&"neighbour", "npc_female_foundation_001", [], 4, &"female")
	if not _expect(male_foundation_profile.get("body_frame") == &"male" and female_foundation_profile.get("body_frame") == &"female", "Character appearance profiles must bind to the explicitly selected independent male or female foundation."):
		return
	if not _expect(CharacterFactory.create(&"neighbour", "npc_invalid_foundation_001", [], 4, &"unknown").is_empty(), "Unsupported character foundation selections must fail closed."):
		return

	var crowd_distinct := CharacterFactory.create(&"market_trader", "npc_market_003", [first, second])
	var crowd_distinct_repeat := CharacterFactory.create(&"market_trader", "npc_market_003", [first, second], 17)
	var crowd_distinct_repeat_again := CharacterFactory.create(&"market_trader", "npc_market_003", [first, second], 17)
	var crowd_distinct_expected := Appearance.create_distinct("npc_market_003", &"trader", &"adult", [first, second], 24, 17)
	crowd_distinct_expected["template_id"] = &"market_trader"
	crowd_distinct_expected["behaviour_preset"] = &"busy"
	crowd_distinct_expected["social_context"] = &"market"
	crowd_distinct_expected["wardrobe_family"] = &"market_practical"
	if not _expect(crowd_distinct_repeat == crowd_distinct_repeat_again and crowd_distinct_repeat == crowd_distinct_expected, "Crowd-aware generation must honour the caller variation salt deterministically."):
		return
	var crowd_male := CharacterFactory.create(&"market_trader", "npc_market_004", [first, second], 9, &"male")
	if not _expect(crowd_male.get("body_frame") == &"male", "Explicit male foundation selection must also hold during crowd-aware generation."):
		return
	if not _expect(not crowd_distinct.is_empty() and Appearance.profile_distance(crowd_distinct, first) > 0 and Appearance.profile_distance(crowd_distinct, second) > 0, "Crowd-aware appearance generation must distinguish a new resident from nearby characters."):
		return
	if not _expect(CharacterFactory.create(&"unknown_template", "npc_invalid").is_empty() and CharacterFactory.create(&"market_trader", "").is_empty(), "Unknown templates and empty identity IDs must be rejected."):
		return

	var district_ids := DistrictCatalog.list_template_ids()
	if not _expect(district_ids.size() >= 6, "District catalog should include the starter world archetypes."):
		return
	for template_id in district_ids:
		if not _expect(DistrictCatalog.validate_template(template_id).is_empty(), "District template failed validation: %s" % template_id):
			return
		var seed_a := DistrictCatalog.create_district_seed(template_id, "district_alpha")
		var seed_b := DistrictCatalog.create_district_seed(template_id, "district_alpha")
		if not _expect(seed_a == seed_b, "District layout seed must be stable for the same district identity."):
			return
	if not _expect(DistrictCatalog.create_district_seed(&"unknown", "district_bad").is_empty(), "Unknown district templates must fail closed."):
		return
	print("PASS: twelve reusable character archetypes, deterministic crowd-distinct appearances and six validated district templates.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("PRODUCTION TEMPLATE TEST FAILURE: " + message)
	quit(1)
	return false
