extends Node3D
class_name DistrictContentLayoutConsumer
## Runtime consumer for a signed district layout JSON asset in an activated content pack.
## Layout JSON contains only stable IDs, GLB paths and numeric transforms; no scripts/scenes.

@export var content_pack_id := ""
@export var layout_asset_path := ""

var _spawned_nodes: Array[Node3D] = []
var _last_error := ""

func _ready() -> void:
	add_to_group("district_content_layout_consumers")
	if not content_pack_id.is_empty() and not layout_asset_path.is_empty():
		call_deferred("refresh_layout")

func refresh_layout() -> PackedStringArray:
	var errors := PackedStringArray()
	var registry := get_tree().root.get_node_or_null("ContentRuntime") as ContentRuntimeRegistry
	if registry == null:
		errors.append("ContentRuntime autoload is unavailable.")
		_last_error = "; ".join(errors)
		return errors
	var layout := registry.read_json_object(content_pack_id, layout_asset_path)
	if layout.is_empty():
		errors.append("District layout is not installed or is not a valid JSON object.")
		_last_error = "; ".join(errors)
		return errors
	var parsed := parse_layout(layout)
	var placements: Array = parsed.get("placements", [])
	errors = parsed.get("errors", PackedStringArray())
	if not errors.is_empty():
		_last_error = "; ".join(errors)
		return errors
	var catalog_service := get_tree().root.get_node_or_null("ContentCatalogs") as ContentCatalogService
	if catalog_service == null or catalog_service.get_district_template(StringName(str(layout.get("template_id", "")))).is_empty():
		errors.append("District layout references a template that is not available in the validated catalog.")
		_last_error = "; ".join(errors)
		return errors
	var staging_root := Node3D.new()
	staging_root.name = "_DistrictContentStaging"
	add_child(staging_root)
	var result := DistrictContentAssembler.assemble(staging_root, registry, content_pack_id, placements)
	errors = result.get("errors", PackedStringArray())
	if not errors.is_empty():
		staging_root.free()
		_last_error = "; ".join(errors)
		return errors
	# Keep the previous district intact until every replacement model is loaded.
	# Then swap in one frame and preserve stable instance names.
	for old_node in _spawned_nodes:
		if is_instance_valid(old_node):
			remove_child(old_node)
			old_node.free()
	_spawned_nodes.clear()
	for node in result.get("nodes", []):
		staging_root.remove_child(node)
		add_child(node)
		_spawned_nodes.append(node)
	staging_root.free()
	_last_error = ""
	return errors

func on_content_pack_activated(installed_pack_id: String) -> void:
	if installed_pack_id == content_pack_id:
		var errors := refresh_layout()
		if not errors.is_empty():
			push_warning("District content refresh failed: %s" % "; ".join(errors))

func get_last_error() -> String:
	return _last_error

static func parse_layout(layout: Dictionary) -> Dictionary:
	var errors := PackedStringArray()
	if int(layout.get("schema_version", 0)) != 1:
		errors.append("District layout schema_version must be 1.")
	if str(layout.get("template_id", "")).strip_edges().is_empty():
		errors.append("District layout requires a template_id.")
	var raw_placements: Variant = layout.get("placements", null)
	if not raw_placements is Array or raw_placements.is_empty():
		errors.append("District layout placements must be a non-empty array.")
		return {"placements": [], "errors": errors}
	var placements: Array = []
	var seen_ids: Dictionary = {}
	for index in raw_placements.size():
		var raw: Variant = raw_placements[index]
		if not raw is Dictionary:
			errors.append("Placement %d must be an object." % index)
			continue
		var instance_id := str(raw.get("instance_id", "")).strip_edges()
		var asset_path := str(raw.get("asset_path", "")).strip_edges()
		if not _valid_id(instance_id) or seen_ids.has(instance_id):
			errors.append("Placement %d requires a unique safe instance_id." % index)
			continue
		seen_ids[instance_id] = true
		if asset_path.is_empty() or asset_path.get_extension().to_lower() != "glb" or asset_path.begins_with("/") or asset_path.contains("..") or asset_path.contains("\\"):
			errors.append("Placement %s requires a safe relative GLB asset_path." % instance_id)
			continue
		var position: Variant = _vector3_from_json(raw.get("position", [0.0, 0.0, 0.0]))
		var rotation: Variant = _vector3_from_json(raw.get("rotation", [0.0, 0.0, 0.0]))
		var scale: Variant = _vector3_from_json(raw.get("scale", [1.0, 1.0, 1.0]))
		if position == null or rotation == null or scale == null:
			errors.append("Placement %s has malformed position, rotation or scale." % instance_id)
			continue
		if scale.x <= 0.0 or scale.y <= 0.0 or scale.z <= 0.0:
			errors.append("Placement %s must have positive scale." % instance_id)
			continue
		placements.append({
			"instance_id": instance_id,
			"asset_path": asset_path,
			"position": position,
			"rotation": rotation,
			"scale": scale
		})
	if not errors.is_empty():
		return {"placements": [], "errors": errors}
	return {"placements": placements, "errors": PackedStringArray()}

static func _vector3_from_json(value: Variant) -> Variant:
	if not value is Array or value.size() != 3:
		return null
	for component in value:
		if typeof(component) != TYPE_INT and typeof(component) != TYPE_FLOAT:
			return null
		if not is_finite(float(component)):
			return null
	return Vector3(float(value[0]), float(value[1]), float(value[2]))

static func _valid_id(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^[a-zA-Z0-9][a-zA-Z0-9_-]{0,63}$")
	return not value.is_empty() and regex.search(value) != null
