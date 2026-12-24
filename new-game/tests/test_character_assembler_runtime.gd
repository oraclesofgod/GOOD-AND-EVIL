extends SceneTree

const Definition = preload("res://scripts/character/character_asset_definition.gd")
const Catalog = preload("res://scripts/character/character_asset_catalog.gd")
const Assembler = preload("res://scripts/character/character_assembler.gd")
const Profile = preload("res://scripts/character/npc_appearance_profile.gd")
const AssemblyPlan = preload("res://scripts/character/npc_appearance_assembly_plan.gd")

const SLOT_TYPES := {
	"body": Definition.AssetType.BODY,
	"head": Definition.AssetType.HEAD,
	"hair": Definition.AssetType.HAIR,
	"outfit": Definition.AssetType.OUTFIT,
}


func _initialize() -> void:
	var fixture_path := "user://good_and_evil_assembler_fixture.tscn"
	var fixture_root := Node3D.new()
	fixture_root.name = "FixturePart"
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "FixtureMesh"
	mesh_instance.mesh = CapsuleMesh.new()
	fixture_root.add_child(mesh_instance)
	mesh_instance.owner = fixture_root
	var packed := PackedScene.new()
	if not _expect(packed.pack(fixture_root) == OK, "A runtime modular-scene fixture must pack successfully."):
		fixture_root.free()
		return
	fixture_root.free()
	if not _expect(ResourceSaver.save(packed, fixture_path) == OK, "A runtime modular-scene fixture must save successfully."):
		return

	var catalog := Catalog.new()
	var asset_map := {}
	for slot in SLOT_TYPES:
		var asset_id := StringName("test_%s_asset" % slot)
		var definition := Definition.new()
		definition.asset_id = asset_id
		definition.asset_type = SLOT_TYPES[slot]
		definition.rig_family = &"test_npc_rig"
		definition.skeleton_profile = &"test_npc_skeleton"
		definition.compatible_body_frames.assign([0])
		definition.scene_path = fixture_path
		definition.provenance_id = &"automated_test_fixture"
		if not _expect(catalog.register_asset(definition).is_empty(), "Runtime test asset metadata must register."):
			return
		asset_map[slot] = asset_id

	var character_root := Node3D.new()
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	character_root.add_child(skeleton)
	skeleton.add_bone("Root")
	var assembler := Assembler.new()
	var profile := Profile.create("runtime_assembly_npc_001", &"resident", &"adult")
	var assembly_errors := AssemblyPlan.validate_and_assemble(
		character_root,
		skeleton,
		profile,
		asset_map,
		catalog,
		assembler,
		&"test_npc_rig",
		&"test_npc_skeleton"
	)
	if not _expect(assembly_errors.is_empty(), "A fully compatible runtime modular set must assemble. Errors: %s" % "; ".join(assembly_errors)):
		character_root.free()
		return
	var assembled_parts := character_root.get_children().filter(func(child: Node) -> bool: return child.is_in_group(Assembler.PART_GROUP))
	if not _expect(assembled_parts.size() == 4, "The runtime assembler must attach all four required modular parts."):
		character_root.free()
		return
	for part in assembled_parts:
		var meshes: Array = part.find_children("*", "MeshInstance3D", true, false)
		if not _expect(meshes.size() == 1 and (meshes[0] as MeshInstance3D).mesh != null, "Every attached modular part must contain a valid mesh."):
			character_root.free()
			return
		if not _expect((meshes[0] as MeshInstance3D).skeleton == (meshes[0] as MeshInstance3D).get_path_to(skeleton), "Every modular mesh must point to the shared character skeleton."):
			character_root.free()
			return

	var existing_part_ids := PackedStringArray()
	for part in assembled_parts:
		existing_part_ids.append(part.name)
	var failed_update := assembler.assemble(
		character_root,
		skeleton,
		catalog,
		[&"test_body_asset", &"missing_asset"],
		0,
		&"test_npc_rig",
		&"test_npc_skeleton"
	)
	if not _expect(not failed_update.is_empty(), "An incomplete replacement set must be rejected."):
		character_root.free()
		return
	var remaining_parts := character_root.get_children().filter(func(child: Node) -> bool: return child.is_in_group(Assembler.PART_GROUP))
	if not _expect(remaining_parts.size() == 4, "A failed replacement must preserve the previously assembled character."):
		character_root.free()
		return

	character_root.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fixture_path))
	print("PASS: runtime modular character assembly, shared-skeleton assignment and transactional replacement.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("CHARACTER ASSEMBLER RUNTIME TEST FAILURE: " + message)
	quit(1)
	return false
