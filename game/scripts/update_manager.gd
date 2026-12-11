extends Node
class_name GoodAndEvilUpdateOrchestrator

## Single public update coordinator. App and content transports are private services;
## checks are serialized and all player-facing state is emitted from this node.
signal state_changed(state: String, details: Dictionary)
signal update_error(message: String)
signal update_current()

enum State { IDLE, CHECKING_APP, CHECKING_CONTENT, APP_AVAILABLE, CONTENT_AVAILABLE, DOWNLOADING_APP, INSTALL_READY, DOWNLOADING_CONTENT, COMPLETE, FAILED }
var state: State = State.IDLE
var app_details: Dictionary = {}
var content_details: Dictionary = {}
var _queued_content_check := false
var _content_pack_manifest: Dictionary = {}
var _app_error_message := ""

func _ready() -> void:
	AppUpdateService.manifest_loaded.connect(_on_manifest_loaded)
	AppUpdateService.update_available.connect(_on_app_available)
	AppUpdateService.install_ready.connect(_on_app_install_ready)
	AppUpdateService.update_current.connect(_on_app_current)
	AppUpdateService.update_error.connect(_on_app_error)
	AppUpdateService.download_progress.connect(_on_app_progress)
	ResourceUpdateManager.content_update_available.connect(_on_content_available)
	ResourceUpdateManager.content_update_error.connect(_on_content_error)
	ResourceUpdateManager.content_update_installed.connect(_on_content_installed)
	ResourceUpdateManager.content_update_current.connect(_on_content_current)
	ResourceUpdateManager.content_download_progress.connect(_on_content_progress)

func check_all_updates() -> void:
	if state in [State.CHECKING_APP, State.CHECKING_CONTENT, State.DOWNLOADING_APP, State.DOWNLOADING_CONTENT]:
		return
	app_details.clear()
	content_details.clear()
	_app_error_message = ""
	_queued_content_check = true
	_set_state(State.CHECKING_APP, {"message": "Checking game version…"})
	AppUpdateService.check_for_updates()

func _on_manifest_loaded(manifest: Dictionary) -> void:
	var packs: Variant = manifest.get("content_packs", [])
	_content_pack_manifest = {}
	if packs is Array and not packs.is_empty() and packs[0] is Dictionary:
		_content_pack_manifest = packs[0].duplicate(true)

func _on_app_install_ready(details: Dictionary) -> void:
	_set_state(State.INSTALL_READY, details)

func _on_app_available(details: Dictionary) -> void:
	app_details = details
	_queued_content_check = false
	_set_state(State.APP_AVAILABLE, details)

func _on_app_current() -> void:
	if _queued_content_check:
		_check_content_channel()
	else:
		_set_state(State.IDLE, {})
		update_current.emit()

func _on_app_error(message: String) -> void:
	if _queued_content_check:
		_app_error_message = message
		_set_state(State.CHECKING_CONTENT, {"message": "App check unavailable. Checking content…"})
		_check_content_channel()
	else:
		_fail(message)

func _check_content_channel() -> void:
	_queued_content_check = false
	_set_state(State.CHECKING_CONTENT, {"message": "Checking world content…"})
	ResourceUpdateManager.check_for_patch(_content_pack_manifest)

func _on_content_available(details: Dictionary) -> void:
	content_details = details
	_set_state(State.CONTENT_AVAILABLE, details)

func _on_content_error(message: String) -> void:
	_fail(message)

func _on_content_current() -> void:
	if app_details.is_empty():
		if not _app_error_message.is_empty():
			_fail("The world content is current, but the app update check failed: " + _app_error_message)
			return
		_set_state(State.IDLE, {})
		update_current.emit()
	else:
		_set_state(State.APP_AVAILABLE, app_details)

func download_app() -> void:
	if state != State.APP_AVAILABLE:
		return
	_set_state(State.DOWNLOADING_APP, app_details)
	AppUpdateService.download_app_update()

func install_ready_app() -> void:
	AppUpdateService.retry_install()

func download_content() -> void:
	if state != State.CONTENT_AVAILABLE:
		return
	_set_state(State.DOWNLOADING_CONTENT, content_details)
	ResourceUpdateManager.download_content_update()

func _on_app_progress(downloaded: int, total: int) -> void:
	state_changed.emit("downloading_app", {"downloaded": downloaded, "total": total})

func _on_content_progress(downloaded: int, total: int) -> void:
	state_changed.emit("downloading_content", {"downloaded": downloaded, "total": total})

func _on_content_installed(version: int) -> void:
	_set_state(State.COMPLETE, {"channel": "content", "version": version, "restart_required": true})

func _fail(message: String) -> void:
	_set_state(State.FAILED, {"message": message})
	update_error.emit(message)

func _set_state(next: State, details: Dictionary) -> void:
	state = next
	var labels := ["idle", "checking_app", "checking_content", "app_available", "content_available", "downloading_app", "install_ready", "downloading_content", "complete", "failed"]
	state_changed.emit(labels[int(state)], details)
