extends Node
class_name PlatformRuntimeService
## Shared runtime facts and writable content locations.
## Native Android APIs must be accessed through a separately reviewed adapter;
## this service deliberately does not claim native permission/install support.

const CONTENT_ROOT := "user://content"
const CONTENT_STAGING := "user://content_staging"
const CONTENT_BACKUPS := "user://content_backups"
const CACHE_ROOT := "user://cache"

const ContentPackInstaller = preload("res://scripts/updates/content_pack_installer.gd")

func _ready() -> void:
	var errors := ensure_runtime_directories()
	errors.append_array(ContentPackInstaller.recover_all_pending_activations(CONTENT_ROOT, CONTENT_STAGING, CONTENT_BACKUPS))
	for error_message in errors:
		push_error(error_message)

func platform_id() -> String:
	match OS.get_name():
		"Android":
			return "android"
		"Windows":
			return "windows"
		"macOS":
			return "macos"
		"Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD":
			return "linux"
		"iOS":
			return "ios"
		_:
			return "unknown"

func is_mobile_platform() -> bool:
	return OS.has_feature("mobile") or platform_id() in ["android", "ios"]

func ensure_runtime_directories() -> PackedStringArray:
	var errors := PackedStringArray()
	for path in [CONTENT_ROOT, CONTENT_STAGING, CONTENT_BACKUPS, CACHE_ROOT]:
		var absolute_path := ProjectSettings.globalize_path(path)
		var error := DirAccess.make_dir_recursive_absolute(absolute_path)
		if error != OK and error != ERR_ALREADY_EXISTS:
			errors.append("Cannot create runtime directory %s (error %d)." % [path, error])
	return errors

func runtime_report() -> Dictionary:
	var version_info: Dictionary = Engine.get_version_info()
	return {
		"platform": platform_id(),
		"is_mobile": is_mobile_platform(),
		"godot_version": str(version_info.get("string", Engine.get_version_info().get("major", 0))),
		"app_version": str(ProjectSettings.get_setting("application/config/version", "0.1.0")),
		"content_root": CONTENT_ROOT,
		"content_staging": CONTENT_STAGING,
		"content_backups": CONTENT_BACKUPS
	}
