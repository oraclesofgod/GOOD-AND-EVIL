extends SceneTree

func _initialize() -> void:
	var households := HouseholdEngine.new()
	var relationships := RelationshipEngine.new()
	if not households.create_household(&"home_a", &"district_a", &"family", &"residence_01"):
		_fail("Household creation failed.")
		return
	if not households.add_member(&"home_a", &"person_a") or not households.add_member(&"home_a", &"person_b"):
		_fail("Household membership failed.")
		return
	if households.add_member(&"home_a", &"person_a"):
		_fail("Duplicate household membership was accepted.")
		return
	if not households.set_residence(&"home_a", &"residence_02"):
		_fail("Household residence update failed.")
		return
	if households.move_household(&"home_a", &"district_b"):
		_fail("A populated household must not move without coordinated population ownership.")
		return
	if not households.create_household(&"home_b", &"district_a", &"shared"):
		_fail("Second household creation failed.")
		return
	if not households.move_household(&"home_b", &"district_b"):
		_fail("An empty household region move failed.")
		return
	if not households.transfer_member(&"person_b", &"home_b"):
		_fail("Household transfer failed.")
		return
	var household_snapshot := households.create_snapshot()
	var restored_households := HouseholdEngine.new()
	if not restored_households.restore_snapshot(household_snapshot) or restored_households.get_household_for_member(&"person_b") != &"home_b":
		_fail("Household snapshot restore failed.")
		return
	if not relationships.set_relationship(&"person_a", &"person_b", &"family", 0.4, 0.6, 0.8):
		_fail("Relationship creation failed.")
		return
	if not relationships.adjust_relationship(&"person_b", &"person_a", 0.2, -0.1, 0.3):
		_fail("Relationship adjustment failed.")
		return
	var relation := relationships.get_relationship(&"person_a", &"person_b")
	if not is_equal_approx(float(relation["affinity"]), 0.6) or not is_equal_approx(float(relation["trust"]), 0.5) or not is_equal_approx(float(relation["familiarity"]), 1.0):
		_fail("Pair lookup or bounded relationship adjustment failed.")
		return
	var relationship_snapshot := relationships.create_snapshot()
	var restored_relationships := RelationshipEngine.new()
	if not restored_relationships.restore_snapshot(relationship_snapshot) or restored_relationships.get_relationship_count() != 1:
		_fail("Relationship snapshot restore failed.")
		return
	if relationships.remove_entity(&"person_a") != 1 or relationships.get_relationship_count() != 0:
		_fail("Entity relationship cleanup failed.")
	print("PASS: household membership, transfer, residence/region changes, pairwise social state and snapshot round trips.")
	quit(0)

func _fail(message: String) -> void:
	push_error("HOUSEHOLD/RELATIONSHIP TEST FAILURE: " + message)
	quit(1)
