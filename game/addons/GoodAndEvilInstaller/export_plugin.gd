@tool
extends EditorPlugin

var export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
    export_plugin = AndroidExportPlugin.new()
    add_export_plugin(export_plugin)

func _exit_tree() -> void:
    remove_export_plugin(export_plugin)
    export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
    func _supports_platform(platform) -> bool:
        return platform is EditorExportPlatformAndroid

    func _get_android_libraries(_platform, debug: bool) -> PackedStringArray:
        if debug:
            return PackedStringArray(["GoodAndEvilInstaller/bin/debug/GoodAndEvilInstaller-debug.aar"])
        return PackedStringArray(["GoodAndEvilInstaller/bin/release/GoodAndEvilInstaller-release.aar"])

    func _get_android_dependencies(_platform, _debug: bool) -> PackedStringArray:
        return PackedStringArray(["androidx.core:core:1.15.0"])

    func _get_name() -> String:
        return "GoodAndEvilInstaller"
