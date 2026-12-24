extends Node
class_name NPCEnvironmentReactionRuntime
## Converts shared environment state into reusable NPC decision-context tags.

@export var life_runtime_path: NodePath = ^"../LifeRuntime"
var _life: NPCLifeRuntime
var _environment: Node
var _base_context_tags := PackedStringArray()

func _ready() -> void:
	_life = get_node_or_null(life_runtime_path) as NPCLifeRuntime
	_environment = get_node_or_null("/root/EnvironmentState")
	if _life == null or _environment == null:
		return
	_base_context_tags = _life.context_tags.duplicate()
	_environment.connect("environment_changed", Callable(self, "_on_environment_changed"))
	call_deferred("_sync_environment")

func _exit_tree() -> void:
	if is_instance_valid(_environment) and _environment.is_connected("environment_changed", Callable(self, "_on_environment_changed")):
		_environment.disconnect("environment_changed", Callable(self, "_on_environment_changed"))

func _sync_environment() -> void:
	if is_instance_valid(_environment):
		_apply_environment_state(_environment.call("get_presentation_state"))

func _on_environment_changed(state: Dictionary) -> void:
	_apply_environment_state(state)

func _apply_environment_state(state: Dictionary) -> void:
	if not is_instance_valid(_life):
		return
	var tags := _base_context_tags.duplicate()
	var weather := str(state.get("weather_id", "clear"))
	var phase := str(state.get("day_phase", "morning"))
	if weather in ["clear", "cloudy", "rain", "storm", "fog"]:
		tags.append("weather_" + weather)
	if weather in ["rain", "storm"] and float(state.get("wetness", 0.0)) > 0.05:
		tags.append("weather_wet")
	if weather in ["rain", "storm"] and float(state.get("weather_intensity", 0.0)) >= 0.7:
		tags.append("weather_heavy")
	if phase in ["night", "dawn", "morning", "midday", "afternoon", "dusk", "evening"]:
		tags.append("time_" + phase)
	_life.set_context_tags(tags)
