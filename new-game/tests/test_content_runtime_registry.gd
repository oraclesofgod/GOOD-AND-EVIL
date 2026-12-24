extends SceneTree

const Registry = preload("res://scripts/updates/content_runtime_registry.gd")
const ModelSpawner = preload("res://scripts/updates/content_model_spawner.gd")
const DistrictAssembler = preload("res://scripts/world/district_content_assembler.gd")
const DistrictLayoutConsumer = preload("res://scripts/world/district_content_layout_consumer.gd")

func _initialize() -> void:
	var root := ProjectSettings.globalize_path("user://content")
	var pack_root := root.path_join("runtime_registry_test")
	if not _expect(DirAccess.make_dir_recursive_absolute(pack_root.path_join("metadata")) == OK, "Test content directory must be created."):
		return
	var metadata := FileAccess.open(pack_root.path_join("metadata/pack.json"), FileAccess.WRITE)
	if not _expect(metadata != null, "JSON fixture must be writable."):
		return
	metadata.store_string(JSON.stringify({"pack_id":"runtime_registry_test","schema":1}))
	metadata.close()
	var marker := FileAccess.open(pack_root.path_join("__gae_pack.json"), FileAccess.WRITE)
	if not _expect(marker != null, "Installed pack marker must be writable."):
		return
	marker.store_string(JSON.stringify({"schema":1,"pack_id":"runtime_registry_test","version":7,"package_sha256":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}))
	marker.close()
	var forbidden := FileAccess.open(pack_root.path_join("metadata/remote.gd"), FileAccess.WRITE)
	if not _expect(forbidden != null, "Forbidden fixture must be writable."):
		return
	forbidden.store_string("extends Node")
	forbidden.close()
	var malformed_model := FileAccess.open(pack_root.path_join("metadata/malformed.glb"), FileAccess.WRITE)
	if not _expect(malformed_model != null, "Malformed model fixture must be writable."):
		return
	malformed_model.store_string("not a valid glTF binary")
	malformed_model.close()
	if not _expect(_write_external_uri_glb(pack_root.path_join("metadata/external_uri.glb")), "External-URI GLB fixture must be writable."):
		return
	if not _expect(_write_valid_glb(pack_root.path_join("metadata/valid.glb")), "Valid GLB fixture must be writable."):
		return
	var registry := Registry.new()
	root = "user://content"
	var errors: PackedStringArray = registry.refresh()
	if not _expect(errors.is_empty(), "Registry should safely ignore non-runtime files without failing: " + str(errors)):
		return
	if not _expect(registry.has_pack("runtime_registry_test"), "Activated pack should be discovered."):
		return
	if not _expect(registry.get_installed_pack_version("runtime_registry_test") == 7, "Installed pack version must be available to runtime consumers."):
		return
	if not _expect(registry.get_asset_path("runtime_registry_test", "metadata/pack.json") != "", "Approved JSON asset should be addressable."):
		return
	if not _expect(registry.get_asset_path("runtime_registry_test", "metadata/remote.gd") == "", "Script files must never be exposed to runtime consumers."):
		return
	if not _expect(registry.get_asset_path("runtime_registry_test", "metadata/malformed.glb") != "", "Approved GLB files should be indexed for model consumers."):
		return
	if not _expect(registry.load_glb_scene("runtime_registry_test", "metadata/malformed.glb") == null, "Malformed GLB data must fail closed without producing a scene."):
		return
	if not _expect(registry.load_glb_scene("runtime_registry_test", "../outside.glb") == null, "GLB loading must reject traversal paths."):
		return
	if not _expect(registry.load_glb_scene("runtime_registry_test", "metadata/external_uri.glb") == null, "GLB files with external resource URIs must be rejected before parsing."):
		return
	var valid_scene := registry.load_glb_scene("runtime_registry_test", "metadata/valid.glb")
	if not _expect(valid_scene is Node3D, "A valid self-contained GLB should produce a Node3D scene."):
		return
	valid_scene.free()
	var scene_root := get_root()
	var model_parent := Node3D.new()
	model_parent.name = "RuntimeContentModels"
	scene_root.add_child(model_parent)
	var placement := Transform3D(Basis.IDENTITY, Vector3(3.0, 0.0, -2.0))
	var spawn_result: Dictionary = ModelSpawner.spawn_model(
		registry,
		model_parent,
		"runtime_registry_test",
		"metadata/valid.glb",
		&"DownloadedDistrictProp",
		placement
	)
	var spawned_model: Node3D = spawn_result.get("node") as Node3D
	if not _expect(spawned_model != null and str(spawn_result.get("error", "missing")) == "", "A validated installed GLB should instantiate beneath the requested runtime parent."):
		return
	if not _expect(spawned_model.get_parent() == model_parent and spawned_model.name == "DownloadedDistrictProp" and spawned_model.transform == placement, "Runtime model instantiation must preserve parent, stable instance name and placement transform."):
		return
	model_parent.queue_free()
	var district_root := Node3D.new()
	district_root.name = "DistrictContentFixture"
	scene_root.add_child(district_root)
	var layout_document := {
		"schema_version": 1,
		"template_id": "market_district",
		"placements": [
			{"instance_id": "market_shop_a", "asset_path": "metadata/valid.glb", "position": [-4.0, 0.0, 2.0], "rotation": [0.0, 0.0, 0.0], "scale": [1.0, 1.0, 1.0]},
			{"instance_id": "market_shop_b", "asset_path": "metadata/valid.glb", "position": [4.0, 0.0, 2.0], "rotation": [0.0, PI, 0.0], "scale": [1.0, 1.0, 1.0]}
		]
	}
	var parsed_layout: Dictionary = DistrictLayoutConsumer.parse_layout(layout_document)
	var layout_errors: PackedStringArray = parsed_layout.get("errors", PackedStringArray())
	if not _expect(layout_errors.is_empty() and parsed_layout.get("placements", []).size() == 2, "Signed district layout JSON should parse into two validated placements."):
		return
	var unsafe_layout: Dictionary = DistrictLayoutConsumer.parse_layout({
		"schema_version": 1,
		"template_id": "market_district",
		"placements": [{"instance_id": "unsafe", "asset_path": "../outside.glb", "position": [0.0, 0.0, 0.0], "rotation": [0.0, 0.0, 0.0], "scale": [1.0, 1.0, 1.0]}]
	})
	var unsafe_errors: PackedStringArray = unsafe_layout.get("errors", PackedStringArray())
	if not _expect(not unsafe_errors.is_empty() and unsafe_layout.get("placements", []).is_empty(), "District layout parser must reject path traversal before model resolution."):
		return
	var district_result: Dictionary = DistrictAssembler.assemble(district_root, registry, "runtime_registry_test", parsed_layout.get("placements", []))
	var district_nodes: Array = district_result.get("nodes", [])
	var district_errors: PackedStringArray = district_result.get("errors", PackedStringArray())
	if not _expect(district_nodes.size() == 2 and district_root.get_child_count() == 2 and district_errors.is_empty(), "District assembler should create all valid model placements."):
		return
	if not _expect((district_nodes[0] as Node3D).position == Vector3(-4.0, 0.0, 2.0) and (district_nodes[1] as Node3D).position == Vector3(4.0, 0.0, 2.0), "District assembler must preserve authored model positions."):
		return
	var invalid_placements := [
		{"instance_id": "valid_before_failure", "asset_path": "metadata/valid.glb", "position": Vector3.ZERO, "rotation": Vector3.ZERO, "scale": Vector3.ONE},
		{"instance_id": "missing_model", "asset_path": "metadata/not-installed.glb", "position": Vector3.ONE, "rotation": Vector3.ZERO, "scale": Vector3.ONE}
	]
	var rollback_result: Dictionary = DistrictAssembler.assemble(district_root, registry, "runtime_registry_test", invalid_placements)
	var rollback_errors: PackedStringArray = rollback_result.get("errors", PackedStringArray())
	if not _expect(rollback_errors.size() > 0 and district_root.get_child_count() == 2, "District assembly must roll back staged models if any required model is unavailable."):
		return
	district_root.queue_free()
	var data := registry.read_json_object("runtime_registry_test", "metadata/pack.json")
	if not _expect(str(data.get("pack_id", "")) == "runtime_registry_test", "JSON metadata should be readable as data."):
		return
	if not _expect(registry.get_asset_path("runtime_registry_test", "../outside.json") == "", "Path traversal must be rejected."):
		return
	if not _expect(registry.get_asset_path("missing_pack", "metadata/pack.json") == "", "Unknown packs must not resolve assets."):
		return
	var listed := registry.list_asset_paths("runtime_registry_test")
	if not _expect(listed.size() == 4 and not listed.has("__gae_pack.json") and listed.has("metadata/pack.json") and listed.has("metadata/malformed.glb") and listed.has("metadata/external_uri.glb") and listed.has("metadata/valid.glb"), "Only consumer-facing data assets should be indexed; internal pack metadata must stay private."):
		return
	DirAccess.remove_absolute(pack_root.path_join("__gae_pack.json"))
	DirAccess.remove_absolute(pack_root.path_join("metadata/pack.json"))
	DirAccess.remove_absolute(pack_root.path_join("metadata/remote.gd"))
	DirAccess.remove_absolute(pack_root.path_join("metadata/malformed.glb"))
	DirAccess.remove_absolute(pack_root.path_join("metadata/external_uri.glb"))
	DirAccess.remove_absolute(pack_root.path_join("metadata/valid.glb"))
	DirAccess.remove_absolute(pack_root.path_join("metadata"))
	DirAccess.remove_absolute(pack_root)
	print("PASS: activated data-only content runtime registry.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TEST FAILURE: " + message)
	quit(1)
	return false

func _write_external_uri_glb(path: String) -> bool:
	var json_bytes := JSON.stringify({
		"asset": {"version": "2.0"},
		"images": [{"uri": "../outside.png"}],
		"scenes": [{"nodes": []}],
		"scene": 0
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

func _write_valid_glb(path: String) -> bool:
	var json_bytes := JSON.stringify({
		"asset": {"version": "2.0"},
		"scene": 0,
		"scenes": [{"nodes": [0]}],
		"nodes": [{"name": "RuntimeRegistryFixture"}]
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
