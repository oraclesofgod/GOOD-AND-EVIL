extends RefCounted
class_name ContentPackInstaller
## Local, fail-closed content-pack verification and activation.
## Network transfer and cryptographic manifest authentication are separate layers.

const ALLOWED_EXTENSIONS := [
	"glb", "png", "jpg", "jpeg", "webp", "ogg", "wav", "mp3",
	"json", "csv", "ttf", "otf", "mp4", "webm"
]
const FORBIDDEN_EXTENSIONS := [
	"gd", "gdc", "gdshader", "gdextension", "dll", "so", "dylib",
	"exe", "apk", "pck", "zip", "aar", "jar", "class", "wasm",
	"cs", "tscn", "tres", "res", "scn", "import", "uid"
]

static func verify_file(file_path: String, expected_size: int, expected_sha256: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if expected_size <= 0:
		errors.append("Expected content size must be positive.")
	if not _is_sha256(expected_sha256):
		errors.append("Expected SHA-256 is malformed.")
	if not FileAccess.file_exists(file_path):
		errors.append("Content archive does not exist.")
		return errors
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		errors.append("Content archive cannot be opened.")
		return errors
	if file.get_length() != expected_size:
		errors.append("Content archive size does not match the manifest.")
		file.close()
		return errors
	var context := HashingContext.new()
	var hash_error := context.start(HashingContext.HASH_SHA256)
	if hash_error != OK:
		errors.append("Unable to initialise SHA-256 verification.")
		file.close()
		return errors
	while file.get_position() < file.get_length():
		var chunk := file.get_buffer(65536)
		if chunk.is_empty():
			errors.append("Content archive read ended unexpectedly.")
			file.close()
			return errors
		hash_error = context.update(chunk)
		if hash_error != OK:
			errors.append("Unable to update SHA-256 verification.")
			file.close()
			return errors
	file.close()
	var actual_hash := context.finish().hex_encode().to_lower()
	if actual_hash != expected_sha256.to_lower():
		errors.append("Content archive SHA-256 does not match the manifest.")
	return errors

static func validate_archive_entries(entries: PackedStringArray) -> PackedStringArray:
	var errors := PackedStringArray()
	if entries.is_empty():
		errors.append("Content archive is empty.")
		return errors
	var seen := {}
	for entry in entries:
		if entry.ends_with("/"):
			continue
		if not _is_safe_relative_path(entry):
			errors.append("Archive contains an unsafe path.")
			continue
		var normalised := entry.replace("\\", "/")
		if seen.has(normalised):
			errors.append("Archive contains duplicate paths.")
			continue
		seen[normalised] = true
		var extension := normalised.get_extension().to_lower()
		if extension in FORBIDDEN_EXTENSIONS or not extension in ALLOWED_EXTENSIONS:
			errors.append("Archive contains a disallowed content type: %s." % extension)
	return errors

static func extract_archive(archive_path: String, staging_path: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if not FileAccess.file_exists(archive_path):
		errors.append("Content archive does not exist.")
		return errors
	var reader := ZIPReader.new()
	var open_error := reader.open(archive_path)
	if open_error != OK:
		errors.append("Content archive is not a readable ZIP file.")
		return errors
	var entries := PackedStringArray()
	for entry in reader.get_files():
		entries.append(str(entry))
	errors.append_array(validate_archive_entries(entries))
	if not errors.is_empty():
		reader.close()
		return errors
	var absolute_staging := ProjectSettings.globalize_path(staging_path)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(absolute_staging)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		errors.append("Unable to create content staging directory.")
		reader.close()
		return errors
	for entry in entries:
		if entry.ends_with("/"):
			continue
		var relative_path := entry.replace("\\", "/")
		var destination := absolute_staging.path_join(relative_path)
		var parent_error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
		if parent_error != OK and parent_error != ERR_ALREADY_EXISTS:
			errors.append("Unable to create a content directory.")
			break
		var bytes := reader.read_file(entry)
		if bytes.is_empty():
			errors.append("Unable to read an archive entry: %s." % relative_path)
			break
		var output := FileAccess.open(destination, FileAccess.WRITE)
		if output == null:
			errors.append("Unable to write a staged content file.")
			break
		output.store_buffer(bytes)
		var write_error := output.get_error()
		output.close()
		if write_error != OK:
			errors.append("A staged content file could not be written.")
			break
	reader.close()
	if not errors.is_empty():
		_remove_tree(absolute_staging)
	return errors

static func activate_staged_pack(staging_path: String, active_path: String, backup_path: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var staging := ProjectSettings.globalize_path(staging_path)
	var active := ProjectSettings.globalize_path(active_path)
	var backup := ProjectSettings.globalize_path(backup_path)
	if not DirAccess.dir_exists_absolute(staging):
		errors.append("Staged content directory does not exist.")
		return errors
	if DirAccess.dir_exists_absolute(backup):
		errors.append("Backup destination already exists; refusing to overwrite recovery data.")
		return errors
	var had_active := DirAccess.dir_exists_absolute(active)
	if had_active:
		var backup_error := DirAccess.rename_absolute(active, backup)
		if backup_error != OK:
			errors.append("Unable to preserve the current active content.")
			return errors
	var activation_error := DirAccess.rename_absolute(staging, active)
	if activation_error != OK:
		errors.append("Unable to activate staged content.")
		if had_active:
			var restore_error := DirAccess.rename_absolute(backup, active)
			if restore_error != OK:
				errors.append("CRITICAL: previous content could not be restored automatically.")
		return errors
	return errors

static func _is_safe_relative_path(path: String) -> bool:
	if path.is_empty() or path.begins_with("/") or path.begins_with("\\"):
		return false
	if path.contains(":") or path.contains("\\"):
		return false
	var segments := path.split("/")
	for segment in segments:
		if segment.is_empty() or segment == "." or segment == "..":
			return false
	return true

static func _is_sha256(value: String) -> bool:
	if value.length() != 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[0-9a-fA-F]{64}$")
	return regex.search(value) != null

static func _remove_tree(absolute_path: String) -> void:
	if not DirAccess.dir_exists_absolute(absolute_path):
		return
	var directory := DirAccess.open(absolute_path)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var child := absolute_path.path_join(entry)
			if directory.current_is_dir():
				_remove_tree(child)
			else:
				DirAccess.remove_absolute(child)
		entry = directory.get_next()
	directory.list_dir_end()
	DirAccess.remove_absolute(absolute_path)
