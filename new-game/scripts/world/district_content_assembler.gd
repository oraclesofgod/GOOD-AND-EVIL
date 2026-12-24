extends RefCounted
class_name DistrictContentAssembler
## Turns validated district placement records into installed, data-only GLB instances.
## Layout generation remains separate; this class only resolves and stages approved model assets.

static func assemble(
	parent: Node3D,
	registry: ContentRuntimeRegistry,
	pack_id: String,
	placements: Array
) -> Dictionary:
	if parent == null or not is_instance_valid(parent):
		return {"nodes": [], "errors": PackedStringArray(["A valid district Node3D parent is required."])}
	if registry == null or pack_id.strip_edges().is_empty():
		return {"nodes": [], "errors": PackedStringArray(["Content registry and pack ID are required."])}
	if placements.is_empty():
		return {"nodes": [], "errors": PackedStringArray(["At least one district model placement is required."])}
	var errors := PackedStringArray()
	var staged: Array[Node3D] = []
	var seen_ids: Dictionary = {}
	for index in placements.size():
		var record: Variant = placements[index]
		if not record is Dictionary:
			errors.append("District placement %d must be an object." % index)
			continue
		var asset_path := str(record.get("asset_path", "")).strip_edges()
		var instance_id := str(record.get("instance_id", "")).strip_edges()
		if asset_path.is_empty() or asset_path.get_extension().to_lower() != "glb":
			errors.append("District placement %d must reference an indexed GLB asset." % index)
			continue
		if instance_id.is_empty() or seen_ids.has(instance_id):
			errors.append("District placement %d must have a unique stable instance ID." % index)
			continue
		seen_ids[instance_id] = true
		var position_value: Variant = record.get("position", Vector3.ZERO)
		var rotation_value: Variant = record.get("rotation", Vector3.ZERO)
		var scale_value: Variant = record.get("scale", Vector3.ONE)
		if not position_value is Vector3 or not rotation_value is Vector3 or not scale_value is Vector3:
			errors.append("District placement %s has invalid transform values." % instance_id)
			continue
		if scale_value.x <= 0.0 or scale_value.y <= 0.0 or scale_value.z <= 0.0:
			errors.append("District placement %s must use positive scale values." % instance_id)
			continue
		var transform := Transform3D(Basis.from_euler(rotation_value).scaled(scale_value), position_value)
		var result := ContentModelSpawner.spawn_model(
			registry, parent, pack_id, asset_path, StringName(instance_id), transform
		)
		var model := result.get("node") as Node3D
		if model == null:
			errors.append("District placement %s could not load its approved model: %s" % [instance_id, str(result.get("error", "unknown error"))])
			continue
		staged.append(model)
	if not errors.is_empty():
		for model in staged:
			if is_instance_valid(model):
				parent.remove_child(model)
				model.free()
		return {"nodes": [], "errors": errors}
	return {"nodes": staged, "errors": PackedStringArray()}
