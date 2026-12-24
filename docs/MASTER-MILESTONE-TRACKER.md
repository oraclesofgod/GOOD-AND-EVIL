# GOOD AND EVIL — Master Milestone Tracker

Last updated: 2026-12-22  
Working branch: `audit/clean-production-source-register`  
Production branch: `production/godot-clean-rebuild` (protected from this work; no merge authorised)

## How progress is counted

Milestones use four gates:

1. **Built** — implementation or asset exists.
2. **Integrated** — connected to the real application path.
3. **Verified** — automated and applicable practical tests pass.
4. **Accepted** — visual/gameplay quality and applicable device criteria are approved.

A milestone is not complete merely because code exists or CI passes. CI does not prove visual quality, real-device behaviour, production signing, or release acceptance.

Status vocabulary: **Not started**, **In progress**, **Partially verified**, **Blocked**, **Complete**. No numeric overall percentage is published until every milestone has a defined, evidence-backed denominator; an invented percentage would misrepresent progress.

## Delivery target A — First complete playable application

This is the immediate delivery target. It is narrower than the full game, but must be a coherent, usable, installable native Android app.

| ID | Milestone | Current status | Completion evidence / remaining gate |
|---|---|---|---|
| A0 | Clean source and architecture baseline | Partially verified | Staging branch is isolated; clean Godot validation passes. Source/decision audit and final production-source selection remain open. |
| A1 | App shell, identity, menus and settings | In progress | Godot startup, main menu, character creator shell and pause menu exist. Full branding, navigation and device usability acceptance remain. |
| A2 | Core player controls and camera | In progress | Player movement and input foundations exist. Complete touch/keyboard/gamepad matrix and device acceptance remain. |
| A3 | Character creation and player visual | In progress | Appearance data and creator UI exist. Preview is explicitly a 2D diagnostic silhouette; production 3D player, rig, animation and visual approval are missing. |
| A4 | First playable district | In progress | Road-network and architecture blockout exist. The scene remains a blockout/candidate, not the approved detailed district. |
| A5 | NPC interaction and first mission | In progress | NPC profile/preset and mission foundations exist. Real NPC models, behaviours, interaction loop and complete mission acceptance remain. |
| A6 | Save, reopen and resume | Partially verified | Save/resume automated coverage exists. Full end-to-end device acceptance remains. |
| A7 | In-app app updater | Partially verified | Signed-manifest validation, package/version/signer checks, download/hash checks and Android installer handoff are implemented. Production credentials, release publication, install-over-existing-production testing and device acceptance remain. |
| A8 | Content updater and runtime delivery | Partially verified | Signed data-only pack installer, activation/recovery, runtime registry, catalog service, guarded GLB loader, district assembler and live district layout consumer are implemented. Clean rebuild #564 passed the runtime registry, live district activation/atomic replacement, catalog, Python pack-builder, startup and district geometry tests. End-to-end publishing/installation of approved production art and on-device visibility remain. |
| A9 | First complete Android APK | Blocked by release gates | Development APK export, archive integrity, APK signature, package ID and version-code checks passed in Android builds #181, #189 and #205. Artifact #205 is development-signed, not production; it was built from the PR merge commit for staging head `23dbd2770dd61541900c12be6e8f9e2cf99277cb`. Production signing, publication and real-device acceptance remain. |

## Delivery target B — Full GOOD AND EVIL game

| ID | Milestone | Current status | Completion evidence / remaining gate |
|---|---|---|---|
| B0 | Engineering foundation and architecture | In progress | Core services, registries, save/input systems and CI exist. Architecture integration and full acceptance remain. |
| B1 | Production character foundations | Not started | Distinct authored male and female 3D foundations, facial/body morphs, rigs, materials and animation validation are required. |
| B2 | NPC ecosystem | In progress | Role/age/behaviour presets exist as data. Production assets, visual variation, animation and AI behaviour remain. |
| B3 | World and district ecosystem | In progress | District templates, road/layout foundations, guarded GLB spawning, transactional multi-model assembly and live layout-consumer integration are implemented and CI-verified in clean rebuild #564. Approved detailed environment assets, terrain, landmarks, multiple districts and visual acceptance remain. |
| B4 | Interiors and enterable locations | Not started | Reusable interior templates, transitions, interactions and performance validation required. |
| B5 | Vehicles and transport | Not started | Vehicle assets, physics, driving/riding interactions and controls required. |
| B6 | Missions, activities and progression | In progress | Mission foundation exists. A complete story/activity framework, consequences, progression and content remain. |
| B7 | World simulation | Not started | Hybrid world clock, population, traffic, weather and event simulation required. |
| B8 | Multiplayer | Not started | Backend, sessions, synchronization, security, progression unlocks and load testing required. |
| B9 | Economy, monetization and DLC | Not started | Fair purchase model, entitlements, content-pack publishing and platform compliance required. |
| B10 | Optimization and quality assurance | In progress | Automated validation and Android export checks exist. Profiling, memory/thermal/frame pacing, compatibility and device matrix remain. |
| B11 | Production release and operations | Blocked by credentials and device acceptance | Permanent Android signing identity, publisher key pair, production secrets, release workflow execution, updater acceptance and operational rollback evidence remain. |
| B12 | Expansion and additional worlds | Not started | Additional real and fictional locations, stories and simulator experiences follow the stable first release. |

## Current verified checkpoint — 2026-12-22

Working branch: `audit/clean-production-source-register` (no production merge authorised). Latest staging revision before this tracker update: `e1e980b4537f08ce34acaca53e3bd7c3b28d9486` (source comparison, hero provenance and dual-character evaluation pipeline improvements).

- Clean Godot rebuild validation: **passed**, runs #596, #597, #600 and #602 (run IDs `51033738571`, `51033829975`, `51034976693`, `51035232121`). Run #602 passed on revision `736813f012bc1847d8ef9cd2ddc9b03668a5fc4e`; run #603 is running after the candidate-report/workflow checks were strengthened.
- Run #597 passed all 23 substantive steps, including clean project import, updater and character regression suites, save/resume and touch/hardware input tests, content-pack integrity, activated content runtime registry, live district content activation and atomic replacement, runtime catalog validation, deterministic Python pack-builder tests, main-scene startup, district road/pedestrian geometry, architecture candidate geometry, and diagnostic capture/upload.
- District diagnostic artifact: `good-and-evil-district-diagnostic`, artifact ID `17532627979`, SHA-256 `01435933df74ec207ed56d43a9287fbd16b61299c59ce4db04d0ac20dd16a9ef`; expires 2027-01-05.
- The failure in run #562 was traced to three inferred Variant declarations in `district_content_layout_consumer.gd` being treated as errors. Commit `72e46b4` explicitly typed the three parser results as Variant. The subsequent full clean rebuild #564 passed.
- Android development build #171 (run ID `51026939190`) **failed** during the generated Godot Gradle export because Maven Central returned repeated HTTP 429 responses. Native updater AAR compilation had completed; APK export did not complete.
- Added a Gradle init-script mirror for Maven Central to both development and production Android workflows in commits `85a3ad8c` and `4da2dc6f`, so the generated Godot export Gradle build receives the same mirror protection as the native updater module. Android development build #174 (run ID `51028861589`) is running; fix is not yet verified.
- Visual review of the actual district diagnostic confirms rendering and geometry only. The scene is still a low-detail blockout/candidate with sparse buildings, excessive empty ground and insufficient street dressing; it does not meet the approved realistic street-level target. Character creator preview remains a 2D diagnostic silhouette, with no accepted production 3D player/NPC assets or rigs.
- Updater handoff batch: commit `82ecba7e` hardened APK installer acknowledgement. Follow-up commit `3bac9d89` applies the same bounded UI-thread launch handling to Android's unknown-app install permission settings and propagates native installer/settings errors into the Godot updater UI. Clean rebuild #573 (run ID `51031595900`) passed all configured regression steps, including updater manifest contract tests. Android development build #181 (run ID `51031595955`) **passed**: native bridge AARs built; clean project imported; development APK exported; APK archive integrity and signature verified; package ID and version code checked; artifact #181 uploaded (27,245,679 bytes, SHA-256 `a846bcd76d0cf0afa854fdb36d21ac2c75d2e6d5118837e8bfbd891549458f35`). It is development-signed, not production. Real-device installer behaviour still requires acceptance testing.
- App-foundation inspection found that the world HUD only persisted player progress when the first objective completed. Commit `5fe07d0b` now saves the current objective state and player checkpoint when the player pauses, returns to the main menu, or exits. Commit `09785107` removes the separate `PauseMenu` node from the player scene: both it and the HUD were listening to the same pause action, creating a double-toggle risk. The HUD remains the single pause owner and retains map, save and menu actions. Clean rebuild #581 (run ID `51032746734`) **passed** all configured checks against the checkpoint and single-pause-owner changes, including save/resume regression, main-scene startup, district geometry and diagnostic capture/upload. Android development build #189 (run ID `51032746353`) **passed**: native updater bridge AARs built, clean Godot project imported, development APK exported and uploaded. Artifact `GOOD-AND-EVIL-Android-Development-189` (27,246,461 bytes; artifact digest SHA-256 `a02f6c04ac572b8d3b1db409ee1a115eca76867e38dcf59fe3b1028a1ff3540c`; expires 2027-01-21). This is development-signed, not production, and device acceptance remains outstanding.
- Input focus-loss inspection found that the mobile control layer released held buttons but could leave queued touch press edges behind. Commits `fef8d906` and `e3f09ddc` add a complete `InputIntentRouter.clear_touch_state()` reset and call it on application/window focus loss. Commit `71e95d85` adds a regression test for touch movement, held actions, one-shot edges and stale-edge clearing; commits `59c466dd` and `04ca47b3` add it to clean rebuild and Android export validation. Clean rebuild #593 (run ID `51033167624`) **passed** all configured steps, including touch/hardware input regression, save/resume, character assembly, updater security, content activation and district diagnostics. Android development build #201 was queued at that checkpoint; its final result must be checked separately.
- No approved production district art pack has been published. The successful diagnostic is a CI validation artifact, not final environment art.
- No production merge, production signing, or production release has occurred. A development artifact must not be treated as the permanent APK.

## Active work order

1. Finish and verify the current Android development export.
2. Inspect the exact runtime model and catalog contracts before wiring downloaded GLBs into gameplay. Do not assume a full character GLB is interchangeable with modular body/head/hair/outfit assets.
3. Complete CI verification of the district layout consumer and atomic replacement, then prepare the first signed district content pack with approved building/environment GLBs and its JSON layout; character modular assembly still needs actual production body/head/hair/outfit assets and rigged scenes.
4. Connect district and character catalog consumers to those mappings and verify the full install → activate → resolve → instantiate path.
5. Replace diagnostic/blockout visuals only with reviewed, licensed assets that meet the production visual brief.
6. Close production updater credentials and release gates separately; never install a temporary development-signed APK as the permanent app.

## User involvement / external gates

The user must complete secure credential provisioning in GitHub Actions when production release preparation reaches that gate. Required secret names are documented in the production workflow/runbook; secret values must never be pasted into chat. The user must also perform or authorise final real-device install/update acceptance and approve final visual assets. These are genuine external gates, not tasks to mark complete by assumption.

## Reporting rule

Every substantial work update must name the milestone ID, what changed, what evidence passed, what remains, and whether user action is required. Keep this file current on the staging branch as evidence changes. Never merge to production without explicit permission.

- HUD usability correction: commit `c091a2772e4fab12e4ce30bce91d6afff5115fe2` now displays mobile-specific movement/look/pinch/action guidance instead of keyboard-only instructions, and restores that guidance after the interaction prompt clears. Clean rebuild #596 (run ID `51033738571`) is running against this change; do not mark it verified until the run completes. Android development build #204 is pending.


## Verified update — 2026-12-22 (latest staging revision)

- Clean rebuild #596 (run ID `51033738571`) **passed** all 23 substantive steps after the mobile HUD guidance change. Clean rebuild #597 (run ID `51033829975`) **also passed** all 23 steps on staging revision `23dbd2770dd61541900c12be6e8f9e2cf99277cb`. This verifies the current clean source, including touch/hardware input, save/resume, updater, character assembly, content activation, startup, district geometry and diagnostic capture/upload. It does not replace phone/device acceptance.
- The legacy hero compatibility audit #171 (run ID `51033830072`) **passed**. It checked out the exact earlier source branch and copied desktop and mobile GLBs byte-for-byte into a clean Godot 4.4.1 evaluation project. Both imported successfully with one mesh instance, one Skeleton3D with 69 bones, 25 animation clips, all five required locomotion/action checks (idle, walk, run, jump, wave) true, and zero import warnings. Desktop source SHA-256: `9fefd17394db1be28900009d29600d6f9e2f536a65170535615cad8bc1fa5648`; mobile source SHA-256: `7c6e05bc11bcdea13fa738ade16504afd3e4ea27a4d81be45e63f186bbe83b6c`. The audit artifact is `good-and-evil-legacy-hero-import-audit` (artifact ID `17536253691`, expires 2027-01-05). This is compatibility evidence only: it does not prove visual quality, licensing/ownership, male/female body variation, morph support, or production rig suitability. **Do not integrate or approve either GLB until source rights and visual/rig suitability are established in the decision register.**
- Android development build #205 (run ID `51033830104`) is currently in progress on the same staging revision. Do not mark it passed until its APK export, signing, integrity checks and artifact upload all complete. Build #204 was cancelled by overlapping newer workflow activity; it is superseded by #205.
- District diagnostic artifact from clean rebuild #597: `good-and-evil-district-diagnostic` (artifact ID `17535872373`, SHA-256 `932dfc18050ec5d566fb60f900ecf2e41506c1fd87b4c8a622baf5bd51e62709`, expires 2027-01-05). This remains a diagnostic of the current blockout/candidate, not approved final district art.
- No production merge, production signing, or production release has occurred.


## Verified update — 2026-12-22 (Android #205 and character source audit)

- Android development build #205 (run ID `51033830104`) **passed** all steps, including native updater bridge AAR compilation, Godot import, APK export, APK ZIP integrity, signature verification and artifact upload. Package `com.elohims.goodandevil.dev`, version name `0.1.0-dev`, version code `205`. APK file size: 78,945,032 bytes; APK SHA-256: `4ca427b9984ef940f9794fbca0d8f9f2418cc3e12b035e6a7c7f48cd6c2224f1`. Development certificate SHA-256: `3320cc5e6ec2c8468238a791e696ee793653acc7e6746af1f14af96d04eb9f7d`. Artifact `GOOD-AND-EVIL-Android-Development-205`, ID `17536648678`, compressed artifact digest SHA-256 `6694c0e71eee2926a3dd4a69b240ed2c03b2f34d2798216f57b5da44c89552b4`, expires 2027-01-21. The workflow checked out PR merge commit `e9dc2e776cf8385bec7aa280ebec00b4b36f900d`, whose parents are production base `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51` and staging head `23dbd2770dd61541900c12be6e8f9e2cf99277cb`. This is a development APK, not production signed.
- Created `docs/SOURCE-COMPARISON-DECISION-REGISTER.md` to record clean-vs-legacy source decisions and hero acceptance gates. The legacy desktop/mobile hero variants both import in Godot 4.4.1 with 69 bones and 25 clips, but GLB inspection found zero morph targets. They remain evaluation candidates, not approved production player assets.
- Checked the legacy hero provenance record and pinned upstream Ara asset notice. MakeHuman-derived character assets are documented as CC0 1.0; generator source is MIT; the project-authored hoodie/cross patch is held in the repository. Provenance is documented, while visual, rig deformation and gender/body acceptance remain open.
- Strengthened the MPFB candidate pipeline to record gender macro settings, mesh/skin counts, vertex counts and morph-target metadata, and to validate that male/female macro values are correct. Dual-character workflow #97 (run ID `51035259480`) is currently in progress; the earlier #96 attempt was superseded by the updated run. It must pass generation, Godot import, diagnostic renders and artifact upload before candidate assets can be reviewed.
- Android development build #208 (run ID `51034976585`) was still in progress at the last check. Build #209 and #211 are subsequent runs for newer staging revisions; do not treat them as complete until their own APK verification and artifact uploads finish.
- No production merge, production signing, or production release has occurred.


## Verified update — 2026-12-22 (dual-character review and Android #209)

- MPFB dual-character accessory evaluation #97 (run ID `51035259480`) **passed**. Artifact `good-and-evil-mpfb-dual-character-accessory-candidates` (ID `17537176614`, 67,055,469 bytes, digest SHA-256 `a5b1d41ebced07637de019b47a5e05027523f5496701776eea1e2f08d993ded2`, expires 2027-01-05) contains four imported candidates and 16 diagnostic renders. Male and female MPFB body foundations use different gender macro values and both export two macro/body morph targets. Neither exports locomotion clips.
- Visual inspection found that the clothing-only variants show distinct male/female body silhouettes, but are still basic evaluation models. The all-accessories variants have visibly broken hair/accessory placement; eye appearance is blank/pale, and there are neckline intersections. Current accessory variants are rejected for this revision; clothing-only variants remain held as body/fit references. No hero asset is approved or integrated.
- Decision register updated with HERO-04 through HERO-07 and specific defect findings. Workflow expanded to test hair, eyes, eyebrows and eyelashes independently for both body foundations, in addition to clothing-only and all-accessories. This isolates the defective attachment category before attempting a correction. The expanded workflow is awaiting its next run.
- Android development build #209 (run ID `51035223549`) **passed** all workflow checks: updater AAR build, Godot import and regression tests, APK export, ZIP integrity, apksigner signature verification, application ID and version-code checks, and artifact upload. Artifact `GOOD-AND-EVIL-Android-Development-209` (ID `17537757052`, 27,248,437 bytes, artifact digest SHA-256 `d3c8a5ec98c746d3e824945642d07a2984b0d3fd7c65fd66fcda9b405e0b0fe8`, expires 2027-01-21). APK file SHA-256 inspected from the artifact: `8b3389eb951d91c046dfe1c2c3a4cd83ac0ead7e09236a6fe699a5f4a981d0bc`. It uses temporary development signing and package `com.elohims.goodandevil.dev`; not a production APK.
- Android build #208 remained in progress during the last check; build #214 is queued against staging revision `6e552de2ba8508ef63dd27ceb4a5b0874a746dab`. Do not report either as passed until all export, signature, package/version and upload steps complete.
- Clean rebuild #605 passed all 23 substantive checks on revision `ee00dd6a0cc5dbdb3b5f05f908f782488f1731c9`. Clean rebuild #606 is running against the newer documentation/decision-register revision.
- No production merge, production signing, or production release has occurred.


## Verified update — 2026-12-22 (clean rebuild #608 and accessory-isolation rerun)

- Clean rebuild #608 (run ID `51037094831`, revision `b76655ad7999f717bbf443d00ce833ce7994f92a`) **passed all 23 validation stages**. Coverage included updater manifest contracts, appearance/assembly, atomic save/resume, touch/hardware input, reusable character/district template factories, NPC assembly, content-manifest/security/archive checks, activated content registry, live district content activation/replacement, schema catalog, deterministic content-pack builder, main-scene startup, junction/pedestrian geometry and district architecture geometry. Artifact `good-and-evil-district-diagnostic` (ID `17538185963`, 143,393 bytes, SHA-256 `dbbc3842ac01dac36bfd2475c05b5074bd1fa1034bd7c8d7edc9c5bbf3ca9f40`) was visually inspected. It is a functional geometry blockout, not a finished city: four simple building masses, roads, junction and crossings are present; detailed street-level architecture and dressing are absent.
- Character accessory evaluation #98 (run ID `51036933882`) successfully generated and Godot-import-tested 12 GLBs (male/female × six accessory profiles). Artifact ID `17538251029`, 114,872,019 bytes, SHA-256 `786d6e7d27bfd14cb4aad11c72f4d2fa5bcd61f0b20af1a259a7b1d4a4f2b715`, expires 2027-01-05. Inspection uncovered a workflow coverage defect: only clothing-only and all-accessories were rendered, leaving 32 of the intended 48 diagnostic views absent. Therefore the isolated accessory profiles are not yet visually evaluated.
- Corrected the MPFB workflow in commit `d50d37dc05cae7d0f048d2c77f2b2ea944df1ece` so all six profiles for both foundations receive four Godot diagnostic views (48 expected). The new run must pass and its actual images must be inspected before accessory-specific fixes or approvals.
- Android development build #216 (run ID `51037094834`) was still pending at last check with no job assigned. Do not count it as a completed build. The latest fully verified APK remains development build #209, not production-signed.
- No production merge, production signing, production release, or physical-device acceptance has occurred.


## Verified update — 2026-12-22 (accessory isolation #99 and Android #217)

- Character accessory-isolation evaluation #99 (run ID `51038674041`) **passed** generation, Godot import and the expanded 48-image diagnostic render/upload workflow. Artifact `good-and-evil-mpfb-dual-character-accessory-candidates`, ID `17538103424`, 119,433,511 bytes, digest SHA-256 `0b5e55471368b8e39a23d1252bbf0511fedfa087c3d50d21ad500e8ce3421a7d`, expires 2027-01-05. All six attachment profiles were rendered for both foundations (full, portrait, face and rig). Actual images were inspected. The isolated hair profiles and all-accessories views still show visibly detached/poorly fitted hair; both foundations show pale/blank-looking eyes; the female all-accessories view also shows neckline/clothing intersection artefacts. Therefore the current accessory variants remain **not approved**. The workflow pass confirms generation/import/render coverage only, not visual acceptance. Candidate exports still contain no locomotion clips; the rig/deformation pass remains open.
- Android development build #217 (run ID `51038682920`) **passed** its workflow and uploaded artifact `GOOD-AND-EVIL-Android-Development-217`, ID `17538782703`, 27,248,584 bytes, compressed artifact digest SHA-256 `2c13a68c13ba0633b3734ce43fd5a5bdbdc7721f797d141e534eaf428e3866de`. Extracted APK: `GOOD_AND_EVIL_DEV.apk`, 78,945,064 bytes, SHA-256 `08c91c2c0ae8901dee04d5db7672b0a60a62389c8267a11a8953f5c12c315038`. Package `com.elohims.goodandevil.dev`, version code 217, temporary development signing, source commit `85cce35cb8b5f6634943b64325b5c164d8805b70`. This is a successful development export only; it is not production signed and does not establish physical-device in-app update acceptance.
- Android development build #219 (run ID `51038768726`) is the next queued/newer revision and was still running at this checkpoint; it has not been counted as passed.
- Clean rebuild #611 (run ID `51038768778`), clean project validation #489 (run ID `51038768729`) and legacy hero compatibility audit #184 (run ID `51038768767`) all **passed** on the latest recorded revision. Legacy audit success is import compatibility only, not visual or production approval.
- No production merge, production signing, production release, or physical-device acceptance has occurred.


## Verified correction — Android development build #219 (2026-12-22)

- Follow-up inspection confirms Android development build #219 (run ID `51038768726`) has now **completed successfully**; the earlier checkpoint that described it as running is superseded. The workflow log confirms APK export, ZIP integrity, APK Signature Scheme v2 verification, application ID and version-code checks, and artifact upload all passed. Package `com.elohims.goodandevil.dev`, version code 219, temporary development signing, certificate SHA-256 `e8be52e9e1177dcda05b8a9a87dde02fd1dacb4caa62120dcc500b559f565727`, source commit `3d7d236f5f5970e0bcac9b95d08a52935e2fdbcb`. Artifact `GOOD-AND-EVIL-Android-Development-219`, ID `17538447781`, 27,252,000 bytes, compressed digest SHA-256 `dec2fef4ee6429ed8763c956596975c503078c735ba95826f64ab69963ba5203`. Downloaded APK is 78,945,064 bytes; SHA-256 `9c4e76f8bd31b5c22a399d47aadc8837ff31c99cfe4d2b9253985a8bc0b238e4`. This is still a development APK, not production signed; no physical-device installation/update acceptance is implied.


## Batch verification — 2026-12-22, diagnostic instrumentation revision

- Commit: \`fd493b8368e77dfd4a83708c6e8d637d557103a8\`.
- Clean Godot project validation run \`51041652431\`: passed. The clean project imported and all configured regression/geometry checks completed; district diagnostic artifact \`17539957162\` was uploaded (143,590 bytes; SHA-256 \`1e1b32cd6018ce335d1b29c40a74f636bb5b0a3e3acafc82687dd2be600aa1ac\`).
- Android development build run \`51041652391\`: passed and exported APK version code 223, package \`com.elohims.goodandevil.dev\`, temporary signing. Artifact \`17539412669\`; artifact archive digest \`187cbcf70b2c9bb058435c1cff04d2af195432804db9086b7e1c437b46f4af81\`. Extracted APK SHA-256 \`a5ed0a63e51691c2876d98f4ca7b38dded347856422e1ef2ebbaa9a98c6bb68c\`. This is a development build, not a production-signed release or physical-device acceptance.
- Expanded character evaluation run \`51041652403\`: still running at this record update, in the Godot 4.4.1 import-test stage. No artifact or visual pass recorded yet.
- Clean rebuild run \`51041652431\` passed on the diagnostic-instrumentation revision. No production merge/release.


## Verified implementation update — 2026-12-22 (gameplay integration batch)

- Staging commits `115437483f13caa0b92fa9e5ea686f22ba4a1068`, `a28ecf5f763d992d63f885367624c2e9d0496fe2`, `5e80e48ee8f2726154ef9c5c553002c4495e1e82`, `81227bad9e134dc1fe7aa8315b07bf480549e22e` and `c501b1e809a8bf12fd93752dd7650a1537424abd` implement the first event-driven gameplay integration batch.
- `InteractionTarget` now publishes the versioned `interaction.target_activated` domain event instead of relying on a direct signal connection to the mission director. It rejects missing event services/invalid event publication and preserves retry state during synchronous event handling.
- `MissionDirector` now subscribes to the domain event bus, validates the event envelope and player actor kind, and requires a valid player and save service. It commits mission/checkpoint data **before** marking the objective complete. If persistence fails, it resets the target so the player can retry. Successful completion publishes `save.progress_committed` and `mission.objective_completed` events; saved completion restores the target state after restart.
- Added `new-game/tests/test_gameplay_integration.gd` covering failed-save rejection, target retry, successful commit, checkpoint correctness, exactly-once event sequence and restart restoration. Added the test to the clean rebuild workflow.
- The target retry ordering was corrected after reviewing synchronous signal semantics: activation is set before publishing, so the mission handler can reliably release it when persistence fails.
- **Verification status: implementation committed; automated execution is not yet evidenced.** The GitHub connection available in this session can read and commit repository files but does not expose a GitHub Actions workflow-dispatch action. No run has appeared for the latest commit, and this record does not claim the new integration test passed. The next required gate is a clean rebuild run against `c501b1e809a8bf12fd93752dd7650a1537424abd`; fix any parse/runtime failures before expanding the chain.
- Production branch remains untouched. No merge, production release, or device acceptance is authorised or claimed.


## Verified implementation update — 2026-12-22 (gameplay integration CI)

- Follow-up commit `55fa562e6427c088c07e7697a2619cc93e4cc537` fixes two test-harness defects before accepting the integration result: reuse the project's existing `DomainEvents` and `SaveService` autoloads instead of adding duplicate nodes, and measure the event sequence relative to its initial value while accounting for the failed interaction event.
- Clean rebuild validation run `51169546564` checked out this exact commit. Clean import, updater manifest tests, appearance/assembly regression, atomic save/resume regression, and the new event-driven gameplay integration test have all reported **success**. The integration test specifically passed failed-save retry, successful persistence, checkpoint verification, event count and restart restoration.
- At the time of this record, the same workflow is continuing through touch/hardware input and the remaining template, NPC, content, startup and district checks. The overall clean rebuild is **still in progress**; do not report the entire run as passed until its final conclusion is successful.
- Current code commit: `55fa562e6427c088c07e7697a2619cc93e4cc537`. Production branch remains untouched; PR #26 remains draft and unmerged. No APK install or production release is authorised or claimed.


## Completed clean rebuild — 2026-12-22 (gameplay foundation)

- Clean Godot 4.4.1 validation run `51169546564` completed with **success** against code commit `55fa562e6427c088c07e7697a2619cc93e4cc537`.
- All configured stages passed: clean import; updater manifest; appearance/assembly; atomic save/resume; event-driven interaction and mission persistence; touch/hardware input; reusable character/district template factories; NPC modular assembly preflight/runtime; publisher signature/manifest security; platform/content manifest; content archive safety; activated runtime registry; live district activation and atomic replacement; catalog; deterministic content-pack builder; main-scene startup; district junction/pedestrian geometry; district architecture candidate geometry; diagnostic render and artifact upload.
- New gameplay integration test passed on the exact code commit. The test verifies a corrupt-save failure does not complete the mission, the target can be retried, a successful save commits the checkpoint before completion, the expected event sequence is emitted, and mission/target state restores after restart.
- District diagnostic artifact: `good-and-evil-district-diagnostic`, artifact ID `17595061080`, 144,121 bytes, SHA-256 `afe6f741db642795237dacde06dfb7cb2099666ed731a41bfadfddac50ed1df3`, expires 2027-01-05. This is geometry/scene evidence only; the district remains an unapproved blockout/candidate, not final realistic art.
- Clean rebuild run: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51169546564
- Android development export run `51169546558` is separate and still running at this checkpoint. No APK export/signature/artifact success is claimed yet.
- Production remains untouched; PR #26 remains draft/unmerged. CI success does not establish real-device controls, visuals, production signing, installer update or final acceptance.


## Android development export evidence — 2026-12-22

- Android development run `51169546558` completed successfully on code commit `55fa562e6427c088c07e7697a2619cc93e4cc537`.
- Uploaded artifact: `GOOD-AND-EVIL-Android-Development-274`, artifact ID `17594995804`, 27,260,024 bytes compressed, expiry 2027-01-21. The downloaded archive's SHA-256 matches GitHub's artifact digest: `4a44afe6e206a45658b721d36480666f35363b9f91f8b72eed3ccb2a52eb07c5`.
- Archive contains APK (78,956,921 bytes), export log, package/version metadata and build metadata. Package ID `com.elohims.goodandevil.dev`; version code `274`. Workflow passed APK ZIP integrity and `apksigner verify --verbose --print-certs` and enforced the package ID/version.
- **Important limitation:** build metadata says `Signing mode: temporary`. This build is signed, but the signing identity is ephemeral and is not suitable for reliable in-place updates of later development APKs. Do not present it as a production APK or as proof of the in-app update/install flow. Stable production signing secrets have not been exercised by this development workflow.
- Artifact is an Android development build, package suffix `.dev`; it is not a production upgrade for package `com.elohims.goodandevil`.
- APK export log also reported `ERROR: No project icon specified`. Inspection found the existing GOOD & EVIL brand SVG under the legacy `game/assets/branding` tree but it was not wired into `new-game`; exported APK therefore lacked the intended configured app icon.
- Corrective commit `b810d139e9d7fd5252ff6976221d33ced4e4680c` copies the existing approved brand SVG into `new-game/assets/branding`, sets `application/config/icon` in `project.godot`, and adds a CI guard requiring the configured icon file. Fresh clean rebuild and Android export runs are now executing against this correction:
  - Clean validation: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51171967715
  - Android development export: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51171967934
- Do not use the earlier artifact as the user-facing install candidate; await branded rebuild, then separately resolve stable signing before any repeatable updater acceptance.


## Player/camera/control foundation batch — verification pending

- Staged commit `ee02fafa4f91d42fb9a70b3ab50462d55a1c5047` decouples the third-person camera rig from the player body's yaw while retaining smoothed world-position follow. This prevents player turning from dragging the camera orbit with it.
- Player facing interpolation now uses an exponential time-based blend to avoid frame-rate-dependent overshoot.
- Added `new-game/tests/test_player_camera_controls.gd` to exercise camera-relative movement vectors, player movement, sprint, jump, camera yaw independence/follow, zoom/pitch bounds, keyboard/gamepad mappings, touch+hardware vector combination and one-shot touch action edges.
- Added this integration test to both clean Godot validation and Android development build workflows.
- These are implementation changes only until the new CI runs finish; do not mark the control milestone passed until the exact commit's test reports success.
- Clean validation run: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51172486239
- Android build run: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51172486339
- Production branch remains untouched. No device acceptance is claimed.


### First controls CI attempt — defects found and corrected

- The first integrated controls test run `51172486239` failed at the new test stage. Logs exposed a real load-path issue: `mobile_touch_controls.gd` referenced the `InputIntent` autoload as a parser global, which was unresolved in the headless SceneTree test; the touch node then loaded only as a plain Control and the player's signal hookup failed.
- The same test's camera-follow assertion relied on wall-clock frame deltas in an unthrottled headless test loop, making the smoothing assertion nondeterministic.
- Corrective commit `d5513df58ae0c012b2cd4071d86e5ab3d0e73a71` changes touch routing to resolve `/root/InputIntent` explicitly, adds a guard for the camera touch signals, and advances the camera follow calculation with a fixed test delta. It also asserts that the mobile control node exposes both look and zoom signals.
- These fixes are awaiting a fresh CI result. The first failed run is retained as evidence; do not report the control milestone as passed until the new run succeeds.


### Second controls CI attempt — runtime checks reached jump

- Corrected run `51172766405` compiled the touch-controls script successfully, passed its new look/zoom signal assertion, passed camera orbit independence and follow, passed forward movement and sprint, and passed the grounded-state precondition.
- It then failed only because the test read the jump velocity immediately after `SceneTree.physics_frame`, which is emitted before the player's `_physics_process` consumes the input edge. The runtime controller had not yet processed that tick when the assertion ran.
- Commit `7e367b0684517305f6bb003d6c331aa57db770cc` waits through the next physics-frame signal before reading the jump result. This is a test synchronization correction, not a weakening of the jump behavior check.
- Fresh CI is running against the corrected test; movement/camera/control acceptance remains pending until it passes.


## Verified player/control foundation and branded Android export — 2026-12-22

- Latest full clean rebuild run 51172979784 completed success on PR head f624747df023e6737e1bec522d3b27010ac2b797. It passed clean import, updater contracts, appearance/assembly, save/resume, event-driven interaction persistence, touch/hardware input, integrated player/camera/control regression, NPC assembly, publisher signature/manifest, content security/runtime/catalog, deterministic pack build, startup, district geometry, diagnostic capture and artifact upload.
- Integrated player/camera/control regression passed: camera orbit remains independent of player yaw; camera position follows the player; forward movement, sprint and jump work; mobile touch controls expose look/zoom signals; keyboard/gamepad mappings and touch+hardware input combination are validated.
- Camera rig is top-level with explicit world-space follow; player turn interpolation uses exponential time-based smoothing. Mobile touch router resolution uses the /root/InputIntent node path rather than an unresolved parser-global reference.
- Android development run 51172979778 completed success on the same PR head. All 24 build steps passed, including branded icon guard, control regression, Android Gradle build, APK export, signature verification and artifact upload.
- APK artifact GOOD-AND-EVIL-Android-Development-289, ID 17594528255, archive size 27,833,593 bytes, SHA-256 99a376d44e23a058f27a4cd7bcab788663d4228e1e92114ae03b2fe02cdb5865, expires 2027-01-21. APK size 79,516,576 bytes; package com.elohims.goodandevil.dev; version code 289.
- Export log confirms Android picked up res://assets/branding/good_and_evil_icon.svg; inspected launcher icon PNG shows the GOOD & EVIL emblem. The previous missing project icon defect is gone.
- APK ZIP integrity passed; apksigner verify passed with one signer and APK Signature Scheme v2; package ID and version code matched the expected development identity.
- Signing limitation remains: workflow metadata says temporary; DEV signing secrets are empty and the build generated a temporary Android debug keystore. This is a valid signed development APK for a fresh install, but it is not stable across workflow runs and cannot serve as a repeatable in-app update candidate. Do not present it as production or updater acceptance. Establish a dedicated persistent development signing key before installing a build intended for subsequent in-place updates.
- Clean validation: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51172979784
- Android export: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51172979778
- Artifact: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51172979778/artifacts/17594528255

## Remaining acceptance gates

1. Persistent development signing identity, then physical Android fresh-install and update/rollback/cancel/retry acceptance. Production signing and release still require their own isolated workflow and explicit approval.
2. Reusable NPC dialogue logic and a real NPC actor integration; current NPC appearance profile/assembly is data/preflight only and no approved authored NPC mesh/rig scene is claimed.
3. Character visual assembly and male/female rig compatibility against approved assets.
4. Final district/world art, realistic population and performance acceptance. Current district geometry remains a candidate/blockout.
5. Final integrated gameplay acceptance on physical Android and PC; CI is not a substitute for device testing.


## NPC dialogue foundation and Android build — 2026-12-22

- Code revision b1ee959c8050b06cbba11b8a64079caec5900480 adds a reusable NPC dialogue actor contract, strict branch-definition validation, one-session dialogue director, versioned domain events and a functional HUD choice panel with world pause/resume. Player identity is now explicit through the player group; mission interaction events no longer infer every CharacterBody3D is the player.
- Dialogue data is bounded (64 lines, 8 choices per line, 600 characters per line/choice), requires unique IDs, validates branch targets and rejects unreachable lines. The session limits transitions to 64 and rejects invalid choices/non-player actors.
- NPC dialogue integration test passed: player-only start, invalid definition rejection, branch selection, choice display, event sequence, pause/resume and safe close. No placeholder NPC mesh/rig was introduced; actual authored NPC scene/visual acceptance remains open.
- Clean rebuild run 51175048086 completed success on exact revision b1ee959c8050b06cbba11b8a64079caec5900480. All configured stages passed, including integrated player/camera/control and NPC dialogue tests, save/mission persistence, updater/content security, NPC assembly, startup and district diagnostic.
- Android development build run 51175048089 completed success on the same revision. All 25 build steps passed, including native updater bridge, project import, branded icon guard, controls/NPC dialogue tests, APK export, ZIP integrity, apksigner verification, package/version checks and artifact upload.
- APK artifact GOOD-AND-EVIL-Android-Development-295, ID 17597092775, archive size 27,850,001 bytes, SHA-256 613d67e1f903c0611ab9c31f1ab20a500513b98ed25b63cd0d775d9ed0b4ac88, expires 2027-01-21. APK size 79,534,218 bytes; package com.elohims.goodandevil.dev; version code 295.
- APK signer: one signer, APK Signature Scheme v2 verified, DN CN=GOOD AND EVIL Development, O=Elohim, C=NG; certificate SHA-256 31a90ff5e2d8a0df962e758316e480d153e6cbbb1826a6df759af9079840a1d7. The exported launcher icon is the GOOD & EVIL emblem; no missing-project-icon error remains.
- Signing mode remains temporary because GAE_DEV_KEYSTORE_BASE64, GAE_DEV_KEYSTORE_PASSWORD and GAE_DEV_KEYSTORE_ALIAS are not configured. Do not use this as a repeatable in-app update candidate or production APK. A separate persistent development keystore must be created and stored in those GitHub Actions secrets before device install/update acceptance.
- Clean validation: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51175048086
- Android export: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51175048089
- Artifact: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51175048089/artifacts/17597092775

## Current visual/source decision — 2026-12-22

- The actual district diagnostic artifact 17597106877 is a blockout/candidate: a simple junction, crossings and low-detail building masses. It confirms scene/geometry diagnostics only and is not accepted final city art.
- The clean project asset tree currently contains the branded application icon but no approved production hero or district art set. Legacy hero desktop/mobile GLBs import successfully, each with one 69-bone skeleton and 25 animation clips; direct GLB inspection shows 15 material primitives, 12 embedded textures and zero morph targets. The variants are not proof of distinct male/female body foundations, facial/body customization, or deformation quality.
- Decision remains HOLD for legacy hero and district integration pending proper Godot-rendered visual review, body/rig/deformation review, licensing provenance, modular assembly compatibility and Android performance. Keep clean runtime architecture; do not copy legacy project wholesale.


## Verified checkpoint — 2026-12-22 (recovered assets + Android dev build #303)

Working branch: `audit/clean-production-source-register`; staging PR #26 remains unmerged. Production branch untouched.

- Clean Godot rebuild #693 (run ID `51177369924`) **passed** all 27 substantive validation steps on staging head `ca03e1c405a51421c9ed00957061c936190044e4`. This includes clean import, updater contract, appearance/assembly, save/resume, event-driven mission persistence, touch/hardware input, player-camera-controls integration, NPC modular assembly, NPC dialogue/UI, the newly persisted desktop/mobile hero and district GLB imports, runtime character assembly, manifest/security, content pack integrity, content runtime activation, catalog, startup and district geometry/diagnostics.
- Legacy hero compatibility audit #? (run ID `51177370002`) **passed** on the same staging head. The downloaded report confirms both desktop and mobile hero variants import in Godot 4.4.1 with one mesh instance, one 69-bone Skeleton3D, 25 animation clips, all required Idle/Walk/Run/Jump/Wave clips, and no import warnings. This is structural evidence only; no visual deformation or gameplay-quality acceptance is claimed.
- Recovered binary package is persisted in `new-game/assets/recovered_candidate/`: hero desktop/mobile, district desktop/mobile, environment resource, HDRI, licence/readme records and review-only manifest. Exact original Git blob objects were reused; runtime activation remains disabled pending visual/licence/Android review.
- District diagnostic artifact `good-and-evil-district-diagnostic` ID `17595784158`, SHA-256 `8c66b8d31207c1c3220e4085794e7220498239a5e3bc30a470ed842b556fef57`. Visual inspection confirms the scene is a low-detail blockout: junction/crossings/building masses exist, but street dressing, building detail, density and realistic finish are not acceptable yet.
- Android development build #303 (run ID `51177369964`) **passed** export, APK ZIP integrity, apksigner verification, package-ID and version-code checks; artifact ID `17598756058`, 109,264,630 bytes, expires 2027-01-21. It is explicitly **temporary-signed**, package `com.elohims.goodandevil.dev`, version code 303. It is not the production package and is not suitable as an update to a production install. Do not install as the requested release APK.
- Provenance note: this Android workflow ran for PR #26. GitHub's workflow SHA was the synthetic PR merge commit `ec8e8031de829a19321413afc922fea072b2bbb8`, while the PR head was `ca03e1c405a51421c9ed00957061c936190044e4` and base was `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51`. The APK metadata's former single `Commit` label was ambiguous. The development workflow is being corrected to record event, workflow SHA, checked-out commit, PR head and base separately, and to run the recovered-asset import test before export.
- Still open: visual review of hero/body deformation and animations; separate male/female production rigs/morphs; replace district blockout with reviewed detailed art; connect approved assets to runtime; real Android device interaction/performance/install/update acceptance; stable production signing and signed manifest publication. No production merge or release authorised.


## Scope recovery update — 2026-12-22

The historical recovery audit found that the established product scope is wider than the original A2/A3/A5 labels implied. The controlling detail is recorded in `new-game/docs/SOURCE_COMPARISON_AND_DECISION_REGISTER.md`, section 8.

- **A2 controls:** the target is the established hybrid gesture/button interaction language, not the current fixed-button touch overlay alone. Floating adaptive movement, independent camera, pointer ownership, tap/hold/drag/swipe, contextual action constellation, accessible button alternatives, handedness/settings, device awareness and shared semantic actions must be reconciled. Keyboard/gamepad declarations and CI tests are not physical-device acceptance.
- **A3 character:** male and female authored foundations, facial/body choices, face presets, skin/hair/clothing compatibility, saved appearance and facial performance remain required. Current 2D creator preview is diagnostic only; neither candidate GLB is approved.
- **A5 NPCs:** role/age/appearance variety, schedules, relationships, needs and context reactions are part of the living-world scope. NPC dialogue flow tests do not prove the full NPC ecosystem.
- **World interaction:** contextual posture/traversal, sit/stand and usable props require authored anchors, animation support and collision checks. Locked/unlocked doors and streamed interiors exist in historical Godot source but are not confirmed integrated into the current `new-game/` runtime. Window entry/fragile glass is not confirmed in source and remains an explicit design extension.
- **World engines:** time, world, reality, environment, event, character, behaviour, population, interaction, animation/expression, story, progression, property, save, content and presentation systems must be tracked as domains and integrated through clear contracts; architecture documentation is not implementation evidence.

### Latest Android development workflow checkpoint

- Run #310 (ID `51180326636`) on audit commit `4457d9d2d359e51b6e3879aec21ee582f477ff8e` completed successfully.
- All 26 substantive workflow steps passed, including native updater AAR build, clean Godot import, recovered hero/district candidate import, character appearance contract, platform/manifest contract, app-updater contract, input intent, player/camera/control integration, NPC dialogue flow, content installer/registry/catalog, Android APK export and artifact upload.
- Artifact: `GOOD-AND-EVIL-Android-Development-310`, ID `17596859722`, 109,264,775 bytes; SHA-256 `e95caeda157c0a9929a75c9649961c3776c574cbed03089b5bb6febc75caa11e`.
- This is a development APK with development package identity/signing. It is not the production APK and does not establish signed production-manifest publication, safe upgrade over the production installation, or real-device update acceptance.

**Preview gate remains:** do not call the first preview the complete update-ready app until the production updater path and the intended playable visual slice have passed their own acceptance gates. A development artifact can be used for engineering checks only; it must not be represented as proof that the in-app update is final.


## Architecture direction update — 2026-12-22

The full-game foundation is now explicitly engine-first. See `new-game/docs/INTERCONNECTED_WORLD_ENGINE_ARCHITECTURE.md` and section 9 of the source decision register.

- Entity Engine: common living-entity identity and lifecycle for humans and animals.
- Character Engine: human specialisation with separately authored male/female foundations.
- NPC/Behaviour Engine: reusable schedules, needs, decisions, social and contextual reactions.
- Time + Event + Environment: coordinated clock, weather, lighting, storms and world reactions.
- Population/Reproduction: bounded households, births, inheritance, age progression and generations.
- World/Spawn: regions, placement, templates and population budgets.

This is an architecture decision, not a completion claim. Existing scripts and partial systems must be inventoried before reuse; contracts, cross-engine tests, performance limits and actual Godot runtime evidence are required.

**Character pipeline hold:** the current Ara workflow generates one protagonist and is not the dual-foundation Character Engine. Its output remains isolated and unapproved; the legacy Rebel is not a source mesh or design base.

### Revised full-game milestone B7 — World simulation
Status remains **Not started** for the integrated engine system. The existing clock/event/NPC foundations are candidates for audit, not proof of the complete system. Required sequence: contract foundation → Entity/Character → Behaviour/NPC → Time/Event/Environment → World/Spawn/Population → bounded reproduction/lifecycle → cross-engine runtime and performance acceptance.


## Time Engine decision — 2026-12-22

Proposed default: **4 real-world hours per 24-hour in-game day** (6× world-clock rate; one game hour per 10 real minutes). This is a configurable starting point pending playtest acceptance, not a hard-coded final. Time Engine owns the authoritative clock; World Orchestrator coordinates simulation; Environment owns weather/lighting state; Event Engine coordinates occurrences and consequences. Offline progression must be bounded, deterministic and safe against clock anomalies and unbounded population growth. See `new-game/docs/TIME_ENGINE_SPECIFICATION.md`.


## GOD Mode engine foundation batch — 2026-12-22

- Time Engine naming collision fixed by removing the redundant global class name; the autoload remains the authoritative runtime singleton.
- Offline catch-up is now capped by both the four-hour wall-time ceiling and the real-time equivalent of one in-game day at the active clock rate.
- The Time Engine contract test now checks the baseline 6× rate, exact day rollover, invalid inputs, disabled offline progression, and the one-day ceiling at the maximum supported 24× rate.
- Clean Godot validation run `51189459287` completed successfully on the corrected Time Engine commit. This confirms the clean import and configured test suite at that revision.
- Added shared living-entity contracts: versioned `EntityIdentity`, reusable `EntityDefinition`, and weak-reference `EntityRegistry` with duplicate protection, definition matching, explicit unregister, and tree-exit cleanup.
- Added `test_entity_registry.gd` and inserted it into clean validation. Its result is pending the next CI run; do not mark the Entity foundation accepted until that run passes.
- The entity registry is not yet an autoload and is not yet wired into Character, NPC, Species, Population, save/load or world spawning. Those connections remain subsequent acceptance work.
- Production branch remains untouched; PR #26 remains the staging review path.


## GOD Mode — species and character foundation contracts — 2026-12-22

- Added a versioned SpeciesDefinition contract for animal-specific identity, capabilities, needs, locomotion, reproduction mode, lifespan and visual/audio definition references. It remains data-only and does not pretend to supply meshes, rigs or behaviours.
- Added CharacterFoundationDefinition metadata requiring distinct male/female foundation IDs and distinct authored base-scene paths, while allowing shared higher-level rig-family infrastructure. This enforces the design rule that the female body is not a renamed or rescaled male base.
- Added automated contract tests for valid/invalid species data and independent male/female foundation metadata; inserted the test into clean Godot validation.
- These are contract foundations only. The referenced example scene paths are test metadata, not created or approved production assets. Actual authored male/female meshes, skeletons, deformation, clothing fit, animation and visual acceptance remain open.
- Validation is pending the workflow triggered by these commits. Do not mark this batch accepted until its CI run passes.


## GOD Mode — reusable NPC needs and goal engine — 2026-12-22

- Added a reusable, versioned NPC behaviour profile with bounded need definitions and semantic goal/action definitions. Validation enforces unique IDs, defined need references, valid thresholds/weights and finite time-based decay values.
- Added deterministic need-state initialization and progression using elapsed **game hours**, not frame counts. Invalid/negative elapsed time is rejected; needs are clamped to [0,1].
- Added utility-based goal selection with context-tag gates and deterministic tie-breaking. The engine returns semantic action IDs; it does not directly move actors, navigate, animate, or fabricate behaviour assets.
- Added automated tests for profile validation, time-based need decay, invalid time rejection, context gating, goal ranking and invalid references; inserted into clean validation.
- Integration remains pending: connect selected actions to NPC navigation, interaction, animation, schedules, relationships and persistence. No NPC is yet claimed to autonomously live a complete daily life from this contract alone.
- Validation is pending the workflow triggered by these commits.


### Live NPC life runtime integration (2026-12-23)
- Added a reusable NPC life component to the shared dialogue actor scene. Configured actors register through the Entity Registry, initialise needs from a reusable behaviour profile, consume authoritative Time Engine deltas, select context-valid semantic goals, and unregister on exit.
- Added validated NPC life-state persistence and profile-matched restoration. Saves include normalised needs, profile ID, semantic goal ID and saved world-time reference; invalid state is rejected. Restoration reevaluates the goal instead of trusting a stale saved action.
- Added a live animal Species runtime component that validates species/entity contracts and registers the animal through the same Entity Registry. It exposes species capabilities, needs and locomotion modes to dependent systems.
- Added isolated NPC save/restore and animal registration regression tests to clean validation.
- Added an Environment Engine for weather state, day-phase response, lighting/visibility/wetness presentation data; Time Engine remains the sole clock owner.
- Added a World Event Engine with bounded scheduling, duplicate-ID rejection, deterministic due-time ordering and a weather-change event integration path.
- Remaining: full offline elapsed-time reconciliation, shared population save orchestration, schedules/relationships/perception, navigation/action execution, animation/audio/feeding, reproduction lifecycle, renderer/audio consumers for environment state, and actual animal/character art. No production release or asset acceptance is implied.
- Validation: clean Godot rebuild run `51195132708` passed all 34 steps, including the integrated Time–Event–Environment test, NPC behaviour and live NPC save/restore, live animal registration, existing gameplay/updater/content regression, main-scene startup, district geometry checks and actual Godot district diagnostic capture/upload. This is CI evidence, not physical-device or artistic approval.


### Time–Event–Environment runtime integration (2026-12-23)
- Added EnvironmentState autoload; it consumes Time Engine phase transitions and owns weather/intensity plus presentation-facing lighting, visibility and wetness values.
- Added WorldEvents autoload; it owns bounded scheduled-event lifecycle and applies validated weather-change events through EnvironmentState without taking clock ownership.
- Added an integration regression covering past/invalid event rejection, scheduled rain, wetness response, event ID reuse rejection, clearing weather and day-phase transition.
- Validation run 51194379370 is pending. This is engine-state integration, not yet full visual lighting, particle/rain audio, NPC shelter/umbrella behaviour, season simulation or persisted event queue.


### NPC goal execution and environment reaction batch (2026-12-23)
- Added reusable NPC action targets with semantic action IDs and validated, bounded need effects.
- Added NPC Goal Executor to resolve the nearest compatible action target, assign a NavigationAgent3D destination, follow a valid navigation path, dispatch the action on arrival and return the resulting need effects to the NPC life runtime.
- Added a regression test for nearby target resolution, action dispatch, need restoration and executor completion. Navigation movement across a baked NavigationRegion and animation blending still require a dedicated scene-level integration test and authored navigation data.
- Next in this batch: connect weather/day-phase context from EnvironmentState to NPC goal eligibility so profiles can request shelter and other weather-appropriate actions. No umbrella, shelter animation, rain particles or audio is implied by context awareness alone.


### NPC goal execution and environment reaction implementation (2026-12-23)
- Added reusable semantic NPC action targets and an executor attached to the shared NPC actor scene. It resolves compatible targets, uses NavigationAgent3D when a navigation map is available, dispatches an action on arrival and applies validated need effects.
- Added all-of and any-of context gating to reusable NPC goal profiles.
- Added an EnvironmentState consumer that updates NPC context tags from weather and day phase, allowing profile-defined shelter goals to become eligible in rain or storms.
- Added dedicated clean-CI tests for nearby goal/action completion and weather-driven goal eligibility. Navigation movement over a baked world navigation region and animation/visual reactions are not yet validated.
- No production branch merge, APK build or release acceptance is implied.

### NPC navigation and animation wiring follow-up (2026-12-23)
- Latest clean validation exposed a test harness defect: the navigation test assigned untyped array literals to typed `Array[Dictionary]` profile properties, causing a runtime assignment error and timeout before navigation assertions ran. The test now constructs typed arrays and validates its profile before scene startup; the corrected integration passed in clean run `51204335982`.
- Added `NPCAnimationBridge` to the shared NPC actor and wired it to the goal executor's locomotion signal. It drives authored `Idle`/`Walk` clips or matching AnimationTree states only when present.
- Added a dedicated AnimationPlayer bridge regression test and inserted it into clean CI. This verifies signal-to-animation dispatch, not the visual quality of the still-unapproved hero rig or actual animation blending in a production scene.
- Current staging commit is audit-only; no production merge or APK release is authorised.

### Verified NPC integration milestone — 2026-12-23
<badge color="success">Clean Godot CI passed</badge>
- Root cause fixed: TimeEngine ticks were re-emitting unchanged NPC semantic goals, resetting NavigationAgent3D paths every frame. `NPCLifeRuntime` now notifies the executor only when goal/action identity changes and sends explicit cancellation when a goal becomes ineligible.
- Added `NPCAnimationBridge`, wired into the shared NPC actor, mapping executor movement/stationary state to existing authored Walk/Idle animations or AnimationTree states only when present.
- Bound `NPCDialogueActor.npc_id` to the shared Entity Engine identity; conflicting pre-existing IDs fail closed.
- Corrected typed profile arrays in navigation/environment tests and added diagnostic output to the navigation regression.
- **Clean Godot rebuild run `51204335982` passed** all configured validation steps on staging commit `b083a1d4ec921509591cfce1a6f7a21b5e09035c`. This includes NPC path-following/action effects, animation bridge, environment context, entity registry, species/character contracts, live animal registration, updater/appearance/save/mission/input/control regressions, recovered asset imports, content integrity/runtime, main-scene startup and district geometry/diagnostic upload.
- Status boundary: CI passed; production assets are not visually accepted; real Android/PC device acceptance is not established; updater production signing/install/update/data continuity remain open. PR #26 remains unmerged and production branch untouched.

### Persisted world-clock milestone — verified 2026-12-23
<badge color="success">Clock and save tests passed</badge>
- Added atomic `world_clock` snapshot persistence: world time plus Unix checkpoint, restored during TimeEngine startup and saved on application pause/close.
- Offline catch-up uses the tighter of the four-real-hour cap and one in-game day at the current rate. Backward wall-clock movement is clamped to zero; invalid snapshots are rejected.
- Updated save recovery so a valid clock-only save is recognised even before a character or mission profile exists.
- Added deterministic snapshot tests for offline disabled, maximum catch-up, backwards system clock and timestamped save/load. Clean validation run `51205052995` passed all configured steps on staging commit `aa3f655ba1a1774259502e939f765e508365bc29`.
- Still open: physical Android pause/resume/process-kill acceptance, long-session autosave policy, full NPC/population offline progression and population/reproduction lifecycle.

### Population and reproduction engine foundation — verified 2026-12-23
<badge color="success">Population CI passed</badge>
- Added versioned `PopulationProfile` contracts for human and animal demographics, age stages, reproductive age windows, reproduction mode, gestation, cooldown, regional population limits and daily birth budgets.
- Added `PopulationService` autoload, connected to EntityRegistryService and TimeEngine. Registered members age in game days, progress through infant/juvenile/adult/elder stages, and unregister with their entity lifecycle.
- Added bounded sexual/asexual reproduction request validation, parent compatibility/age/cooldown checks, daily and regional caps, gestation scheduling, deterministic inherited traits and one-shot offspring-ready spawn requests.
- Wired optional population registration into both `NPCLifeRuntime` and `SpeciesLifeRuntime`; profiles must be deliberately assigned per authored human/animal type.
- Added `test_population_engine.gd` covering population counts, reproduction limits, gestation, inherited traits, parent cooldown and offspring registration. **Clean Godot rebuild run `51205913094` passed** all configured checks on staging commit `6d35630c002e4932f84759c1ae9dcb69d1ac74d4`.
- Still open: persistent population snapshots/migrations, actual World/Spawn consumer and child scene creation, approved species-specific models/rigs/animations/behaviours, household relationships and long-run population performance. No offspring art is fabricated; `offspring_ready` is a spawn contract.

### Population persistence and streaming continuity — verified 2026-12-23
<badge color="success">Clean Godot validation passed</badge>
- Atomic `SaveService` snapshots now contain active and dormant population records, pending offspring and daily birth counters. Authored profile resource paths are restored and validated before reattachment.
- Region unload preserves the population record instead of deleting the resident. Returning actors reclaim stable entity identity and restore age, cooldown and inherited traits. Regional caps count active, dormant and pending members; `retire_member` is reserved for permanent removal.
- Pending offspring spawn requests are made replayable across restart until a real spawned actor is registered and `complete_birth` succeeds.
- NPC need state now reconciles elapsed authoritative world time on restore. Save recovery supports population-only saves and rejects invalid snapshots without overwriting valid data.
- Clean validation run `51209273136` passed on commit `10a297d5a31c0bfd37ca1d395db29943a8c428bc`; all configured validation steps completed successfully.
- Still open: scheduled long-session autosave cadence, actual authored World/Spawn actor scenes, approved offspring visuals/rigs/animations, household/relationship simulation, species-specific reproduction and long-run/device acceptance.

### Household and relationship engines — integration verified (2026-12-23)
- Added a separate bounded Household Engine for stable household identity, resident membership, household transfers, residence assignment, region assignment and snapshot restoration. Household Engine does not own demographics or reproduction.
- Added a separate bounded Relationship Engine for pairwise family, friend, acquaintance, romantic, rival, hostile and professional state. Affinity and trust are bounded to [-1, 1], familiarity to [0, 1]. It does not own dialogue, AI goals or animation.
- Registered both services as autoloads. Population registration now synchronizes residents into their declared household; parent IDs create family relationship records when an offspring actor registers.
- Added a shared atomic social snapshot section in SaveService, with strict validation, invalid-write preservation, pause/close save handling and dirty-state autosave. Household and relationship snapshots are stored together so one engine cannot overwrite the other's records.
- Added tests for household creation/transfer/residence/region changes, relationship updates and cleanup, snapshot round trips, invalid social save rejection, population-to-household synchronization and automatic parent-child family links.
- Initial isolated household/relationship contract batch passed clean Godot validation run `51210872968`. Expanded persistence and population integration passed clean Godot validation run `51212076993` on commit `514d76b5c2ac779bc4e25a643650267e7181e2f7`. The subsequent autosave-timer correction on commit `035ef7968d32c5818aa754e7189fe98a4f5af9cd` also passed both push-triggered validation workflows. The branch's current tip is documentation-only commit `a5bbe63d90d5885cf93f11a23aa1a385895980a1`; the latest tested code commit is therefore `035ef7968d32c5818aa754e7189fe98a4f5af9cd`.
- Remaining: household movement must coordinate with resident region ownership and capacity; broader relationship lifecycle/decay and social interaction consequences; family/household spawn restoration; actual World/Spawn actor creation from approved scenes; long-run and device validation. Production remains untouched.


### Household migration and World/Spawn bridge — 2026-12-23

- Fixed PopulationService.move_members_to_region so it builds the actual moving-member set, validates destination capacity, updates active and dormant records, and synchronises active identity region ownership.
- Corrected the household migration test setup so the destination household exists before its empty-household move is attempted.
- Added member_retired lifecycle propagation. Permanent resident retirement now removes household membership and relationship records; ordinary region unload continues to preserve resident continuity.
- Clean Godot validation run 51219946386 passed on commit a4186c22c335661cfd2207169386bf4eed4a93d4. Household/relationship, population/reproduction, save/resume, controls, updater, content activation, startup and district geometry checks passed; the complete workflow finished successfully.
- Added WorldSpawnCoordinator to instantiate authored Node3D actor scenes with exactly one NPC or animal life runtime. It clones identity resources, binds stable entity IDs and regions before activation, configures runtime profiles, verifies EntityRegistry and optional PopulationService registration, and rolls back failed activation.
- Added test_world_spawn_coordinator.gd for NPC and animal spawn, cloned identity integrity, transform/region binding, duplicate-ID rejection and registry cleanup. Added it to clean rebuild CI. The test profile was corrected to provide valid typed NPC need/goal definitions.
- Latest clean validation for this new World/Spawn test: run 51220228351 is in progress on commit 391f64dd899eabfb6e2e25442a64803e49db9a36. World/Spawn remains implemented but not yet CI-verified until this run completes.
- Still open: real authored human/animal actor scenes and approved meshes/rigs/animations; wiring population/offspring-ready requests to actual scene factories; region streaming/spawn budgets and long-run performance; visual and device acceptance. No production merge or release has occurred.


### Population-to-world actor scene catalog and birth bridge — implementation pending clean validation (2026-12-23)

- Added WorldActorSceneDefinition and WorldActorSceneCatalog as an explicit allow-list for authored population scenes. Definitions validate population/entity/identity compatibility, required human or animal runtime type, instantiable Node3D scene roots, exactly one life runtime, and a non-empty asset provenance reference. The catalog rejects duplicate profile mappings and does not generate substitute assets.
- Added WorldPopulationSpawnBridge to consume due offspring records and resolve only a matching approved scene definition. If the catalog, world parent, or actor spawn is unavailable, the pending birth is retained and can be retried through get_due_pending_birth_records; a failed or rejected spawn is rolled back.
- Made birth activation transactional: the actor runtime registers its shared entity identity first while population registration is deferred; PopulationService then exchanges the pending birth slot for a live resident via complete_birth; the runtime adopts that successful registration for later cleanup. Both human and animal life runtimes support this deferred path.
- Added deterministic male/female assignment for sexual offspring, carried it through pending-birth snapshots and restore, validated persisted values, and passed the sex into the spawned actor's population record. Asexual offspring retain none.
- Added test_world_population_spawn_bridge.gd to check missing-scene deferral, approved-scene resolution, retry, population-cap slot exchange and parent lineage. Added the test to clean rebuild CI.
- Earlier CI runs 51223543487 and 51223550722 exposed GDScript inferred-Variant warnings in the coordinator/test; these were corrected with explicit types. The latest clean validation run 51223935100 targets commit 594a6ff3b77e9dd877e0d716a4811b3053f7bfc5 and is queued. Do not mark this batch verified until the coordinator and population-bridge test steps both pass.
- Still open: no approved production human/animal scenes are registered yet; test-only scenes prove the wiring, not final character or species assets. Spawn placement/residence-aware positioning, region activation/unload budgets, per-actor persistence under streaming, visual acceptance and device performance remain outstanding. Production remains untouched.


### World actor birth bridge and region lifecycle — expanded implementation (2026-12-23)

- Clean CI run 51223935100 completed successfully on commit 594a6ff3b77e9dd877e0d716a4811b3053f7bfc. The world actor spawn coordinator and population birth-to-authored-scene bridge tests both passed, including due-birth deferral, approved catalog resolution, retry, population-slot exchange and lineage checks.
- Added WorldRegionLifecycle with bounded activation and unload batches. It rehydrates dormant residents only through a validated WorldActorSceneCatalog and leaves residents dormant when their approved scene is unavailable.
- Region unload saves NPC needs before actor removal, preserves population records and captures region-local actor positions. Population snapshots now serialize live actor positions and the 60-second dirty autosave interval also checks active resident positions, so movement is checkpointed without writing every frame.
- Initial region lifecycle integration test passed in clean run 51228290229 on commit 6494edd9b87bb07b9592b9c408954e434c2c0f0e. That test verified unload/reactivation and restoration of identity, position, age, sex and NPC needs.
- The expanded latest test now also moves the active actor before unload and asserts that the population snapshot captures its latest position. Latest validation run 51228498470 targets commit d61a20dd521bf2cfd1d978319fb504bc8adac000; the full clean workflow is still in progress. Do not mark the expanded position-autosave test verified until this run passes.
- Remaining limitations: no approved production human/animal actor scene set is registered; the integration scenes are test-only. Resident spawn anchors, streaming orchestration across actual district scenes, animal profile coverage, full animation/appearance assembly, device performance and visual acceptance remain open. Production branch remains untouched.


### Region position checkpoint and character preset regression coverage — 2026-12-23

- The expanded region lifecycle test in clean run 51228498470 has passed its dedicated step. It now moves a live resident after initial registration, unloads the region, verifies the persisted position snapshot, then reactivates the resident and checks position, age, sex and NPC need restoration.
- Population autosave now checks active resident transforms at its existing 60-real-second checkpoint interval and only writes when a position or other population state has changed.
- Expanded the existing production template factory test to cover all twelve character presets, deterministic identity/variation output, valid age/body-frame metadata, crowd-aware variation and invalid input rejection. This new test change is on the latest staging commit e95cb2cacd9c436667e3312f52d519dd6c489e55 and is awaiting its own clean CI run.
- No production character assets were introduced by this test expansion. Male/female authored foundation scenes and approved modular asset mappings remain a separate visual/asset acceptance gate.


### Queued region streaming orchestration — implementation pending validation (2026-12-23)

- Added a bounded region-operation queue to WorldRegionLifecycle. Callers can request activation or unloading; the lifecycle processes one bounded batch per frame and requeues work only when progress was made and more actors remain.
- Duplicate requests are rejected, opposite activation/unload requests for the same region cannot be queued concurrently, and callers can cancel queued operations. This keeps region streaming work out of unbounded one-frame spawn/despawn bursts.
- Extended the region lifecycle integration test to exercise queued activation and request deduplication. The latest relevant clean validation run is 51228799929 on commit f01de7fa53c264864853d6cf99acd390ed8dbe00; its region and character-template test steps are pending. A follow-up test assertion for conflicting opposite operations is on commit 7b55671277d4b54af3e9cad3e57a96406aea0960 and still needs its own CI result.


### Character template factory coverage — clean CI passed (2026-12-23)

- Clean Godot validation run 51228666345 completed successfully with 44/44 steps on commit e95cb2cacd9c436667e3312f52d519dd6c489e55.
- Expanded factory regression coverage passed for all twelve curated character templates, deterministic appearance generation, valid age/body-frame metadata, crowd-aware appearance variation, and rejection of unknown templates/empty identity IDs.
- This validates reusable appearance-profile generation only. It does not validate final male/female meshes, skinning, clothing fit, facial detail or in-game appearance acceptance; those remain dependent on approved authored assets.


### Queued region streaming scheduler — clean CI passed (2026-12-23)

- Clean Godot validation run 51228824154 completed successfully, 44/44 steps, on commit 7b55671277d4b54af3e9cad3e57a96406aea0960.
- The region lifecycle integration test passed with queued activation, duplicate request rejection and rejection of a conflicting unload request while activation was queued.
- The queue processes one bounded region batch per frame and continues only when progress is made. This validates the scheduler's activation path and queue conflict protection.
- A follow-up change adds an explicit queued-unload test and persisted dormant population assertion (commit 8e07bddbfc9ad1d0c73e69d575c40873c29384a4). That final test extension is awaiting clean CI; the direct unload path and the queued activation path are already validated.


### Queued region unload and persistence regression — targeted CI checks passed (2026-12-23)

- Clean run 51229051175 on commit 8e07bddbfc9ad1d0c73e69d575c40873c29384a4 has passed the World Spawn Coordinator, population birth bridge, bounded region lifecycle and character/district template factory test steps.
- The region lifecycle test now exercises queued unload as well as queued activation, rejects conflicting opposite requests, verifies the queue drains, and confirms that the dormant resident was persisted in the population snapshot before reactivation.
- At the time of this tracker update, the overall clean workflow is still completing its final startup/district diagnostic steps; there are no reported failed steps. Keep full-workflow status separate from the targeted integration-test results.


### Full World/Spawn and queued region lifecycle milestone — clean rebuild passed (2026-12-23)

- Clean Godot workflow run 51229051175 completed successfully with 44/44 steps and zero failures on commit 8e07bddbfc9ad1d0c73e69d575c40873c29384a4.
- Passed integration coverage now includes authored NPC/animal scene coordinator contracts, pending offspring birth deferral and retry, transactional population registration, queued region activation and unloading, duplicate/conflicting request rejection, resident position persistence, NPC need-state restoration, and all twelve reusable character template presets.
- This closes the current code-and-contract milestone for reusable actor spawning, population birth bridging and bounded region streaming.
- It does not close production asset or release acceptance: approved male/female authored character scenes, real animal scenes and population profiles, actual modular body/head/hair/outfit assets, full animation binding, final district art, visual approval, Android production signing/update/device tests, and PC/device performance remain open. No production merge or release was performed.


### Queued region unload and activation — full clean rebuild passed (2026-12-23)

- Clean Godot validation run 51229051175 completed successfully, 44/44 steps, zero failures, on commit 8e07bddbfc9ad1d0c73e69d575c40873c29384a4.
- The final region lifecycle test now validates queued unload, queued activation, duplicate request rejection, conflicting operation rejection, queue completion and persisted dormant resident state. Resident position, age, sex and NPC needs survive the unload/reactivation cycle.
- This closes the current bounded region streaming implementation and regression milestone. It still needs real-world district scene integration and device performance acceptance.


### Role-linked NPC behaviour preset factory — implementation pending clean validation (2026-12-23)

- Added NPCBehaviourPresetFactory with ten reusable role-linked presets covering market trader, senior trader, office professional, security, mechanic, driver, student, resident and street-role behaviour archetypes.
- Each preset creates a validated five-need profile and semantic role goal. The shared profile also includes food, rest, social and weather-shelter goals; weather shelter is gated by EnvironmentState context tags such as rain/storm/heavy weather.
- Added create_for_character_template so all twelve CharacterTemplateFactory archetypes can resolve their behaviour_preset to a reusable NPCBehaviourProfile. Navigation and world actions remain separate; authored NPCActionTargets must provide the actual action implementations.
- Added tests for all ten presets, all twelve character mappings, role-context goal selection and weather shelter reactions. Clean validation run 51229457490 is in progress on commit d19adda31b379e49074f850ea505cc6a407c8103; do not mark this batch verified until the new preset test passes.


### NPC behaviour preset test correction — 2026-12-23

- The first clean run for the new preset factory test exposed a test-only GDScript naming error: a constant named Engine shadowed Godot's native Engine class. The failure was not in the behaviour factory implementation.
- Renamed the test reference to BehaviourEngineScript and normalized preset context values to String before adding them to PackedStringArray.
- The birth bridge and region lifecycle now resolve a behaviour preset directly from WorldActorSceneDefinition and include that preset's role context tag, allowing the NPC goal engine to select the intended semantic work goal after spawn/reactivation.
- Latest validation run 51229712143 targets commit 0dda720750f4a7592335c72aaa16e90153b09e7d and is in progress. The preset test and both spawn/reactivation integration tests must pass before this connection is considered verified.


### Role-linked NPC behaviour presets — factory test passed; spawn integration in validation (2026-12-23)

- The new role-linked NPC behaviour preset factory test passed in clean run 51229829557. It validates all ten role presets, maps all twelve character archetypes, checks role-context work-goal selection and verifies the shared weather-shelter reaction.
- WorldActorSceneDefinition can now resolve either an explicitly authored NPCBehaviourProfile or a reusable behaviour_preset_id. It also merges the preset's role context into actor context tags.
- WorldPopulationSpawnBridge and WorldRegionLifecycle now resolve the role-linked behaviour profile and context tags at spawn/reactivation. The birth and region lifecycle integration tests exercise these preset-backed paths.
- Latest clean run 51229829557 is still progressing through the broader suite. Its role-preset test has passed; birth/region integration steps are pending at the time of this entry. A follow-up run 51229901573 validates the latest variable-scope cleanup commit.


### Role-linked behaviour presets integrated into actor scene spawning — targeted CI passed (2026-12-23)

- In clean validation run 51230061014, the new NPC behaviour preset factory test passed, as did the WorldSpawnCoordinator, population birth bridge and bounded region lifecycle integration tests.
- Human WorldActorSceneDefinition entries can select either an explicit NPCBehaviourProfile or a reusable behaviour_preset_id. Scene definitions resolve the profile at activation time and automatically add the preset's role context tag.
- Both offspring spawning and dormant-resident reactivation now use the resolved preset profile/context. This removes the need to hand-author a separate behaviour resource for every human role.
- The overall 44-step workflow is still progressing through the remaining save/updater/startup/district checks. Targeted integration steps above are completed successfully; full workflow conclusion remains pending.


### Role-linked NPC behaviour presets and spawn integration — full clean CI passed (2026-12-23)

- Clean Godot workflow run 51230061014 completed successfully with 45/45 steps and zero failures on commit e93d659d6a9cfcfc37a25909197249d29d1a39cd.
- Verified ten reusable role-linked NPC behaviour presets and mappings from all twelve curated character templates. Presets provide five bounded needs, role-specific semantic work goals, and shared food/rest/social/weather-shelter goals.
- Verified WorldActorSceneDefinition preset resolution and automatic role context binding. Both population offspring spawning and region resident reactivation now use these generated behaviour profiles.
- Birth bridge, WorldSpawnCoordinator and queued region lifecycle integration tests all passed with preset-backed actor definitions.
- The behavior layer now has reusable profiles, but actual semantic action targets for every role still need authored world content. A selected action is not proof that the character has reached a real work station or completed a fully animated task.


### Explicit male/female appearance foundation binding — implementation pending validation (2026-12-23)

- CharacterTemplateFactory.create now accepts an optional explicit body_frame. When supplied, it validates and binds the generated appearance profile to the requested male or female foundation instead of leaving that selection to random profile generation.
- Invalid foundation selections fail closed. The existing template factory regression test now checks explicit male/female binding and invalid body-frame rejection.
- This is profile metadata binding only; it does not create or approve the separate authored male/female body meshes, skeletons, faces, clothing sets or final visual quality.
- Latest clean validation run 51230391907 is in progress; the expanded character-template test must pass before this addition is marked verified.


### Protagonist look-development and render pipeline — execution passed; asset acceptance remains open (2026-12-23)

- The Blender workflow dependency fixes are now validated: both the legacy GLB visual render and the pinned Ara look-development generation completed successfully in run 51241966983 / 51241967062 on commit 095eea6ecf2160651beed26012f8ae089a6ec152.
- The pipeline generated desktop and mobile GLBs, retained 25 named game animation clips, verified hoodie/hood/cross material slots, and rendered six orthographic views for each target.
- The look-development artifact is explicitly marked NOT_APPROVED_PENDING_USER_REFERENCE_AND_IN_GAME_REVIEW. Generation and rendering success do not mean the protagonist is visually accepted.
- The inspected mobile render still resembles the previously rejected simple dark outfit/orange-footwear candidate. The review manifest also reports zero rendered animation poses despite 25 clips being present in the GLB. Do not use this candidate as the final protagonist or claim animation presentation is verified.
- Follow-up render tooling now records imported Blender action names and attempts suffix-qualified action matching, so the next render can diagnose why named GLB clips were not found by the pose renderer.
- Remaining character asset gates: target-reference match for face/body/garment/footwear, visibly correct GOOD & EVIL hoodie/back-cross design, animation pose review, gameplay camera framing, separately authored male and female body foundations and outfit fitting, and in-game visual acceptance.
- Latest clean Godot rebuild, clean project validation, legacy GLB compatibility audit and Android development export all passed on the same revision. The Android artifact remains a development build, not a production-signed release.
- Production branch, signing workflow and public release remain untouched. No APK has been published and no production merge was performed.


## Verified update — 2026-12-23 (staging revision 394b19291a638c25bf233a4ca7a72532311a0365)

- Clean Godot rebuild validation **passed** on this exact staging revision: workflow run #51315351892. The 44-step job completed all configured integrated engine, entity, NPC, species, population, social, save/resume, gameplay, controls, dialogue, updater, content runtime, startup and district geometry/diagnostic checks.
- Clean-project-only import/boot validation **passed**: workflow run #51315352090. Legacy desktop/mobile hero compatibility import audit **passed**: workflow run #51315351885. These checks establish clean import compatibility, not production asset acceptance.
- Corrected the Blender review action matcher in commit `394b19291a638c25bf233a4ca7a72532311a0365` to recognise the generator's actual `Idle_Armature`, `Walk_Armature`, `Run_Armature` and `Wave_Armature` action names. Added a fail-closed requirement that all four poses must render. Render Protagonist Visual Review **passed**: workflow run #51315351821. Artifact `good-and-evil-hero-visual-review`, ID `17654793687`, includes the six-angle views and all four actual animation-pose images. The generated look remains a candidate; no user visual acceptance or in-game quality approval is claimed.
- The latest Android development export (run #51311865979, artifact ID `17652948086`) **passed export and APK integrity checks** but explicitly reports `Signing mode: temporary`, package `com.elohims.goodandevil.dev`, version code 760. It is not a stable-signed release or proof of in-place updater/device acceptance. A fresh Android validation run #51315352207 is still in progress on this revision.
- A fresh four-variant protagonist look-development generation run #51315351978 is still in progress. Keep all generated candidates isolated until source/visual/rig acceptance. The clean district diagnostic remains a blockout only; the captured scene is not the approved realistic district.
- Earlier runs cancelled by overlapping staging updates are superseded by the completed runs above; no cancelled result is counted as a pass.
- Production branch remains untouched; PR #26 remains draft/open/unmerged. No production merge, release or final APK download is authorised by this checkpoint.
