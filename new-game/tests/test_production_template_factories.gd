extends SceneTree

const CharacterFactory = preload("res://scripts/character/character_template_factory.gd")
const DistrictCatalog = preload("res://scripts/world/district_template_catalog.gd")


func _initialize() -> void:
	var character_ids := CharacterFactory.list_template_ids()
	if not _expect(character_ids.size() >= 10, "Character factory should expose a useful starter library."):
		return
	for template_id in character_ids:
		if not _expect(CharacterFactory.validate_template(template_id).is_empty(), "Character template failed validation: %s" % template_id):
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
	print("PASS: reusable character archetypes and six validated district templates.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("PRODUCTION TEMPLATE TEST FAILURE: " + message)
	quit(1)
	return false
