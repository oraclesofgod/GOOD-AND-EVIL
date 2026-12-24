@tool
extends EditorPlugin

var android_export_plugin: EditorExportPlugin

func _enter_tree() -> void:
	android_export_plugin = AndroidUpdaterExportPlugin.new()
	add_export_plugin(android_export_plugin)

func _exit_tree() -> void:
	if android_export_plugin != null:
		remove_export_plugin(android_export_plugin)
		android_export_plugin = null

class AndroidUpdaterExportPlugin extends EditorExportPlugin:
	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		var variant := "debug" if debug else "release"
		var filename := "GoodAndEvilAndroidUpdater-%s.aar" % variant
		return PackedStringArray(["res://addons/GoodAndEvilAndroidUpdater/bin/%s/%s" % [variant, filename]])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["androidx.core:core:1.13.1"])

	func _get_name() -> String:
		return "GoodAndEvilAndroidUpdater"
