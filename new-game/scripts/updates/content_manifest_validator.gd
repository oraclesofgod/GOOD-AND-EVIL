extends RefCounted
class_name ContentManifestValidator
## Validates untrusted manifest structure before any download or activation.
## Authenticity/signature verification and network transfer are separate gates.

const MANIFEST_SCHEMA_VERSION := 1

static func validate(manifest: Dictionary, installed_app_version_code: int, installed_content_version: int) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in ["schema_version", "channel", "app_version", "version_code", "minimum_supported_version_code", "content_manifest_version", "content_packs"]:
		if not manifest.has(key):
			errors.append("Missing required manifest field: %s." % key)
	if not errors.is_empty():
		return errors

	if int(manifest["schema_version"]) != MANIFEST_SCHEMA_VERSION:
		errors.append("Unsupported manifest schema version.")
	if str(manifest["channel"]).strip_edges().is_empty():
		errors.append("Release channel cannot be empty.")
	if str(manifest["app_version"]).strip_edges().is_empty():
		errors.append("Application version cannot be empty.")

	var version_code := int(manifest["version_code"])
	var minimum_code := int(manifest["minimum_supported_version_code"])
	if version_code < 1 or minimum_code < 1 or minimum_code > version_code:
		errors.append("Application version codes are invalid.")
	if installed_app_version_code < minimum_code:
		errors.append("Installed application is below the minimum supported version.")
	if int(manifest["content_manifest_version"]) < installed_content_version:
		errors.append("Content manifest cannot move backwards.")

	if not manifest["content_packs"] is Array:
		errors.append("content_packs must be an array.")
		return errors

	var seen_ids := {}
	var hash_pattern := RegEx.new()
	hash_pattern.compile("^[0-9a-fA-F]{64}$")
	for pack_variant in manifest["content_packs"]:
		if not pack_variant is Dictionary:
			errors.append("Every content pack entry must be an object.")
			continue
		var pack: Dictionary = pack_variant
		for key in ["id", "version", "url", "sha256", "size_bytes"]:
			if not pack.has(key):
				errors.append("Content pack is missing field: %s." % key)
		if not ["id", "version", "url", "sha256", "size_bytes"].all(func(key): return pack.has(key)):
			continue
		var pack_id := str(pack["id"]).strip_edges()
		if pack_id.is_empty() or seen_ids.has(pack_id):
			errors.append("Content pack IDs must be non-empty and unique.")
		else:
			seen_ids[pack_id] = true
		if int(pack["version"]) < 1 or int(pack["size_bytes"]) < 1:
			errors.append("Content pack version and size must be positive.")
		if not str(pack["url"]).begins_with("https://"):
			errors.append("Content pack URLs must use HTTPS.")
		if hash_pattern.search(str(pack["sha256"])) == null:
			errors.append("Content pack SHA-256 must contain exactly 64 hexadecimal characters.")
	return errors
