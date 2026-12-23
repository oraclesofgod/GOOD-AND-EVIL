extends SceneTree

const Factory = preload("res://scripts/character/human_foundation_factory.gd")

func _initialize() -> void:
	var male := Factory.create_foundation(&"male")
	var female := Factory.create_foundation(&"female")
	if not _expect(male != null and female != null, "Both independent 3D human foundations must build."):
		return
	if not _expect(male.get_meta("foundation_id") != female.get_meta("foundation_id"), "Male and female foundation identities must be distinct."):
		return
	var male_skeleton := male.get_node_or_null("Skeleton3D") as Skeleton3D
	var female_skeleton := female.get_node_or_null("Skeleton3D") as Skeleton3D
	if not _expect(male_skeleton != null and female_skeleton != null, "Each foundation must own a Skeleton3D."):
		return
	if not _expect(male_skeleton.get_bone_count() >= 18 and female_skeleton.get_bone_count() == male_skeleton.get_bone_count(), "Both foundations must expose the same animation-ready semantic rig."):
		return
	var male_meshes := male.find_children("*", "MeshInstance3D", true, false)
	var female_meshes := female.find_children("*", "MeshInstance3D", true, false)
	if not _expect(male_meshes.size() >= 20 and female_meshes.size() == male_meshes.size(), "Each foundation must build a complete set of visible body and clothing meshes."):
		return
	var male_attachments := male.find_children("*", "BoneAttachment3D", true, false)
	var female_attachments := female.find_children("*", "BoneAttachment3D", true, false)
	if not _expect(male_attachments.size() == male_meshes.size() and female_attachments.size() == female_meshes.size(), "Every visible mesh must be attached to a semantic skeleton bone."):
		return
	for attachment in male_attachments + female_attachments:
		if not _expect(attachment.get_bone_idx() >= 0, "Every mesh attachment must resolve to a real skeleton bone index."):
			return
	var invalid := Factory.create_foundation(&"neutral")
	if not _expect(invalid == null, "Unsupported body frames must fail closed."):
		return
	male.free()
	female.free()
	print("PASS: independent male/female 3D foundations, shared semantic rig and complete procedural mesh assembly.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("HUMAN FOUNDATION TEST FAILURE: " + message)
	quit(1)
	return false
