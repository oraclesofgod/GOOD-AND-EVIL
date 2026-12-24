class_name HumanFoundationFactory
extends RefCounted
## Builds a clean-room, rig-attached 3D human foundation.
## This is an authored procedural foundation for runtime assembly and review,
## not a claim that final scanned/high-detail character art is complete.

const RIG_FAMILY := &"gae_human_v1"
const SKELETON_PROFILE := &"gae_human_skeleton_v1"

const MALE := &"male"
const FEMALE := &"female"

static func create_foundation(body_frame: StringName, appearance: Dictionary = {}) -> Node3D:
	if body_frame not in [MALE, FEMALE]:
		return null
	var root := Node3D.new()
	root.name = "HumanFoundation_" + String(body_frame).capitalize()
	root.set_meta("foundation_id", body_frame)
	root.set_meta("rig_family", RIG_FAMILY)
	root.set_meta("skeleton_profile", SKELETON_PROFILE)
	root.set_meta("provenance", "good_and_evil_original_procedural_foundation_v1")

	var stature := clampf(float(appearance.get("height_scale", 1.0)), 0.90, 1.10)
	var shoulder := clampf(float(appearance.get("shoulder_scale", 1.0)), 0.88, 1.14)
	var hips := clampf(float(appearance.get("hip_scale", 1.0)), 0.88, 1.14)
	var torso_scale := clampf(float(appearance.get("torso_scale", 1.0)), 0.92, 1.08)
	var leg_scale := clampf(float(appearance.get("leg_scale", 1.0)), 0.90, 1.10)
	var arm_scale := clampf(float(appearance.get("arm_scale", 1.0)), 0.85, 1.15)
	var skin := _material(Color.from_string(str(appearance.get("skin_tone", "#9b684d")), Color("#9b684d")), 0.82)
	var cloth_color := _resolve_clothing_color(appearance)
	var cloth := _material(cloth_color, 0.88)
	var trousers := _material(cloth_color.darkened(0.22), 0.9)
	var hair := _material(Color.from_string(str(appearance.get("hair_color", "#211812")), Color("#211812")), 0.92)
	var shoe := _material(Color("#171b20"), 0.92)
	var eye := _material(Color("#211710"), 0.5)

	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	root.add_child(skeleton)
	var female := body_frame == FEMALE
	var shoulder_width := (0.235 if female else 0.285) * shoulder
	var hip_width := (0.225 if female else 0.185) * hips
	var leg_length := 0.88 * stature
	var torso_length := (0.77 if female else 0.80) * torso_scale
	_build_skeleton(skeleton, shoulder_width, hip_width, leg_length, torso_length)
	for side in ["L", "R"]:
		_scale_bone_axis(skeleton, "thigh_" + side, Vector3(1.0, leg_scale, 1.0))
		_scale_bone_axis(skeleton, "calf_" + side, Vector3(1.0, leg_scale, 1.0))
		_scale_bone_axis(skeleton, "upper_arm_" + side, Vector3(arm_scale, 1.0, 1.0))
		_scale_bone_axis(skeleton, "forearm_" + side, Vector3(arm_scale, 1.0, 1.0))

	_attach_capsule(skeleton, "pelvis", 0.19 if female else 0.17, 0.34, trousers, Vector3(0, 0.0, 0), Vector3(0, 0, 0), Vector3(hip_width / 0.20, 1.0, 0.82))
	_attach_capsule(skeleton, "spine", 0.205 if female else 0.22, 0.46, skin, Vector3(0, 0.12, 0), Vector3.ZERO)
	_attach_capsule(skeleton, "chest", 0.235 if female else 0.255, 0.50, skin, Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(shoulder / 1.0, 1.0, 0.88))
	_attach_capsule(skeleton, "chest", 0.245 if female else 0.265, 0.48, cloth, Vector3(0, 0.08, -0.012), Vector3.ZERO, Vector3(shoulder, 1.0, 0.92))
	_attach_capsule(skeleton, "neck", 0.075, 0.20, skin, Vector3(0, 0.02, 0), Vector3.ZERO)

	_attach_sphere(skeleton, "head", 0.17, skin, Vector3(0, 0.015, 0), Vector3(0.92, 1.08, 0.92))
	_attach_sphere(skeleton, "head", 0.174, hair, Vector3(0, 0.095, 0.008), Vector3(1.0, 0.55, 1.0))
	_attach_sphere(skeleton, "head", 0.026, eye, Vector3(-0.064, 0.018, -0.145), Vector3(1.0, 0.75, 0.45))
	_attach_sphere(skeleton, "head", 0.026, eye, Vector3(0.064, 0.018, -0.145), Vector3(1.0, 0.75, 0.45))

	for side in ["L", "R"]:
		var sign: float = -1.0 if side == "L" else 1.0
		_attach_capsule(skeleton, "upper_arm_" + side, 0.078, 0.39, skin, Vector3(sign * -0.16, -0.015, 0), Vector3(0, 0, PI * 0.5))
		_attach_capsule(skeleton, "forearm_" + side, 0.064, 0.36, skin, Vector3(sign * -0.13, -0.015, 0), Vector3(0, 0, PI * 0.5))
		_attach_sphere(skeleton, "hand_" + side, 0.067, skin, Vector3(0, 0, 0), Vector3(0.78, 1.22, 0.55))
		_attach_capsule(skeleton, "thigh_" + side, 0.105 if female else 0.11, 0.48, trousers, Vector3(0, -0.13, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.9))
		_attach_capsule(skeleton, "calf_" + side, 0.074, 0.43, trousers, Vector3(0, -0.13, 0), Vector3.ZERO)
		_attach_box(skeleton, "foot_" + side, Vector3(0.13, 0.105, 0.27), shoe, Vector3(0, -0.015, -0.07))

	root.set_meta("body_frame", body_frame)
	root.set_meta("stature_scale", stature)
	root.set_meta("leg_scale", leg_scale)
	root.set_meta("arm_scale", arm_scale)
	return root


static func _build_skeleton(skeleton: Skeleton3D, shoulder_width: float, hip_width: float, leg_length: float, torso_length: float) -> void:
	var indices := {}
	_add_bone(skeleton, indices, "root", "", Vector3.ZERO)
	_add_bone(skeleton, indices, "pelvis", "root", Vector3(0, 1.02 * leg_length, 0))
	_add_bone(skeleton, indices, "spine", "pelvis", Vector3(0, 0.20, 0))
	_add_bone(skeleton, indices, "chest", "spine", Vector3(0, torso_length * 0.48, 0))
	_add_bone(skeleton, indices, "neck", "chest", Vector3(0, torso_length * 0.46, 0))
	_add_bone(skeleton, indices, "head", "neck", Vector3(0, 0.17, 0))
	for side in ["L", "R"]:
		var sign := -1.0 if side == "L" else 1.0
		var shoulder_name: String = "shoulder_" + side
		var upper_name: String = "upper_arm_" + side
		var forearm_name: String = "forearm_" + side
		var hand_name: String = "hand_" + side
		var thigh_name: String = "thigh_" + side
		var calf_name: String = "calf_" + side
		var foot_name: String = "foot_" + side
		_add_bone(skeleton, indices, shoulder_name, "chest", Vector3(sign * shoulder_width, 0.16, 0))
		_add_bone(skeleton, indices, upper_name, shoulder_name, Vector3(sign * 0.07, 0, 0))
		_add_bone(skeleton, indices, forearm_name, upper_name, Vector3(sign * 0.31, 0, 0))
		_add_bone(skeleton, indices, hand_name, forearm_name, Vector3(sign * 0.27, 0, 0))
		_add_bone(skeleton, indices, thigh_name, "pelvis", Vector3(sign * hip_width * 0.52, -0.10, 0))
		_add_bone(skeleton, indices, calf_name, thigh_name, Vector3(0, -0.43, 0))
		_add_bone(skeleton, indices, foot_name, calf_name, Vector3(0, -0.42, 0.02))


static func _add_bone(skeleton: Skeleton3D, indices: Dictionary, bone_name: String, parent_name: String, origin: Vector3) -> void:
	var index := skeleton.get_bone_count()
	skeleton.add_bone(StringName(bone_name))
	skeleton.set_bone_parent(index, int(indices[parent_name]) if not parent_name.is_empty() else -1)
	skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, origin))
	indices[bone_name] = index

static func _scale_bone_axis(skeleton: Skeleton3D, bone_name: String, axis_scale: Vector3) -> void:
	var bone_index := skeleton.find_bone(bone_name)
	if bone_index < 0:
		return
	var rest := skeleton.get_bone_rest(bone_index)
	rest.basis = rest.basis.scaled(axis_scale)
	skeleton.set_bone_rest(bone_index, rest)


static func _attachment(skeleton: Skeleton3D, bone_name: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.name = "Attach_" + bone_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	attachment.bone_idx = skeleton.find_bone(bone_name)
	return attachment


static func _attach_capsule(skeleton: Skeleton3D, bone: String, radius: float, height: float, material: Material, offset: Vector3, rotation: Vector3, scale: Vector3 = Vector3.ONE) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	_add_mesh(skeleton, bone, mesh, material, offset, rotation, scale)


static func _attach_sphere(skeleton: Skeleton3D, bone: String, radius: float, material: Material, offset: Vector3, scale: Vector3) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	_add_mesh(skeleton, bone, mesh, material, offset, Vector3.ZERO, scale)


static func _attach_box(skeleton: Skeleton3D, bone: String, dimensions: Vector3, material: Material, offset: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	_add_mesh(skeleton, bone, mesh, material, offset, Vector3.ZERO, Vector3.ONE)


static func _add_mesh(skeleton: Skeleton3D, bone: String, mesh: Mesh, material: Material, offset: Vector3, rotation: Vector3, scale: Vector3) -> void:
	var attachment := _attachment(skeleton, bone)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = offset
	instance.rotation = rotation
	instance.scale = scale
	attachment.add_child(instance)


static func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func _resolve_clothing_color(appearance: Dictionary) -> Color:
	if appearance.has("outfit_color"):
		return Color.from_string(str(appearance.outfit_color), Color("#263b4b"))
	var seed_value := int(appearance.get("outfit_color_seed", 0))
	if seed_value == 0:
		return Color("#263b4b")
	var palette := [Color("#263b4b"), Color("#4b3430"), Color("#58624b"), Color("#6a5945"), Color("#353b46"), Color("#7b6b58")]
	return palette[posmod(seed_value, palette.size())]
