extends SceneTree

const MANIFEST_PATH := "res://assets/recovered_candidate/manifest.json"
const EXCLUDED_PATHS := [
	"res://assets/recovered_candidate/hero/good_and_evil_hero.glb",
	"res://assets/recovered_candidate/hero/good_and_evil_hero_mobile.glb",
	"res://assets/recovered_candidate/world/golden_hour_district/district.glb",
	"res://assets/recovered_candidate/world/golden_hour_district/district_mobile.glb",
	"res://assets/recovered_candidate/world/golden_hour_district/environment.tres",
	"res://assets/recovered_candidate/world/golden_hour_district/sunset_jhbcentral_2k.hdr"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		_fail("Inherited-asset exclusion manifest is missing.")
		return
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not manifest is Dictionary:
		_fail("Inherited-asset exclusion manifest is invalid JSON.")
		return
	if manifest.get("status", "") != "excluded_from_new_project":
		_fail("Manifest must explicitly reject inherited previous-project assets.")
		return
	if not manifest.get("assets", []).is_empty():
		_fail("No inherited visual assets may remain approved or staged as candidates.")
		return
	for resource_path in EXCLUDED_PATHS:
		var absolute_path := ProjectSettings.globalize_path(resource_path)
		if FileAccess.file_exists(absolute_path):
			_fail("Inherited asset is still present in the clean project: " + resource_path)
			return
	print("PASS: inherited previous-repository hero, district, environment and HDRI binaries are excluded from the clean project.")
	quit(0)

func _fail(message: String) -> void:
	push_error("INHERITED ASSET EXCLUSION FAILURE: " + message)
	quit(1)
