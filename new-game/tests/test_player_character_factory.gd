extends SceneTree

const Appearance = preload("res://scripts/character/character_appearance.gd")
const PlayerFactory = preload("res://scripts/character/player_character_factory.gd")

func _initialize() -> void:
	var appearance := Appearance.new()
	if not _expect(PlayerFactory.create_from_appearance(appearance) == null, "An unselected neutral body frame must not silently create a protagonist."):
		return
	appearance.body_frame = Appearance.BodyFrame.MASCULINE
	appearance.foundation_id = &"male"
	var male := PlayerFactory.create_from_appearance(appearance)
	if not _expect(male != null and male.get_meta("foundation_id") == &"male", "A saved masculine appearance must instantiate the independent male foundation."):
		return
	appearance.body_frame = Appearance.BodyFrame.FEMININE
	appearance.foundation_id = &"female"
	appearance.hip_scale = 1.08
	var female := PlayerFactory.create_from_appearance(appearance)
	if not _expect(female != null and female.get_meta("foundation_id") == &"female", "A saved feminine appearance must instantiate the independent female foundation."):
		return
	if not _expect(male.get_meta("appearance_profile") != female.get_meta("appearance_profile"), "The assembled protagonist must retain its distinct saved appearance profile."):
		return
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
