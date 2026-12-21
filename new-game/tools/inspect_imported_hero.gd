extends SceneTree

const MODEL_PATH := "res://assets/evaluation/hero_candidate.glb"
const REPORT_PATH := "res://assets/evaluation/hero_import_report.json"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var report := {
		"model_path": MODEL_PATH,
		"godot_version": Engine.get_version_info(),
		"loaded": false,
		"root_type": "",
		"mesh_instances": 0,
		"skeletons": [],
		"animation_players": [],
		"animations": [],
		"required_clip_checks": {},
		"warnings": []
	}
	if not ResourceLoader.exists(MODEL_PATH):
		report["warnings"].append("GLB resource does not exist after import.")
		_write_report(report)
		quit(2)
		return
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		report["warnings"].append("GLB did not import as PackedScene.")
		_write_report(report)
		quit(3)
		return
	var instance := packed.instantiate()
	if instance == null:
		report["warnings"].append("PackedScene instantiate returned null.")
		_write_report(report)
		quit(4)
		return
	root.add_child(instance)
	await process_frame
	report["loaded"] = true
	report["root_type"] = instance.get_class()
	_inspect_node(instance, report)
	var animation_names: Array = report["animations"]
	for required in ["idle", "walk", "run", "jump", "wave"]:
		var found := false
		for candidate in animation_names:
			var normalized := String(candidate).to_lower().replace("-", "_").replace(" ", "_")
			if (required == "idle" and normalized.contains("idle")) or normalized.contains(required):
				found = true
				break
		report["required_clip_checks"][required] = found
	if int(report["mesh_instances"]) == 0:
		report["warnings"].append("No MeshInstance3D nodes found.")
	if (report["skeletons"] as Array).is_empty():
		report["warnings"].append("No Skeleton3D nodes found.")
	if (report["animation_players"] as Array).is_empty():
		report["warnings"].append("No AnimationPlayer nodes found.")
	_write_report(report)
	var required_ok := true\n\tfor required in ["idle", "walk", "run", "jump", "wave"]:\n\t\tif not bool((report["required_clip_checks"] as Dictionary).get(required, false)):\n\t\t\trequired_ok = false\n\t\t\treport["warnings"].append("Required animation clip not found: %s" % required)\n\t_write_report(report)\n\tquit(0 if report["loaded"] and int(report["mesh_instances"]) > 0 and not (report["skeletons"] as Array).is_empty() and required_ok else 5)

func _inspect_node(node: Node, report: Dictionary) -> void:
	if node is MeshInstance3D:
		report["mesh_instances"] = int(report["mesh_instances"]) + 1
	if node is Skeleton3D:
		var skeleton := node as Skeleton3D
		report["skeletons"].append({
			"name": skeleton.name,
			"bone_count": skeleton.get_bone_count(),
			"bones": _bone_names(skeleton)
		})
	if node is AnimationPlayer:
		var player := node as AnimationPlayer
		var clips: Array[String] = []
		for animation_name in player.get_animation_list():
			clips.append(String(animation_name))
			(report["animations"] as Array).append(String(animation_name))
		report["animation_players"].append({
			"name": player.name,
			"root_node": str(player.root_node),
			"clips": clips
		})
	for child in node.get_children():
		_inspect_node(child, report)

func _bone_names(skeleton: Skeleton3D) -> Array[String]:
	var names: Array[String] = []
	for index in range(skeleton.get_bone_count()):
		names.append(skeleton.get_bone_name(index))
	return names

func _write_report(report: Dictionary) -> void:
	var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write hero import report.")
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify(report))
