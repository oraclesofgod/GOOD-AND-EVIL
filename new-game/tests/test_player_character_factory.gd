extends SceneTree

const Appearance = preload("res://scripts/character/character_appearance.gd")
const PlayerFactory = preload("res://scripts/character/player_character_factory.gd")

func _initialize() -> void:
	var appearance := Appearance.new()
	if not _expect(appearance.body_frame == Appearance.BodyFrame.MASCULINE and appearance.foundation_id == &"male", "A new character profile must start with a valid male foundation instead of an unusable neutral selection."):
		return
	var male := PlayerFactory.create_from_appearance(appearance)
	if not _expect(male != null, "The default male appearance must create a playable character foundation."):
		return
	appearance.body_frame = Appearance.BodyFrame.NEUTRAL
	appearance.foundation_id = &"neutral"
	if not _expect(PlayerFactory.create_from_appearance(appearance) == null, "An unsupported neutral frame must still fail closed rather than selecting a model silently."):
		return
	appearance.body_frame = Appearance.BodyFrame.MASCULINE
	appearance.foundation_id = &"male"
	male = PlayerFactory.create_from_appearance(appearance)
	if not _expect(male != null and male.get_meta("foundation_id") == &"male", "A saved masculine appearance must instantiate the independent male foundation."):
		return
	appearance.body_frame = Appearance.BodyFrame.FEMININE
	appearance.foundation_id = &"female"
	appearance.hip_scale = 1.08
	appearance.leg_scale = 1.07
	appearance.arm_scale = 0.93
	var female := PlayerFactory.create_from_appearance(appearance)
	if not _expect(female != null and female.get_meta("foundation_id") == &"female", "A saved feminine appearance must instantiate the independent female foundation."):
		return
	if not _expect(male.get_meta("appearance_profile") != female.get_meta("appearance_profile"), "The assembled protagonist must retain its distinct saved appearance profile."):
		return
	if not _expect(is_equal_approx(float(female.get_meta("leg_scale")), 1.07) and is_equal_approx(float(female.get_meta("arm_scale")), 0.93), "The protagonist foundation must retain the saved leg and arm proportion choices."):
		return
	var female_skeleton := female.get_node("Skeleton3D") as Skeleton3D
	var thigh_rest := female_skeleton.get_bone_rest(female_skeleton.find_bone("thigh_L"))
	var forearm_rest := female_skeleton.get_bone_rest(female_skeleton.find_bone("forearm_L"))
	if not _expect(is_equal_approx(thigh_rest.basis.y.length(), 1.07), "Leg proportion must reach the actual thigh rig rest transform."):
		return
	if not _expect(is_equal_approx(forearm_rest.basis.x.length(), 0.93), "Arm proportion must reach the actual forearm rig rest transform."):
		return
	var player_host := Node3D.new()
	var visual_root := Node3D.new()
	visual_root.name = "CharacterVisualRoot"
	player_host.add_child(visual_root)
	var attached := PlayerFactory.attach_to_player(player_host, appearance)
	if not _expect(attached != null and attached.get_parent() == visual_root, "The selected appearance must attach beneath the gameplay player's visual root."):
		return
	if not _expect(attached.get_meta("visual_quality_tier") == "procedural_diagnostic_foundation" and not attached.get_meta("production_art_approved"), "The runtime must explicitly label procedural geometry as diagnostic, not approved production art."):
		return
	player_host.free()
	male.free()
	female.free()
	print("PASS: saved player appearance resource to independent 3D protagonist foundation.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("PLAYER CHARACTER FACTORY TEST FAILURE: " + message)
	quit(1)
	return false
