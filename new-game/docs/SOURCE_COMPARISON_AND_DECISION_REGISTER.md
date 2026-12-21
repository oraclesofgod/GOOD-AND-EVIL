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
