# Production Status Ledger

Last updated: 2026-12-14

## Achieved in the clean generation

- Dedicated branch: `production/godot-clean-rebuild`.
- Dedicated project root: `new-game/`.
- Minimal fresh Godot project configuration.
- Legacy dependency prohibition documented.
- Fresh `project.godot` and boot scene created inside `new-game/`.
- Fresh validation workflow added, scoped to `new-game/**` only (first execution still needs confirmation).
- Rendering strategy documented; Compatibility, Mobile and Forward+ remain candidates pending device evidence.
- Architecture defined for game runtime, Android shell, content delivery, update service and build/release pipeline.
- App updates separated from downloadable game-content updates.
- Quality gates and evidence requirements documented.

## Preserved but not imported

- Earlier Godot prototype and its assets.
- Unreal exploration and its notes.
- Earlier CI/rendering experiments.

These are historical references only. No previous hero, district, scene, material, script, resource UID, plugin or build artifact is approved for reuse in this generation.

## Not yet built

- Fresh CI workflow scoped exclusively to `new-game/`.
- Verified Godot 4.4.1 import and startup from the new project root.
- Renderer comparison: Compatibility vs Mobile on Android; Forward+ on supported desktop.
- New original hero design, model, rig, materials and animation set.
- New environment blockout and final art pipeline.
- Character controller, camera, input abstraction and interaction system.
- Narrative/mission framework and save schema.
- Native Android app shell and update handoff.
- Signed app-release manifest and secure content manifest.
- Content download, verification, staging, activation and rollback.
- Reproducible Android/Windows builds.
- Device profiling and release acceptance.

## Immediate sequence

1. Validate that the clean project imports and launches with no legacy paths.
2. Add CI that runs only from `new-game/project.godot`.
3. Decide renderer profile from a documented device test—not assumption.
4. Lock art direction and character/environment acceptance criteria.
5. Build a fresh character and one compact environment vertical slice.
6. Implement app/content update architecture after package identity and distribution route are established.
