extends SceneTree

func _initialize() -> void:
    call_deferred("_run_scene_test")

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
    var solid_world_objects := 0
    var imported_lamp_models := 0
    if district != null:
        for child in district.get_children():
            if child is StaticBody3D:
                solid_world_objects += 1
            if child.name.begins_with("PolyHaven Street Lamp"):
                imported_lamp_models += 1
    print("TEST solid_world_objects=", solid_world_objects, " imported_lamp_models=", imported_lamp_models)
    valid = valid and solid_world_objects >= 30
    valid = valid and imported_lamp_models >= 8
    if not valid:
        push_error("Native scene is missing a required player, camera, district or HUD node")
        quit(1)
        return
    print("GOOD AND EVIL | native scene, player, camera, collisions, HUD and imported CC0 street lamps: PASS")
    quit(0)
