extends SceneTree

const ManifestValidator = preload("res://scripts/updates/content_manifest_validator.gd")
const PlatformService = preload("res://scripts/core/platform_runtime_service.gd")
const SignatureVerifier = preload("res://scripts/updates/content_manifest_signature_verifier.gd")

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
	if not _test_manifest_signature_verification():
		return
	var platform := PlatformService.new()
	if not _expect(not platform.platform_id().is_empty(), "Platform service must identify the running platform."):
		return
	if not _expect(platform.runtime_report().has("godot_version"), "Runtime report must expose the engine version."):
		return
	print("PASS: platform runtime and content-manifest validation tests.")
	quit(0)

func _test_manifest_signature_verification() -> bool:
	var crypto := Crypto.new()
	var private_key := crypto.generate_rsa(2048)
	if not _expect(private_key != null, "A test RSA signing key must be generated."):
		return false
	var payload := "GOOD_AND_EVIL_SIGNED_MANIFEST_FIXTURE"
	var hash_context := HashingContext.new()
	if not _expect(hash_context.start(HashingContext.HASH_SHA256) == OK, "Test hash context must initialise."):
		return false
	if not _expect(hash_context.update(payload.to_utf8_buffer()) == OK, "Test hash context must accept payload bytes."):
		return false
	var signature := crypto.sign(HashingContext.HASH_SHA256, hash_context.finish(), private_key)
	var public_key_pem := private_key.save_to_string(true)
	var signature_base64 := Marshalls.raw_to_base64(signature)
	if not _expect(SignatureVerifier.verify_payload(payload, signature_base64, public_key_pem), "A correctly signed manifest payload must verify."):
		return false
	if not _expect(not SignatureVerifier.verify_payload(payload + " ", signature_base64, public_key_pem), "Any payload alteration must invalidate its signature."):
		return false
	if not _expect(not SignatureVerifier.verify_payload(payload, signature_base64, ""), "A missing publisher key must fail closed."):
		return false
	return true

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
