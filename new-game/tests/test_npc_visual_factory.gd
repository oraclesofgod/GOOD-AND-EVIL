extends SceneTree

const Profile = preload("res://scripts/character/npc_appearance_profile.gd")
const Templates = preload("res://scripts/character/character_template_factory.gd")
const Visuals = preload("res://scripts/character/npc_visual_factory.gd")
const Identity = preload("res://scripts/entity/entity_identity.gd")
const NPCScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")

func _initialize() -> void:
	var trader_profile := Templates.create(&"market_trader", "npc_market_001", [], 13, &"female")
	var office_profile := Templates.create(&"office_professional", "npc_office_001", [], 27, &"male")
	if not _expect(not trader_profile.is_empty() and not office_profile.is_empty(), "Role-linked profiles must be created by the existing character template engine."):
		return
	var trader := Visuals.create_actor(trader_profile)
	var office_worker := Visuals.create_actor(office_profile)
	if not _expect(trader != null and office_worker != null, "Engine-generated NPC profiles must produce real 3D actors."):
		return
	if not _expect(trader.get_meta("entity_identity") == "npc_market_001" and office_worker.get_meta("entity_identity") == "npc_office_001", "NPC visual actors must retain their engine identity."):
		return
	if not _expect(trader.get_meta("npc_role") == &"trader" and office_worker.get_meta("npc_role") == &"office_worker", "NPC role identity must survive visual assembly."):
		return
	if not _expect(trader.get_node_or_null("Skeleton3D") != null and office_worker.get_node_or_null("Skeleton3D") != null, "Every NPC visual must have the shared animation-ready rig."):
		return
	if not _expect(trader.get_meta("foundation_id") == &"female" and office_worker.get_meta("foundation_id") == &"male", "NPC body frames must select independent foundations."):
		return
	if not _expect(Visuals.create_actor({}) == null, "Invalid identity profiles must fail closed."):
		return
	var npc_actor := NPCScene.instantiate() as Node3D
	var life_runtime := npc_actor.get_node("LifeRuntime") as NPCLifeRuntime
	var identity := Identity.new()
	identity.entity_id = &"npc_scene_visual_integration_001"
	life_runtime.identity = identity
	if not _expect(npc_actor.bind_entity_identity(identity.entity_id), "NPC scene must bind its stable entity identity before entering the world."):
		return
	root.add_child(npc_actor)
	await process_frame
	var visual_root := npc_actor.get_node("VisualRoot") as Node3D
	if not _expect(visual_root.get_child_count() == 1, "A spawned NPC actor with a stable identity must assemble its deterministic visual profile."):
		return
	var scene_visual := visual_root.get_child(0)
	if not _expect(scene_visual.get_meta("visual_quality_tier") == "procedural_diagnostic_foundation" and not scene_visual.get_meta("production_art_approved"), "NPC scene visuals must remain explicitly diagnostic until approved authored art is integrated."):
		return
	npc_actor.queue_free()
	trader.free()
	office_worker.free()
	print("PASS: engine-driven NPC identity, role, body frame and 3D visual assembly.")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC VISUAL FACTORY TEST FAILURE: " + message)
	quit(1)
	return false
