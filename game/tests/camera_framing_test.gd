extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _camera_tracks_hero(hero: CharacterBody3D, camera: Camera3D, label: String) -> bool:
	if camera == null:
		push_error("Camera framing test: Camera3D missing at " + label)
		return false
	var target := hero.global_position + Vector3(0.0, 1.15, 0.0)
	var to_target := (target - camera.global_position).normalized()
	var view_forward := -camera.global_basis.z.normalized()
	var alignment := view_forward.dot(to_target)
	print("CAMERA DEBUG ", label, " pos=", camera.global_position, " target=", target, " forward=", view_forward, " to_target=", to_target, " alignment=", alignment, " local_rotation=", camera.rotation)
	if alignment < 0.98:
		push_error("Camera framing test: protagonist leaves centre framing at %s (alignment %.3f)" % [label, alignment])
		return false
	return true

func _run() -> void:
	var packed := load("res://scenes/hero.tscn") as PackedScene
	if packed == null:
		push_error("Camera framing test: hero scene failed to load.")
		quit(1)
		return
	var hero := packed.instantiate() as CharacterBody3D
	root.add_child(hero)
	await process_frame
	await physics_frame
	await physics_frame
	await process_frame
	var camera := hero.get_node_or_null("CameraRig/ShoulderPivot/SpringArm3D/Camera3D") as Camera3D
	var ok := _camera_tracks_hero(hero, camera, "default")
	hero.call("add_mobile_camera_delta", Vector2(210.0, 0.0))
	await physics_frame
	await process_frame
	ok = _camera_tracks_hero(hero, camera, "horizontal orbit") and ok
	hero.call("add_mobile_camera_delta", Vector2(0.0, -2000.0))
	await physics_frame
	await process_frame
	ok = _camera_tracks_hero(hero, camera, "maximum upward swipe") and ok
	hero.call("add_mobile_camera_delta", Vector2(0.0, 2000.0))
	await physics_frame
	await process_frame
	ok = _camera_tracks_hero(hero, camera, "maximum downward swipe") and ok
	if not ok:
		quit(1)
		return
	print("GOOD AND EVIL | third-person camera framing across orbit and pitch limits: PASS")
	quit(0)
