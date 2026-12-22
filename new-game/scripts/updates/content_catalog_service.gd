extends Node
class_name ContentCatalogService
## Schema-validated adapters for optional, data-only district and character catalogs.
## Built-in catalogs remain authoritative; remote packs may add new IDs but cannot shadow them.

const Districts = preload("res://scripts/world/district_template_catalog.gd")
const Characters = preload("res://scripts/character/character_template_factory.gd")
const Profile = preload("res://scripts/character/npc_appearance_profile.gd")
const DISTRICT_FILE := "catalogs/district_templates.json"
const CHARACTER_FILE := "catalogs/character_templates.json"
const CATALOG_SCHEMA_VERSION := 1

var _district_templates: Dictionary = {}
var _character_templates: Dictionary = {}
var _source_packs: Dictionary = {}

func _ready() -> void:
	refresh()

func refresh() -> PackedStringArray:
	var errors := PackedStringArray()
	_district_templates.clear()
	_character_templates.clear()
	_source_packs.clear()
	var registry := get_tree().root.get_node_or_null("ContentRuntime") as ContentRuntimeRegistry
	if registry == null:
		errors.append("Content runtime registry is unavailable; remote catalogs were not loaded.")
		return errors
	for pack_id in registry.list_pack_ids():
		_load_catalog(registry, pack_id, DISTRICT_FILE, true, errors)
		_load_catalog(registry, pack_id, CHARACTER_FILE, false, errors)
	return errors

func get_district_template(template_id: StringName) -> Dictionary:
	var built_in := Districts.get_template(template_id)
	if not built_in.is_empty():
		return built_in
	return (_district_templates.get(String(template_id), {}) as Dictionary).duplicate(true)

func get_character_template(template_id: StringName) -> Dictionary:
	if Characters.TEMPLATES.has(template_id):
		return (Characters.TEMPLATES[template_id] as Dictionary).duplicate(true)
	return (_character_templates.get(String(template_id), {}) as Dictionary).duplicate(true)

func list_remote_district_template_ids() -> PackedStringArray:
	return _sorted_ids(_district_templates)

func list_remote_character_template_ids() -> PackedStringArray:
	return _sorted_ids(_character_templates)

func get_template_source_pack(kind: String, template_id: StringName) -> String:
	return str(_source_packs.get(kind + ":" + String(template_id), ""))

func _load_catalog(
	registry: ContentRuntimeRegistry,
	pack_id: String,
	relative_path: String,
	is_district: bool,
	errors: PackedStringArray
) -> void:
	if registry.get_asset_path(pack_id, relative_path).is_empty():
		return
	var catalog := registry.read_json_object(pack_id, relative_path)
	if int(catalog.get("schema_version", 0)) != CATALOG_SCHEMA_VERSION:
		errors.append("%s: unsupported catalog schema in %s." % [pack_id, relative_path])
		return
	var templates: Variant = catalog.get("templates", null)
	if not templates is Dictionary:
		errors.append("%s: catalog templates must be an object in %s." % [pack_id, relative_path])
		return
	var keys: Array = templates.keys()
	keys.sort()
	for raw_id in keys:
		var template_id := str(raw_id)
		var definition: Variant = templates[raw_id]
		if not _valid_id(template_id) or not definition is Dictionary:
			errors.append("%s: invalid template entry in %s." % [pack_id, relative_path])
			continue
		var kind := "district" if is_district else "character"
		if _is_builtin(kind, StringName(template_id)):
			errors.append("%s: remote catalog cannot replace built-in %s template '%s'." % [pack_id, kind, template_id])
			continue
		var target: Dictionary = _district_templates if is_district else _character_templates
		if target.has(template_id):
			errors.append("%s: duplicate remote %s template '%s' ignored; first pack wins." % [pack_id, kind, template_id])
			continue
		var validation := _validate_district(template_id, definition) if is_district else _validate_character(template_id, definition)
		if not validation.is_empty():
			for issue in validation:
				errors.append("%s: %s" % [pack_id, issue])
			continue
		target[template_id] = definition.duplicate(true)
		_source_packs[kind + ":" + template_id] = pack_id

func _validate_district(template_id: String, definition: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in ["label", "building_mix", "road_hierarchy", "landmarks", "population_density", "traffic_density", "ambient_profile"]:
		if not definition.has(key):
			errors.append("District template %s is missing %s." % [template_id, key])
	if not errors.is_empty():
		return errors
	if str(definition["label"]).strip_edges().is_empty() or str(definition["ambient_profile"]).strip_edges().is_empty():
		errors.append("District template %s has an empty label or ambient profile." % template_id)
	if not definition["building_mix"] is Dictionary or not definition["road_hierarchy"] is Dictionary or not definition["landmarks"] is Array:
		errors.append("District template %s has invalid mix, road hierarchy, or landmarks types." % template_id)
	else:
		var total := 0.0
		for key in definition["building_mix"]:
			var weight: Variant = definition["building_mix"][key]
			if not _is_number(weight) or float(weight) < 0.0:
				errors.append("District template %s has an invalid building weight." % template_id)
			else:
				total += float(weight)
		if not is_equal_approx(total, 1.0):
			errors.append("District template %s building mix must total 1.0." % template_id)
		for key in definition["road_hierarchy"]:
			var count: Variant = definition["road_hierarchy"][key]
			if not _is_non_negative_integer(count):
				errors.append("District template %s has an invalid road count." % template_id)
		for landmark in definition["landmarks"]:
			if not _valid_id(str(landmark)):
				errors.append("District template %s has an invalid landmark ID." % template_id)
	for key in ["population_density", "traffic_density"]:
		if not _is_number(definition[key]) or float(definition[key]) < 0.0 or float(definition[key]) > 1.0:
			errors.append("District template %s has invalid %s." % [template_id, key])
	return errors

func _validate_character(template_id: String, definition: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in ["role", "age_band", "behaviour", "social_context", "wardrobe_family"]:
		if not definition.has(key) or str(definition.get(key, "")).strip_edges().is_empty():
			errors.append("Character template %s is missing or has an empty %s." % [template_id, key])
	if errors.is_empty():
		var age_band := StringName(str(definition["age_band"]))
		if age_band not in Profile.AGE_BANDS:
			errors.append("Character template %s has an unsupported age band." % template_id)
	return errors

func _is_builtin(kind: String, template_id: StringName) -> bool:
	return Districts.TEMPLATES.has(template_id) if kind == "district" else Characters.TEMPLATES.has(template_id)

func _valid_id(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9_-]{0,63}$")
	return regex.search(value) != null

func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or (typeof(value) == TYPE_FLOAT and is_finite(float(value)))

func _is_non_negative_integer(value: Variant) -> bool:
	return _is_number(value) and float(value) >= 0.0 and floor(float(value)) == float(value)

func _sorted_ids(source: Dictionary) -> PackedStringArray:
	var ids := PackedStringArray()
	for key in source:
		ids.append(str(key))
	ids.sort()
	return ids
