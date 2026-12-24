extends SceneTree

const ResidentDirector = preload("res://scripts/world/world_district_resident_director.gd")
const ActorCatalog = preload("res://scripts/world/world_actor_scene_catalog.gd")

func _initialize() -> void:
	var district := Node3D.new()
	district.name = "TestDistrict"
	root.add_child(district)
	var director := ResidentDirector.new()
	director.region_id = &"test_market_district"
	director.max_active_residents = 4
	director.spawn_slots = PackedVector3Array([Vector3.ZERO, Vector3(2, 0, 0)])
	director.auto_populate_on_ready = false
	district.add_child(director)
	if not _expect(director.populate_district() == 0, "A missing approved scene catalog must never fabricate district residents."):
		return
	if not _expect(director.get_resident_count() == 0, "A rejected population plan must leave the district empty."):
		return
	var catalog := ActorCatalog.new()
	director.scene_catalog = catalog
	if not _expect(director.populate_district() == 0, "An empty approved scene catalog must never spawn residents."):
		return
	if not _expect(director.get_resident_count() == 0, "An empty catalog must keep the active resident count at zero."):
		return
	var first_id: StringName = director.call("_make_entity_id", 0, &"market_resident")
	var repeated_id: StringName = director.call("_make_entity_id", 0, &"market_resident")
	var second_id: StringName = director.call("_make_entity_id", 1, &"market_resident")
	if not _expect(first_id == repeated_id and first_id != second_id, "District resident IDs must be deterministic and unique per spawn slot."):
		return
	district.free()
	print("PASS: district resident director fails closed without approved scenes and produces stable slot identities.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("DISTRICT RESIDENT DIRECTOR TEST FAILURE: " + message)
	quit(1)
	return false
