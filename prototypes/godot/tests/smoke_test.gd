extends SceneTree

func _initialize() -> void:
    call_deferred("_run_scene_test")

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func _inspect_character(node: Node) -> Dictionary:
    var result := {"meshes": 0, "skeletons": 0, "animations": 0}
    if node is MeshInstance3D:
        result.meshes += 1
    if node is Skeleton3D:
        result.skeletons += 1
    if node is AnimationPlayer:
        result.animations += node.get_animation_list().size()
    for child in node.get_children():
        var child_result := _inspect_character(child)
        result.meshes += child_result.meshes
        result.skeletons += child_result.skeletons
        result.animations += child_result.animations
    return result

func _run_scene_test() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    if packed == null:
        push_error("Main scene failed to load")
        quit(1)
        return
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    var player := game.get_node_or_null("Player")
    var district := game.get_node_or_null("LivingDistrict")
    print("TEST player=", player, " district=", district, " hud=", game.get_node_or_null("MobileHUD"))
    if player != null:
        print("TEST camera=", player.get_node_or_null("CameraPivot/Camera3D"), " collision=", player.get_node_or_null("CollisionShape3D"))
    var player_animation_player := _find_animation_player(player) if player != null else null
    var player_has_full_locomotion := player_animation_player != null and player_animation_player.has_animation("Idle") and player_animation_player.has_animation("Walk") and player_animation_player.has_animation("Run")
    print("TEST player_animation_tracks=", player_animation_player.get_animation_list() if player_animation_player != null else [])
    var valid := player is CharacterBody3D
    valid = valid and district != null
    valid = valid and player.get_node_or_null("CameraPivot/Camera3D") != null
    valid = valid and player.get_node_or_null("CollisionShape3D") != null
    valid = valid and player.get_node_or_null("CharacterVisual") != null
    valid = valid and player_has_full_locomotion
    valid = valid and game.get_node_or_null("MobileHUD") != null
    var character_scene := load("res://assets/characters/player-casual-man.glb") as PackedScene
    var character_meshes := 0
    var character_skeletons := 0
    var character_animations := 0
    if character_scene != null:
        var character_instance := character_scene.instantiate()
        var character_metrics := _inspect_character(character_instance)
        character_meshes = character_metrics.meshes
        character_skeletons = character_metrics.skeletons
        character_animations = character_metrics.animations
        print("CHARACTER meshes=", character_meshes, " skeletons=", character_skeletons, " animations=", character_animations)
        character_instance.free()
    var pedestrian_nodes := game.get_tree().get_nodes_in_group("ambient_pedestrian")
    var interactable_nodes := game.get_tree().get_nodes_in_group("interactable")
    var animated_pedestrians := 0
    for pedestrian in pedestrian_nodes:
        var pedestrian_animator := _find_animation_player(pedestrian)
        if pedestrian is CharacterBody3D and pedestrian_animator != null and pedestrian_animator.has_animation("Walk"):
            animated_pedestrians += 1
    var solid_world_objects := 0
    var imported_lamp_models := game.get_tree().get_nodes_in_group("polyhaven_street_lamp").size()
    var imported_facade_pieces := game.get_tree().get_nodes_in_group("polyhaven_facade_piece").size()
    var tree_foliage_clusters := game.get_tree().get_nodes_in_group("tree_foliage_cluster").size()
    var palm_trees := game.get_tree().get_nodes_in_group("palm_tree").size()
    var palm_leaflets := game.get_tree().get_nodes_in_group("palm_frond_leaflet").size()
    var district_vehicles := game.get_tree().get_nodes_in_group("district_vehicle").size()
    var vehicle_wheels := game.get_tree().get_nodes_in_group("district_vehicle_wheel").size()
    var vehicle_collisions := game.get_tree().get_nodes_in_group("district_vehicle_collision").size()
    var street_furniture := game.get_tree().get_nodes_in_group("district_street_furniture").size()
    var city_architecture_details := game.get_tree().get_nodes_in_group("city_architecture_detail").size()
    var residential_landscaping := game.get_tree().get_nodes_in_group("residential_landscaping").size()
    var crossing_markings := game.get_tree().get_nodes_in_group("pedestrian_crossing_marking").size()
    var crossing_signals := game.get_tree().get_nodes_in_group("pedestrian_crossing_signal").size()
    var crossing_bollards := game.get_tree().get_nodes_in_group("pedestrian_crossing_bollard").size()
    var pbr_surface_nodes := game.get_tree().get_nodes_in_group("polyhaven_pbr_surface")
    var pbr_material_surfaces := pbr_surface_nodes.size()
    var loaded_pbr_texture_sets := 0
    for surface in pbr_surface_nodes:
        var surface_material := surface.material_override as StandardMaterial3D
        if surface_material != null and surface_material.albedo_texture != null and surface_material.normal_texture != null and surface_material.roughness_texture != null:
            loaded_pbr_texture_sets += 1
    if district != null:
        for child in district.get_children():
            if child is StaticBody3D:
                solid_world_objects += 1
    print("TEST interactables=", interactable_nodes.size(), " solid_world_objects=", solid_world_objects, " imported_lamp_models=", imported_lamp_models, " facade_pieces=", imported_facade_pieces, " foliage_clusters=", tree_foliage_clusters, " palm_trees=", palm_trees, " palm_leaflets=", palm_leaflets, " vehicles=", district_vehicles, " vehicle_wheels=", vehicle_wheels, " vehicle_collisions=", vehicle_collisions, " street_furniture=", street_furniture, " city_architecture_details=", city_architecture_details, " residential_landscaping=", residential_landscaping, " crossing_markings=", crossing_markings, " crossing_signals=", crossing_signals, " crossing_bollards=", crossing_bollards, " pedestrians=", pedestrian_nodes.size(), " animated_pedestrians=", animated_pedestrians, " pbr_material_surfaces=", pbr_material_surfaces, " loaded_pbr_texture_sets=", loaded_pbr_texture_sets)
    valid = valid and solid_world_objects >= 30
    valid = valid and imported_lamp_models >= 8
    valid = valid and imported_facade_pieces >= 90
    valid = valid and tree_foliage_clusters >= 100
    valid = valid and palm_trees >= 6
    valid = valid and palm_leaflets >= 360
    valid = valid and district_vehicles == 6
    valid = valid and vehicle_wheels == 24
    valid = valid and vehicle_collisions == 6
    valid = valid and street_furniture >= 16
    valid = valid and city_architecture_details >= 500
    valid = valid and residential_landscaping >= 36
    valid = valid and crossing_markings >= 9
    valid = valid and crossing_signals == 2
    valid = valid and crossing_bollards == 4
    valid = valid and pedestrian_nodes.size() == 4
    valid = valid and animated_pedestrians == 4
    valid = valid and interactable_nodes.size() == 4
    for interactable in interactable_nodes:
        valid = valid and interactable.has_method("interact") and str(interactable.get("interaction_prompt")) == "TALK"
    var interaction_verified := false
    var behind_target_rejected := false
    if player != null and not interactable_nodes.is_empty():
        var target_npc = interactable_nodes[0]
        player.global_position = target_npc.global_position + Vector3(0.0, 0.0, 1.5)
        player.rotation.y = 0.0
        player.call("_update_interaction_target")
        var prompt_matches := str(player.get("interaction_prompt")) == "TALK"
        player.request_interact()
        interaction_verified = prompt_matches and int(target_npc.get("interaction_count")) == 1
        player.rotation.y = PI
        player.call("_update_interaction_target")
        behind_target_rejected = str(player.get("interaction_prompt")).is_empty()
    print("TEST proximity_prompt_and_interaction=", interaction_verified)
    print("TEST interaction_requires_facing=", behind_target_rejected)
    valid = valid and interaction_verified and behind_target_rejected
    valid = valid and character_scene != null
    valid = valid and character_meshes > 0
    valid = valid and pbr_material_surfaces >= 15
    valid = valid and loaded_pbr_texture_sets >= 15
    if not valid:
        push_error("Native scene is missing a required player, camera, district or HUD node")
        quit(1)
        return
    print("GOOD AND EVIL | native scene, rigged player, four animated pedestrians with proximity interaction, layered tree canopies, six structured coastal palms with 360 frond leaflets, six collision-backed vehicles with 24 wheels, sidewalk benches and litter bins, detailed residential frontages, landscaping, pedestrian crossing infrastructure, camera, collisions, HUD, CC0 architecture and PBR: PASS")
    quit(0)
