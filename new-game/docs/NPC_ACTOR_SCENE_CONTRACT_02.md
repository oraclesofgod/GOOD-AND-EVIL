# Reusable NPC dialogue actor scene — 2026-12-22

The NPC dialogue actor now has a reusable Godot scene contract rather than only a script class.

- Root: `CharacterBody3D` with the validated `NPCDialogueActor` interaction script.
- Collision: capsule body for the player's existing camera interaction ray.
- `VisualRoot`: attachment point for a reviewed, authored character scene; intentionally contains no mesh placeholder.
- `NavigationAgent3D`: navigation integration point for a later validated pedestrian/resident brain. No movement AI or baked navigation is claimed by this scene.
- The scene's runtime test instantiates the actual PackedScene, checks collision/navigation attachment points and rejects fake mesh placeholders before testing the dialogue flow.

This makes the conversation layer attachable to future reviewed NPC art without duplicating interaction logic. It does not yet constitute a populated pedestrian ecosystem.
