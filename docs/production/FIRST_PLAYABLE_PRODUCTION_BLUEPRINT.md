# GOOD & EVIL — First Playable Production Blueprint

Status: **PROPOSED EXECUTION BASELINE — NOT YET USER-APPROVED**
Date: 2026-12-24
Target branch: `audit/clean-production-source-register`
Scope: first integrated playable vertical slice with male/female character choice, controllable player, living NPCs, one explorable district, persistence, Android and PC builds.

## 1. Release definition

The first playable milestone is achieved only when a fresh player can:

1. Launch the game and choose a male or female character.
2. Preview and customise the available approved appearance options.
3. Enter the same explorable district as the selected character.
4. Move, rotate the camera, run, jump and interact using the supported input schemes.
5. Encounter a varied population of NPCs that navigate, perform basic routines and respond to the player.
6. Start and complete an NPC dialogue interaction.
7. Save, quit, relaunch and resume with the selected character and required world/player state restored.
8. Complete the above on a tested Android device and a tested PC build.

This is a vertical slice, not the full game. The initial population target is approximately 20 varied NPCs; this is a content target, not a hard engine limit.

## 2. Existing foundations and limits

The staging acceptance register records the following foundations: event-driven interaction and persistence flows; camera orbit/follow, movement, sprint, jump and input routing; reusable NPC dialogue definitions/director/HUD choice flow; character and NPC assembly contracts; world lifecycle/spawn coordination; district road-network/content-layout foundations; native Android updater bridge and signed content-manifest validation.

The clean-project validation, MPFB evaluation/import, and Android development-export workflows passed on revision `1ef10b4d6ac61e75819ca962fd8e23c971cb6fec`. These are automated checks, not proof of complete runtime gameplay or visual/device acceptance.

Character assets remain a blocking risk:
- Procedural human foundations are primitive diagnostic geometry, not final art.
- MPFB male candidate is rejected in its current assembly due to visibly detached hair/eye geometry.
- MPFB female candidate is a provisional static-fit candidate only.
- Both candidate exports have zero animation clips and have not passed deformation, retargeting, creator integration or final visual acceptance.
- The district render is a diagnostic blockout, not final environment art.

No candidate is approved for player or NPC production use. No production branch promotion or release is authorised by this document.

## 3. Engine boundaries

| System | Owns | Must not own |
|---|---|---|
| Entity Engine | Common living-entity identity, lifecycle, state and persistence contracts | Human-only appearance or species-specific anatomy |
| Character Engine | Human identity, body frame, rig profile, appearance, customisation and player/NPC human assembly | NPC decision-making or world scheduling |
| Species Engine | Non-human anatomy, capabilities, needs and species assets | Human character creator |
| NPC Behaviour/Intelligence | Perception, goals, needs, routines, occupation, relationships and decisions | Global clock ownership or mesh authoring |
| Population/Reproduction | Households, population bounds, relationships, aging, reproduction and inheritance | Rendering or moment-to-moment navigation |
| Time Engine | Clock, calendar, time scale and bounded offline progression | Weather or event consequence logic |
| Event Engine | Trigger ordering, consequences and event lifecycle | Owning the clock or weather simulation |
| Environment Engine | Weather, lighting, sky, visibility and wetness | Scheduling NPC daily routines |
| World Orchestrator | Region lifecycle, activation, spawn coordination and system scheduling | Reimplementing the rules owned by other engines |
| Input/Player Controller | Input mapping, player movement intent, camera interaction and action routing | Character appearance data or NPC intelligence |
| Save/Persistence | Versioned save contracts, atomic writes, recovery and restoration | Owning gameplay decisions |

Engines expose explicit contracts and signals/data events. Avoid circular dependencies. The world orchestrator coordinates; domain engines own their rules.

## 4. Four execution batches and ten gates

### Batch A — Character foundation

**Gate A1 — Blueprint and architecture lock**
- Inventory existing scripts, scenes, resources, tests and workflows.
- Record reuse / repair / replace / defer decisions.
- Confirm engine contracts, asset provenance rules, rig profiles, platform/performance budgets and acceptance tests.
- No legacy asset import without explicit provenance and acceptance.

**Acceptance:** reviewed architecture and decision register; every first-slice feature has an owner, dependency and test.

**Gate A2 — Male/female asset readiness**
- Correct source attachment transforms, beginning with the male candidate's detached hair/eyes.
- Evaluate both body-specific foundations independently.
- Verify skeleton hierarchy, bone names/rest transforms, skin binding, mesh bounds, material slots and modular attachment points.
- Replace low-quality placeholder clothing/footwear and improve face, hair and materials.
- Capture game-camera views in representative lighting.

**Acceptance:** both candidates pass import/rig checks and visual review. Neither may be promoted merely because import succeeds.

**Gate A3 — Animation and customisation foundation**
- Establish explicit project rig/animation profile and retargeting map.
- Add idle, locomotion, turning, jump and interaction animation coverage.
- Run repeatable deformation poses across shoulders, elbows, wrists, spine, hips, knees, ankles and neck.
- Define independently supported male/female body controls and appearance channels.
- Test clothing/hair fit during motion and customisation swaps.

**Acceptance:** both models deform and animate correctly; approved customisation controls visibly work and persist.

### Batch B — Playable player

**Gate B1 — Character creator and selection**
- Build the selection/preview flow.
- Select male or female and supported appearance presets.
- Validate selection, confirm, cancel/back, defaults and invalid/missing asset handling.
- Save and restore selected character data.
- Spawn the correct approved character into gameplay.

**Acceptance:** both choices reliably enter gameplay and retain their selected appearance after restart.

**Gate B2 — Player, camera and controls**
- Connect selected character to movement, animation and camera.
- Complete mobile hybrid gesture/button scheme and PC keyboard/mouse mapping.
- Verify Android/PC gamepad input and remapping foundations.
- Test camera orbit/follow, sprint, jump, interaction and transitions.
- Ensure animation state follows movement and action state.

**Acceptance:** end-to-end control works in the target district on Android and PC; no input mode breaks another.

### Batch C — Living world

**Gate C1 — NPC visual population**
- Use only approved character assets and rig profiles.
- Build reusable age, appearance, clothing, role and occupation presets.
- Assemble approximately 20 varied NPCs with deterministic seeds where useful.
- Add spawn bounds, LOD/visibility rules and pooling appropriate to target hardware.

**Acceptance:** varied NPCs spawn correctly, have no broken attachments/rigs, and remain within performance budgets.

**Gate C2 — NPC behaviour and interaction**
- Connect NPCs to navigation, routine schedules, goals/needs and simple decision logic.
- Add idle, walk, work/occupation and social behaviours appropriate to the first district.
- Connect dialogue to the existing dialogue director and event flow.
- Ensure player interaction has clear range, focus, UI pause/resume and cancellation.
- Add safe fallbacks for blocked navigation and unavailable destinations.

**Acceptance:** NPCs visibly perform basic routines, navigate without persistent deadlocks and respond to player interaction.

**Gate C3 — First district and integrated simulation**
- Replace the diagnostic blockout with a coherent authored district asset set.
- Build roads, junctions, sidewalks, buildings, entrances, street furniture, lighting and navigation.
- Integrate player, NPCs, clock, environment, events, spawn lifecycle and save data.
- Use streaming/activation boundaries and performance-aware population budgets.
- Keep procedural generation constrained to validated authored modules and presets; do not expect code alone to invent premium art.

**Acceptance:** one continuous, explorable district supports player movement, NPC routines, interaction and world-time/environment changes.

### Batch D — First playable build

**Gate D1 — Integration, persistence and release acceptance**
- Run clean-project, unit, integration and regression tests.
- Verify new-game, save, quit, resume and recovery paths.
- Profile frame time, memory, loading and thermal behaviour on target Android hardware and representative PC.
- Fix blockers and critical visual defects.
- Produce Android and PC builds from the approved staging revision.
- Verify package identity/signing and installation on physical devices.
- Keep production release signing/updater promotion as a separate authorised release gate; a development APK is not a production update.

**Acceptance:** an independent tester can complete the release definition in section 1 on Android and PC. Record device/build identifiers, test evidence, known limitations and final sign-off.

## 5. Parallel work and dependency policy

Can run in parallel after Gate A1:
- Character asset/rig pipeline (A2–A3).
- District modular asset library and environment art preparation (part of C3).
- Input/player integration preparation (B2).
- NPC behaviour test harness and routine definitions (C2).

Must wait for dependencies:
- Player creator cannot approve or ship unapproved character assets.
- NPC population cannot use unapproved human assets as final content.
- Full NPC population presentation depends on approved character assembly and basic navigation.
- Integrated district acceptance depends on player control, NPC navigation and save contracts.
- Final Android/PC acceptance depends on integrated runtime and performance tests.

Batch boundaries are checkpoints, not reasons to stop. Continue automatically to the next gate when its dependencies and acceptance checks pass. If a tool/build boundary interrupts execution, resume from the committed checkpoint and report the exact remaining work.

## 6. Quality and evidence rules

For every gate, record:
- code/assets changed and commit SHA;
- automated tests and their exact run results;
- visual evidence from the actual game runtime where applicable;
- device/platform and performance observations;
- defects, limitations and rollback/recovery notes;
- status: NOT STARTED / IN PROGRESS / BLOCKED / PASS / FAIL / NOT VERIFIED.

Never equate generated assets with approved assets, successful import with correct deformation, successful CI with playable runtime, APK export with device acceptance, or a draft PR with production release.

## 7. Immediate next actions

1. Complete a file-by-file staging inventory for character, NPC, input, world, save/persistence, environment, tests and workflows.
2. Compare each implementation to the acceptance gates above and produce a decision register: RETAIN / REPAIR / REPLACE / DEFER.
3. Build the missing automated character evaluation scene: explicit rig mapping, repeatable pose suite, animation retarget checks, accessory bounds and diagnostic captures.
4. Correct and regenerate candidate assets; do not integrate until both pass technical and visual acceptance.
5. In parallel, prepare the authored modular district asset specification and NPC preset/behaviour contract.
6. Execute B, C and D gates in dependency order, preserving staging-only changes until explicitly authorised.

## 8. Non-goals for this first playable slice

Do not delay the first playable build for full multiplayer, all cities/locations, complete animal species, reproduction at scale, advanced vehicle systems, DLC, monetisation or final production updater rollout. Keep their architecture extension points clean, but finish the first coherent player/NPC/world loop first.
