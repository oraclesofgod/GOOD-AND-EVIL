extends SceneTree

func _initialize() -> void:
    call_deferred("_run_scene_test")

func _inspect_model(node: Node, prefix: String, mesh_count: int) -> void:
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        mesh_count += 1
        print(prefix, " mesh=", mesh_instance.name, " pos=", mesh_instance.position, " rot=", mesh_instance.rotation_degrees, " scale=", mesh_instance.scale, " bounds=", mesh_instance.get_aabb())
    for child in node.get_children():
        _inspect_model(child, prefix, mesh_count)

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
    var valid := player is CharacterBody3D
    valid = valid and district != null
    valid = valid and player.get_node_or_null("CameraPivot/Camera3D") != null
    valid = valid and player.get_node_or_null("CollisionShape3D") != null
    valid = valid and game.get_node_or_null("MobileHUD") != null
    var facade_model_meshes := 0
    var facade_scene := load("res://assets/polyhaven/modular_urban_apartments_facade/modular_urban_apartments_facade_2k.gltf") as PackedScene
    if facade_scene != null:
        var facade_instance := facade_scene.instantiate()
        _inspect_model(facade_instance, "FACADE", facade_model_meshes)
        facade_instance.free()
    var solid_world_objects := 0
    var imported_lamp_models := game.get_tree().get_nodes_in_group("polyhaven_street_lamp").size()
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
    print("TEST solid_world_objects=", solid_world_objects, " imported_lamp_models=", imported_lamp_models, " pbr_material_surfaces=", pbr_material_surfaces, " loaded_pbr_texture_sets=", loaded_pbr_texture_sets)
    valid = valid and solid_world_objects >= 30
    valid = valid and imported_lamp_models >= 8
    valid = valid and pbr_material_surfaces >= 15
    valid = valid and loaded_pbr_texture_sets >= 15
    if not valid:
        push_error("Native scene is missing a required player, camera, district or HUD node")
        quit(1)
        return
    print("GOOD AND EVIL | native scene, player, camera, collisions, HUD, CC0 models and PBR surfaces: PASS")
    quit(0)
