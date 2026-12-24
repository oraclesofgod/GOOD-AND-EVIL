extends RefCounted
class_name UpdateBuildConfig
## One source of truth for application/content update identity.
## Exported production builds must include the custom feature "production".
## The publisher public key is supplied as a reviewed PEM file at release-build time.

const DEVELOPMENT_PACKAGE_ID := "com.elohims.goodandevil.dev"
const PRODUCTION_PACKAGE_ID := "com.elohims.goodandevil"
const DEVELOPMENT_CHANNEL := "development"
const PRODUCTION_CHANNEL := "stable"
const PRODUCTION_APP_MANIFEST_URL := "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/latest/download/app-update-manifest.json"
const PRODUCTION_CONTENT_MANIFEST_URL := "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/latest/download/content-update-manifest.json"
const PUBLISHER_PUBLIC_KEY_PATH := "res://updates/publisher_public.pem"

static func is_production_build() -> bool:
	return OS.has_feature("production")

static func package_id() -> String:
	return PRODUCTION_PACKAGE_ID if is_production_build() else DEVELOPMENT_PACKAGE_ID

static func channel() -> String:
	return PRODUCTION_CHANNEL if is_production_build() else DEVELOPMENT_CHANNEL

static func app_manifest_url() -> String:
	return PRODUCTION_APP_MANIFEST_URL if is_production_build() else ""

static func content_manifest_url() -> String:
	return PRODUCTION_CONTENT_MANIFEST_URL if is_production_build() else ""

static func publisher_public_key() -> String:
	if not FileAccess.file_exists(PUBLISHER_PUBLIC_KEY_PATH):
		return ""
	var file := FileAccess.open(PUBLISHER_PUBLIC_KEY_PATH, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()

static func configure_app_updater(coordinator: Node) -> void:
	coordinator.set("expected_package_id", package_id())
	coordinator.set("expected_channel", channel())
	coordinator.set("manifest_url", app_manifest_url())
	coordinator.set("publisher_public_key_pem", publisher_public_key())

static func configure_content_updater(coordinator: Node) -> void:
	coordinator.set("expected_channel", channel())
	coordinator.set("publisher_public_key_pem", publisher_public_key())
