# GOOD AND EVIL — Clean Production Game

This directory is the new game project. It is deliberately separate from prototypes/.

## Rebuild boundary
- prototypes/threejs and prototypes/godot are historical reference/test material only.
- No prototype player controller, world builder, HUD, scene hierarchy or procedural blockout is imported.
- New gameplay is assembled from authored scenes and assets.
- No primitive capsule, generic stock hero, greybox city or procedural-box substitute may be presented as the target experience.

## Current implemented systems
- Independent Godot 4.4 project and composition root.
- Dedicated third-person CharacterBody3D controller with camera-relative walk/run/jump.
- Shoulder camera rig and explicit authored-asset VisualRoot.
- Touch movement joystick, camera-look surface, hold-to-run and jump controls.
- Asset manifest and production asset acceptance pipeline.
- Mission director with objective progression and completion/failure signals.
- World interaction targets with a camera raycast and contextual mobile/keyboard action.
- Persistent Depths, collectible records and checkpoint transforms.
- Runtime objective HUD displaying mission state and Depths.
- Automated headless import and gameplay-system smoke test.

## Remaining production blockers
- Final original rigged hero model, textures, LODs and animation set.
- Authored, coherent district environment and traffic/pedestrian content.
- Final art-directed presentation, authored mission content, audio and complete gameplay loop.
- Android device profiling and visual acceptance.

The project is not a completed game milestone until the hero and environment are integrated, tested in motion and validated on a representative Android device.