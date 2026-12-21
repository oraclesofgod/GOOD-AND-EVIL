extends Node3D
class_name GoodAndEvilGameRoot

## Clean production entry point.
## Final hero, world, camera and HUD are loaded as authored scenes;
## no legacy prototype nodes or primitive fallback characters are instantiated.

const WORLD_MAP_SCRIPT := preload("res://scripts/world_map.gd")
@export var hero_scene: PackedScene
@export var world_scene: PackedScene = preload("res://scenes/world.tscn")
@export var presentation_scene: PackedScene

@onready var world_anchor: Marker3D = %WorldAnchor
@onready var hero_anchor: Marker3D = %HeroAnchor
@onready var presentation_anchor: Marker3D = %PresentationAnchor

func _ready() -> void:
	var director := GoodAndEvilMissionDirector.new()
	director.name = "MissionDirector"
	director.add_to_group("mission_director")
	add_child(director)

	if world_scene != null:
		if not LocationRegistry.register_location(&"golden_hour_district", world_scene, PackedStringArray(["realistic", "starter_district"])):
			push_warning("Starter district location was already registered or could not be registered.")
		var district := LocationRegistry.load_location(&"golden_hour_district", world_anchor)
		if district == null:
			push_error("Starter district could not be instantiated.")
	else:
		push_warning("Starter district scene is not assigned.")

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
	var world_map := WORLD_MAP_SCRIPT.new()
	world_map.name = "WorldMap"
	add_child(world_map)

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
