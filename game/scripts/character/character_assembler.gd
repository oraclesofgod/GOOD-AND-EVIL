class_name CharacterAssembler
extends RefCounted
## Instantiates approved modular scenes onto one shared character skeleton.
## Fails closed: existing parts are preserved unless the entire new set validates.

const PART_GROUP := "assembled_character_parts"


func assemble(
	character_root: Node3D,
	skeleton: Skeleton3D,
	catalog: CharacterAssetCatalog,
	asset_ids: Array[StringName],
	body_frame: int,
	expected_rig_family: StringName,
	expected_skeleton_profile: StringName
) -> PackedStringArray:
	var errors := PackedStringArray()
	if character_root == null or skeleton == null or catalog == null:
		errors.append("Character root, shared skeleton and asset catalog are required.")
		return errors
	if not character_root.is_ancestor_of(skeleton) and character_root != skeleton:
		errors.append("Shared skeleton must belong to the character root.")
		return errors
	if skeleton.get_bone_count() == 0:
		errors.append("Shared character skeleton has no bones.")
		return errors
	if asset_ids.is_empty():
		errors.append("At least one modular character asset must be selected.")
		return errors
	if expected_rig_family.is_empty() or expected_skeleton_profile.is_empty():
		errors.append("Expected rig family and skeleton profile are required.")
		return errors

	var staged: Array[Node3D] = []
	var seen_types: Dictionary = {}
	for asset_id in asset_ids:
		var definition := catalog.get_asset(asset_id)
		if definition == null:
			errors.append("Unregistered character asset: %s" % asset_id)
			continue
		if seen_types.has(definition.asset_type):
			errors.append("More than one asset selected for modular slot %s." % definition.asset_type)
			continue
		seen_types[definition.asset_type] = true
		if not definition.supports_body_frame(body_frame):
			errors.append("Asset %s does not support this body frame." % asset_id)
			continue
		if definition.rig_family != expected_rig_family:
			errors.append("Asset %s belongs to a different rig family." % asset_id)
			continue
		if definition.skeleton_profile != expected_skeleton_profile:
			errors.append("Asset %s uses a different skeleton profile." % asset_id)
			continue
		if not definition.resource_errors().is_empty():
			errors.append_array(definition.resource_errors())
			continue

		var packed := ResourceLoader.load(definition.scene_path) as PackedScene
		if packed == null:
			errors.append("Could not load modular scene for %s." % asset_id)
			continue
		var instance := packed.instantiate() as Node3D
		if instance == null:
			errors.append("Modular scene %s must have a Node3D root." % asset_id)
			continue
		var meshes := instance.find_children("*", "MeshInstance3D", true, false)
		if meshes.is_empty():
			instance.free()
			errors.append("Modular scene %s contains no MeshInstance3D." % asset_id)
			continue
		var has_invalid_mesh := false
		for mesh_node in meshes:
			var mesh_instance := mesh_node as MeshInstance3D
			if mesh_instance.mesh == null:
				has_invalid_mesh = true
				break
		if has_invalid_mesh:
			instance.free()
			errors.append("Modular scene %s contains an empty mesh instance." % asset_id)
			continue
		staged.append(instance)

	if not errors.is_empty():
		for instance in staged:
			instance.free()
		return errors

	for child in character_root.get_children():
		if child.is_in_group(PART_GROUP):
			character_root.remove_child(child)
			child.queue_free()

	for instance in staged:
		character_root.add_child(instance)
		instance.add_to_group(PART_GROUP)
		var meshes := instance.find_children("*", "MeshInstance3D", true, false)
		for mesh_node in meshes:
			var mesh_instance := mesh_node as MeshInstance3D
			mesh_instance.skeleton = mesh_instance.get_path_to(skeleton)
	return errors
