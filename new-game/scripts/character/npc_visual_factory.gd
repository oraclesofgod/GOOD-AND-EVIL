class_name NPCVisualFactory
extends RefCounted
## Turns engine-produced NPC appearance profiles into rig-attached 3D actors.
## Identity, behaviour and life remain owned by the existing engines.

const HumanFactory = preload("res://scripts/character/human_foundation_factory.gd")

static func create_actor(profile: Dictionary) -> Node3D:
	if profile.is_empty() or str(profile.get("identity_id", "")).strip_edges().is_empty():
		return null
	var body_frame := StringName(str(profile.get("body_frame", "")))
	if body_frame not in [HumanFactory.MALE, HumanFactory.FEMALE]:
		return null
	var skin_value: Variant = profile.get("skin_tone", Color("#9b684d"))
	var skin_color: Color = skin_value if skin_value is Color else Color.from_string(str(skin_value), Color("#9b684d"))
	var build := StringName(str(profile.get("build_type", "average")))
	var outfit_seed := int(profile.get("outfit_color_seed", 0))
	var hair_seed := int(profile.get("hair_color_seed", 0))
	var appearance := {
		"height_scale": clampf(float(profile.get("height_scale", 1.0)), 0.72, 1.10),
		"shoulder_scale": _build_scale(build, body_frame, true),
		"hip_scale": _build_scale(build, body_frame, false),
		"skin_tone": skin_color.to_html(true),
		"hair_color": _hair_color(hair_seed).to_html(true),
		"outfit_color": _wardrobe_color(StringName(str(profile.get("wardrobe_family", profile.get("outfit_id", "")))), outfit_seed).to_html(true),
	}
	var actor := HumanFactory.create_foundation(body_frame, appearance)
	if actor == null:
		return null
	actor.name = "NPC_" + str(profile.identity_id).validate_node_name()
	actor.set_meta("entity_identity", str(profile.identity_id))
	actor.set_meta("npc_role", StringName(str(profile.get("role", "resident"))))
	actor.set_meta("age_band", StringName(str(profile.get("age_band", "adult"))))
	actor.set_meta("appearance_profile", profile.duplicate(true))
	actor.set_meta("wardrobe_family", StringName(str(profile.get("wardrobe_family", profile.get("outfit_id", "")))))
	actor.set_meta("hair_style", StringName(str(profile.get("hair_style", "short_curls"))))
	actor.set_meta("visual_factory", "npc_visual_factory_v1")
	return actor


static func _build_scale(build: StringName, frame: StringName, shoulders: bool) -> float:
	var base := 1.0
	match build:
		&"slim":
			base = 0.91 if shoulders else 0.94
		&"broad":
			base = 1.10 if shoulders else 1.03
		&"stocky":
			base = 1.06 if shoulders else 1.10
		_:
			base = 1.0
	if frame == HumanFactory.FEMALE and shoulders:
		base *= 0.94
	if frame == HumanFactory.FEMALE and not shoulders:
		base *= 1.05
	return base


static func _hair_color(seed_value: int) -> Color:
	var palette := [Color("#17120f"), Color("#2a1d16"), Color("#493124"), Color("#6a4935"), Color("#77716b"), Color("#b6aaa0")]
	return palette[posmod(seed_value, palette.size())]


static func _wardrobe_color(family: StringName, seed_value: int) -> Color:
	var palette := [Color("#263b4b"), Color("#4b3430"), Color("#58624b"), Color("#6a5945"), Color("#353b46"), Color("#7b6b58"), Color("#8a7658")]
	var role_color := {
		&"business_formal": Color("#202a38"),
		&"business_casual": Color("#34475a"),
		&"security_uniform": Color("#263b36"),
		&"mechanic_coveralls": Color("#48515b"),
		&"cleaner_uniform": Color("#64727b"),
		&"work_apron": Color("#604735"),
		&"urban_streetwear": Color("#34313e"),
		&"student_casual": Color("#3d5068")
	}
	return role_color.get(family, palette[posmod(seed_value, palette.size())])
