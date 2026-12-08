extends Node3D
class_name GoodAndEvilGameRoot

## Clean production entry point.
## Gameplay is not instantiated until the Android update gate grants access.

@export var hero_scene: PackedScene
@export var world_scene: PackedScene = preload("res://scenes/world.tscn")
@export var presentation_scene: PackedScene

@onready var world_anchor: Marker3D = %WorldAnchor
@onready var hero_anchor: Marker3D = %HeroAnchor
@onready var presentation_anchor: Marker3D = %PresentationAnchor

var _gameplay_started := false

func _ready() -> void:
	var update_checker := GoodAndEvilUpdateChecker.new()
	update_checker.name = "UpdateChecker"
	update_checker.access_granted.connect(_start_gameplay, CONNECT_ONE_SHOT)
	add_child(update_checker)

func _start_gameplay() -> void:
	if _gameplay_started:
		return
	_gameplay_started = true
	var director := GoodAndEvilMissionDirector.new()
	director.name = "MissionDirector"
	director.add_to_group("mission_director")
	add_child(director)
	_load_authored_scene(world_scene, world_anchor, "World")
	var hero := _load_authored_scene(hero_scene, hero_anchor, "Hero") as GoodAndEvilHeroController
	if hero != null and not GoodAndEvilSaveService.checkpoint().is_empty():
		hero.global_transform = GoodAndEvilSaveService.spawn_transform()
	_load_authored_scene(presentation_scene, presentation_anchor, "Presentation")
	var prompt := GoodAndEvilInteractionPrompt.new()
	prompt.name = "InteractionPrompt"
	add_child(prompt)
	var hud := GoodAndEvilObjectiveHUD.new()
	hud.name = "ObjectiveHUD"
	add_child(hud)
	if GoodAndEvilSaveService.checkpoint().is_empty():
		director.mission_completed.connect(_on_mission_completed)
		director.start_mission("FIRST LIGHT", "A new day begins in the district.", "Reach the church landmark", 1)

func _on_mission_completed(_title: String) -> void:
	GoodAndEvilSaveService.add_depths(25)

func _load_authored_scene(scene: PackedScene, anchor: Node3D, instance_name: String) -> Node:
	if scene == null:
		push_warning("%s scene is not assigned; production asset gate remains open." % instance_name)
		return null
	var instance := scene.instantiate()
	instance.name = instance_name
	anchor.add_child(instance)
	return instance
