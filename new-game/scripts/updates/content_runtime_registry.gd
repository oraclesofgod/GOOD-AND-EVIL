extends Node
class_name ContentRuntimeRegistry
## Read-only runtime index for authenticated, activated data-only content packs.
## It never loads scripts, scenes, resources, extensions, or executable content.

signal registry_refreshed(pack_count: int, asset_count: int)

const CONTENT_ROOT := "user://content"
const MAX_JSON_BYTES := 4 * 1024 * 1024
const ALLOWED_RUNTIME_EXTENSIONS := ["glb", "png", "jpg", "jpeg", "webp", "ogg", "wav", "mp3", "json", "csv", "ttf", "otf", "mp4", "webm"]

var _packs: Dictionary = {}
var _assets: Dictionary = {}

func _ready() -> void:
	refresh()

func refresh() -> PackedStringArray:
	var errors := PackedStringArray()
	_packs.clear()
	_assets.clear()
	var root := ProjectSettings.globalize_path(CONTENT_ROOT)
	if not DirAccess.dir_exists_absolute(root):
		registry_refreshed.emit(0, 0)
		return errors
	var pack_names := DirAccess.get_directories_at(root)
	pack_names.sort()
	for pack_id in pack_names:
		if not _is_safe_pack_id(pack_id):
			errors.append("Ignored an activated content directory with an invalid pack ID.")
			continue
		var pack_root := root.path_join(pack_id)
		var pack_assets: Dictionary = {}
		_scan_directory(pack_root, pack_root, pack_assets, errors)
		_packs[pack_id] = {"root":pack_root,"assets":pack_assets,"asset_count":pack_assets.size()}
		for relative_path in pack_assets:
			_assets[pack_id + "/" + relative_path] = pack_assets[relative_path]
	registry_refreshed.emit(_packs.size(), _assets.size())
	return errors

func has_pack(pack_id: String) -> bool:
	return _packs.has(pack_id)

func get_pack_metadata(pack_id: String) -> Dictionary:
	if not _packs.has(pack_id):
		return {}
	var marker_path := str(_packs[pack_id]["root"]).path_join("__gae_pack.json")
	if not FileAccess.file_exists(marker_path):
		return {}
	var file := FileAccess.open(marker_path, FileAccess.READ)
	if file == null or file.get_length() > 4096:
		if file != null:
			file.close()
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return {}
	var metadata: Dictionary = parsed
	if int(metadata.get("schema", 0)) != 1 or str(metadata.get("pack_id", "")) != pack_id:
		return {}
	var version: Variant = metadata.get("version", null)
	var digest := str(metadata.get("package_sha256", ""))
	if not _is_positive_integer(version) or not _is_sha256(digest):
		return {}
	return metadata.duplicate(true)

func get_installed_pack_version(pack_id: String) -> int:
	return int(get_pack_metadata(pack_id).get("version", 0))

func list_pack_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for pack_id in _packs:
		ids.append(str(pack_id))
	ids.sort()
	return ids

func list_asset_paths(pack_id: String) -> PackedStringArray:
	var result := PackedStringArray()
	if not _packs.has(pack_id):
		return result
	for relative_path in _packs[pack_id]["assets"]:
		result.append(str(relative_path))
	result.sort()
	return result

func get_asset_path(pack_id: String, relative_path: String) -> String:
	if not _is_safe_relative_path(relative_path) or not _packs.has(pack_id):
		return ""
	var assets: Dictionary = _packs[pack_id]["assets"]
	return str(assets.get(relative_path, ""))

func read_json_object(pack_id: String, relative_path: String) -> Dictionary:
	if relative_path.get_extension().to_lower() != "json":
		return {}
	var path := get_asset_path(pack_id, relative_path)
	if path.is_empty():
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_JSON_BYTES:
		if file != null:
			file.close()
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed if parsed is Dictionary else {}

func load_texture(pack_id: String, relative_path: String) -> Texture2D:
	var extension := relative_path.get_extension().to_lower()
	if extension not in ["png", "jpg", "jpeg", "webp"]:
		return null
	var path := get_asset_path(pack_id, relative_path)
	if path.is_empty():
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)

func load_glb_scene(pack_id: String, relative_path: String) -> Node3D:
	## Loads only a GLB already indexed from an activated data-only pack.
	## GLB is parsed as a model asset; no scripts or project resources are executed.
	if relative_path.get_extension().to_lower() != "glb":
		return null
	var path := get_asset_path(pack_id, relative_path)
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var file_size := file.get_length()
	if file_size < 20 or file_size > 128 * 1024 * 1024:
		file.close()
		return null
	# Validate the GLB container and reject external URI references before parsing.
	var magic := file.get_32()
	var version := file.get_32()
	var declared_length := file.get_32()
	var json_length := file.get_32()
	var json_chunk_type := file.get_32()
	if magic != 0x46546C67 or version != 2 or declared_length != file_size:
		file.close()
		return null
	if json_chunk_type != 0x4E4F534A or json_length < 2 or json_length > file_size - 20:
		file.close()
		return null
	var json_bytes := file.get_buffer(json_length)
	file.close()
	var gltf_json: Variant = JSON.parse_string(json_bytes.get_string_from_utf8())
	if not gltf_json is Dictionary or _contains_external_gltf_uri(gltf_json):
		return null
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(path, state) != OK:
		return null
	var generated := document.generate_scene(state)
	if generated == null or not generated is Node3D:
		if generated != null:
			generated.free()
		return null
	return generated as Node3D

func _scan_directory(pack_root: String, current: String, output: Dictionary, errors: PackedStringArray) -> void:
	var directory := DirAccess.open(current)
	if directory == null:
		errors.append("Unable to inspect an activated content directory.")
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var absolute_path := current.path_join(entry)
			if directory.current_is_dir():
				_scan_directory(pack_root, absolute_path, output, errors)
			else:
				var extension := entry.get_extension().to_lower()
				var relative_path := absolute_path.trim_prefix(pack_root + "/")
				if relative_path != "__gae_pack.json" and _is_safe_relative_path(relative_path) and extension in ALLOWED_RUNTIME_EXTENSIONS:
					output[relative_path] = absolute_path
		entry = directory.get_next()
	directory.list_dir_end()

static func _is_positive_integer(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return int(value) > 0
	if typeof(value) == TYPE_FLOAT:
		var number := float(value)
		return is_finite(number) and number > 0.0 and floor(number) == number
	return false

static func _is_sha256(value: String) -> bool:
	if value.length() != 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[0-9a-fA-F]{64}$")
	return regex.search(value) != null

static func _is_safe_pack_id(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9_-]{0,63}$")
	return regex.search(value) != null

static func _is_safe_relative_path(value: String) -> bool:
	if value.is_empty() or value.begins_with("/") or value.contains(":") or value.contains(String.chr(92)):
		return false
	for segment in value.split("/"):
		if segment.is_empty() or segment == "." or segment == "..":
			return false
		var regex := RegEx.new()
		regex.compile("^[A-Za-z0-9][A-Za-z0-9._-]*$")
		if regex.search(segment) == null:
			return false
	return true

static func _contains_external_gltf_uri(value: Variant) -> bool:
	if value is Dictionary:
		for key in value:
			if str(key) == "uri" and value[key] is String:
				var uri := str(value[key])
				if not uri.begins_with("data:"):
					return true
			if _contains_external_gltf_uri(value[key]):
				return true
	elif value is Array:
		for item in value:
			if _contains_external_gltf_uri(item):
				return true
	return false
