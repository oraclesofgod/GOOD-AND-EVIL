extends SceneTree

const Registry = preload("res://scripts/updates/content_runtime_registry.gd")
const Catalogs = preload("res://scripts/updates/content_catalog_service.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var content_root := ProjectSettings.globalize_path("user://content")
	var pack_root := content_root.path_join("catalog_service_test")
	var catalog_root := pack_root.path_join("catalogs")
	if not _expect(DirAccess.make_dir_recursive_absolute(catalog_root) == OK, "Fixture directory must be created."):
		return
	var district := FileAccess.open(catalog_root.path_join("district_templates.json"), FileAccess.WRITE)
	if not _expect(district != null, "District fixture must be writable."):
		return
	district.store_string(JSON.stringify({
		"schema_version": 1,
		"templates": {
			"coastal_extension": {
				"label": "Coastal Extension",
				"building_mix": {"residential": 0.6, "commercial": 0.4},
				"road_hierarchy": {"arterial": 1, "local": 4},
				"landmarks": ["waterfront_walk"],
				"population_density": 0.4,
				"traffic_density": 0.3,
				"ambient_profile": "coastal"
			},
			"central_city": {
				"label": "Remote Override",
				"building_mix": {"residential": 1.0},
				"road_hierarchy": {"local": 1},
				"landmarks": ["plaza"],
				"population_density": 0.1,
				"traffic_density": 0.1,
				"ambient_profile": "quiet"
			},
			"broken_template": {
				"label": "Broken",
				"building_mix": {"residential": 0.3},
				"road_hierarchy": {"local": -2},
				"landmarks": [],
				"population_density": 1.4,
				"traffic_density": 0.1,
				"ambient_profile": "invalid"
			}
		}
	}))
	district.close()
	var character := FileAccess.open(catalog_root.path_join("character_templates.json"), FileAccess.WRITE)
	if not _expect(character != null, "Character fixture must be writable."):
		return
	character.store_string(JSON.stringify({
		"schema_version": 1,
		"templates": {
			"coastal_fisher": {
				"role": "trader",
				"age_band": "adult",
				"behaviour": "patient",
				"social_context": "coastal",
				"wardrobe_family": "workwear"
			},
			"invalid_age": {
				"role": "resident",
				"age_band": "unknown",
				"behaviour": "calm",
				"social_context": "residential",
				"wardrobe_family": "everyday_casual"
			}
		}
	}))
	character.close()

	# Use the project's real ContentRuntime autoload instead of creating a duplicate.
	var registry := get_root().get_node_or_null("ContentRuntime") as ContentRuntimeRegistry
	if not _expect(registry != null, "ContentRuntime autoload must be available in the test project."):
		return
	registry.refresh()
	var catalogs := Catalogs.new()
	catalogs.name = "ContentCatalogServiceTest"
	get_root().add_child(catalogs)
	var errors: PackedStringArray = catalogs.refresh()
	if not _expect(catalogs.get_district_template(&"coastal_extension").get("label") == "Coastal Extension", "Valid remote district templates should be available."):
		return
	if not _expect(catalogs.get_district_template(&"central_city").get("label") == "Central City", "Remote packs must not shadow built-in district templates."):
		return
	if not _expect(catalogs.get_district_template(&"broken_template").is_empty(), "Invalid district templates must be rejected."):
		return
	if not _expect(catalogs.get_character_template(&"coastal_fisher").get("role") == "trader", "Valid remote character templates should be available."):
		return
	if not _expect(catalogs.get_character_template(&"invalid_age").is_empty(), "Invalid character age bands must be rejected."):
		return
	if not _expect(catalogs.get_template_source_pack("district", &"coastal_extension") == "catalog_service_test", "Catalog provenance must be retained."):
		return
	if not _expect(not errors.is_empty(), "Rejected built-in shadow and invalid templates should be reported."):
		return

	DirAccess.remove_absolute(catalog_root.path_join("district_templates.json"))
	DirAccess.remove_absolute(catalog_root.path_join("character_templates.json"))
	DirAccess.remove_absolute(catalog_root)
	DirAccess.remove_absolute(pack_root)
	catalogs.queue_free()
	print("PASS: schema-validated runtime content catalogs.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false
