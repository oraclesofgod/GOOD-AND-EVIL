extends RefCounted
class_name ContentManifestValidator
## Validates untrusted manifest structure before any download or activation.
## Publisher authenticity/signature verification is a separate mandatory gate.

const MANIFEST_SCHEMA_VERSION := 1
const MAX_CONTENT_PACK_BYTES := 1500 * 1024 * 1024

static func validate(manifest: Dictionary, installed_app_version_code: int, installed_content_version: int) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in ["schema_version", "channel", "app_version", "version_code", "minimum_supported_version_code", "content_manifest_version", "content_packs"]:
		if not manifest.has(key):
			errors.append("Missing required manifest field: %s." % key)
	if not errors.is_empty():
		return errors

	if not _is_positive_integer(manifest["schema_version"]) or int(manifest["schema_version"]) != MANIFEST_SCHEMA_VERSION:
		errors.append("Unsupported manifest schema version.")
	if not _matches(str(manifest["channel"]), "^[a-z0-9][a-z0-9_-]{0,31}$"):
		errors.append("Release channel is invalid.")
	if str(manifest["app_version"]).strip_edges().is_empty():
		errors.append("Application version cannot be empty.")
	if not _is_positive_integer(manifest["version_code"]) or not _is_positive_integer(manifest["minimum_supported_version_code"]):
		errors.append("Application version codes must be positive integers.")
	else:
		var version_code := int(manifest["version_code"])
		var minimum_code := int(manifest["minimum_supported_version_code"])
		if minimum_code > version_code:
			errors.append("Minimum supported application version exceeds this release.")
		if installed_app_version_code < minimum_code:
			errors.append("Installed application is below the minimum supported version.")
	if not _is_positive_integer(manifest["content_manifest_version"]):
		errors.append("Content manifest version must be a positive integer.")
	elif int(manifest["content_manifest_version"]) < installed_content_version:
		errors.append("Content manifest cannot move backwards.")

	if not manifest["content_packs"] is Array:
		errors.append("content_packs must be an array.")
		return errors

	var seen_ids := {}
	for pack_variant in manifest["content_packs"]:
		if not pack_variant is Dictionary:
			errors.append("Every content pack entry must be an object.")
			continue
		var pack: Dictionary = pack_variant
		var required := ["id", "version", "url", "sha256", "size_bytes"]
		var missing := false
		for key in required:
			if not pack.has(key):
				errors.append("Content pack is missing field: %s." % key)
				missing = true
		if missing:
			continue
		var pack_id := str(pack["id"]).strip_edges()
		if not _matches(pack_id, "^[a-z0-9][a-z0-9_-]{0,63}$") or seen_ids.has(pack_id):
			errors.append("Content pack IDs must be valid, non-empty and unique.")
		else:
			seen_ids[pack_id] = true
		if not _is_positive_integer(pack["version"]) or not _is_positive_integer(pack["size_bytes"]):
			errors.append("Content pack version and size must be positive integers.")
		elif int(pack["size_bytes"]) > MAX_CONTENT_PACK_BYTES:
			errors.append("Content pack exceeds the supported safety size limit.")
		if not _is_https_url(str(pack["url"])):
			errors.append("Content pack URL must be a valid HTTPS URL without embedded credentials.")
		if not _matches(str(pack["sha256"]), "^[0-9a-fA-F]{64}$"):
			errors.append("Content pack SHA-256 must contain exactly 64 hexadecimal characters.")
	return errors

static func _is_positive_integer(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return int(value) > 0
	# JSON.parse_string represents JSON numeric values as floats in Godot.
	# Accept only finite, whole-number floats; never coerce fractions or strings.
	if typeof(value) == TYPE_FLOAT:
		var numeric_value := float(value)
		return is_finite(numeric_value) and numeric_value > 0.0 and floor(numeric_value) == numeric_value and numeric_value <= 9007199254740991.0
	return false

static func _matches(value: String, pattern: String) -> bool:
	var regex := RegEx.new()
	if regex.compile(pattern) != OK:
		return false
	return regex.search(value) != null

static func _is_https_url(value: String) -> bool:
	if value.contains("@") or value.contains("\\") or value.contains(" "):
		return false
	return _matches(value, "^https://[A-Za-z0-9][A-Za-z0-9.-]*(?::[0-9]{1,5})?(?:/[^\\s]*)?$")
