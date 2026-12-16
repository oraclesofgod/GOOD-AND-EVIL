# GOOD & EVIL — Unified Production Integration Register

Status: integration work branch created from the preserved visual-foundation reset.
Base: `production/visual-foundation-reset`.
Working branch: `integration/unified-production-foundation`.

## 1. Non-destructive integration rule

The frozen visual-foundation branch remains unchanged. All integration happens on this branch. No source branch or asset is deleted during discovery. A duplicate is removed from the final runtime only after its replacement is integrated, references are migrated, tests pass, and the original remains recoverable in Git history.

## 2. Visual acceptance contract

### Character creator — face view
- The selected face is the dominant, large preview and is framed clearly enough to inspect facial shape and details.
- A compact rail/grid of smaller face variations sits beside the main preview.
- Relevant controls occupy a separate, restrained panel; controls must not cover or visually compete with the face.
- Selecting a thumbnail updates the dominant preview immediately and consistently.
- The selected variation has an unmistakable state; scrolling/browsing does not unexpectedly reset the selection.
- The preview supports useful front, three-quarter and side inspection where the character asset permits it.
- The UI must remain usable in landscape mobile and desktop layouts without shrinking the face into a tiny tile.

### Character creator — body view
- The full character/body is the dominant preview, with enough space to inspect silhouette, proportions, posture and outfit.
- Smaller body/shape or outfit variations sit in a separate browsing rail.
- Controls are grouped by purpose and do not obscure the preview.
- Face and body selections remain coordinated on the same character; switching categories must not silently replace the character or reset unrelated choices.
- Male and female character foundations remain distinct; no simple duplicated mesh/skeleton presented as a finished second character.

### Shared visual rules
- References define composition, hierarchy, clarity and interaction—not merely colour or mood.
- Actual running Godot scenes must be captured and reviewed. A mock-up, design note or static reference image alone is not acceptance.
- Every approved visual capture must be tagged with branch, commit, scene, device/layout and review status.
- No placeholder-quality final assets or controls.

## 3. Branch inventory and integration disposition

| Source branch | Discovered contribution | Disposition |
|---|---|---|
| `production/visual-foundation-reset` | Existing Godot visual foundation, hero/world scenes, controls, interaction, save, mission, vehicle and world runtime | Destination baseline; preserve |
| `production/godot-clean-rebuild` | New character creator/assembler/catalog, third-person camera, player/input/session/save, road network, content-pack updater, tests and build tools under `new-game/` | Selectively port into `game/`; do not copy the second project root wholesale |
| `production/godot-production-migration` | Engine migration decision, scene/hero visual adjustments, production validation and rendered-scene capture | Review and port verified changes |
| `production/hero-camera-framing` | Hero scene and camera/render review changes | Compare against destination; adopt only if better and tested |
| `production/hero-character-pipeline` | Character art brief | Keep as source specification; reconcile with actual character pipeline |
| `upgrade/mobile-first-control-foundation` | Updated mobile control and hero visual implementation | Compare file-by-file; select one authoritative control implementation |
| `feature/permanent-in-app-updater` | Native Android updater plugin, app/resource update managers, manifests, landing/update UI, NPC runtime, asset and world improvements, validation workflows | Review as a coherent candidate; separate native app update from downloadable content packs |
| `work/milestone-01-gameplay-delivery` | Broader district/NPC/resource-pack delivery and release workflows | Use as evidence/source for tested milestone work; reconcile overlaps with updater branch |
| `fix/persistent-android-signing` | Android build/signing fixes | Inspect signing configuration and history before adoption; never replace a user's installed app with a mismatched signing identity |

## 4. Runtime ownership map

One authoritative implementation must own each responsibility:

- App boot and game session: one boot path and one session state owner.
- Player and character: one player controller; appearance/assembly separated from locomotion.
- Camera: one third-person camera owner with explicit framing presets for gameplay and creator inspection.
- Input: one action map shared by touch, keyboard and gamepad; device-specific presentation can differ.
- Mobile controls: one touch-control scene/controller, not competing joystick implementations.
- World and district: one runtime owner for streaming, interaction registration and world state.
- Roads/buildings: authored district assets and road network data, not competing procedural and baked copies in the active scene.
- Missions/interactions: one mission director and one interaction-target contract.
- Vehicles: one vehicle controller interface with per-vehicle control profiles.
- Save/progression: one versioned local-save service and migration path.
- Updates: distinct services for native Android application updates and in-game resource/content packs.
- NPCs: one NPC runtime and behaviour contract.
- Build/release: one canonical Android export preset and one release workflow with persistent signing.

## 5. Required integration gates

1. **Source audit:** compare exact branch heads, file paths, scene references, project settings, assets, licences and workflow triggers.
2. **Character creator:** import assets; validate male/female source separation; validate rig/skeleton compatibility; implement face/body preview hierarchy; run creator tests and render review.
3. **Runtime integration:** resolve class names, autoloads, input actions, scene paths, resource UIDs, signal contracts and save schema.
4. **World integration:** validate road/district assets, collision, navigation, interaction and streaming; run district acceptance tests.
5. **Controls:** test touch, keyboard and gamepad without duplicate input events; validate camera touch region and gameplay buttons.
6. **Update safety:** verify persistent signing identity; verify app-update approval flow separately from resource-pack download/install/rollback.
7. **Build validation:** run headless/import tests, project smoke tests, visual captures and Android export; test on target Android hardware before calling it accepted.
8. **Cleanup:** only after all gates pass, remove obsolete runtime files and unused assets from the integration branch; retain source branches and Git history.

## 6. Known not-yet-proven areas

The presence of a script, specification or workflow does not prove a finished feature. The following require runtime evidence before acceptance: full creator visual quality, independent male/female character quality, complete NPC life simulation, world time/weather/events, broad location streaming, economy/inventory/relationships, multiplayer unlock/progression, vehicle variety, secure account services, and final in-app application-update experience.

## 7. Current execution boundary

This register records the verified branch-level inventory and the integration contract. It does not claim that the systems have already been merged, that duplicate files have already been removed, or that an Android build has passed. Integration is performed incrementally on this branch, with tests and visual evidence attached to each accepted milestone.


## 8. Expanded source audit — 2026-12-16

The branch graph was rechecked against the live repository. The following source heads are present:

| Branch | Head commit | Audit finding |
|---|---|---|
| `production/visual-foundation-reset` | `25cb3348262cec1174105774eadd18cd70623ac6` | Preserved candidate destination; its own status marks the visual foundation NOT APPROVED |
| `production/godot-clean-rebuild` | `0668d6a6bf923837d92394a94b618cdcf201a980` | 322 commits ahead of the visual-reset branch; contains a separate `new-game/` Godot project root |
| `production/godot-production-migration` | `f6b7e262ca47042230289554051f8a35b93e5643` | Small migration/capture/test delta; review against newer clean-rebuild work |
| `production/hero-camera-framing` | `71b08b0c6612ec8e6e3175c0c0cbfe4e763b107a` | Changes the legacy hero scene and adds camera/render validation; this is not the newer creator camera |
| `production/hero-character-pipeline` | `45194d918497730d93292c110e1d84aef2a6e22b` | Adds a detailed character production brief; specification, not a completed hero asset |
| `upgrade/mobile-first-control-foundation` | `da2e4a95503e3171f49b2820c076ba3f191b39b9` | Competing revisions to legacy mobile controls/hero presentation; select by tests, not branch age |
| `production/city-district-frontage-v1` | `f2ad1eba4e4fef34de6bd90052e5da435816c8f2` | Diverged district work; inspect asset provenance and runtime integration before adoption |
| `upgrade/district-envelope-density` | `b045c6c5c0bd430f59f0c9f7b1aa83fbc1bd33a1` | District asset/generator changes; not safe to merge by branch name alone |
| `feature/permanent-in-app-updater` | `e5d15dea39eb5cc71174666dd5bb01971e124afc` | Broad app/content updater and runtime changes; candidate only until signer, Android lifecycle and end-to-end tests pass |
| `feature/mandatory-in-app-updater` | `fcd933ebfbc390860b8d5b91dd3ec66bd8a54df1` | Separate updater iteration; compare with permanent updater before selecting one |
| `feature/in-app-update-detector` | `3927c987acbbdf3799a0169d46c36bd97d33efd1` | Detector-only iteration; do not install beside another detector |
| `fix/in-app-update-detector-integration` | `1e8fcff446c4b8ddab5ef9eb2227e1454858182b` | Integration fix candidate; inspect its exact diff and tests |
| `fix/reliable-in-app-updater` | `946fedadfd4386ea38a0d00a778618756d7f5685` | Reliability fix candidate; compare against the chosen updater implementation |
| `fix/persistent-android-signing` | `e37844f4683d2c4b0f10f1569d4c3a9ab9a24280` | Signing fix candidate; signing identity must be verified against the already-installed package before release |
| `fix/release-apk-export-validation` | `d0c232588546520e38cb0cea19424d8e1313b669` | Release export validation candidate |
| `fix/android-fileprovider-mobile-validation` | `ecbf6414a813a7af739761df0262800f6d66d7fd` | Android FileProvider/mobile validation candidate |
| `work/milestone-01-gameplay-delivery` | `4ef39d4bd6907639edcca463adbe3f292649e8e2` | Broad gameplay/district delivery snapshot; overlaps several other branches |
| `milestone/01-city-environment` | `53bd7c29bd181c05805df8feb6b7c6c2e638fee5` | Diverged environment milestone; candidate source, not a clean merge target |
| `review/visual-asset-acceptance` | `465975b47ae991847beeaf903317226ddbdbacd6` | Visual review workflow and acceptance changes; useful gate source |
| `chore/enable-android-workflow-dispatch` | `6b2b1946a7026b79bad1f234551b84528ec52122` | CI workflow dispatch convenience |
| `planning/master-foundation-documents` | `0dea1ca56df7dc04b96c172d2fdc748ab0318d02` | Planning documents; reconcile against current architecture |
| `production/rebuild-foundation` | `ff306dd65d5b46a5b8a5e9fb4b30d53aff113a12` | Earlier rebuild snapshot; historical source |
| `production/unreal-clean-start` | `b56ab145cc6a1a1437cb90244ba950a6a603ea39` | Unreal experiment; not part of the Godot runtime |
| `recovery/candidate-2026-12-08` | `3d05bad519ef9ad64cfaa5448523b522e8aee7ae` | Recovery snapshot |
| `recovery/0.1.1-baseline` | `a70a2f6a9792f597d7f6420db4f3ad6820e573af` | Earlier release baseline |
| `work/landing-page-update-v0.1.8` | `c0914f747f45008805a7fef1f528bde5e53b9db8` | Landing/update presentation snapshot |
| `main` | `56479a712f43c888c93e3163e95dfb39466cfbb1` | Default branch; not the selected integration destination |

### Critical architecture conflict — must be resolved before code movement

The clean-rebuild architecture explicitly says `new-game/` is its only project root and must not reference recovered `game/` assets, scenes, scripts, UIDs or plugins. The selected visual-reset branch is the legacy `game/` project. These are two different project generations with an explicit isolation rule on the newer one.

Therefore, "merge everything into the frozen project" cannot be performed as a blind folder copy or Git merge. It requires a deliberate migration decision: either port selected, tested modules into the legacy project while re-authoring references and validating them, or promote the clean project root and bring the visual assets forward through a reviewed asset pipeline. No runtime files have been deleted or silently combined in this pass.

### Verified implementation-state corrections

- The visual-reset candidate's own status says its hero and district are not approved; it does not contain an approved final district/hero combination.
- The newer clean-rebuild branch has a character-creator scene and code, but its status ledger describes the preview as an early interactive creator and the character candidates/building masses as NOT_APPROVED.
- The newer architecture document says it currently establishes architecture/configuration only; it explicitly distinguishes specification from complete character creator, Android shell, updater and content-delivery backend.
- The hero-character-pipeline branch contributes a production brief, not the finished character asset.
- The camera-framing branch modifies the legacy hero scene; its scene still uses a capsule collider and visual-root script. It is not proof that the final character is present or correctly framed.
- The newer clean-rebuild status ledger reports automated CI passes for its own project snapshot, but also states that physical Android/Windows gameplay, final art, and production release/signing are not accepted.

### Consolidation policy

- Never delete source branches as part of cleanup.
- Never remove a file just because another file has a similar name. Confirm scene references, autoloads, resource paths, UIDs, input maps, tests and build workflow ownership first.
- Where two implementations overlap, select one canonical owner and port required behaviour/tests into it; keep the non-selected implementation in Git history until the unified build passes.
- The content-pack updater and native Android package updater remain separate systems.
- A permanent Android signing identity is a release prerequisite, not something to generate or rotate casually during integration.
- This audit is a repository-level source comparison. It is not a successful Godot import, runtime test, visual review, Android install or device acceptance.
