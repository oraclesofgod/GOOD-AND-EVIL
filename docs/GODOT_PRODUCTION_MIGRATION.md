# GOOD AND EVIL — Godot Production Migration

**Working branch:** `production/godot-production-migration`  
**Base:** `production/visual-foundation-reset`  
**Status:** migration audit started; no engine build or device test claimed

## 1. Scope

Move active implementation work to the existing clean Godot native project while preserving the game's approved vision and all valuable engine-independent foundations. This is not permission to lower the art target or to merge unverified work into `main`.

## 2. Repository findings at migration start

The active project is under `game/`, not at repository root. The branch named `production/godot-world-foundation` currently contains only a README and is not the recoverable runtime project; the usable Godot project is on the `production/visual-foundation-reset` lineage. This distinction prevents us from migrating an empty/documentation-only branch by mistake.

- `game/project.godot` currently identifies a Godot 4.4 project using the GL Compatibility renderer for desktop and mobile.
- `game/scenes/game_root.tscn` is the composition root. It loads authored hero, world, and presentation scenes.
- `game/scenes/hero.tscn` contains a CharacterBody3D, collision-only capsule, visual root, shoulder camera, spring arm, and camera.
- `game/scripts/hero_controller.gd` contains third-person movement, camera handling, interaction, social action, and vehicle-entry integration.
- `game/scripts/hero_visual.gd` loads rigged GLB models and maps locomotion/social animation clips. It deliberately does not create a visible fallback character.
- `game/scripts/mobile_controls.gd`, `mobile_joystick.gd`, and `mobile_camera_pad.gd` implement touch movement, camera look, and action controls.
- `game/scripts/mission_director.gd` and `save_service.gd` provide candidate mission progression and local story/progress persistence.
- `game/scripts/vehicle_controller.gd` provides a VehicleBody3D controller foundation, but no complete vehicle catalogue or validated playable vehicle experience is established.
- `game/scripts/world_runtime.gd` loads desktop/mobile district GLBs and creates collision/landmark logic.
- `game/scenes/world.tscn` references an authored environment resource.

The repository's reset acceptance document explicitly says the candidate is not visually accepted and describes earlier asset/import/CI failures. Binary GLB paths cannot be assessed through a text-only file fetch; their contents, provenance, import health, and actual visual quality must be verified in a Godot-capable build before acceptance. Resolve any discrepancy between the current binary assets and older reset notes during the asset audit.

## 3. Foundation migration map

### Retain as engine-independent requirements

- GOOD AND EVIL creative direction and Christian narrative standards.
- Visual quality target and no-placeholder acceptance rules.
- Android-first and Windows support requirements.
- Mobile, keyboard/mouse, and gamepad control specifications.
- Quest, mission, interaction, and progression design.
- Vehicle categories and control requirements.
- Offline-first play, local progression, and optional future cloud-sync architecture.
- Asset provenance, licensing, performance-tier, and release-quality requirements.
- Repository safety: preserve `main`, existing package identity, signing lineage, update manifests, and recovery branches.

### Reuse or adapt in Godot after tests

- Godot composition root and authored scene structure.
- Third-person controller and shoulder-camera rig.
- Touch joystick, camera-look area, and action controls.
- Mission director, interaction prompt, objective HUD, and local save service.
- Hero GLB loader and animation clip mapping.
- District GLB loader and collision/landmark integration.
- VehicleBody3D controller foundation.

These are candidate implementations, not certified finished systems.

### Port or reimplement from Unreal-specific work

- Unreal C++ character, Enhanced Input, UMG, GameMode/GameInstance, and plugin integration.
- Unreal-specific quest subsystem wrappers and actor classes.
- Unreal-specific vehicle/Chaos integration.
- Unreal build, packaging, and project configuration.
- Portable algorithms or C++ modules may be reused only after a dependency and licensing review; do not copy Unreal engine APIs into Godot.

The portable save-format design from the Unreal work should be compared with the current Godot ConfigFile save service before choosing a durable cross-version save format. Preserve player data and version migration as a first-class requirement.

## 4. Non-negotiable visual target

The first milestone remains a compact but convincing living district with:
- A fully modelled and rigged original protagonist, correct proportions, face, hair, clothing, materials, and natural locomotion.
- A coherent contemporary tropical/coastal neighbourhood with authored architecture, roads, pavements, vegetation, props, vehicles, and lighting.
- A close, readable third-person camera and polished mobile HUD.
- Meaningful interactions and a small narrative encounter.
- Stable Android performance and a Windows build.

No capsule, mannequin, primitive city, flat-colour frontage, or disconnected asset-pack collage may be presented as the final target.

## 5. Immediate execution order

1. Keep Unreal and all legacy/recovery branches untouched.
2. Verify the Godot version/tooling available to CI and pin the exact version; do not upgrade from 4.4 until the current project imports cleanly.
3. Audit every referenced scene, script, resource, GLB, texture, animation, and export preset for missing paths and licensing/provenance.
4. Correct the CI workflow so its import/smoke tests operate on the actual assets present in the branch and fail clearly on missing required assets.
5. Run headless editor import and project validation; capture logs and exact commit SHA.
6. Run gameplay smoke tests for character spawn, movement, camera, touch controls, interaction, mission progression, and save/load.
7. Build Android and Windows packages from the same revision.
8. Install and test the Android package on the target phone; record frame time, memory, load time, thermal behaviour, and input usability.
9. Produce genuine in-engine and running-build captures for visual review.
10. Only after the gates pass, approve the Godot production foundation and plan the next content milestone.

## 6. Explicitly out of scope until the first slice passes

- Full open-world expansion.
- Multiplayer and live services.
- Full vehicle fleet (cars, motorcycles, bicycles, aircraft, and watercraft).
- Large-scale pedestrian/traffic simulation.
- Monetisation, external account linking, and production Elohim's Bible integration.
- Any paid cloud workstation or service without a separately reviewed and approved cost/terms decision.

## 7. Automation result at migration start

The first GitHub Actions run (run ID `49165720084`) exposed a workflow command-path mistake before project import. The alias was corrected. The next run (run ID `49165813765`, commit `8c4e77f22cc0763ce83342dac1cbacc1edc081ca`) completed successfully: Godot `4.4.1.stable.official.49a5bc7b6` imported the project and completed a 120-frame headless main-scene startup. The import log nevertheless reports `Parameter \"t\" is null` from Godot's dummy headless rendering texture storage while importing each GLB. This did not fail the process, but it means texture/material appearance is not validated by this headless run; the GLB materials must be checked in a real renderer. The log also reports no ADB daemon on the runner, so this was not an Android device test.

An existing regression script at `game/tests/foundation_smoke_test.gd` was added to the CI workflow to exercise required scene/script loading, door state transitions, and persistent story-decision/flag behaviour. Its newly wired CI run is pending confirmation; do not report it as passed until its own job log confirms the `GOOD AND EVIL | candidate scene and script import: PASS` marker.

## 8. Status reporting rules

A repository commit is not a build. A successful static check is not a playable game. An asset file is not visual approval. A browser preview is not a native package. Report each gate only with logs, screenshots, package hashes, and device evidence that actually exist.
