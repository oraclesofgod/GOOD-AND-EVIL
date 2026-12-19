@tool
extends EditorPlugin

var _android_export_plugin: EditorExportPlugin

func _enter_tree() -> void:
	_android_export_plugin = GoodAndEvilUpdaterExportPlugin.new()
	add_export_plugin(_android_export_plugin)

func _exit_tree() -> void:
	if _android_export_plugin != null:
		remove_export_plugin(_android_export_plugin)
		_android_export_plugin = null

class GoodAndEvilUpdaterExportPlugin extends EditorExportPlugin:
	func _get_name() -> String:
		return "GoodAndEvilUpdaterExportPlugin"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["res://addons/good_and_evil_updater/bin/goodandevilupdater-release.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["androidx.core:core:1.13.1"])

	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		return '<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />'
