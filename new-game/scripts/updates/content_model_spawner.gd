extends RefCounted
class_name ContentModelSpawner
## Instantiates a self-contained GLB from an activated, indexed content pack.
## Callers provide placement; this class never interprets remote scripts or scenes.

static func spawn_model(
	registry: ContentRuntimeRegistry,
	parent: Node3D,
	pack_id: String,
	relative_path: String,
	instance_name: StringName = &"",
	local_transform: Transform3D = Transform3D.IDENTITY
) -> Dictionary:
	if registry == null:
		return {"node": null, "error": "Content runtime registry is required."}
	if parent == null or not is_instance_valid(parent):
		return {"node": null, "error": "A valid Node3D parent is required."}
	if pack_id.strip_edges().is_empty() or relative_path.strip_edges().is_empty():
		return {"node": null, "error": "Pack ID and model path are required."}
	var model := registry.load_glb_scene(pack_id, relative_path)
	if model == null:
		return {"node": null, "error": "The indexed GLB could not be loaded safely."}
	model.name = String(instance_name) if not instance_name.is_empty() else relative_path.get_file().get_basename()
	model.transform = local_transform
	parent.add_child(model)
	return {"node": model, "error": ""}
