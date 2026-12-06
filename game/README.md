# GOOD AND EVIL — Clean Production Game

This directory is the new game project. It is deliberately separate from prototypes/.

## Rebuild boundary
- `prototypes/threejs` and `prototypes/godot` are historical reference/test material only.
- No prototype player controller, world builder, HUD, scene hierarchy or procedural blockout is imported.
- New gameplay is assembled from authored scenes and production assets.
- No primitive capsule, generic stock hero, greybox city or procedural-box substitute may be presented as the target experience.

## Current implemented systems
- Independent Godot 4.4 project and composition root.
- Dedicated third-person controller, shoulder camera, movement and mobile touch controls.
- Mission director, objective progression, world interaction and collectible rewards.
- Persistent Depths, collectible records and checkpoint transforms.
- Runtime objective HUD and contextual interaction prompt.
- CI smoke tests for project import, mobile controls and mission progression.
- Repeatable character asset build: high-detail desktop GLB and low-detail mobile GLB from a version-pinned generator pipeline.

## Visual production
- Hero source configuration is stored in `assets/hero/good_and_evil_hero.ara-character.json`.
- Desktop and mobile rigged hero GLBs are generated and committed by CI, with idle, walk, run and jump clips.
- The golden-hour district is generated as a textured GLB with residences, compound frontages, road markings, wet-surface detail, palms, trees, street furniture, parked vehicles, church landmark and distant skyline.
- Runtime collision includes the street surface and building footprints so the protagonist can move through the district without falling through the scene.
- A reduced-detail district GLB is built for mobile, with a dedicated runtime collision layout.
- GitHub Actions generates rigged, animated GLB variants and commits the outputs to this rebuild branch.
- The white back-cross emblem is attached to the upper-spine bone at runtime.
- The generator's available top garment is a dark techwear jacket, not the final custom hoodie. The custom hoodie garment remains an explicit visual acceptance item.

## Remaining production blockers
- Final custom hoodie garment and close visual review of the protagonist.
- Final visual review of the generated district, additional pedestrian/traffic behaviour and mobile performance tuning.
- Final art-directed presentation, authored mission content, audio and complete gameplay loop.
- Android device profiling and visual acceptance.

The project is not a completed game milestone until the hero and environment are integrated, tested in motion and validated on a representative Android device.
