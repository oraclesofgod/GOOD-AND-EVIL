extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if UpdateBuildConfig.is_production_build():
		push_error("Editor test unexpectedly has the production custom feature enabled.")
		quit(1)
		return
	if UpdateBuildConfig.package_id() != "com.elohims.goodandevil.dev":
		push_error("Development build package identity is incorrect.")
		quit(1)
		return
	if UpdateBuildConfig.channel() != "development":
		push_error("Development build channel is incorrect.")
		quit(1)
		return
	if UpdateBuildConfig.app_manifest_url() != "":
		push_error("Development build must not poll the production release manifest.")
		quit(1)
		return
	if UpdateBuildConfig.PRODUCTION_PACKAGE_ID != "com.elohims.goodandevil":
		push_error("Production package identity constant is incorrect.")
		quit(1)
		return
	if UpdateBuildConfig.PRODUCTION_CHANNEL != "stable":
		push_error("Production channel constant is incorrect.")
		quit(1)
		return
	if UpdateBuildConfig.PRODUCTION_APP_MANIFEST_URL != "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/latest/download/app-update-manifest.json":
		push_error("Production app manifest endpoint is incorrect.")
		quit(1)
		return
	if UpdateBuildConfig.PRODUCTION_CONTENT_MANIFEST_URL != "https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/latest/download/content-update-manifest.json":
		push_error("Production content manifest endpoint is incorrect.")
		quit(1)
		return
	print("PASS: development and production updater identities are separated.")
	quit(0)
