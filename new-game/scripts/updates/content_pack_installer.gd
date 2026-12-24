extends RefCounted
class_name ContentPackInstaller
## GAE v1 streaming content installer. Asset bytes are copied in bounded chunks.

const PACK_MAGIC := "GAEPACK1"
const FORMAT_VERSION := 1
const HASH_CHUNK_BYTES := 65536
const MAX_HEADER_BYTES := 16 * 1024 * 1024
const ALLOWED_EXTENSIONS := ["glb", "png", "jpg", "jpeg", "webp", "ogg", "wav", "mp3", "json", "csv", "ttf", "otf", "mp4", "webm"]
const FORBIDDEN_EXTENSIONS := ["gd", "gdc", "gdshader", "gdextension", "dll", "so", "dylib", "exe", "apk", "pck", "zip", "aar", "jar", "class", "wasm", "cs", "tscn", "tres", "res", "scn", "import", "uid"]

static func verify_file(path: String, expected_size: int, expected_hash: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if expected_size <= 0 or not _is_sha256(expected_hash):
		errors.append("Expected package size or SHA-256 is invalid.")
	if not FileAccess.file_exists(path):
		errors.append("Content package does not exist.")
		return errors
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		errors.append("Content package cannot be opened.")
		return errors
	if file.get_length() != expected_size:
		file.close()
		errors.append("Content package size does not match the authenticated manifest.")
		return errors
	var hash := HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256) != OK:
		file.close()
		errors.append("Unable to initialise package hash.")
		return errors
	while file.get_position() < file.get_length():
		var chunk := file.get_buffer(HASH_CHUNK_BYTES)
		if chunk.is_empty() or hash.update(chunk) != OK:
			file.close()
			errors.append("Package read or hash update failed.")
			return errors
	file.close()
	if hash.finish().hex_encode().to_lower() != expected_hash.to_lower():
		errors.append("Package SHA-256 does not match the authenticated manifest.")
	return errors

static func validate_archive_entries(entries: PackedStringArray) -> PackedStringArray:
	var errors := PackedStringArray()
	if entries.is_empty():
		errors.append("Content package contains no entries.")
		return errors
	var seen := {}
	for path in entries:
		if not _is_safe_relative_path(path):
			errors.append("Content package contains an unsafe path.")
			continue
		var portable_path := path.to_lower()
		if seen.has(portable_path):
			errors.append("Content package contains duplicate or case-colliding paths.")
			continue
		seen[portable_path] = true
		var extension := path.get_extension().to_lower()
		if extension in FORBIDDEN_EXTENSIONS or not extension in ALLOWED_EXTENSIONS:
			errors.append("Content package contains a disallowed file type.")
	return errors

static func extract_archive(package_path: String, staging_path: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if not FileAccess.file_exists(package_path):
		errors.append("Content package does not exist.")
		return errors
	var package := FileAccess.open(package_path, FileAccess.READ)
	if package == null:
		errors.append("Content package cannot be opened.")
		return errors
	if package.get_length() < 16 or package.get_buffer(8).get_string_from_ascii() != PACK_MAGIC:
		package.close()
		errors.append("GAE package magic is invalid.")
		return errors
	var header_size := package.get_64()
	if header_size <= 0 or header_size > MAX_HEADER_BYTES or 16 + header_size > package.get_length():
		package.close()
		errors.append("GAE index length is invalid.")
		return errors
	var parsed: Variant = JSON.parse_string(package.get_buffer(header_size).get_string_from_utf8())
	if not parsed is Dictionary:
		package.close()
		errors.append("GAE index is not a JSON object.")
		return errors
	var header: Dictionary = parsed
	if int(header.get("format_version", -1)) != FORMAT_VERSION or not header.get("entries", null) is Array:
		package.close()
		errors.append("GAE format version or entry list is unsupported.")
		return errors
	var indexed: Array[Dictionary] = []
	var names := PackedStringArray()
	for item in header["entries"]:
		if not item is Dictionary:
			errors.append("GAE index contains a malformed entry.")
			break
		var entry: Dictionary = item
		var size_value: Variant = entry.get("size_bytes", null)
		var offset_value: Variant = entry.get("offset", null)
		if not _is_integral_number(size_value) or not _is_integral_number(offset_value):
			errors.append("GAE entry sizes and offsets must be whole numbers.")
			break
		var size_bytes := int(size_value)
		var offset := int(offset_value)
		var path := str(entry.get("path", ""))
		var digest := str(entry.get("sha256", ""))
		if size_bytes <= 0 or offset < 0 or not _is_sha256(digest):
			errors.append("GAE entry metadata is invalid.")
			break
		names.append(path)
		indexed.append({"path":path,"size_bytes":size_bytes,"offset":offset,"sha256":digest.to_lower()})
	if not errors.is_empty():
		package.close()
		return errors
	errors.append_array(validate_archive_entries(names))
	if not errors.is_empty() or indexed.is_empty():
		package.close()
		if errors.is_empty():
			errors.append("GAE package contains no files.")
		return errors
	indexed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["offset"]) < int(b["offset"])
	)
	var payload_start := 16 + header_size
	var expected_offset := 0
	for entry in indexed:
		if int(entry["offset"]) != expected_offset:
			errors.append("GAE payload ranges overlap or contain gaps.")
			break
		expected_offset += int(entry["size_bytes"])
	if expected_offset != package.get_length() - payload_start:
		errors.append("GAE payload length does not match its index.")
	if not errors.is_empty():
		package.close()
		return errors
	var staging := ProjectSettings.globalize_path(staging_path)
	if DirAccess.dir_exists_absolute(staging):
		package.close()
		errors.append("Staging directory already exists; refusing to mix content.")
		return errors
	if DirAccess.make_dir_recursive_absolute(staging) != OK:
		package.close()
		errors.append("Unable to create staging directory.")
		return errors
	for entry in indexed:
		var relative_path := str(entry["path"])
		var destination := staging.path_join(relative_path)
		var parent_error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
		if parent_error != OK and parent_error != ERR_ALREADY_EXISTS:
			errors.append("Unable to create staged asset directory.")
			break
		package.seek(payload_start + int(entry["offset"]))
		var output := FileAccess.open(destination, FileAccess.WRITE)
		if output == null:
			errors.append("Unable to create staged asset file.")
			break
		var hash := HashingContext.new()
		if hash.start(HashingContext.HASH_SHA256) != OK:
			output.close()
			errors.append("Unable to initialise asset hash.")
			break
		var remaining: int = entry["size_bytes"]
		while remaining > 0:
			var amount := mini(HASH_CHUNK_BYTES, remaining)
			var chunk := package.get_buffer(amount)
			if chunk.size() != amount or hash.update(chunk) != OK:
				errors.append("Asset payload read or hash failed.")
				break
			output.store_buffer(chunk)
			if output.get_error() != OK:
				errors.append("Staged asset write failed.")
				break
			remaining -= chunk.size()
		output.close()
		if not errors.is_empty():
			break
		if hash.finish().hex_encode().to_lower() != str(entry["sha256"]):
			errors.append("Staged asset SHA-256 does not match its index.")
			break
	package.close()
	if not errors.is_empty():
		_remove_tree(staging)
	return errors

static func write_pack_metadata(staging_path: String, pack_id: String, version: int, package_sha256: String) -> Error:
	var id_regex := RegEx.new()
	id_regex.compile("^[a-z0-9][a-z0-9_-]{0,63}$")
	if id_regex.search(pack_id) == null or version <= 0 or not _is_sha256(package_sha256):
		return ERR_INVALID_PARAMETER
	var staging := ProjectSettings.globalize_path(staging_path).simplify_path()
	if not DirAccess.dir_exists_absolute(staging):
		return ERR_FILE_NOT_FOUND
	var metadata_path := staging.path_join("__gae_pack.json")
	if FileAccess.file_exists(metadata_path):
		return ERR_ALREADY_EXISTS
	var temporary_path := metadata_path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"schema":1,"pack_id":pack_id,"version":version,"package_sha256":package_sha256.to_lower()}))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(temporary_path)
		return write_error
	return DirAccess.rename_absolute(temporary_path, metadata_path)

static func activate_staged_pack(staging_path: String, active_path: String, backup_path: String) -> PackedStringArray:
	var errors := recover_pending_activation(active_path, staging_path.get_base_dir(), backup_path.get_base_dir())
	if not errors.is_empty():
		return errors
	var staging := ProjectSettings.globalize_path(staging_path)
	var active := ProjectSettings.globalize_path(active_path)
	var backup := ProjectSettings.globalize_path(backup_path)
	if not DirAccess.dir_exists_absolute(staging):
		errors.append("Staged content directory does not exist.")
		return errors
	if DirAccess.dir_exists_absolute(backup):
		errors.append("Backup destination already exists; refusing to overwrite recovery data.")
		return errors
	var journal_path := active + ".activation.json"
	var had_active := DirAccess.dir_exists_absolute(active)
	var journal := {"schema":1,"active":active,"staging":staging,"backup":backup,"had_active":had_active}
	if _write_journal(journal_path, journal) != OK:
		errors.append("Unable to write activation recovery journal.")
		return errors
	if had_active and DirAccess.rename_absolute(active, backup) != OK:
		_remove_journal(journal_path)
		errors.append("Unable to preserve previous active content.")
		return errors
	if DirAccess.rename_absolute(staging, active) != OK:
		errors.append("Unable to activate staged content.")
		if had_active and DirAccess.rename_absolute(backup, active) != OK:
			errors.append("CRITICAL: previous content could not be restored; journal retained.")
			return errors
		_remove_journal(journal_path)
		return errors
	_remove_journal(journal_path)
	return errors

static func recover_all_pending_activations(content_root: String, staging_root: String, backup_root: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var root := ProjectSettings.globalize_path(content_root)
	if not DirAccess.dir_exists_absolute(root):
		return errors
	for journal_name in DirAccess.get_files_at(root):
		if not journal_name.ends_with(".activation.json"):
			continue
		var active_name := journal_name.trim_suffix(".activation.json")
		if active_name.is_empty():
			errors.append("An activation journal has no corresponding pack name.")
			continue
		var active_path := root.path_join(active_name)
		errors.append_array(recover_pending_activation(active_path, staging_root, backup_root))
	return errors

static func recover_pending_activation(active_path: String, staging_root: String, backup_root: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var active := ProjectSettings.globalize_path(active_path)
	var journal_path := active + ".activation.json"
	if not FileAccess.file_exists(journal_path):
		return errors
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(journal_path))
	if not parsed is Dictionary:
		errors.append("Activation journal is corrupt; preserving all files.")
		return errors
	var journal: Dictionary = parsed
	var staging := str(journal.get("staging", ""))
	var backup := str(journal.get("backup", ""))
	if int(journal.get("schema", 0)) != 1 or str(journal.get("active", "")) != active or staging.is_empty() or backup.is_empty():
		errors.append("Activation journal paths or schema are invalid.")
		return errors
	var safe_staging_root := ProjectSettings.globalize_path(staging_root).simplify_path()
	var safe_backup_root := ProjectSettings.globalize_path(backup_root).simplify_path()
	if not _is_direct_child_path(staging, safe_staging_root) or not _is_direct_child_path(backup, safe_backup_root):
		errors.append("Activation journal points outside the managed staging or backup directories; preserving all files.")
		return errors
	var active_exists := DirAccess.dir_exists_absolute(active)
	var staging_exists := DirAccess.dir_exists_absolute(staging)
	var backup_exists := DirAccess.dir_exists_absolute(backup)
	if backup_exists and not active_exists:
		if DirAccess.rename_absolute(backup, active) != OK:
			errors.append("CRITICAL: interrupted activation backup could not be restored.")
			return errors
		_remove_journal(journal_path)
		return errors
	if active_exists and not staging_exists:
		_remove_journal(journal_path)
		return errors
	if active_exists and not backup_exists and staging_exists:
		_remove_journal(journal_path)
		return errors
	if not active_exists and not backup_exists and staging_exists:
		_remove_journal(journal_path)
		return errors
	errors.append("Activation state is ambiguous; preserving all files.")
	return errors

static func _is_direct_child_path(candidate: String, expected_parent: String) -> bool:
	var normalized_candidate := candidate.simplify_path()
	var normalized_parent := expected_parent.simplify_path()
	if normalized_candidate == normalized_parent or normalized_candidate.get_base_dir() != normalized_parent:
		return false
	var leaf := normalized_candidate.get_file()
	var regex := RegEx.new()
	if regex.compile("^[A-Za-z0-9][A-Za-z0-9_-]{0,95}$") != OK:
		return false
	return regex.search(leaf) != null

static func _write_journal(path: String, value: Dictionary) -> Error:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(value))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(temporary)
		return write_error
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	return DirAccess.rename_absolute(temporary, path)

static func _remove_journal(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	if FileAccess.file_exists(path + ".tmp"):
		DirAccess.remove_absolute(path + ".tmp")

static func _is_safe_relative_path(path: String) -> bool:
	if path.is_empty() or path.begins_with("/") or path.contains(":") or path.contains(String.chr(92)):
		return false
	for segment in path.split("/"):
		if segment.is_empty() or segment == "." or segment == ".." or segment.ends_with(".") or segment.ends_with(" "):
			return false
		if not _matches_safe_segment(segment):
			return false
		var stem := segment.split(".")[0].to_upper()
		if stem in ["CON", "PRN", "AUX", "NUL"]:
			return false
		if stem.begins_with("COM") or stem.begins_with("LPT"):
			if stem.length() == 4 and stem.substr(3, 1) in ["1", "2", "3", "4", "5", "6", "7", "8", "9"]:
				return false
	return true

static func _matches_safe_segment(segment: String) -> bool:
	var regex := RegEx.new()
	if regex.compile("^[A-Za-z0-9][A-Za-z0-9._-]*$") != OK:
		return false
	return regex.search(segment) != null

static func _is_integral_number(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	var number := float(value)
	return is_finite(number) and number >= 0.0 and number == float(int(number))

static func _is_sha256(value: String) -> bool:
	if value.length() != 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[0-9a-fA-F]{64}$")
	return regex.search(value) != null

static func _remove_tree(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var directory := DirAccess.open(path)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var child := path.path_join(entry)
			if directory.current_is_dir():
				_remove_tree(child)
			else:
				DirAccess.remove_absolute(child)
		entry = directory.get_next()
	directory.list_dir_end()
	DirAccess.remove_absolute(path)
