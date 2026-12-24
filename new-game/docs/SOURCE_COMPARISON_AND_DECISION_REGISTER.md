# GOOD AND EVIL — Source Comparison & Decision Register

**Register status:** Baseline decision established; integration remains gated by acceptance tests.  
**Audit date:** 2026-12-21  
**Staging branch:** `audit/clean-production-source-register`  
**Selected clean-project source snapshot:** `production/godot-clean-rebuild` at `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51`  
**Production release snapshot reviewed:** `recovery/production-baseline` at `a8039cd683e8c6b8876d444f8e071b45f40c7151`

## 1. Non-negotiable decisions

1. The next production codebase is a **new repository**, not a continuation of the mixed historical repository.
2. The historical repository remains read-only source history during migration; no old production branch is overwritten.
3. The clean Godot project under `new-game/` is the architectural starting point, not a claim that it is already a complete game.
4. Port only reviewed implementations and assets. Do not merge entire branches or cherry-pick large histories wholesale.
5. The release must preserve the established Android package identity and signing lineage if Android upgrades from the prior production app are ever required. The first clean full install can be treated separately only after the product owner confirms no user data needs migration.
6. Update policy: **critical updates are mandatory**; non-critical feature/content updates may remain optional. The app must never falsely claim that an update was installed.
7. Foundation-first: a stable playable vertical slice and coherent native systems precede broad feature expansion.
8. No release is called error-free solely because CI passes. CI, import, runtime, device install, and gameplay acceptance are separate gates.

## 2. Source inventory reviewed

The connected repository currently exposes 38 branches. The relevant project generations and candidate branches reviewed are:

| Source | Snapshot | Purpose / disposition |
|---|---|---|
| `prototypes/threejs/` | historical tree | Browser prototype; archive for reference, do not migrate runtime wholesale |
| `prototypes/godot/` | historical tree | Earlier Godot prototype; archive for reference, do not use as production root |
| `production/godot-world-foundation` | `c45bc009...` | Early Godot world foundation; superseded by later Godot work |
| `production/visual-foundation-reset` | comparison base | Visual reset baseline; reference only |
| `upgrade/district-envelope-density` | `b045c6c5...` | District envelope / density generation candidate |
| `upgrade/mobile-first-control-foundation` | `da2e4a95...` | Responsive mobile control and camera-pad candidate |
| `work/milestone-01-gameplay-delivery` | `4ef39d4b...` | Gameplay delivery branch with hero controller, mobile camera pad, interaction and world systems |
| `integration/unified-production-foundation` | `30ec08c9...` | Character appearance/assembly, save integration, renderer and world updates; PR #20 remains open |
| `integration/frozen-edition-current-update` | `ea7a6cfc...` | Frozen-edition character/visual fixes; PR #21 remains open |
| `production/godot-clean-rebuild` | `ffd8c3f0...` | Clean Godot architecture and vertical-slice scaffolding; selected architecture starting point |
| `feature/permanent-in-app-updater` | `e5d15dea...` | Permanent updater experiment; PR #17 remains open |
| `fix/reliable-in-app-updater` | `946fedad...` | Earlier updater repair; PR #14 remains open |
| `feature/mandatory-in-app-updater` | `fcd933eb...` | Mandatory updater experiment; PR #15 remains open |
| `fix/android-fileprovider-mobile-validation` | `ecbf6414...` | FileProvider integration attempt; PR #16 remains open |
| `recovery/production-baseline` | `a8039cd6...` | Source of published Android 0.2.4; production reference, not complete development truth |
| `release/consolidated-android-update` | `a66dd05e...` | Release candidate; diverged from recovery baseline and remains open as PR #23 |
| `milestone/01-city-environment` | `53bd7c29...` | City/environment milestone candidate; PR #13 remains open |
| `production/hero-character-pipeline` | `45194d91...` | Hero art pipeline and brief candidate |

This inventory is a source-selection inventory, not a claim that every historical blob, imported asset, or binary has been visually validated.

## 3. Selected implementation decisions

| System | Selected source / approach | Reason | Gate before acceptance |
|---|---|---|---|
| Project structure | `production/godot-clean-rebuild:new-game/` | Clean boundary, documented architecture, vertical-slice scenes and tests | Godot import, scene launch, clean export |
| Engine | Godot 4.x, exact pinned version to be set in CI | Existing project and native Android work are Godot-based | Pinned editor/template compatibility |
| Input model | Rebuild around independent action state + pointer ownership; use clean-project `game_input.gd` and `mobile_touch_controls.gd` as starting point | Avoid one-control-at-a-time input and touch ownership collisions | Multi-touch automated tests + Android touch test |
| Camera-relative movement | Port the corrected camera basis and update ordering from `work/milestone-01-gameplay-delivery` hero controller | Camera input is applied before movement direction is derived; corrected horizontal camera basis | 0/90/180/270-degree movement tests and live device test |
| Mobile camera gestures | Use `mobile_camera_pad.gd` from gameplay delivery as a reference, then unify it with clean input router | Independent pointer tracking and pinch distance support exist | Movement + look + pinch + action simultaneously |
| Run/jump | New locomotion state machine, informed by gameplay controller | Current jump is primarily vertical; running jump must carry horizontal momentum and have distinct leap animation | Run-to-jump trajectory and animation acceptance |
| Character visual runtime | Recovery baseline `character_runtime.gd` plus PR #20 appearance/assembler/catalog after review | Profile-aware runtime exists; PR #20 adds reusable appearance/assembly | Male/female distinct authored rigs, retarget and save/load tests |
| Character assets | Only licensed, source-attributed, visually reviewed assets; no automatic reuse of unreviewed GLBs | Existing asset audit has inconsistent status and no tracked assets in clean-project tree | License, topology, scale, skeleton, animation and render review |
| City/district | Compare district-density branch, milestone manifests and rendered outputs; do not select by file size | Binary size/node counts do not prove visual quality | Reproducible desktop/mobile captures and visual acceptance |
| World/NPC simulation | Port selected recovery-baseline services in dependency order | Existing world clock, events, NPC directors, interaction and mission systems | Deterministic simulation tests and runtime profiling |
| Interaction / sitting | Extend clean interaction-target pattern into typed interactables and seat anchors | Current code does not prove a universal sit-anywhere feature | Seat discovery, alignment, sit/stand, blocked-seat and multiplayer-ready authority tests |
| Vehicles | Port existing vehicle controller and seat/exit integration only after input abstraction | Existing vehicle path exists but must share input context safely | Enter/drive/brake/exit and simultaneous input tests |
| Flying | Separate aircraft control context; do not represent this as already implemented | Unreal aircraft design references are not a Godot gameplay implementation | Flight state, input mapping, camera and collision tests |
| Save | Compare PR #20 save changes with clean `local_save_service.gd`; adopt versioned schema and migration layer | Need one source of truth and future-safe save migrations | Fresh save, existing save, interrupted write, migration tests |
| App updater | New single updater contract combining proven release delivery with strict package/version/certificate/hash preflight | Existing experiments disagree on URLs, plugin names and method names | Native Android plugin contract test + signed device install |
| Content updater | Clean-project signed content-manifest/pack pipeline, separately versioned from APK | App update and downloadable content have different trust/lifecycle | Signature, hash, traversal, rollback and atomic install tests |
| Branding | Custom GOOD AND EVIL artwork from reviewed branding source | Remove default Godot identity from release-facing surfaces | Launcher icon screenshot on Android |
| Android release | New repo workflow with deterministic signing, package/version audit, artifact checksum and manifest publication | 0.2.4 build workflow is useful but does not prove successful installation on device | Install/upgrade on supported Android device and launch/gameplay test |

## 4. Critical code-level findings

### 4.1 Camera-relative movement

The current production baseline's controller was not selected as the final movement source. The gameplay delivery branch uses a corrected camera-relative basis and applies camera input before calculating movement direction. That is the better starting point.

The clean project should own the final implementation. Do not simply copy the older controller wholesale: it still needs locomotion-state design, animation coordination, controller/gamepad parity, and test coverage.

### 4.2 Mobile input

The responsive mobile-controls branch has separate joystick and camera touch areas, but action buttons are separate Godot Buttons. The gameplay camera pad tracks touch indices and pinch distance. The clean project's input scripts are a better architectural home for a unified action router.

Acceptance must include simultaneous joystick + camera drag + run hold + jump press + interaction, without pointer theft or action loss.

### 4.3 Updater incompatibilities — release blocker

The updater experiments are not safe to combine blindly:

- The mandatory updater references a `main`-branch manifest path, but the reviewed `main` tree is not the release source and does not establish a valid published manifest at that path.
- The mandatory checker looks for the native singleton `GoodAndEvilInstaller` and camelCase methods such as `canInstallPackages` and `installApk`.
- The permanent updater Java plugin declares `GoodAndEvilAndroidUpdater` and exposes snake_case methods such as `get_version_code`, `get_apk_package_name`, and `install_apk`.
- The current release updater and the permanent updater do not share a single documented manifest schema or plugin contract.
- The mandatory updater's network-unavailable state is fail-closed, which is consistent with mandatory critical updates but needs an accessible retry/quit path and a tested recovery route.

Decision: define one typed manifest and one native plugin interface, then implement both sides against that contract. Do not reuse either updater script as-is.

### 4.4 Clean project is a foundation, not a finished game

The clean project has architecture, scenes, GDScript, tests and content-update infrastructure, but the audited `new-game/` tree has no tracked production art assets. Its current Android package identifier is a development identity. It is not ready to be packaged as the complete game.

### 4.5 Additional workflow defect found during full-source review

The existing `.github/workflows/mpfb-character-candidate.yml` in the clean-rebuild source snapshot contains a malformed shell/YAML section: the alternative-hairstyle asset-discovery pipeline is cut off and a subsequent step is spliced into the same line. GitHub Actions reports a workflow-level failure with no job execution for pushes on the audit branch. This is a pre-existing source/workflow defect, not caused by the player-control changes.

Decision: do not migrate this candidate-generation workflow into the new repository until it is reconstructed and validated independently. The character candidate generator is not a release prerequisite and must not be allowed to block the primary Godot validation workflow.

### 4.6 District and character assets

A larger GLB or more mesh-bearing nodes is not proof of a better district. The asset-selection gate is visual comparison plus licensing and runtime validation. The female profile in the recovery runtime has no production model path and must remain explicitly blocked until a separately authored and approved female rig is available.

## 5. Release/update policy

- **Critical security, compatibility, save-schema or service-breaking updates:** mandatory gate before entering the game world.
- **Non-critical gameplay/content improvements:** may be optional, subject to compatibility rules.
- Download inside the app with progress, retry, pause/resume where supported, size display and integrity verification.
- APK installation on Android must use the OS package installer and the user's required confirmation/permission; an ordinary app cannot silently bypass Android's install-consent protections.
- Verify package ID, version code, declared size, SHA-256 and signing certificate before invoking the installer.
- After returning from Android installer, re-check installed package/version before unlocking the game.
- Keep a recoverable retry path if network or installation fails. Never claim success based only on launching the installer intent.
- Content packs use a separate signed manifest and atomic staging/activation. Never overwrite the running content pack in place.

## 6. Repository and migration rules

1. Create a separate repository named for the production project after the account owner creates/provisions it; the available GitHub connection in this session exposes repository and file operations but no repository-creation operation.
2. Start its first commit from the reviewed clean-project source snapshot, not from `main` and not from the 0.2.4 release branch.
3. Preserve source provenance in a migration ledger: original repo, branch, commit SHA, path, license, chosen destination, reason and tests.
4. Copy approved source files and assets with their dependencies; do not copy old `.godot/`, imported caches, build outputs, or unlicensed binaries.
5. Keep old source repo unchanged. No production branch merge or release until acceptance gates pass.

## 7. Integration gate

No code integration is approved by this register alone. Before importing each system, record:

- Exact source commit and file list.
- Dependencies and autoload/project settings.
- Asset and license requirements.
- Tests added or adapted.
- Runtime and platform checks.
- Known gaps and rollback path.

**Current status:** source-selection decisions are established for the foundation architecture. Full integration is not complete; Android installation and gameplay have not been device-verified.


## 8. Expanded historical design recovery — 2026-12-22

This section corrects the scope of the initial register. The earlier comparison was too narrow: it focused on the clean Godot project and a few controller files, and did not fully account for the established interaction language, character/NPC design, contextual world interaction, and wider engine architecture.

### 8.1 Historical source lineage — keep distinct, do not flatten

The repository exposes several related but non-identical generations:

| Source | Exact snapshot | What it establishes | Treatment |
|---|---|---|---|
| `production/unreal-clean-start` | `b56ab145cc6a1a1437cb90244ba950a6a603ea39` | Master game design, engine architecture, hybrid gesture/button interaction language, semantic input model, vehicle and world interaction standards | Preserve as the broad design/architecture authority; Unreal implementation is not proof of a shipped Godot runtime |
| `production/visual-foundation-reset` | `c7c5c8e4749c6a9e8c94819a9fbd8d3edb008494` | Frozen visual baseline and legacy Godot game tree | Preserve as frozen comparison baseline |
| `upgrade/mobile-first-control-foundation` | `da2e4a95503e3171f49b2820c076ba3f191b39b9` | Later Godot mobile control, hero/camera, vehicle and world-interaction work; 14 commits ahead of visual reset | Treat as newer Godot implementation candidate, not automatically as final |
| `work/milestone-01-gameplay-delivery` | `4ef39d4bd6907639edcca463adbe3f292649e8e2` | Broader gameplay delivery: NPC controller, interaction, door/interior, vehicle, camera and visual workflows | Compare and selectively recover after dependency audit |
| `integration/frozen-edition-current-update` | `ea7a6cfc8b1c49084b7f92e257b5d26534f74762` | Frozen-edition integration candidate; diverged from mobile-first branch (7 commits ahead / 18 behind) | Do not conflate with the mobile-first branch; compare file-by-file |
| `integration/unified-production-foundation` | `30ec08c9989e1075b4232976a13ee722981136d9` | Later character appearance/catalog/assembler modules and save-profile integration | Recover contracts and modules only after asset/runtime gates |
| `production/godot-clean-rebuild` | `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51` | New Godot runtime under `new-game/`, validation and update foundations | Current implementation destination, not a replacement for the complete historical design |

The branch graph confirms that `upgrade/mobile-first-control-foundation` is 14 commits ahead of `production/visual-foundation-reset`. The frozen-edition integration branch is divergent from the mobile-first branch, so these must not be treated as the same snapshot. The separate Unreal branch contains the broadest written interaction/engine standards, but its documented Unreal work was still awaiting compile/device verification; it is a design source, not evidence that the Godot game already implements every item.

### 8.2 Recovered established design scope

| Domain | Established direction / behaviour | Evidence and present boundary |
|---|---|---|
| Hybrid controls | Gesture-first but not gesture-only. Floating/recentering movement field; independent camera field; tap, hold, drag, directional swipe, contextual action ring/constellation; buttons retained for precision, accessibility, repeated actions and discoverability; configurable left/right-handed layouts and touch alternatives | `docs/interaction/INTERACTION_LANGUAGE_STANDARD.md` and `UNIFIED_INPUT_ARCHITECTURE.md` on `production/unreal-clean-start`. The current Godot `new-game/scripts/input/mobile_touch_controls.gd` is a simpler two-zone movement/look plus fixed action-button implementation; it does not implement the complete gesture recogniser, contextual action ring, adaptive touch ownership model or saved settings |
| Shared input semantics | Touch, keyboard/mouse and physical gamepad must express the same gameplay intents; device activity detection and adaptive prompts; separate mapping contexts for on-foot, UI and contextual interactions; connection/focus loss must neutralise transient input | Same Unreal input architecture. Current Godot `game_input.gd` declares keyboard and joypad button/axis mappings, but the visible touch layer is not yet the complete shared gesture/context system. CI contract tests do not prove physical controller, Bluetooth, reconnect or simultaneous multi-touch acceptance |
| Character identity and creator | Distinct authored male and female foundations; separate compatible body/head/hair/outfit catalogues; face presets and adjustable facial features; skin tones; hair and clothing choices; stature and supported proportions; saved appearance profiles; creator and gameplay use the same profile | `new-game/docs/CHARACTER_CREATION_SPEC.md` and `CHARACTER_SOURCE_AND_BUILD_PIPELINE.md`; character modules also ported on `integration/unified-production-foundation`. Current creator preview explicitly remains a diagnostic 2D proportion study. Production 3D male/female assets and the final 3D face/body creator are not accepted |
| Facial expression/performance | Facial expressions and dialogue performance are part of the core character presentation; optional advanced face-likeness is not required for story access and has separate privacy/consent requirements | Master Game Design Document and character specification. Facial expression animation and final facial customisation assets/runtime are not demonstrated by current candidate imports |
| NPCs | Distinct identities and visible variety; age, occupation, clothing/role, routines, destinations, needs, relationships and reactions; near/regional/distant simulation at different fidelity; not merely repeated decorative pedestrians | Master Game Design Document and engine architecture; `npc_controller.gd` exists in gameplay-delivery source and NPC dialogue foundations exist in clean rebuild. Current clean rebuild does not yet demonstrate the full living population system or broad visual preset catalogue |
| Postures and contextual reactions | Context-gated sit/stand, jump, climb/vault and other traversal; actions must be feasible, reachable, collision-aware and backed by real animation clips; obstacles and interactables should produce authored reactions | Interaction language standard; gameplay-delivery controller and world-interaction authoring. Current hero asset audit confirms only the clips present in the recovered candidate; it does not prove the complete contextual posture/traversal system |
| General usable objects and seating | World interaction is authored through reusable interactables and contextual intent selection. Seating should be represented by valid authored seat anchors/targets, with alignment, occupancy/availability and a safe stand/exit path. The roadside drum is an example of an object that can expose a sit interaction when authored as sit-capable | Design intent is consistent with the Interaction Engine and contextual interaction standard. No universal seat-anchor/sit-anywhere implementation or drum-specific scene is confirmed in the audited clean runtime. Do not claim every arbitrary prop is automatically sit-able |
| Houses and doors | House access has distinct locked/unlocked states; unlocking is controlled by story, key, ownership or mission rules; doors can open/close and stream authored interiors aligned to the exterior doorway | `game/docs/WORLD_INTERACTION_AUTHORING.md`, `world_door.gd` on gameplay-delivery branch. These are concrete reusable Godot door/interior foundations, but are not shown as integrated into the current `new-game/` runtime |
| Window entry / break-in | User-described extension: selected houses may permit a window-entry route, with fragile glass as a possible authored breakable entry element | Not confirmed as implemented in the reviewed Godot source. Treat as a design requirement to specify, not an existing feature. Must be gated by house type, world rules, consequences and authored traversal; no blanket permission to break every window |
| Vehicles | Separate vehicle interaction/control context, entry/exit anchors, seat and camera; mobile steering and driving-specific controls; vehicle input shares semantic input layer | `vehicle_controller.gd`, authoring contract and vehicle specs exist on historical branches. Current clean rebuild does not yet prove integrated vehicle gameplay |
| World/engine systems | Time, World, Reality, Environment, Event, Character, Behaviour, Population, Interaction, Animation/Expression, Story, Progression, Inventory/Property, Save, Cloud Sync, Multiplayer Authority, Content Delivery, Rendering, Audio, Cinematic and platform-input domains | `docs/foundation/MASTER_TECHNICAL_ARCHITECTURE.md` on Unreal design branch. Current Godot project has a subset of these as autoloads/services; do not infer that every named engine is already implemented merely because the architecture was agreed |
| Visual world | Grounded connected districts and multiple regions/realities, believable street-level spaces, usable buildings/objects and authored world interactions; visual quality before expanding map size | Master Game Design Document, district art direction and world-interaction docs. Current clean district diagnostic remains a blockout; visual acceptance is still open |

### 8.3 Recovery decisions — no wholesale branch merge

1. Preserve the gesture/button hybrid as the target interaction language. Do not downgrade the product to fixed joystick + four buttons simply because that is what the current clean Godot touch script contains.
2. Keep the current Godot input router as an architectural starting point only. Recover and adapt the older adaptive mobile layout, camera-pad/pinch behaviour, gesture recognition, device awareness, settings and contextual action resolution into one tested semantic input system.
3. Preserve the male/female appearance schema, compatibility catalogue, assembler and save migration work from the unified foundation branch. Do not promote the current 2D preview or the rejected MPFB candidate renders to final character quality.
4. Build the character/NPC system around reusable authored presets and explicit asset compatibility, not one generic model recoloured repeatedly.
5. Extend the reusable interaction model to support typed world actions (inspect, use, sit, stand, open/close, enter/exit, traversal and vehicle entry) with valid target/range/line-of-sight/state checks. Seating must use authored anchors and animation compatibility.
6. Retain the locked/unlocked door and interior-streaming implementation as a candidate source. Window entry and fragile-glass behaviour remain an unimplemented design extension until source evidence and safety/gameplay rules are recorded.
7. Keep world/time/event/character/behaviour/interaction/animation engines as coordinated domains with typed event contracts and persistent outcomes. Do not create duplicate systems where the clean project already has an equivalent service.
8. Before any code or asset integration, record exact source commit, dependencies, project settings, autoloads, scene references, resource paths, asset provenance, test evidence and rollback route.

### 8.4 Updated acceptance boundary

**Established design is not the same as implemented, and implemented is not the same as accepted.** For each feature, track these separately:
- Design recorded.
- Source implementation located.
- Current runtime integration located.
- Automated contract test passed.
- Engine import/scene validation passed.
- Runtime behaviour demonstrated.
- Android/Windows hardware behaviour demonstrated.
- Visual acceptance signed off.

No feature is to be called complete by collapsing these gates into one.

**Decision:** this expanded inventory is now the controlling scope for the historical recovery audit. It does not authorise wholesale integration or production merge. The next implementation batch must be selected from exact source files only after the remaining current-runtime and dependency comparisons are complete.


## 9. Interconnected engine architecture — 2026-12-22

The product owner clarified that the target is a systemic world built from reusable, interconnected engines—not mass production of individually scripted NPCs, animals or weather reactions.

The authoritative architecture and engine boundaries are specified in `new-game/docs/INTERCONNECTED_WORLD_ENGINE_ARCHITECTURE.md`. Core decisions:
- Entity Engine is the common foundation for living entities, including humans and animals.
- Character Engine specialises Entity for human identity, independently authored male/female foundations, appearance, rigging and animation.
- NPC/Behaviour supplies routines, decisions and reactions; an NPC is a behavioural role on an entity, not a separate duplicated human model system.
- Time, Event and Environment engines coordinate clock boundaries, weather states, world occurrences, lighting and context-aware reactions.
- Population/Reproduction manages households, lifecycle, birth, inheritance and generations under explicit simulation limits.
- World/Spawn resolves regions, placements, templates and population budgets.
- Engines own separate state and communicate through typed, versioned contracts; no giant monolithic manager or circular dependencies.

**Character pipeline correction:** `.github/workflows/audit-protagonist-lookdev.yml` currently evaluates one Ara-generated protagonist and applies a specific hoodie/cross garment patch. This is not the required dual-foundation Character Engine and is not approved as its source of truth. Keep its output isolated; do not promote it. The legacy Rebel model is explicitly not a new character foundation.

**Integration rule:** inventory existing clock, event, NPC, entity, character, weather and population code before implementation. Reuse only after file-level dependency review and contract tests. Engine architecture is now a decision; implementation and acceptance remain open.


## 9. Interconnected engine and time-scale decisions — 2026-12-22

- The living-world architecture is Entity-first: humans, NPCs and animals share the Entity lifecycle foundation; Character specialises humans; species definitions specialise animals; Behaviour provides context-aware decision-making; Population/Reproduction manages bounded families and generations.
- Time Engine is the sole authority for the world clock/calendar and time-scale. World Orchestrator coordinates the simulation but does not own clock rules. Environment owns weather/lighting state. Event Engine coordinates occurrences and consequences. These responsibilities supersede any older table row that assigned the clock directly to World Engine.
- Proposed time-scale baseline: 4 real-world hours = 24 in-game hours (6×; one in-game hour per 10 real minutes). Five hours per game day remains a possible tuning alternative; the 4-hour setting is not final until gameplay pacing tests.
- Active time, pause/background behaviour and bounded offline catch-up must be explicit policies. Distant populations are aggregated rather than frame-simulated while the player is away.
- The time specification and test gates are documented in `TIME_ENGINE_SPECIFICATION.md`; implementation remains pending.
