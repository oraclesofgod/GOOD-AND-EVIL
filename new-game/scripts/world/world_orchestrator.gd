extends Node3D
class_name WorldOrchestrator
## Runtime composition root for one loaded world region.
## Engines own their domains; this node connects presentation and world-scoped services.
## It never invents actor assets or activates an unapproved scene catalog.

signal world_runtime_ready(status: Dictionary)
signal world_runtime_warning(service_id: StringName, message: String)

@export var world_actors_path: NodePath = ^"WorldActors"
@export var key_light_path: NodePath = ^"../DirectionalLight3D"
@export var enable_environment_presentation := true

var _world_actors: Node3D
var _key_light: DirectionalLight3D
var _services: Dictionary = {}
var _runtime_ready := false
var _base_light_energy := 1.0

func _ready() -> void:
	_world_actors = get_node_or_null(world_actors_path) as Node3D
	_key_light = get_node_or_null(key_light_path) as DirectionalLight3D
	if _key_light != null:
		_base_light_energy = _key_light.light_energy
	_bind_service(&"time", "/root/TimeEngine", [&"time_advanced", &"phase_changed"])
	_bind_service(&"environment", "/root/EnvironmentState", [&"environment_changed", &"weather_changed"])
	_bind_service(&"events", "/root/WorldEvents", [&"event_scheduled", &"event_fired"])
	_bind_service(&"entities", "/root/EntityRegistryService", [&"entity_registered", &"entity_unregistered"])
	_bind_service(&"population", "/root/PopulationService", [&"member_registered", &"member_unregistered", &"offspring_ready"])
	_bind_service(&"households", "/root/HouseholdService", [])
	_bind_service(&"relationships", "/root/RelationshipService", [])
	if enable_environment_presentation:
		_apply_environment_state()
	_runtime_ready = _has_required_services()
	var status := get_runtime_status()
	if not _runtime_ready:
		world_runtime_warning.emit(&"world_orchestrator", "One or more required world services are unavailable; this region remains in a safe, non-populated state.")
	world_runtime_ready.emit(status)

func _exit_tree() -> void:
	var environment: Node = _services.get(&"environment")
	if environment != null and is_instance_valid(environment):
		var callback := Callable(self, "_on_environment_changed")
		if environment.is_connected("environment_changed", callback):
			environment.disconnect("environment_changed", callback)

func get_runtime_status() -> Dictionary:
	var service_status := {}
	for service_id in _services:
		service_status[String(service_id)] = is_instance_valid(_services[service_id])
	return {
		"ready": _runtime_ready,
		"services": service_status,
		"world_actor_root_available": is_instance_valid(_world_actors),
		"approved_actor_catalog_required_before_population": true,
		"active_entity_count": _active_entity_count(),
		"population_engine_present": service_status.get("population", false)
	}

func get_world_actor_root() -> Node3D:
	return _world_actors

func _bind_service(service_id: StringName, path: NodePath, required_signals: Array) -> void:
	var service := get_node_or_null(path)
	if service == null:
		world_runtime_warning.emit(service_id, "Required autoload is missing: %s" % path)
		return
	_services[service_id] = service
	for signal_id in required_signals:
		if not service.has_signal(signal_id):
			world_runtime_warning.emit(service_id, "Expected signal is missing: %s" % signal_id)
			continue
		if service_id == &"environment" and signal_id == &"environment_changed":
			var callback := Callable(self, "_on_environment_changed")
			if not service.is_connected(signal_id, callback):
				service.connect(signal_id, callback)

func _has_required_services() -> bool:
	for service_id in [&"time", &"environment", &"events", &"entities", &"population"]:
		if not _services.has(service_id) or not is_instance_valid(_services[service_id]):
			return false
	return is_instance_valid(_world_actors)

func _active_entity_count() -> int:
	var registry: Node = _services.get(&"entities")
	return int(registry.call("get_entity_count")) if registry != null else 0

func _apply_environment_state() -> void:
	var environment: Node = _services.get(&"environment")
	if environment == null or not is_instance_valid(environment) or _key_light == null:
		return
	var state: Dictionary = environment.call("get_presentation_state")
	_on_environment_changed(state)

func _on_environment_changed(state: Dictionary) -> void:
	if not enable_environment_presentation or _key_light == null:
		return
	var intensity := float(state.get("lighting_intensity", 1.0))
	if not is_finite(intensity):
		return
	_key_light.light_energy = _base_light_energy * clampf(intensity, 0.05, 1.0)
