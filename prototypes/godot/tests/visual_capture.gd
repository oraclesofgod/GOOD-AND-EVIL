extends SceneTree

func _initialize() -> void:
    call_deferred("_capture_native_scene")

func _capture_native_scene() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    if packed == null:
        push_error("Native visual capture could not load the main scene")
        quit(1)
        return
    var game := packed.instantiate()
    root.add_child(game)
    for frame in range(60):
        await process_frame
    var viewport_image := root.get_viewport().get_texture().get_image()
    if viewport_image == null or viewport_image.is_empty():
        push_error("Native visual capture returned an empty viewport")
        quit(1)
        return
    var output_dir := ProjectSettings.globalize_path("res://test-results")
    DirAccess.make_dir_recursive_absolute(output_dir)
    var output_path := output_dir.path_join("native-district.png")
    var save_result := viewport_image.save_png(output_path)
    if save_result != OK:
        push_error("Could not save native visual capture: %s" % save_result)
        quit(1)
        return
    print("GOOD AND EVIL | native Godot visual capture saved: ", output_path, " size=", viewport_image.get_size())
    quit(0)
