# Production Status Ledger

Last updated: 2026-12-14

## Achieved in the clean generation

- Dedicated branch: `production/godot-clean-rebuild`.
- Dedicated project root: `new-game/`; old project assets are not dependencies or approved sources.
- Fresh Godot 4.4.1 project configuration and boot scene.
- Platform renderer profiles configured: Forward+ for desktop; Mobile renderer for Android. This is configured direction, not yet device-approved.
- Legacy dependency prohibition documented.
- Fresh validation workflow scoped exclusively to `new-game/**`.
- Architecture defined for game runtime, character creation, Android shell, content delivery, update service and build/release pipeline.
- Character creation specification established: modular body/face/hair/clothing options, saved appearance profile, creator preview and compatibility/deformation gates.
- Core story expressions remain part of the base game; advanced facial customisation/synchronisation may be optional premium content, never required to understand the story.
- App updates separated from downloadable game-content updates.
- Quality gates and evidence requirements documented.

## CI status — do not overstate

- The first workflow execution failed before project import because the downloaded Godot executable was not added to PATH correctly.
- The workflow path handling has been corrected, including persistence to later steps.
- The clean project import and boot both passed on Godot 4.4.1 in run `49206373217` (commit `3f1e60d`). This verifies the fresh project shell, not a playable game or visual quality.
- A character appearance resource and validation test have now been added; the new CI run including that test is pending.

## Preserved but not imported

- Earlier Godot prototype and its assets.
- Unreal exploration and its notes.
- Earlier CI/rendering experiments.

These are historical references only. No previous hero, district, scene, material, script, resource UID, plugin or build artifact is approved for reuse in this generation.

## Not yet built

- Verified Godot 4.4.1 import and startup from the new project root (passed once; rerun with character test pending).
- Android renderer benchmark on representative real devices; desktop Forward+ benchmark.
- Original customisable hero mesh, rig, materials, modular parts and animation set.
- Character creator UI, appearance profile save/load implementation and modular asset assembly.
- New environment blockout and final art pipeline.
- Character controller, camera, input abstraction and interaction system.
- Narrative/mission framework and save implementation.
- Native Android app shell and update handoff.
- Signed app-release manifest and secure content manifest.
- Content download, verification, staging, activation and rollback.
- Reproducible Android/Windows builds.
- Device profiling and release acceptance.

## Immediate sequence

1. Pass clean-project CI import and startup.
2. Produce the first fresh visual benchmark using new-generation assets only.
3. Validate Mobile renderer on Android and Forward+ on desktop.
4. Build the original modular character and character-creator preview.
5. Build one compact, visually coherent environment vertical slice.
6. Implement app/content update architecture after package identity and distribution route are established.
