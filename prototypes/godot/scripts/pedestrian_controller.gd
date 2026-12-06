extends CharacterBody3D

const CHARACTER_SCENE := "res://assets/characters/player-casual-man.glb"

@export var walk_speed := 1.15
@export var patrol_min_z := -112.0
@export var patrol_max_z := 18.0

var travel_direction := 1.0
var animation_player: AnimationPlayer
var interaction_prompt := "TALK"
var interaction_count := 0

func _ready() -> void:
    name = "Pedestrian"
    add_to_group("ambient_pedestrian")
    add_to_group("interactable")
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

    var character_scene := load(CHARACTER_SCENE) as PackedScene
    if character_scene != null:
        var visual := character_scene.instantiate()
        visual.name = "CharacterVisual"
        visual.rotation_degrees.y = 180.0
        add_child(visual)
        animation_player = _find_animation_player(visual)
        if animation_player != null and animation_player.has_animation("Walk"):
            animation_player.play("Walk")

func _physics_process(delta: float) -> void:
    velocity.x = 0.0
    velocity.z = walk_speed * travel_direction
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()

    if global_position.z >= patrol_max_z:
        travel_direction = -1.0
    elif global_position.z <= patrol_min_z:
        travel_direction = 1.0
    if is_on_wall():
        travel_direction *= -1.0
    rotation.y = PI if travel_direction > 0.0 else 0.0

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func interact(_actor: Node) -> String:
    interaction_count += 1
    return "A passerby acknowledges your greeting."
