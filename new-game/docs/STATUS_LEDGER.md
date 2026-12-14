# Production Status Ledger

Last updated: 2026-12-14

## Achieved in the clean generation

- Dedicated branch: `production/godot-clean-rebuild`.
- Dedicated Godot project root: `new-game/`; old project assets are not dependencies or approved sources.
- Fresh Godot 4.4.1 project configuration and boot scene.
- Renderer profiles configured: Forward+ for desktop and Mobile for Android. This is the intended profile split, not proof of device compatibility or final visual quality.
- Legacy dependency prohibition documented.
- CI workflow scoped exclusively to `new-game/**`.
- Architecture defined for game runtime, character creation, Android shell, content delivery, update service and build/release pipeline.
- Character creation specification established: modular body/face/hair/clothing options, saved appearance profile, creator preview and compatibility/deformation gates.
- First interactive character-creator scene added as the development entry point: body-frame selection, stature slider, face presets, skin/hair swatches, hairstyle/outfit selection, randomise, and local appearance save/load.
- A live 2D proportion/colour study is wired to body frame, stature, face preset, skin, hair, and adjustable facial feature controls. It is explicitly diagnostic artwork, not the final 3D hero asset.
- Creator supports local appearance profile save/load; slider and selector state is restored from the saved profile.
- Character appearance data resource implemented with versioned body, stature, proportion, face-feature, skin, hair and outfit selections.
- Automated appearance-data validation covers valid defaults, invalid ranges, missing required selections and serialisable profile output.
- Core story expressions remain part of the base game; advanced facial customisation/synchronisation may be optional premium content, never required to understand the story.
- App updates are architecturally separated from downloadable game-content updates.

## Verified CI

- Latest fully verified baseline: [49208140138](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49208140138), commit `76e642b`, passed Godot 4.4.1 import, headless boot and appearance-data tests. Subsequent creator changes are being revalidated; see branch Actions for the latest run.
- Verified steps: pinned Godot 4.4.1 installation, import of `new-game/` only, headless boot of `new-game/` only, and character appearance data tests.
- This verifies project import/startup and the appearance-data schema. It does not verify a playable character, visual quality, Android renderer compatibility or a release build.

## Preserved but not imported

- Earlier Godot prototype and its assets.
- Unreal exploration and its notes.
- Earlier CI/rendering experiments.

These are historical references only. No previous hero, district, scene, material, script, resource UID, plugin or build artifact is approved for reuse in this generation.

## Not yet built or verified

- Original custom hero mesh, rig, materials, modular body/face/hair/clothing assets and animation set.
- Production 3D character preview, original hero mesh/rig, modular asset assembly and gameplay character integration.
- Android Mobile renderer benchmark on representative real devices; desktop Forward+ visual/performance benchmark.
- Fresh environment art pipeline and coherent environment vertical slice.
- Character controller, third-person camera, input abstraction and interaction system.
- Narrative/mission framework and production save system.
- Native Android application shell and in-app app-update handoff.
- Signed app-release manifest and secure content manifest.
- Content download, verification, staging, activation and rollback.
- Reproducible Android/Windows builds.
- Device profiling, thermal testing and release acceptance.

## Immediate sequence

1. Extend appearance data into a catalog-backed modular assembly contract.
2. Establish the original hero mesh/rig and validate deformation before exposing creator options.
3. Build the live creator preview using the actual production character assets.
4. Benchmark Mobile on Android and Forward+ on desktop with the same art target.
5. Build one compact, visually coherent environment vertical slice.
6. Implement app/content update systems after package identity and distribution route are established.
