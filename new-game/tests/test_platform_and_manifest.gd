extends SceneTree

const ManifestValidator = preload("res://scripts/updates/content_manifest_validator.gd")
const PlatformService = preload("res://scripts/core/platform_runtime_service.gd")

func _initialize() -> void:
	var manifest := {
		"schema_version": 1,
		"channel": "stable",
		"app_version": "0.1.0",
		"version_code": 1,
		"minimum_supported_version_code": 1,
		"content_manifest_version": 2,
		"content_packs": [{
			"id": "district_intro",
			"version": 1,
			"url": "https://updates.example.invalid/content/district_intro.pck",
			"sha256": "a".repeat(64),
			"size_bytes": 1024
		}]
	}
	if not _expect(ManifestValidator.validate(manifest, 1, 1).is_empty(), "A valid content manifest must pass structural validation."):
		return
	var invalid := manifest.duplicate(true)
	invalid["content_packs"][0]["url"] = "http://insecure.example.invalid/pack"
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "Insecure content URLs must be rejected."):
		return
	invalid = manifest.duplicate(true)
	invalid["content_packs"][0]["sha256"] = "not-a-hash"
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "Malformed hashes must be rejected."):
		return
	invalid = manifest.duplicate(true)
	invalid["minimum_supported_version_code"] = 2
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "Incompatible application versions must be rejected."):
		return
	invalid = manifest.duplicate(true)
	invalid["content_packs"].append(invalid["content_packs"][0].duplicate(true))
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "Duplicate content IDs must be rejected."):
		return
	invalid = manifest.duplicate(true)
	invalid["content_packs"][0]["size_bytes"] = "1024"
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "String values must not be coerced into numeric size fields."):
		return
	invalid = manifest.duplicate(true)
	invalid["content_packs"][0]["url"] = "https://user:password@updates.example.invalid/pack"
	if not _expect(not ManifestValidator.validate(invalid, 1, 1).is_empty(), "URLs with embedded credentials must be rejected."):
		return
	var platform := PlatformService.new()
	if not _expect(not platform.platform_id().is_empty(), "Platform service must identify the running platform."):
		return
	if not _expect(platform.runtime_report().has("godot_version"), "Runtime report must expose the engine version."):
		return
	print("PASS: platform runtime and content-manifest validation tests.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
