# Production Status Ledger

Last updated: 2026-12-14

## Latest product decision

- Quality-first asset and content policy approved: no arbitrary small download-size cap may force weak final art. Larger high-quality assets and optional high-resolution packs are acceptable when they create real player-visible value. Runtime memory, loading, performance, battery and thermal limits remain measured engineering constraints, managed without silently downgrading source art. See [Asset Quality and Content Delivery Policy](ASSET_QUALITY_AND_DELIVERY_POLICY.md).
- The actual Godot project configuration already selects `forward_plus` as the desktop renderer and `mobile` as the mobile renderer. This split remains intentional; forcing Forward+ onto Android is not an approved cross-device strategy.

## Achieved in the clean generation

- Dedicated branch: `production/godot-clean-rebuild`.
- Dedicated Godot project root: `new-game/`; old project assets are not dependencies or approved sources.
- Fresh Godot 4.4.1 project configuration and boot scene.
- Renderer profiles configured: Forward+ for desktop and Mobile for Android. This is the intended profile split, not proof of device compatibility or final visual quality.
- Legacy dependency prohibition documented.
- CI workflow scoped exclusively to `new-game/**`.
- Architecture defined for game runtime, character creation, Android shell, content delivery, update service and build/release pipeline.
- Character creation specification now requires two distinct authored foundations (male and female), each with its own compatible asset family, body proportions, face options, rig/deformation review and clothing matrix. Shared rigs are permitted only after validation.
- Fitness/gym progression design contract added: gameplay attributes are stored separately from player-controlled appearance; foundation-specific physique morphs are bounded, gradual, reversible and clothing-tested. This is design documentation only; no gym or fitness gameplay is implemented.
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
- The non-publishing MPFB candidate workflow generated a male-only evaluation GLB and passed Godot 4.4.1 structural import validation in [49327305107](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49327305107), commit `18b3547b731733749e961e59b7c1eb5fc408426b`. The candidate reports 6 mesh instances, 6 materials, 1 skeleton, 53 bones and 2 morph channels. This proves one male candidate imported; it does not prove visual quality, locomotion, Android compatibility or female support. Candidate remains NOT_APPROVED.
- The generator and CI workflow have now been extended to build separate male and female evaluation candidates. Female selections use the pack's female African skin, female casual outfit, and a separate hairstyle. The female body macro is explicitly selected; this is still an unverified generation hypothesis until CI and visual review pass. A later dual-candidate attempt [49333058936](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49333058936) generated the male GLB (18.8 MB) but exited non-zero before the female candidate and before Godot import/render. The failure is in the Blender generation step after export; the workflow logs need diagnosis before another visual result can be claimed. No candidate is approved.
- The Godot diagnostic camera now enters the scene tree before `look_at()` is called, and the capture label is configured to show the full commit SHA. This correction is committed but awaits a fresh CI render.
- The first evaluation's single skeleton belongs only to the male test GLB. The architecture now explicitly requires a separately authored female foundation and separate evaluation. MPFB's available female-compatible material/clothing assets must be inspected before generating that candidate; no automatic reuse of the male outfit is allowed.
- First integration attempt [49323548411](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49323548411) downloaded Blender and the asset pack successfully but failed because MPFB was imported as a plain Python package rather than installed as a Blender extension. The workflow and generator were corrected to install/enable the extension before generation. No model was produced by that failed attempt.
- The candidate workflow is not a publishing or promotion workflow. The male GLB passed structural import validation but has not passed final visual/deformation review; the female candidate is not yet generated/validated.
- Verified steps: pinned Godot 4.4.1 installation, import of `new-game/` only, headless boot of `new-game/` only, and character appearance/catalog/assembler tests.
- This verifies project import/startup and the appearance-data schema. It does not verify a playable character, visual quality, Android renderer compatibility or a release build.

## Preserved but not imported

- Earlier Godot prototype and its assets.
- Unreal exploration and its notes.
- Earlier CI/rendering experiments.

These are historical references only. No previous hero, district, scene, material, script, resource UID, plugin or build artifact is approved for reuse in this generation.

## Not yet built or verified

- Production-quality male and female hero meshes, their rig(s), materials, modular body/face/hair/clothing assets and animation set.
- Actual gym location/interactions, workout progression, fitness attribute persistence and foundation-specific physique morph integration.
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

1. Complete the dual-candidate CI run and verify both exports, imports, materials and tagged full-body renders.
2. Compare both foundations' rigs, morphs, clothing compatibility and animation deformation; do not assume one skeleton fits both.
3. Reconcile the validated asset hierarchy with the character catalog/assembler and appearance profile.
4. Implement the 3D creator preview only after both foundations pass the asset gates.
5. Implement the gym loop, separate fitness attributes and optional gradual physique morph progression.
6. Benchmark Mobile on Android and Forward+ on desktop with the same art target.
7. Build one compact, visually coherent environment vertical slice.


## 2026-12-14 integrated-slice direction update

The previous immediate sequence above is superseded by this integrated-game sequence. The dual-candidate render work completed in run [49360486637](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49360486637), commit `3427d04e51f69bcbeb99a32602d6e5f41e5bfb11`. Both MPFB candidates imported and rendered for diagnostic review, but the visible detached head/hair assembly defect and low realism mean neither candidate is approved. These are Compatibility/Mesa software renders, not Android captures. Do not spend further effort merely reframing these candidates.

The production project currently contains a boot scene and character-creation scene, appearance/catalog/assembler scripts and character schema tests. The configured main scene is still the character creator. It does not yet contain an integrated player controller, third-person gameplay camera, world runtime, interaction loop, mission flow or production save service. The current CI evidence must not be described as proof of a playable game.

A new implementation contract is now recorded in [VERTICAL_SLICE_IMPLEMENTATION_PLAN.md](VERTICAL_SLICE_IMPLEMENTATION_PLAN.md). It defines module ownership, the intended runtime scene composition, shared semantic input actions for touch/keyboard/gamepad, world/interaction/mission/save boundaries and explicit integration, visual and device acceptance gates.

### Updated immediate sequence
1. Implement the runtime lifecycle and module boundaries in `new-game/` without importing legacy scenes/assets.
2. Implement and test the shared input map, player locomotion, third-person camera and collision behavior.
3. Add the district/world root, spawn/checkpoint contract and common interactable interface.
4. Connect one real world interaction to mission state and HUD presentation.
5. Add versioned local save/load and pause/resume behavior.
6. Add touch controls as an adapter over the same semantic actions used by desktop/gamepad.
7. Develop and review original high-quality character and environment assets independently; do not promote the current MPFB candidates.
8. Integrate approved art into the connected slice, then benchmark real Android Mobile and desktop Forward+ hardware.

A development blockout may be used only to test scale, collision and camera. It is not final art and cannot pass the visual acceptance gate.


## 2026-12-14 platform/native foundation progress

- Added `PlatformRuntime` autoload for platform identification, mobile classification, engine/app version reporting and managed writable content/staging/backup/cache directories.
- Added a structural content-manifest validator covering required fields, schema, app-version compatibility, monotonic content-manifest version, HTTPS URLs, unique pack IDs, positive size/version and SHA-256 formatting.
- Added automated platform/manifest contract tests to clean Godot CI.
- Added [Platform, Native Integration and Update Foundation](PLATFORM_NATIVE_UPDATE_FOUNDATION.md) to distinguish implemented runtime foundations from unfinished native adapters and update delivery.
- Application installer handoff, Android native lifecycle/permissions, cryptographic manifest authentication, network transfer, pack validation/activation/rollback, signing and release exports remain NOT IMPLEMENTED. No production Android or Windows release is claimed.


## 2026-12-14 content-pack verification and activation layer

- Added a local content-pack installer utility that verifies exact file size and SHA-256 before extraction.
- Added a strict archive-entry allowlist for data/assets, rejecting executable code, native libraries, APK/PCK payloads, Godot scenes/resources and unsafe archive paths.
- Added staging extraction with path traversal checks and cleanup on extraction failure.
- Added atomic directory activation that preserves the previous active pack as a backup and attempts restoration if activation fails.
- Added regression tests for allowed asset types, path traversal, executable-content rejection, matching/mismatching size and matching/mismatching SHA-256.
- This layer does not fetch files from a server, authenticate a signed release manifest, mount downloaded assets into the game, or prove platform-specific filesystem behavior. Those are separate unfinished tasks.

- The content-pack regression test now creates a real ZIP fixture, verifies its size/hash, extracts it into staging, activates it, and confirms the previous active content remains in the backup directory. This validates the local archive/extraction/rename path in CI; it is not a remote download, cryptographic publisher-authentication, Android storage, or live game resource-loading test.


## Authenticated content-update coordinator checkpoint

- Added RSA/SHA-256 signature verification using Godot Crypto and public-only PEM keys.
- Added a stateful HTTPS manifest-check and content-download coordinator. An invalid or unsigned manifest cannot authorize a pack download.
- Downloads are written to disk with HTTPRequest.download_file and checked against the authenticated manifest byte size and SHA-256.
- Added generated-key signature tests, including altered-payload and missing-key rejection.
- The coordinator does not activate or mount downloaded packs. No production public key or private signing process has been provisioned. No physical Android/Windows interoperability test has been completed.
- ZIP extraction still reads each archive entry into memory; production-scale asset packaging and activation remain blocked on a safer format and end-to-end tests.


## 2026-12-15 streaming content-pack and activation recovery checkpoint

- Replaced ZIP runtime extraction with GAE v1 streaming asset packs: fixed magic, bounded JSON index, contiguous payload ranges and per-file SHA-256.
- Asset payloads are copied in 64 KiB chunks; no complete asset is loaded into memory. The 16 MiB index bound limits metadata parsing only, not pack or asset quality/size.
- Index validation rejects unsafe/duplicate paths, unsupported extensions, malformed ranges, overlaps, gaps and mismatched per-file hashes. Script/native code, APK/PCK and Godot scene/resource payloads remain prohibited.
- Added a recovery journal before directory swaps. If interrupted after moving the old active pack aside, recovery restores the last-known-good backup. Backups are retained.
- Added CI fixtures for package writing/streaming extraction, byte-for-byte output verification, activation with backup retention and simulated interrupted-activation recovery.
- The network coordinator is not yet wired to invoke extraction/activation automatically; startup recovery, pack-specific directory policy, deterministic production pack-builder, end-to-end network tests and physical Android/Windows validation remain outstanding.


## 2026-12-15 update-to-activation integration

- Registered the content update coordinator as a runtime autoload; it remains dormant until explicitly configured and called.
- Added a download-and-install path: authenticated manifest selection, streamed HTTP download, exact size/SHA-256 verification, GAE streaming extraction, then journalled activation with previous-version backup retention.
- Kept a separate verified-download installation method for callers that need to review or defer activation.
- Added startup scanning of active content directories for interrupted activation journals and recovery of last-known-good packs.
- Hardened GAE path rules for case-insensitive collisions, Windows reserved device names, trailing dots/spaces and portable ASCII path segments.
- Added CI tests for cross-platform path rejection and startup recovery scanning.
- This does not provision a publisher key, publish a signing service, configure a production manifest URL, or validate Android/Windows filesystem behavior. The coordinator remains disabled for network checks until a real public key is provisioned.


## 2026-12-15 deterministic GAE pack builder

- Added a standard-library Python builder for the runtime's GAE v1 streaming package format.
- Builder hashes source assets in bounded 64 KiB reads, writes sorted deterministic indexes, then streams asset bytes into the package without loading complete assets into memory.
- Validates the same portable asset extension/path policy as the runtime, rejects symlinks, Windows reserved names, case-colliding paths, empty files and executable/native/Godot resource types.
- Emits the exact outer package byte size and SHA-256 needed by the publisher-signed content manifest.
- Added automated tests for runtime-compatible index/payload layout, per-entry hashes, deterministic byte output, overwrite protection and unsafe content rejection.
- The builder is a local content-authoring utility; no publisher key, signing process, hosted manifest or production pack publishing pipeline has been provisioned.

## 2026-12-15 runtime input and local-save hardening

- The full Godot clean-rebuild validation now passes on commit e4abee3010c68d2895c1c4683ea2f0b10e5687b2: [run 49429242998](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49429242998). This includes clean import, appearance/assembly tests, platform and signed-manifest contract tests, content-pack integrity/archive-safety tests, deterministic content-pack builder tests and configured main-scene startup.
- The separate clean-project import/boot workflow also passes on the same commit: [run 49429243012](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49429243012).
- Mobile touch input now treats the four on-screen action buttons as independent touch targets rather than routing every right-side touch through camera-look. A button touch no longer moves the camera; multiple held button fingers are tracked independently, and releasing one button does not release another held action.
- Local save replacement now preserves the previous save as a recovery backup until the new save is activated. Interrupted replacement attempts restore the previous file when possible. Loading validates schema, objective ID, completion type and finite checkpoint coordinates; invalid save input cannot overwrite a valid save.
- Added automated local-save round-trip and invalid-input regression checks. The test instantiates the save service directly because SceneTree script tests do not expose project autoload names as global identifiers.
- These are code and CI improvements only. Touch behavior, save recovery, player locomotion, camera collision and mission interaction have not yet been validated on physical Android hardware. The current capsule player and district buildings remain development geometry, not approved art. No production publisher key, signed release, Android APK or Windows release is claimed.

### Current next work
1. Add deterministic automated gameplay tests for movement direction, collision recovery, camera pitch limits, touch multi-input and interaction/mission state transitions.
2. Validate the connected blockout on an actual Android device and a Windows desktop before making performance or control-quality claims.
3. Continue the independent, quality-gated hero-character and district-art pipeline; do not promote the current MPFB character candidates or primitive building masses.
4. Add mocked HTTP integration tests for signed manifest fetch, streamed download, cancellation, integrity rejection and interrupted activation. Production signing key creation and pinning remain a separate user-controlled offline release step.

## 2026-12-15 shared gamepad input and camera look

- Shared semantic input now also maps standard gamepad controls: left stick for movement, right stick for camera look, A for jump, left-stick click for sprint, X for interaction and Start for pause. Keyboard and gamepad feed the same gameplay actions; touch remains an adapter over those actions.
- Third-person camera now consumes the right-stick look actions with a separately configurable look speed.
- Added regression assertions that verify left-stick movement and right-stick camera-look bindings exist in the generated InputMap.
- Latest full Godot clean-rebuild validation passed on commit a894ae32afc2a6cedf1962562d8dfaf27d9e41cf: [run 49429502869](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49429502869). The separate fresh import/boot workflow passed: [run 49429502872](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49429502872).
- This is automated input-map and project validation, not physical controller, Android touch, or desktop gameplay acceptance. Device tests remain outstanding.


## 2026-12-15 district junction and pedestrian geometry verified

- Full Godot clean-rebuild validation passed on commit `e463719daeb2efe8789d44964ee88a951a9df0fd`: [run 49434423114](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49434423114).
- Passed clean Godot 4.4.1 import, appearance/assembly tests, platform/content-manifest tests, content-pack integrity/archive-safety tests, deterministic streaming-pack builder tests, main-scene startup, and the new district junction/pedestrian geometry test.
- District road generator now segments sidewalks around junction clearance zones, creates six collision-backed corner pavement pads, and creates 35 crosswalk stripe meshes across the four-way and T-junctions. The test verifies counts and corner-pad collision children.
- Actual tagged diagnostic render captured from the exact tested commit using Compatibility/Mesa software rendering. This is not a real Android/Windows hardware capture and does not pass the final visual-art gate.
- Visual review: junction/crossing layout is now visibly established, but the four building masses, capsule player and simple materials remain temporary blockout geometry. They are NOT_APPROVED. Authored district architecture and approved character art remain outstanding.
- No APK, production release, final environment art, or physical-device acceptance is claimed.
