extends CharacterBody3D
class_name GoodAndEvilDistrictNPC

@export var walk_speed: float = 1.15
@export var acceleration: float = 7.0
@export var arrival_radius: float = 0.8
@export var pause_at_waypoints: float = 1.2

var _waypoints := PackedVector3Array()
var _target_index := 0
var _pause_remaining := 0.0
var _visual: Node3D
var _palette: Dictionary = {}

func _ready() -> void:
	add_to_group("district_npcs")
	_visual = get_node_or_null("VisualRoot") as Node3D
	floor_snap_length = 0.25
	safe_margin = 0.02
	if _visual == null:
		push_error("District NPC requires a rigged VisualRoot.")
		return
	_apply_palette()

func get_interaction_label() -> String:
	return "Greet resident"

func interact(_actor: Node) -> bool:
	if _visual == null or not _visual.has_method("play_social_action"):
		return false
	return bool(_visual.call("play_social_action", "wave"))

func configure_route(points: PackedVector3Array, palette: Dictionary = {}) -> void:
	_waypoints = points
	_palette = palette.duplicate(true)
	_target_index = 0
	_pause_remaining = 0.0
	if not _waypoints.is_empty():
		global_position = _waypoints[0] + Vector3.UP * 0.08
	_apply_palette()

func _physics_process(delta: float) -> void:
	if _visual == null or _waypoints.size() < 2:
		return
	if _pause_remaining > 0.0:
		_pause_remaining = maxf(0.0, _pause_remaining - delta)
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		if not is_on_floor():
			velocity.y -= 16.5 * delta
		move_and_slide()
		_visual.call("set_motion_state", Vector2(velocity.x, velocity.z).length(), is_on_floor(), velocity.y, false)
		return

	var target := _waypoints[_target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() <= arrival_radius:
		_target_index = (_target_index + 1) % _waypoints.size()
		_pause_remaining = pause_at_waypoints
		return

	var direction := offset.normalized()
	velocity.x = move_toward(velocity.x, direction.x * walk_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * walk_speed, acceleration * delta)
	if not is_on_floor():
		velocity.y -= 16.5 * delta
	else:
		velocity.y = -0.5
	move_and_slide()
	_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(direction.x, direction.z), minf(8.0 * delta, 1.0))
	_visual.call("set_motion_state", Vector2(velocity.x, velocity.z).length(), is_on_floor(), velocity.y, false)

func _apply_palette() -> void:
	if _visual == null:
		return
	var meshes := _visual.find_children("*", "MeshInstance3D", true, false)
	for item in meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		for surface in range(mesh_instance.mesh.get_surface_count()):
			var material := mesh_instance.mesh.surface_get_material(surface)
			if material == null:
				continue
			var key := ""
			var material_name := material.resource_name.to_lower()
			if material_name.contains("hoodie") or material_name.contains("hood fabric"):
				key = "top"
			elif material_name.contains("trouser") or material_name.contains("pants") or material_name.contains("straps"):
				key = "bottom"
			elif material_name.contains("shoe") or material_name.contains("boot"):
				key = "shoes"
			if not _palette.has(key) or key.is_empty():
				continue
			var tinted := material.duplicate() as BaseMaterial3D
			if tinted != null:
				tinted.albedo_color = _palette[key]
				mesh_instance.set_surface_override_material(surface, tinted)
