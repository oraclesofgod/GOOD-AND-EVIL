extends SceneTree

## Candidate-project import and foundation integration test.
## Visual hero/district assets remain gated pending review and licence approval.

const REQUIRED_SCENES := [
	"res://scenes/game_root.tscn",
	"res://scenes/hero.tscn",
	"res://scenes/world.tscn",
	"res://scenes/mobile_controls.tscn",
]

const REQUIRED_SCRIPTS := [
	"res://scripts/game_root.gd",
	"res://scripts/world_map.gd",
	"res://scripts/world_map_canvas.gd",
	"res://scripts/hero_controller.gd",
	"res://scripts/hero_visual.gd",
	"res://scripts/interaction_prompt.gd",
	"res://scripts/mission_director.gd",
	"res://scripts/mobile_camera_pad.gd",
	"res://scripts/mobile_controls.gd",
	"res://scripts/mobile_joystick.gd",
	"res://scripts/objective_hud.gd",
	"res://scripts/save_service.gd",
	"res://scripts/world_checkpoint.gd",
	"res://scripts/world_collectible.gd",
	"res://scripts/world_interactable.gd",
	"res://scripts/world_runtime.gd",
	"res://scripts/foundation/world_event_bus.gd",
	"res://scripts/foundation/world_clock.gd",
	"res://scripts/foundation/location_registry.gd",
	"res://scripts/foundation/npc_registry.gd",
	"res://scripts/npc/npc_life_director.gd",
	"res://scripts/npc/npc_agent.gd",
	"res://scripts/npc/npc_dialogue_service.gd",
	"res://scripts/npc/npc_social_director.gd",
	"res://scripts/npc/npc_household_director.gd",
	"res://scripts/npc/npc_work_director.gd",
	"res://scripts/npc/npc_reaction_director.gd",
	"res://scripts/npc/npc_population_director.gd",
	"res://scripts/npc/npc_interaction_target.gd",
	"res://scripts/world_door.gd",
	"res://scripts/vehicle_controller.gd",
	"res://scripts/character_runtime.gd",
]

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var errors: Array[String] = []

	var icon_path := "res://assets/branding/good_and_evil_icon.svg"
	if not ResourceLoader.exists(icon_path):
		errors.append("Missing branded application icon asset")
	if String(ProjectSettings.get_setting("application/config/icon", "")) != icon_path:
		errors.append("Godot application icon is not wired to the branded icon asset")

	for scene_path in REQUIRED_SCENES:
		var packed_scene := load(scene_path) as PackedScene
		if packed_scene == null:
			errors.append("Could not load scene: %s" % scene_path)

	for script_path in REQUIRED_SCRIPTS:
		if load(script_path) as Script == null:
			errors.append("Could not parse/load script: %s" % script_path)

	for service_name in ["GoodAndEvilWorldEventBus", "WorldClock", "LocationRegistry", "NPCRegistry", "NPCLifeDirector", "NPCDialogueService", "NPCSocialDirector", "NPCHouseholdDirector", "NPCWorkDirector", "NPCReactionDirector", "NPCPopulationDirector", "CharacterRuntime"]:
		if root.get_node_or_null(service_name) == null:
			errors.append("Missing foundation autoload: %s" % service_name)

	await _test_npc_registry(errors)
	_test_npc_life_director(errors)
	_test_npc_personality(errors)
	_test_npc_identity(errors)
	_test_npc_player_reactions(errors)
	_test_npc_population_validation(errors)
	_test_npc_social_persistence(errors)
	_test_npc_interaction_target(errors)
	_test_npc_employment(errors)
	_test_npc_dialogue(errors)
	_test_npc_social_simulation(errors)
	await _test_location_registry(errors)
	_test_world_clock(errors)
	_test_world_map(errors)
	await _test_door_interaction(errors)
	_test_persistent_story_state(errors)
	_test_character_runtime(errors)

	if errors.size() > 0:
		for error in errors:
			push_error(error)
		quit(1)
		return

	print("GOOD AND EVIL | candidate scene/script import: PASS")
	print("GOOD AND EVIL | location, NPC, clock, interaction and save integration: PASS")
	print("Visual hero/district assets remain blocked and are not falsely tested as approved.")
	quit(0)

func _test_npc_registry(errors: Array[String]) -> void:
	var registry := root.get_node("NPCRegistry")
	var npc := Node3D.new()
	npc.name = "SmokeTestNPC"
	root.add_child(npc)
	if not registry.register_npc(&"smoke_test_npc", npc):
		errors.append("NPC registry rejected a valid NPC")
	if registry.get_npc(&"smoke_test_npc") != npc:
		errors.append("NPC registry did not return the registered NPC")
	if registry.register_npc(&"smoke_test_npc", npc):
		errors.append("NPC registry accepted a duplicate stable ID")
	if registry.count() < 1 or not registry.all_npcs().has(npc):
		errors.append("NPC registry enumeration failed")

	registry.unregister_npc(&"smoke_test_npc")
	var replacement := Node3D.new()
	replacement.name = "ReplacementSmokeTestNPC"
	root.add_child(replacement)
	if not registry.register_npc(&"smoke_test_npc", replacement):
		errors.append("NPC registry did not allow a valid ID to be reused")
	npc.queue_free()
	await process_frame
	if registry.get_npc(&"smoke_test_npc") != replacement:
		errors.append("An old NPC exit incorrectly removed its replacement")
	replacement.queue_free()
	await process_frame
	if registry.get_npc(&"smoke_test_npc") != null:
		errors.append("NPC registry did not automatically unregister an exiting NPC")

func _test_location_registry(errors: Array[String]) -> void:
	var registry := root.get_node("LocationRegistry")
	var parent := Node3D.new()
	parent.name = "LocationRegistryTestRoot"
	root.add_child(parent)

	var first_scene := _make_test_scene("TestDistrictA")
	var second_scene := _make_test_scene("TestDistrictB")
	if first_scene == null or second_scene == null:
		errors.append("Could not construct in-memory location test scenes")
		parent.queue_free()
		return

	if not registry.register_location(&"smoke_test_location_a", first_scene, PackedStringArray(["test", "realistic"])):
		errors.append("Location registry rejected a valid location definition")
	if registry.register_location(&"smoke_test_location_a", first_scene):
		errors.append("Location registry accepted a duplicate location ID")
	if not registry.has_location(&"smoke_test_location_a"):
		errors.append("Location registry could not find a registered location")
	if registry.location_tags(&"smoke_test_location_a").size() != 2:
		errors.append("Location registry did not preserve location tags")

	if not registry.register_location(&"smoke_test_location_b", second_scene):
		errors.append("Location registry rejected a second location definition")

	var first_instance: Node = registry.load_location(&"smoke_test_location_a", parent)
	if first_instance == null or registry.active_instance() != first_instance:
		errors.append("Location registry failed to activate the first location")
	if registry.active_location_id() != &"smoke_test_location_a":
		errors.append("Location registry reported the wrong active location")

	var repeated_instance: Node = registry.load_location(&"smoke_test_location_a", parent)
	if repeated_instance != first_instance:
		errors.append("Loading the active location created a duplicate instance")

	var second_instance: Node = registry.load_location(&"smoke_test_location_b", parent)
	if second_instance == null or registry.active_instance() != second_instance:
		errors.append("Location registry failed to switch active locations")
	await process_frame
	if is_instance_valid(first_instance):
		errors.append("Location registry did not release the previous location")

	registry.unload_active_location()
	await process_frame
	if registry.active_location_id() != &"" or registry.active_instance() != null:
		errors.append("Location registry did not clear the active location on unload")
	if is_instance_valid(second_instance):
		errors.append("Location registry did not free the unloaded location")
	parent.queue_free()
	await process_frame

func _make_test_scene(scene_name: String) -> PackedScene:
	var scene_root := Node3D.new()
	scene_root.name = scene_name
	var packed := PackedScene.new()
	var result := packed.pack(scene_root)
	scene_root.free()
	if result != OK:
		return null
	return packed

func _test_world_clock(errors: Array[String]) -> void:
	var clock := root.get_node("WorldClock")
	clock.process_mode = Node.PROCESS_MODE_DISABLED
	var original_hour: float = clock.hour
	var original_day: int = clock.day
	var original_rate: float = clock.game_minutes_per_real_minute
	var original_offline_cap: float = clock.max_offline_real_hours

	clock.hour = 10.9
	clock.advance_hours(0.2)
	if clock.period() != &"afternoon":
		errors.append("World clock did not transition from morning to afternoon")

	clock.hour = 23.9
	clock.advance_hours(0.2)
	if clock.day != original_day + 1 or absf(clock.hour - 0.1) > 0.01:
		errors.append("World clock did not roll over to the next day")

	clock.hour = 8.0
	clock.day = 1
	clock.game_minutes_per_real_minute = 2.0
	clock.max_offline_real_hours = 1.0
	clock.apply_offline_seconds(7200.0)
	if absf(clock.hour - 10.0) > 0.01:
		errors.append("Offline clock catch-up did not respect its one-real-hour cap")

	clock.hour = original_hour
	clock.day = original_day
	clock.game_minutes_per_real_minute = original_rate
	clock.max_offline_real_hours = original_offline_cap
	clock.process_mode = Node.PROCESS_MODE_INHERIT

func _test_door_interaction(errors: Array[String]) -> void:
	var door := Node3D.new()
	door.set_script(load("res://scripts/world_door.gd"))
	var hinge := Node3D.new()
	hinge.name = "Hinge"
	door.add_child(hinge)
	door.set("persistent_lock_flag", "smoke_test_door_lock")
	root.add_child(door)
	await process_frame
	door.call("set_locked", false)
	if String(door.call("get_interaction_label")) != "Open door":
		errors.append("Unlocked door did not expose its open action")
	door.call("set_locked", true)
	if String(door.call("get_interaction_label")) != "Locked":
		errors.append("Locked door did not expose locked state")
	var actor := Node3D.new()
	root.add_child(actor)
	if bool(door.call("interact", actor)):
		errors.append("Locked door accepted an interaction")
	door.call("set_locked", false)
	if not bool(door.call("interact", actor)):
		errors.append("Unlocked door refused to open")
	if String(door.call("get_interaction_label")) != "Close door":
		errors.append("Door did not transition to open state")
	door.queue_free()
	actor.queue_free()
	await process_frame

func _test_persistent_story_state(errors: Array[String]) -> void:
	var decision_id := "smoke_test_first_choice"
	var existing_choice := GoodAndEvilSaveService.story_decision(decision_id)
	if existing_choice.is_empty():
		if not GoodAndEvilSaveService.record_story_decision(decision_id, "show_mercy"):
			errors.append("Could not persist a new story decision")
	elif existing_choice != "show_mercy":
		errors.append("Persisted story decision changed unexpectedly: %s" % existing_choice)
	if GoodAndEvilSaveService.story_decision(decision_id) != "show_mercy":
		errors.append("Story decision could not be read back")
	if GoodAndEvilSaveService.record_story_decision(decision_id, "seek_revenge"):
		errors.append("Story decision was overwritten; first choice must remain immutable")
	GoodAndEvilSaveService.set_story_flag("smoke_test_world_state", true)
	if not GoodAndEvilSaveService.story_flag("smoke_test_world_state"):
		errors.append("Story consequence flag could not be enabled")
	GoodAndEvilSaveService.set_story_flag("smoke_test_world_state", false)
	if GoodAndEvilSaveService.story_flag("smoke_test_world_state"):
		errors.append("Story consequence flag could not be reversed")

func _test_character_runtime(errors: Array[String]) -> void:
	var runtime := root.get_node("CharacterRuntime")
	var catalog: Dictionary = runtime.profile_catalog()
	if not catalog.has(&"male") or not catalog.has(&"female"):
		errors.append("Character runtime must expose distinct male and female profiles")
		return
	if catalog[&"male"].rig_family == catalog[&"female"].rig_family:
		errors.append("Male and female profiles must not share an authored rig family")
	if String(catalog[&"male"].desktop_model_path) != "res://assets/hero/good_and_evil_hero.glb" or String(catalog[&"male"].mobile_model_path) != "res://assets/hero/good_and_evil_hero_mobile.glb":
		errors.append("Male profile is not mapped to its approved desktop/mobile hero assets")
	if not String(catalog[&"female"].desktop_model_path).is_empty() or not String(catalog[&"female"].mobile_model_path).is_empty():
		errors.append("Female profile must remain unbound until its separate authored assets are approved")
	if not runtime.select_profile(&"female") or runtime.selected_profile_id() != &"female":
		errors.append("Character runtime could not select the female profile")
	if runtime.select_profile(&"unknown"):
		errors.append("Character runtime accepted an undefined profile")
	if not runtime.select_profile(&"male"):
		errors.append("Character runtime could not restore the male profile")
	if not runtime.set_display_name("Smoke Test"):
		errors.append("Character runtime rejected a valid display name")
	if runtime.set_display_name(""):
		errors.append("Character runtime accepted an empty display name")
	if runtime.add_experience(100) != 1 or runtime.level() != 2:
		errors.append("Character experience did not advance the player to level two")
	if runtime.unspent_attribute_points() != 2:
		errors.append("Character level-up did not award two attribute points")
	var original_strength: int = runtime.attribute_value(&"strength")
	if not runtime.improve_attribute(&"strength"):
		errors.append("Character runtime could not spend a valid attribute point")
	if runtime.attribute_value(&"strength") != original_strength + 1:
		errors.append("Character attribute did not increase after spending a point")
	if runtime.improve_attribute(&"unknown"):
		errors.append("Character runtime accepted an unknown attribute")

func _test_npc_life_director(errors: Array[String]) -> void:
	var director := root.get_node("NPCLifeDirector")
	var resident := {
		"id": &"smoke_resident",
		"role": &"resident",
		"schedule": [
			{"start": 6.0, "end": 9.0, "activity": &"commuting", "destination": &"home_to_work"},
			{"start": 9.0, "end": 17.0, "activity": &"working", "destination": &"workplace"},
			{"start": 17.0, "end": 6.0, "activity": &"resting", "destination": &"home"}
		]
	}
	if not director.register_profile(resident):
		errors.append("NPC life director rejected a valid resident schedule")
	if director.register_profile(resident):
		errors.append("NPC life director accepted a duplicate stable profile ID")
	var morning: Dictionary = director.resolve_activity(&"smoke_resident", 7.0)
	if StringName(morning.get("activity", &"")) != &"commuting" or StringName(morning.get("destination", &"")) != &"home_to_work":
		errors.append("NPC daily schedule did not resolve morning activity and destination")
	var overnight: Dictionary = director.resolve_activity(&"smoke_resident", 23.0)
	if StringName(overnight.get("activity", &"")) != &"resting":
		errors.append("NPC daily schedule did not resolve an overnight activity")
	if director.resolve_activity(&"smoke_resident", 12.0).get("destination") != &"workplace":
		errors.append("NPC daily schedule did not resolve work location")
	if director.simulation_tier(&"smoke_resident", 20.0) != director.SimulationTier.STORY:
		errors.append("Nearby residents were not assigned high-fidelity local simulation")
	if director.simulation_tier(&"smoke_resident", 90.0) != director.SimulationTier.RESIDENT:
		errors.append("Mid-range residents were not assigned standard resident simulation")
	if director.simulation_tier(&"smoke_resident", 200.0) != director.SimulationTier.CROWD:
		errors.append("Distant residents were not assigned lightweight crowd simulation")
	var story_profile := {
		"id": &"smoke_story_npc",
		"role": &"story",
		"schedule": [{"start": 0.0, "end": 24.0, "activity": &"story"}]
	}
	if not director.register_profile(story_profile):
		errors.append("NPC life director rejected a valid story-character profile")
	if director.simulation_tier(&"smoke_story_npc", 500.0) != director.SimulationTier.STORY:
		errors.append("Important story NPC lost its full simulation tier at distance")
	if director.should_simulate(&"smoke_resident", 0.25, director.SimulationTier.RESIDENT):
		errors.append("Resident simulation ignored its bounded update cadence")
	if not director.should_simulate(&"smoke_resident", 0.80, director.SimulationTier.RESIDENT):
		errors.append("Resident simulation did not run when its update interval elapsed")
	if not director.adjust_relationship(&"smoke_resident", 30, 20):
		errors.append("NPC relationship system rejected a registered NPC")
	var relationship: Dictionary = director.relationship(&"smoke_resident")
	if int(relationship.get("trust", 0)) != 30 or int(relationship.get("friendship", 0)) != 20:
		errors.append("NPC relationship values did not update")
	director.adjust_relationship(&"smoke_resident", 500, -500)
	relationship = director.relationship(&"smoke_resident")
	if int(relationship.trust) != 100 or int(relationship.friendship) != -100:
		errors.append("NPC relationship values were not bounded")
	if not director.remember_event(&"smoke_resident", &"player_helped", {"choice": &"helped"}):
		errors.append("NPC failed to record a new player interaction")
	if director.remember_event(&"smoke_resident", &"player_helped"):
		errors.append("NPC overwrote an existing remembered event")
	if not director.has_memory(&"smoke_resident", &"player_helped") or director.memory(&"smoke_resident", &"player_helped").get("choice") != &"helped":
		errors.append("NPC memory could not be retrieved")
	if director.adjust_relationship(&"unknown_npc", 1, 1) or director.remember_event(&"unknown_npc", &"event"):
		errors.append("NPC social system accepted an unknown identity")
	director.unregister_profile(&"smoke_resident")
	director.unregister_profile(&"smoke_story_npc")
	if director.has_profile(&"smoke_resident") or director.profile_count() != 0:
		errors.append("NPC life director did not release profile data")

func _test_npc_dialogue(errors: Array[String]) -> void:
	var director := root.get_node("NPCLifeDirector")
	var dialogue := root.get_node("NPCDialogueService")
	var profile := {"id": &"dialogue_test_npc", "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"available"}]}
	if not director.register_profile(profile):
		errors.append("Could not register NPC for dialogue test")
		return
	var lines := [
		{"id": &"greeting", "text": "Hello.", "choices": [
			{"id": &"help", "text": "Offer help", "next": &"thanks", "trust_delta": 15, "friendship_delta": 10, "memory_id": &"player_offered_help"},
			{"id": &"locked", "text": "Restricted option", "next": &"thanks", "minimum_trust": 50}
		]},
		{"id": &"thanks", "text": "Thank you.", "choices": [
			{"id": &"end", "text": "Goodbye"}
		]}
	]
	if not dialogue.begin_conversation(&"dialogue_test_npc", &"resident_intro", lines):
		errors.append("NPC dialogue service rejected valid authored dialogue")
		return
	if dialogue.begin_conversation(&"dialogue_test_npc", &"duplicate", lines):
		errors.append("NPC dialogue service allowed overlapping conversations")
	if dialogue.current_line(&"dialogue_test_npc").get("id") != &"greeting":
		errors.append("NPC dialogue did not start at the first authored line")
	if dialogue.available_choices(&"dialogue_test_npc").size() != 1:
		errors.append("NPC dialogue did not enforce relationship requirements")
	if not dialogue.choose(&"dialogue_test_npc", &"help"):
		errors.append("NPC dialogue rejected an available player choice")
	if dialogue.current_line(&"dialogue_test_npc").get("id") != &"thanks":
		errors.append("NPC dialogue did not follow the selected branch")
	if not director.has_memory(&"dialogue_test_npc", &"player_offered_help"):
		errors.append("NPC dialogue did not record a consequential choice")
	if not dialogue.choose(&"dialogue_test_npc", &"end") or dialogue.is_conversing(&"dialogue_test_npc"):
		errors.append("NPC dialogue did not end cleanly")
	var before_trust: int = int(director.relationship(&"dialogue_test_npc").trust)
	if dialogue.begin_conversation(&"dialogue_test_npc", &"bad_branch", [
		{"id": &"start", "text": "Invalid branch", "choices": [
			{"id": &"bad", "text": "Bad", "next": &"missing", "trust_delta": 20}
		]}
	]):
		errors.append("NPC dialogue accepted a branch pointing to a missing line")
		dialogue.end_conversation(&"dialogue_test_npc")
	if int(director.relationship(&"dialogue_test_npc").trust) != before_trust:
		errors.append("Invalid dialogue branch changed relationship state")
	director.unregister_profile(&"dialogue_test_npc")

func _test_npc_social_simulation(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var social := root.get_node("NPCSocialDirector")
	var schedule := [{"start": 0.0, "end": 24.0, "activity": &"socialise"}]
	for npc_id in [&"social_test_a", &"social_test_b"]:
		if not life.register_profile({"id": npc_id, "role": &"resident", "schedule": schedule, "personality": {"empathy": 100, "sociability": 100}}):
			errors.append("Could not register NPC for social simulation")
			return
	if not social.start_interaction(&"social_test_a", &"social_test_b", &"conversation"):
		errors.append("NPC social director rejected valid interaction")
	if social.start_interaction(&"social_test_b", &"social_test_a", &"conversation"):
		errors.append("NPC social director allowed duplicate pair interaction")
	if social.active_interaction_count() != 1:
		errors.append("NPC social director did not track active interaction")
	social._process(6.0)
	if social.active_interaction_count() != 0:
		errors.append("NPC social interaction did not complete")
	var relationship: Dictionary = social.relationship(&"social_test_a", &"social_test_b")
	if int(relationship.friendship) != 3 or int(relationship.trust) != 2:
		errors.append("NPC social interaction did not update pair relationship")
	if not life.has_memory(&"social_test_a", &"npc_social_test_b_conversation"):
		errors.append("NPC social interaction did not record participant memory")
	if social.start_interaction(&"social_test_a", &"social_test_b", &"conversation"):
		errors.append("NPC social cooldown did not prevent immediate repeat")
	if social.start_interaction(&"social_test_a", &"social_test_a", &"conversation"):
		errors.append("NPC social director allowed self-interaction")
	if not social.set_family_relation(&"social_test_a", &"social_test_b", &"siblings"):
		errors.append("NPC social director rejected valid family link")
	if social.family_relation(&"social_test_b", &"social_test_a") != &"siblings":
		errors.append("NPC family link was not symmetric")
	if social.set_family_relation(&"social_test_a", &"social_test_a", &"siblings"):
		errors.append("NPC social director allowed self-family link")
	var households := root.get_node("NPCHouseholdDirector")
	if not households.register_household(&"smoke_household", &"home_smoke"):
		errors.append("NPC household director rejected a valid household")
	if not households.add_member(&"smoke_household", &"social_test_a") or not households.add_member(&"smoke_household", &"social_test_b"):
		errors.append("NPC household director rejected valid household members")
	if households.add_member(&"smoke_household", &"social_test_a"):
		errors.append("NPC household director allowed duplicate membership")
	if households.household_of(&"social_test_b") != &"smoke_household" or households.members(&"smoke_household").size() != 2:
		errors.append("NPC household membership lookup failed")
	if households.home_destination(&"smoke_household") != &"home_smoke":
		errors.append("NPC household did not preserve shared home destination")
	if not households.set_routine(&"smoke_household", [
		{"start": 18.0, "end": 20.0, "activity": &"family_dinner", "destination": &"dining_room"},
		{"start": 20.0, "end": 6.0, "activity": &"resting"}
	]):
		errors.append("NPC household rejected a valid shared daily routine")
	var dinner_routine: Dictionary = households.routine_for(&"social_test_a", 19.0)
	if StringName(dinner_routine.get("activity", &"")) != &"family_dinner" or StringName(dinner_routine.get("destination", &"")) != &"dining_room":
		errors.append("NPC household did not resolve a shared family activity")
	if StringName(households.routine_for(&"social_test_b", 22.0).get("activity", &"")) != &"resting":
		errors.append("NPC household did not resolve an overnight shared routine")
	if households.set_routine(&"smoke_household", [{"start": 25.0, "end": 26.0, "activity": &"invalid"}]):
		errors.append("NPC household accepted an invalid routine time")
	if not households.set_home_destination(&"smoke_household", &"new_home_smoke") or households.home_destination(&"smoke_household") != &"new_home_smoke":
		errors.append("NPC household home destination could not be updated")
	if not households.remove_member(&"social_test_b") or households.household_of(&"social_test_b") != &"":
		errors.append("NPC household could not remove a member cleanly")
	households.remove_member(&"social_test_a")
	life.unregister_profile(&"social_test_a")
	life.unregister_profile(&"social_test_b")


func _test_npc_player_reactions(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var reactions := root.get_node("NPCReactionDirector")
	var npc_id := &"reaction_smoke_npc"
	var profile := {
		"id": npc_id,
		"role": &"resident",
		"schedule": [{"start": 0.0, "end": 24.0, "activity": &"available"}],
		"personality": {"sociability": 100, "empathy": 100, "patience": 50}
	}
	if not life.register_profile(profile):
		errors.append("Could not register NPC player-reaction profile")
		return
	var clock := root.get_node("WorldClock")
	var original_day: int = clock.day
	var original_hour: float = clock.hour
	clock.process_mode = Node.PROCESS_MODE_DISABLED
	clock.day = 9001
	clock.hour = 4.0
	var greeting: Dictionary = reactions.react_to_player_action(npc_id, &"greet", {"source": &"smoke_test"})
	if StringName(greeting.get("response", &"")) != &"warm_greeting":
		errors.append("Sociable NPC did not produce a warm greeting")
	if int(life.relationship(npc_id).friendship) != 3:
		errors.append("Greeting did not apply personality-scaled friendship")
	var repeated: Dictionary = reactions.react_to_player_action(npc_id, &"greet")
	if not bool(repeated.get("repeat", false)) or int(life.relationship(npc_id).friendship) != 3:
		errors.append("Repeated player action was not safely deduplicated inside its cooldown")
	clock.hour = 6.1
	var later_greeting: Dictionary = reactions.react_to_player_action(npc_id, &"greet")
	if bool(later_greeting.get("repeat", true)) or int(life.relationship(npc_id).friendship) != 6:
		errors.append("NPC greeting did not become available after its two-hour cooldown")
	var promise_without_id: Dictionary = reactions.react_to_player_action(npc_id, &"keep_promise")
	if not promise_without_id.is_empty():
		errors.append("NPC promise reaction accepted an event without a unique event ID")
	var promise: Dictionary = reactions.react_to_player_action(npc_id, &"keep_promise", {"event_id": "mission_001"})
	var repeated_promise: Dictionary = reactions.react_to_player_action(npc_id, &"keep_promise", {"event_id": "mission_001"})
	if StringName(promise.get("response", &"")) != &"promise_kept" or not bool(repeated_promise.get("repeat", false)):
		errors.append("NPC promise memory was not scoped to its unique event ID")
	clock.day = original_day
	clock.hour = original_hour
	clock.process_mode = Node.PROCESS_MODE_INHERIT
	var helped: Dictionary = reactions.react_to_player_action(npc_id, &"help")
	if StringName(helped.get("response", &"")) != &"grateful" or int(life.relationship(npc_id).trust) != 8:
		errors.append("Helpful player action did not affect NPC trust")
	if reactions.react_to_player_action(npc_id, &"undefined_action").size() != 0:
		errors.append("NPC reaction service accepted an undefined player action")
	if reactions.react_to_player_action(&"unknown_npc", &"greet").size() != 0:
		errors.append("NPC reaction service accepted an unknown NPC")
	life.unregister_profile(npc_id)


func _test_npc_social_persistence(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var npc_id := &"social_persistence_smoke_npc"
	var memory_id := &"persistence_smoke_memory"
	var profile := {
		"id": npc_id,
		"role": &"resident",
		"schedule": [{"start": 0.0, "end": 24.0, "activity": &"available"}],
		"identity": {"display_name": "Persistence Test Resident"}
	}
	if not life.register_profile(profile):
		errors.append("Could not register NPC social persistence test profile")
		return
	life.adjust_relationship(npc_id, 7, 11)
	life.remember_event(npc_id, memory_id, {"event": "persistence_check", "value": 42})

	var restored := load("res://scripts/npc/npc_life_director.gd").new() as Node
	restored.name = "SocialPersistenceRestoreTest"
	root.add_child(restored)
	if not restored.call("register_profile", profile):
		errors.append("Restored NPC life director rejected persistence test profile")
	else:
		var saved_relationship: Dictionary = restored.call("relationship", npc_id)
		var saved_memory: Dictionary = restored.call("memory", npc_id, memory_id)
		if int(saved_relationship.get("trust", 0)) != 7 or int(saved_relationship.get("friendship", 0)) != 11:
			errors.append("NPC trust/friendship did not survive a director reload")
		if String(saved_memory.get("event", "")) != "persistence_check" or int(saved_memory.get("value", 0)) != 42:
			errors.append("NPC remembered event did not survive a director reload")
	restored.queue_free()
	life.unregister_profile(npc_id)


func _test_npc_interaction_target(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var npc_id := &"interaction_target_smoke_npc"
	if not life.register_profile({
		"id": npc_id,
		"role": &"resident",
		"schedule": [{"start": 0.0, "end": 24.0, "activity": &"available"}],
		"personality": {"sociability": 75}
	}):
		errors.append("Could not register NPC interaction target test profile")
		return
	var target := Area3D.new()
	target.set_script(load("res://scripts/npc/npc_interaction_target.gd"))
	target.set("npc_id", npc_id)
	root.add_child(target)
	await process_frame
	if String(target.call("get_interaction_label")) != "Talk":
		errors.append("NPC interaction target did not expose its talk label")
	var actor := Node3D.new()
	root.add_child(actor)
	if not bool(target.call("interact", actor)):
		errors.append("NPC interaction target did not invoke player reaction")
	var clock := root.get_node("WorldClock")
	var greeting_memory := StringName("player_action_greet_day_%d_period_%d" % [clock.day, int(floor(float(clock.hour) / 2.0))])
	if not life.has_memory(npc_id, greeting_memory):
		errors.append("NPC interaction target did not record the greeting")
	target.queue_free()
	actor.queue_free()
	await process_frame
	life.unregister_profile(npc_id)

func _test_npc_employment(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var work := root.get_node("NPCWorkDirector")
	var npc_id := &"employment_smoke_npc"
	var job_id := &"employment_smoke_job"
	if not life.register_profile({"id": npc_id, "role": &"resident", "schedule": [{"start": 9.0, "end": 17.0, "activity": &"working"}]}):
		errors.append("Could not register NPC employment test profile")
		return
	if not work.register_job(job_id, &"shopkeeper", &"district_shop", 1):
		errors.append("NPC work director rejected a valid job")
	if not work.assign_job(npc_id, job_id):
		errors.append("NPC work director could not assign a registered resident")
	if work.assign_job(npc_id, job_id):
		errors.append("NPC work director allowed duplicate employment")
	if work.workplace_for(npc_id) != &"district_shop" or work.occupation_for(npc_id) != &"shopkeeper":
		errors.append("NPC employment did not resolve occupation and workplace")
	if work.employee_count(job_id) != 1:
		errors.append("NPC employment did not track job capacity")
	if not work.unassign_job(npc_id) or work.workplace_for(npc_id) != &"":
		errors.append("NPC employment could not release a job cleanly")
	life.unregister_profile(npc_id)

func _test_npc_personality(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var npc_id := &"personality_smoke_npc"
	var profile := {"id": npc_id, "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}], "personality": {"sociability": 80, "empathy": -20, "diligence": 45, "courage": 10, "curiosity": 65, "patience": -5}}
	if not life.register_profile(profile):
		errors.append("NPC life director rejected valid authored personality traits")
		return
	if life.personality_trait(npc_id, &"sociability") != 80 or life.personality_trait(npc_id, &"empathy") != -20:
		errors.append("NPC personality traits were not preserved")
	if life.personality_trait(npc_id, &"diligence") != 45:
		errors.append("NPC personality trait lookup failed")
	life.unregister_profile(npc_id)
	if life.register_profile({"id": &"invalid_personality_npc", "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}], "personality": {"sociability": 101}}):
		errors.append("NPC personality accepted a trait outside its -100 to 100 range")
	if life.register_profile({"id": &"unknown_trait_npc", "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}], "personality": {"telepathy": 50}}):
		errors.append("NPC personality accepted an undefined trait")

func _test_npc_identity(errors: Array[String]) -> void:
	var life := root.get_node("NPCLifeDirector")
	var npc_id := &"identity_smoke_npc"
	var profile := {
		"id": npc_id,
		"role": &"resident",
		"schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}],
		"identity": {"display_name": "Ada Okafor", "background_id": "market_vendor_family", "dialogue_id": "ada_resident_intro"}
	}
	if not life.register_profile(profile):
		errors.append("NPC life director rejected valid authored identity metadata")
		return
	var identity: Dictionary = life.identity(npc_id)
	if life.display_name(npc_id) != "Ada Okafor" or String(identity.get("background_id", "")) != "market_vendor_family":
		errors.append("NPC identity metadata could not be retrieved")
	if life.register_profile({"id": &"invalid_visual_identity_npc", "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}], "identity": {"display_name": "Missing Asset", "visual_scene": "res://scenes/npcs/does_not_exist.tscn"}}):
		errors.append("NPC identity accepted a visual scene path that does not exist")
	life.unregister_profile(npc_id)
	if life.register_profile({"id": &"invalid_identity_npc", "role": &"resident", "schedule": [{"start": 0.0, "end": 24.0, "activity": &"idle"}], "identity": {"display_name": ""}}):
		errors.append("NPC identity accepted an empty display name")

func _test_npc_population_validation(errors: Array[String]) -> void:
	var population := root.get_node("NPCPopulationDirector")
	var missing: Dictionary = population.validate_definition({
		"id": &"missing_visual_npc",
		"scene_path": "res://scenes/npc/not_authored_yet.tscn",
		"profile": {"identity": {"display_name": "Missing Resident", "visual_scene": "res://scenes/npc/not_authored_yet.tscn"}}
	})
	if bool(missing.get("valid", true)) or String(missing.get("reason", "")) != "authored_scene_missing":
		errors.append("NPC population accepted a missing authored character scene")
	var unrigged: Dictionary = population.validate_definition({
		"id": &"unrigged_visual_npc",
		"scene_path": "res://assets/hero/good_and_evil_hero.glb",
		"profile": {"identity": {"display_name": "Unrigged Resident", "visual_scene": "res://assets/hero/good_and_evil_hero.glb"}}
	})
	if bool(unrigged.get("valid", true)) or String(unrigged.get("reason", "")) != "scene_root_must_be_npc_agent":
		errors.append("NPC population accepted a visual asset without the NPC agent root")
	if population.active_count() != 0:
		errors.append("NPC population director unexpectedly created residents without approved authored scenes")

func _test_world_map(errors: Array[String]) -> void:
	var canvas_script := load("res://scripts/world_map_canvas.gd") as Script
	var overlay_script := load("res://scripts/world_map.gd") as Script
	if canvas_script == null or overlay_script == null:
		errors.append("World map scripts could not be loaded")
		return
	var canvas := canvas_script.new() as Control
	if canvas == null:
		errors.append("World map canvas could not be instantiated")
		return
	var expected_position := Vector3(14.0, 0.0, -9.0)
	canvas.call("set_player_position", expected_position)
	if canvas.get("player_position") != expected_position:
		errors.append("World map canvas did not retain the live player position")
	var map_center := Vector2(100.0, 100.0)
	var player_marker: Vector2 = canvas.call("_world_to_map", map_center, 1.0, expected_position)
	if player_marker.distance_to(map_center) > 0.001:
		errors.append("World map did not keep the live player centred while navigating")
	canvas.call("set_church_landmark", Vector3(47.0, 1.0, -26.0), true)
	if not bool(canvas.get("has_church_landmark")):
		errors.append("World map did not accept a live landmark position")
	var church_position: Vector3 = canvas.get("church_position")
	var church_marker: Vector2 = canvas.call("_world_to_map", map_center, 1.0, church_position)
	if church_marker != map_center + Vector2(33.0, -17.0):
		errors.append("World map landmark projection did not use its supplied live position")
	canvas.call("set_church_landmark", Vector3.ZERO, false)
	if bool(canvas.get("has_church_landmark")):
		errors.append("World map displayed a landmark after its world node was unavailable")
	canvas.free()

	var landmark := Area3D.new()
	landmark.add_to_group("map_landmark")
	landmark.position = Vector3(47.0, 1.0, -26.0)
	root.add_child(landmark)
	var overlay := overlay_script.new() as CanvasLayer
	if overlay == null:
		errors.append("World map overlay could not be instantiated")
		landmark.queue_free()
		return
	root.add_child(overlay)
	await process_frame
	var overlay_canvas := overlay.get("_map_canvas") as Control
	if overlay_canvas == null or not bool(overlay_canvas.get("has_church_landmark")):
		errors.append("World map overlay did not discover the live world landmark group")
	overlay.call("_set_open", true)
	var panel := overlay.get("_panel") as Control
	if panel == null or not panel.visible:
		errors.append("World map overlay did not open its navigation panel")
	overlay.call("_set_open", false)
	if panel != null and panel.visible:
		errors.append("World map overlay did not close its navigation panel")
	overlay.queue_free()
	landmark.queue_free()
	await process_frame
