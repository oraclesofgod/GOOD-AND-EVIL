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
- Verified latest Godot run: [49234808163](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49234808163), commit `697f0b2`, passed fresh Godot 4.4.1 import, headless boot, appearance/catalog/assembler tests. The test command now exits non-zero on assertion failure.
- Latest Godot validation after the MPFB preflight setup: [49317064179](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49317064179), passed the clean Godot project validation.
- MPFB preflight: [49317100258](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49317100258), commit `d0fd75877f969dc652193bacdd85cc3a3db1b871`, completed successfully. It downloaded and integrity-checked the official 280,737,770-byte CC0 system archive; verified MPFB v2.0.18 manifest/API and the game-engine rig; discovered 20 clothes, 10 hair, 2 eye, 12 eyebrow, 4 eyelash and 23 skin assets.
- The MPFB preflight found no licence/readme entries inside the archive. This is not a licence failure, but provenance must be recorded against the official CC0 asset-pack and project licence statements before any asset is approved.
- A separate non-publishing character-candidate workflow now installs Blender 4.2.23 and MPFB 2.0.18 as an actual Blender extension, extracts the checksum-pinned CC0 pack into MPFB's installed data root, and runs a scripted adult-human generation/export attempt. Current run: [49323776484](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49323776484), commit `2c49fae`; it is still in progress at the Blender download step.
- First integration attempt [49323548411](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49323548411) downloaded Blender and the asset pack successfully but failed because MPFB was imported as a plain Python package rather than installed as a Blender extension. The workflow and generator were corrected to install/enable the extension before generation. No model was produced by that failed attempt.
- No generated GLB has yet passed validation. The candidate workflow is not a publishing or promotion workflow.
- Verified steps: pinned Godot 4.4.1 installation, import of `new-game/` only, headless boot of `new-game/` only, and character appearance/catalog/assembler tests.
- This verifies project import/startup and the appearance-data schema. It does not verify a playable character, visual quality, Android renderer compatibility or a release build.

## Preserved but not imported

- Earlier Godot prototype and its assets.
- Unreal exploration and its notes.
- Earlier CI/rendering experiments.

These are historical references only. No previous hero, district, scene, material, script, resource UID, plugin or build artifact is approved for reuse in this generation.

## Not yet built or verified

- Original custom hero mesh, rig, materials, modular body/face/hair/clothing assets and animation set.
- MPFB 2.0.18 is pinned for controlled CC0 asset-pipeline evaluation. The official asset archive and required API entry points passed preflight. The pinned `AssetService` does not provide the previously assumed `install_asset_pack_zip` method, so the generation workflow must extract the pack into the configured data root and verify asset discovery. No MPFB export has yet been generated, imported or approved. See [3D Character Source and Build Pipeline](CHARACTER_SOURCE_AND_BUILD_PIPELINE.md).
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

1. Complete the active Blender/MPFB candidate build and fix any integration errors from its logs.
2. Reconcile the actual exported mesh/face-morph hierarchy with the current modular asset catalog and assembler.
3. Validate Godot GLB import, materials, skeleton, facial morphs and locomotion deformation; capture a tagged actual render.
4. Only then promote the character asset and build the live creator preview around it.
5. Benchmark Mobile on Android and Forward+ on desktop with the same art target.
6. Build one compact, visually coherent environment vertical slice.
