extends SceneTree

const ManifestValidator = preload("res://scripts/updates/content_manifest_validator.gd")
const PlatformService = preload("res://scripts/core/platform_runtime_service.gd")
const SignatureVerifier = preload("res://scripts/updates/content_manifest_signature_verifier.gd")
const UpdateCoordinator = preload("res://scripts/updates/content_update_coordinator.gd")
const SaveServiceScript = preload("res://scripts/save/local_save_service.gd")
const MissionDirectorScript = preload("res://scripts/missions/mission_director.gd")
const ThirdPersonCameraScript = preload("res://scripts/camera/third_person_camera.gd")
const PlayerControllerScript = preload("res://scripts/player/player_controller.gd")
const InputIntentScript = preload("res://scripts/input/input_intent_router.gd")
const NPCAppearanceProfile = preload("res://scripts/character/npc_appearance_profile.gd")
const EXTERNAL_TEST_PUBLIC_KEY := """-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA0h6yr1n8O4zIqgIfunUC
OhwlRTx+KzoKoM9z5CTxo/v+whQ9EzwJ0V9ALc4B7gu3p6cNGed5ve1cwjsIgrd9
Q6/eCfTxDF4gEMwo1G2XfkkUl1A8FSRzG1l8599yGhMmO+htn2m3jKWtV8anFJzU
4iq+cAyFSYiyCnBaRekK9YthHK69frCDPkGOnTS89ZU8SMTdmkDVgoMTEJOpdfZG
NFWywRZf8fM4YoFs7/6FXIRbCvofWFxMnamg/jLKQcnKTd3lVBoB59bqwVzf0GMr
kFUbDAXDgE7qLZHrE+Z30mq6eJ7lFBs9aa1ggoxrIrK/yhtY6wdXDUkl6sTYOdGl
xQIDAQAB
-----END PUBLIC KEY-----"""
const EXTERNAL_TEST_SIGNATURE := "KMPhy9ynb5UzRNzXmc7sq04EvqQcP9t3+V+CoKE17TOHRlDYW71t3VoAHRT4s5r/jPm31w5HqfHb5zXt+HE9hOUvlsqDHNaqyJAwXoRYIAl5/7Hl+Rfj2VbPdIBAe+TzrW5cqbL8iH3aejtD24KHRhq24noJ7KKCen7doHyj/mwuidFWqH8Zn+OZdCH52VyAUaiAO74jUw3X/pNRUglWP7GaJfDSEdVPuIBjf4XlqW2phfo9oXDWkqJX3yad4c3vp3YQGG+q68mH/vU1JwfHStakrmsrLkF9APr2pMmtxSV5uqf9839spp/5BD4dwIKLhnFL+TK7/dzErraaD0jGFQ=="
const EXTERNAL_TEST_PAYLOAD := "{\"channel\":\"stable\",\"version\":7,\"note\":\"GOOD & EVIL signature fixture\"}"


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
	if not _test_coordinator_manifest_gate():
		return
	if not _expect(UpdateCoordinator._is_expected_download_destination("district-intro", 2, "user://cache/downloads/district-intro_2.gae"), "A canonical cache destination must be accepted."):
		return
	if not _expect(not UpdateCoordinator._is_expected_download_destination("district-intro", 2, "user://important/savegame.dat"), "A download must not target an arbitrary user file."):
		return
	if not _expect(not UpdateCoordinator._is_expected_download_destination("../outside", 2, "user://cache/downloads/outside_2.gae"), "A pack ID containing traversal must be rejected."):
		return
	var platform := PlatformService.new()
	if not _expect(not platform.platform_id().is_empty(), "Platform service must identify the running platform."):
		return
	if not _expect(platform.runtime_report().has("godot_version"), "Runtime report must expose the engine version."):
		return
	var save_service := SaveServiceScript.new()
	if not _expect(save_service.save_progress("runtime_save_test", true, Vector3(1.0, 2.0, 3.0)), "A valid local checkpoint must save successfully."):
		return
	var appearance_script = load("res://scripts/character/character_appearance.gd")
	var appearance_profile = appearance_script.new()
	var appearance_dictionary: Dictionary = appearance_profile.to_profile_dictionary()
	if not _expect(save_service.save_character_appearance(appearance_dictionary), "A valid character profile must save through the main save service."):
		return
	var restored_appearance: Dictionary = save_service.load_character_appearance()
	if not _expect(restored_appearance.get("foundation_id", "") == "neutral" and restored_appearance.get("schema_version", 0) == 3, "The main save service must round-trip the versioned character profile."):
		return
	var saved_progress := save_service.load_progress()
	if not _expect(saved_progress.get("objective_id", "") == "runtime_save_test" and saved_progress.get("completed", false) and saved_progress.get("checkpoint", Vector3.ZERO) == Vector3(1.0, 2.0, 3.0), "A saved objective and checkpoint must round-trip."):
		return
	if not _expect(not save_service.save_progress("", false, Vector3.ZERO), "An empty objective ID must not overwrite a valid save."):
		return
	if not _expect(save_service.load_character_appearance().get("foundation_id", "") == "neutral", "Saving invalid progress must not erase the character profile."):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_service.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_service.TEMP_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_service.BACKUP_PATH))
	save_service.free()
	if not _expect(MissionDirectorScript.is_saved_objective_complete({"objective_id": "find_the_marker", "completed": true}), "The matching completed mission must restore as complete."):
		return
	if not _expect(not MissionDirectorScript.is_saved_objective_complete({"objective_id": "another_mission", "completed": true}), "A different completed mission must not complete this objective."):
		return
	if not _expect(not MissionDirectorScript.is_saved_objective_complete({"objective_id": "find_the_marker", "completed": "true"}), "A non-boolean completion value must not restore as complete."):
		return
	var minimum_pitch := deg_to_rad(-35.0)
	var maximum_pitch := deg_to_rad(65.0)
	if not _expect(is_equal_approx(ThirdPersonCameraScript.clamp_pitch(0.0, deg_to_rad(-8.0), -35.0, 65.0), deg_to_rad(-8.0)), "Default camera pitch must angle slightly down toward nearby interactions."):
		return
	if not _expect(is_equal_approx(ThirdPersonCameraScript.clamp_pitch(0.0, deg_to_rad(-90.0), -35.0, 65.0), minimum_pitch), "Camera pitch must clamp at its lower limit."):
		return
	if not _expect(is_equal_approx(ThirdPersonCameraScript.clamp_pitch(0.0, deg_to_rad(90.0), -35.0, 65.0), maximum_pitch), "Camera pitch must clamp at its upper limit."):
		return
	var forward_direction := PlayerControllerScript.calculate_world_direction(Vector2(0.0, -1.0), Basis.IDENTITY)
	if not _expect(forward_direction.is_equal_approx(Vector3(0.0, 0.0, -1.0)), "Forward input must move along camera-relative forward."):
		return
	var right_direction := PlayerControllerScript.calculate_world_direction(Vector2(1.0, 0.0), Basis.IDENTITY)
	if not _expect(right_direction.is_equal_approx(Vector3(1.0, 0.0, 0.0)), "Right input must move along camera-relative right."):
		return
	var diagonal_direction := PlayerControllerScript.calculate_world_direction(Vector2(1.0, -1.0), Basis.IDENTITY)
	if not _expect(is_equal_approx(diagonal_direction.length(), 1.0), "Diagonal movement must be normalized to prevent faster diagonal travel."):
		return

	var yaw_90 := Basis(Vector3.UP, deg_to_rad(90.0))
	var yaw_180 := Basis(Vector3.UP, deg_to_rad(180.0))
	var yaw_270 := Basis(Vector3.UP, deg_to_rad(270.0))
	if not _expect(PlayerControllerScript.calculate_world_direction(Vector2(0.0, -1.0), yaw_90).is_equal_approx(Vector3(-1.0, 0.0, 0.0)), "Forward input must follow a camera rotated 90 degrees."):
		return
	if not _expect(PlayerControllerScript.calculate_world_direction(Vector2(0.0, -1.0), yaw_180).is_equal_approx(Vector3(0.0, 0.0, 1.0)), "Forward input must follow a camera rotated 180 degrees."):
		return
	if not _expect(PlayerControllerScript.calculate_world_direction(Vector2(0.0, -1.0), yaw_270).is_equal_approx(Vector3(1.0, 0.0, 0.0)), "Forward input must follow a camera rotated 270 degrees."):
		return
	var running_velocity := PlayerControllerScript.calculate_run_jump_planar_velocity(
		Vector3(0.0, 0.0, -6.4),
		Vector3(0.0, 0.0, -1.0),
		true,
		2.2,
		8.2
	)
	if not _expect(running_velocity.z < -6.4 and running_velocity.length() <= 8.2, "A running jump must add bounded forward momentum."):
		return
	var walking_velocity := PlayerControllerScript.calculate_run_jump_planar_velocity(
		Vector3(0.0, 0.0, -4.2),
		Vector3(0.0, 0.0, -1.0),
		false,
		2.2,
		8.2
	)
	if not _expect(walking_velocity.is_equal_approx(Vector3(0.0, 0.0, -4.2)), "A non-running jump must not receive the run-leap boost."):
		return
	if not _expect(is_equal_approx(ThirdPersonCameraScript.calculate_zoom_length(4.2, 100.0, 0.012, 2.5, 6.2), 3.0), "Pinch zoom must respond to distance changes."):
		return
	if not _expect(is_equal_approx(ThirdPersonCameraScript.calculate_zoom_length(4.2, 1000.0, 0.012, 2.5, 6.2), 2.5), "Pinch zoom must clamp to the minimum camera distance."):
		return
	if not _expect(is_equal_approx(ThirdPersonCameraScript.calculate_zoom_length(4.2, -1000.0, 0.012, 2.5, 6.2), 6.2), "Pinch zoom must clamp to the maximum camera distance."):
		return
	var touch_forward := InputIntentScript.combine_move_vectors(Vector2.ZERO, Vector2(0.0, -1.0))
	if not _expect(touch_forward.is_equal_approx(Vector2(0.0, -1.0)), "Pushing the touch joystick upward must preserve forward-negative-Y convention."):
		return
	var combined_touch_and_hardware := InputIntentScript.combine_move_vectors(Vector2(0.0, -0.7), Vector2(0.0, -0.6))
	if not _expect(combined_touch_and_hardware.is_equal_approx(Vector2(0.0, -1.0)), "Touch and hardware movement must combine without exceeding unit speed."):
		return
	if not _expect(InputIntentScript.is_action_active(true, false), "A touch release must not cancel a hardware action that remains held."):
		return
	if not _expect(InputIntentScript.is_action_active(false, true), "A touch-held action must remain active without a hardware input."):
		return
	if not _expect(not InputIntentScript.is_action_active(false, false), "An action must be inactive when no input source holds it."):
		return
	var npc_a := NPCAppearanceProfile.create("resident_0001", &"office_worker", &"adult")
	var npc_a_repeat := NPCAppearanceProfile.create("resident_0001", &"office_worker", &"adult")
	var npc_b := NPCAppearanceProfile.create("resident_0002", &"office_worker", &"adult")
	var npc_elder := NPCAppearanceProfile.create("resident_0003", &"resident", &"elder")
	var npc_thug := NPCAppearanceProfile.create("resident_0004", &"street_thug", &"young_adult")
	if not _expect(not npc_a.is_empty() and npc_a == npc_a_repeat, "An NPC identity must produce a stable appearance profile across runs."):
		return
	if not _expect(npc_a.get("identity_id", "") != npc_b.get("identity_id", ""), "Distinct NPCs must retain distinct identity IDs."):
		return
	if not _expect(npc_a.get("outfit_id", "") in NPCAppearanceProfile.ROLE_OUTFITS[&"office_worker"], "Office workers must receive a role-appropriate wardrobe family."):
		return
	if not _expect(npc_thug.get("outfit_id", "") in NPCAppearanceProfile.ROLE_OUTFITS[&"street_thug"], "Street thugs must receive a distinct role-appropriate wardrobe family."):
		return
	if not _expect(npc_elder.get("age_visual_preset", &"") == &"elderly" and npc_elder.get("hair_color_preset", &"") == &"grey_or_white", "Elder NPCs must receive age-specific visual traits."):
		return
	if not _expect(npc_a.get("accessory_seed", -1) != npc_b.get("accessory_seed", -1), "Different NPC identities should receive different accessory variation seeds."):
		return
	var nearby_profiles: Array = [npc_a, npc_b, npc_elder, npc_thug]
	var crowd_candidate := NPCAppearanceProfile.create_distinct("resident_0099", &"office_worker", &"adult", nearby_profiles)
	var repeated_crowd_candidate := NPCAppearanceProfile.create_distinct("resident_0099", &"office_worker", &"adult", nearby_profiles)
	if not _expect(not crowd_candidate.is_empty() and crowd_candidate == repeated_crowd_candidate, "Crowd-aware appearance selection must remain deterministic."):
		return
	var nearest_distance := NPCAppearanceProfile.DISTINCT_CHANNELS.size()
	for nearby_profile in nearby_profiles:
		nearest_distance = mini(nearest_distance, NPCAppearanceProfile.profile_distance(crowd_candidate, nearby_profile))
	if not _expect(nearest_distance >= 4, "A nearby NPC should differ across at least four independent appearance channels."):
		return
	for age_band in NPCAppearanceProfile.AGE_BANDS:
		var age_profile := NPCAppearanceProfile.create("age_test_" + String(age_band), &"resident", age_band)
		if not _expect(age_profile.get("age_visual_preset", &"") != &"", "Every supported NPC age band must resolve to a visual preset."):
			return
	GameInput.ensure_actions()
	var has_left_stick := false
	for input_event in InputMap.action_get_events("move_left"):
		if input_event is InputEventJoypadMotion and input_event.axis == JOY_AXIS_LEFT_X and input_event.axis_value < 0.0:
			has_left_stick = true
			break
	if not _expect(has_left_stick, "Left-stick movement must map to the shared move action."):
		return
	var has_right_stick_look := false
	for input_event in InputMap.action_get_events("look_right"):
		if input_event is InputEventJoypadMotion and input_event.axis == JOY_AXIS_RIGHT_X and input_event.axis_value > 0.0:
			has_right_stick_look = true
			break
	if not _expect(has_right_stick_look, "Right-stick camera look must map to the shared look action."):
		return
	print("PASS: platform runtime, content-manifest, local-save, and shared-input validation tests.")
	quit(0)


func _test_coordinator_manifest_gate() -> bool:
	var crypto := Crypto.new()
	var private_key := crypto.generate_rsa(2048)
	if not _expect(private_key != null, "Coordinator test signing key must be generated."):
		return false
	var payload_data := {
		"schema_version": 1,
		"channel": "stable",
		"app_version": "0.1.0",
		"version_code": 1,
		"minimum_supported_version_code": 1,
		"content_manifest_version": 1,
		"content_packs": []
	}
	var payload := JSON.stringify(payload_data)
	var hash_context := HashingContext.new()
	if not _expect(hash_context.start(HashingContext.HASH_SHA256) == OK, "Coordinator payload hash must initialise."):
		return false
	if not _expect(hash_context.update(payload.to_utf8_buffer()) == OK, "Coordinator payload hash must accept bytes."):
		return false
	var signature := Marshalls.raw_to_base64(crypto.sign(HashingContext.HASH_SHA256, hash_context.finish(), private_key))
	var coordinator := UpdateCoordinator.new()
	# The coordinator must receive the public PEM, never the private-key PEM.
	coordinator.publisher_public_key_pem = private_key.save_to_string(true)
	var coordinator_messages := PackedStringArray()
	coordinator.state_changed.connect(func(_state: int, message: String) -> void: coordinator_messages.append(message))
	coordinator._installed_app_version_code = 1
	coordinator._installed_content_version = 0
	coordinator._handle_manifest_response(HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"payload":payload,"signature":signature}).to_utf8_buffer())
	if not _expect(coordinator.state == UpdateCoordinator.State.READY, "A correctly signed, structurally valid manifest must unlock READY state. Actual state=%d; message=%s" % [coordinator.state, coordinator_messages[coordinator_messages.size() - 1] if not coordinator_messages.is_empty() else "no state transition"]):
		coordinator.free()
		return false
	if not _expect(coordinator.verified_manifest.get("channel", "") == "stable", "Only the authenticated manifest should be retained."):
		coordinator.free()
		return false
	coordinator._handle_manifest_response(HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"payload":payload + " ","signature":signature}).to_utf8_buffer())
	if not _expect(coordinator.state == UpdateCoordinator.State.FAILED, "A tampered manifest payload must fail closed."):
		coordinator.free()
		return false
	coordinator.free()
	return true

func _test_manifest_signature_verification() -> bool:
	if not _expect(SignatureVerifier.verify_payload(EXTERNAL_TEST_PAYLOAD, EXTERNAL_TEST_SIGNATURE, EXTERNAL_TEST_PUBLIC_KEY), "An OpenSSL-produced RSA/SHA-256 signature must verify in Godot."):
		return false
	if not _expect(not SignatureVerifier.verify_payload(EXTERNAL_TEST_PAYLOAD + " ", EXTERNAL_TEST_SIGNATURE, EXTERNAL_TEST_PUBLIC_KEY), "OpenSSL signature must reject altered payload bytes."):
		return false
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
