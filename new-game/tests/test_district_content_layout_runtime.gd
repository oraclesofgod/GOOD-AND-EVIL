extends SceneTree

const Consumer = preload("res://scripts/world/district_content_layout_consumer.gd")

const PACK_ID := "district_layout_runtime_test"
const PACK_ROOT := "user://content/" + PACK_ID
const LAYOUT_PATH := "districts/market/layout.json"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var root_path := ProjectSettings.globalize_path(PACK_ROOT)
	var layout_dir := root_path.path_join("districts/market")
	var catalog_dir := root_path.path_join("catalogs")
	var model_dir := root_path.path_join("models")
	for directory in [layout_dir, catalog_dir, model_dir]:
		if not _expect(DirAccess.make_dir_recursive_absolute(directory) == OK, "Runtime fixture directories must be created."):
			return
	if not _expect(_write_json(root_path.path_join("__gae_pack.json"), {
		"schema": 1, "pack_id": PACK_ID, "version": 1,
		"package_sha256": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
	}), "Pack activation marker must be written."):
		return
	if not _expect(_write_json(catalog_dir.path_join("district_templates.json"), {
		"schema_version": 1,
		"templates": {
			"market_extension": {
				"label": "Market Extension",
				"building_mix": {"market": 0.7, "commercial": 0.3},
				"road_hierarchy": {"arterial": 1, "local": 3},
				"landmarks": ["covered_market"],
				"population_density": 0.8,
				"traffic_density": 0.6,
				"ambient_profile": "market_activity"
			}
		}
	}), "District catalog fixture must be written."):
		return
	if not _expect(_write_json(layout_dir.path_join("layout.json"), _layout("models/market.glb")), "District layout fixture must be written."):
		return
	if not _expect(_write_valid_glb(model_dir.path_join("market.glb")), "Self-contained model fixture must be written."):
		return

	var registry := get_root().get_node_or_null("ContentRuntime") as ContentRuntimeRegistry
	var catalogs := get_root().get_node_or_null("ContentCatalogs") as ContentCatalogService
	if not _expect(registry != null and catalogs != null, "The real ContentRuntime and ContentCatalogs autoloads must be available."):
		return
	registry.refresh()
	var catalog_errors := catalogs.refresh()
	if not _expect(catalog_errors.is_empty(), "The signed-pack catalog fixture must validate: %s" % "; ".join(catalog_errors)):
		return

	var consumer := Consumer.new()
	consumer.name = "DistrictContentRuntimeFixture"
	consumer.content_pack_id = PACK_ID
	consumer.layout_asset_path = LAYOUT_PATH
	get_root().add_child(consumer)
	var first_errors := consumer.refresh_layout()
	if not _expect(first_errors.is_empty(), "A valid activated district pack must instantiate into the live scene: %s" % "; ".join(first_errors)):
		return
	if not _expect(consumer.get_child_count() == 1 and consumer.get_node_or_null("market_shop_01") is Node3D, "The live consumer must attach the expected stable model instance name."):
		return
	var first_model := consumer.get_node("market_shop_01") as Node3D
	if not _expect(first_model.position == Vector3(-12.0, 0.0, -8.0), "The live model must preserve layout position."):
		return

	# A broken replacement must not remove the currently visible district.
	if not _expect(_write_json(layout_dir.path_join("layout.json"), _layout("models/missing.glb")), "Broken replacement layout must be writable."):
		return
	registry.refresh()
	var failed_errors := consumer.refresh_layout()
	if not _expect(not failed_errors.is_empty(), "A missing required model must fail the live layout replacement."):
		return
	if not _expect(consumer.get_child_count() == 1 and consumer.get_node_or_null("market_shop_01") == first_model, "A failed replacement must preserve the previous live district node."):
		return

	consumer.free()
	_remove_fixture(root_path)
	print("PASS: signed-pack catalog resolution, live district instantiation and atomic replacement.")
	quit(0)

func _layout(asset_path: String) -> Dictionary:
	return {
		"schema_version": 1,
		"template_id": "market_extension",
		"placements": [{
			"instance_id": "market_shop_01",
			"asset_path": asset_path,
			"position": [-12.0, 0.0, -8.0],
			"rotation": [0.0, 0.0, 0.0],
			"scale": [1.0, 1.0, 1.0]
		}]
	}

func _write_json(path: String, value: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(value))
	file.close()
	return true

func _write_valid_glb(path: String) -> bool:
	var json_bytes := JSON.stringify({
		"asset": {"version": "2.0"},
		"scene": 0,
		"scenes": [{"nodes": [0]}],
		"nodes": [{"name": "MarketModelFixture"}]
	}).to_utf8_buffer()
	while json_bytes.size() % 4 != 0:
		json_bytes.append(0x20)
	var bytes := PackedByteArray()
	bytes.resize(20)
	bytes.encode_u32(0, 0x46546C67)
	bytes.encode_u32(4, 2)
	bytes.encode_u32(8, 20 + json_bytes.size())
	bytes.encode_u32(12, json_bytes.size())
	bytes.encode_u32(16, 0x4E4F534A)
	bytes.append_array(json_bytes)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	return true

func _remove_fixture(path: String) -> void:
	var files := [
		path.path_join("__gae_pack.json"),
		path.path_join("catalogs/district_templates.json"),
		path.path_join("districts/market/layout.json"),
		path.path_join("models/market.glb")
	]
	for file_path in files:
		DirAccess.remove_absolute(file_path)
	for directory in [
		path.path_join("catalogs"),
		path.path_join("districts/market"),
		path.path_join("districts"),
		path.path_join("models"),
		path
	]:
		DirAccess.remove_absolute(directory)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("DISTRICT CONTENT RUNTIME TEST FAILURE: " + message)
	quit(1)
	return false
