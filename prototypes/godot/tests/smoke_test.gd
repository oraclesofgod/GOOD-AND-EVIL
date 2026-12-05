extends SceneTree

func _initialize() -> void:
    call_deferred("_run_scene_test")

func _run_scene_test() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    assert(packed != null, "Main scene must load")
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    var player := game.get_node_or_null("Player")
    var district := game.get_node_or_null("LivingDistrict")
    assert(player is CharacterBody3D, "Player must be a CharacterBody3D")
    assert(district != null, "District builder must be present")
    assert(player.get_node_or_null("CameraPivot/Camera3D") != null, "Third-person camera must exist")
    assert(game.get_node_or_null("MobileHUD") != null, "Mobile HUD must exist")
    print("GOOD AND EVIL | native scene, player, camera, district and HUD: PASS")
    quit(0)
