# GOOD & EVIL — GOD MODE Foundation Audit

**Audit date:** 2026-12-21  
**Audited ref:** `audit/clean-production-source-register`  
**Audited commit:** `954c70a163730ce927764480a9241cfe5b78ae17`  
**Scope:** clean production root `new-game/` only. The recovered `game/` prototype is excluded from runtime scope.

## Executive finding

The clean project is not an empty shell: it already contains a Godot 4.4 project, six autoload services, a branded menu/startup route, a playable-slice scene structure, player movement and touch input, a district blockout/road-network foundation, a marker interaction, a minimal mission, local save recovery, character/NPC data foundations, content-pack verification/activation, and an Android updater bridge.

It is **not yet a complete first-release game**. Several major systems are architectural or data-only foundations; final character/world assets and runtime populations are absent; app update publishing is not configured; no real-device acceptance is recorded. This audit distinguishes code presence from end-to-end acceptance.

## Evidence inventory

### Project and services
- `new-game/project.godot`: Godot 4.4 project; desktop Forward+ and mobile renderer; startup router; autoloads `PlatformRuntime`, `ContentUpdates`, `AppUpdates`, `Session`, `SaveService`, `InputIntent`.
- Core service files: `scripts/core/game_session.gd`, `scripts/core/platform_runtime_service.gd`.
- Input: `scripts/input/game_input.gd`, `scripts/input/input_intent_router.gd`, `scripts/input/mobile_touch_controls.gd`.
- Save: `scripts/save/local_save_service.gd`.
- Current test suite includes save recovery, character appearance/assembly, NPC appearance assembly, district architecture/roads, app update contract, manifest security, content pack installer, platform/manifest and template factory tests.

### Runtime content
- Scenes include startup router, boot, main menu, player, character creator, vertical-slice world, district blockout, mission marker, HUD and world map.
- Player controller provides camera-relative locomotion, sprint/jump, interaction ray and checkpoint restoration. Player scene remains a development capsule, not approved production character art.
- Mission director currently implements one marker objective. It is not a complete authored story mission.
- World road-network and district-architecture scripts provide a procedural/parametric foundation and district templates. Current authored district remains a blockout; no complete production city, populated streets, finished building/interior library or world streaming acceptance is established.
- Character appearance/profile, assembler, asset catalog and template factories exist. They do not establish approved final male/female body/head/rig assets, complete morph integration, production hair/eyes/clothing or finished NPCs.
- NPC archetype and appearance assembly foundations exist; no verified populated, animated, schedule-driven NPC runtime/crowd system is present in the clean project inventory.
- No production audio system, vehicle runtime/handling system, traffic simulation, weather/time simulation, multiplayer runtime or complete narrative/dialogue system is present in the clean project inventory.
- The clean project inventory has no production `assets/` tree. Candidate assets and visual-review workflows exist elsewhere in the repository, but candidates are not approved runtime content.

### Updates and delivery
- App updater coordinator, Android Kotlin plugin and Godot export plugin are present.
- Content manifest validation, signature verification, download/verification and staged pack activation are present with tests.
- Android build workflow builds the native bridge, imports/tests the project and exports/verifies an APK.
- App update publishing remains incomplete: production manifest endpoint and publisher public key are not configured in the project defaults; stable development signing secrets are not established. A temporary-signing APK is not a safe successive-install candidate.
- No physical Android install/update test or Windows player acceptance is evidenced by this source audit.

## 21-domain status matrix

| Domain | Status | Evidence and gap |
|---|---|---|
| 1. Core Runtime | **Partial** | Startup and six autoload services exist. No typed event bus/domain-event contract or formal service lifecycle/health registry is visible. |
| 2. World Engine | **Partial** | District scene, road network and blockout exist. No production streaming/region lifecycle or finished world. |
| 3. Location Engine | **Partial** | District templates encode location categories. No complete region/location identity, time/weather or offline simulation runtime. |
| 4. Architecture & Building Engine | **Partial** | Architecture candidate and modular-building design exist. No production building kit/runtime assembly acceptance. |
| 5. Interior Engine | **Missing at runtime** | Interior architecture is specified, but no interior scenes/templates/streaming/access implementation appears in the clean project inventory. |
| 6. Character Engine | **Partial** | Appearance profile, catalog and assembler exist. Approved male/female production foundations and complete runtime assembly are missing. |
| 7. Human Look Development | **Research/workbench only** | Look-development pipeline and candidate review exist; no approved production skin/eye/hair/fabric material set or character. |
| 8. Animation Engine | **Partial / unproven** | Player controller exists; no production animation state/retarget pipeline or approved character deformation evidence. |
| 9. NPC Intelligence Engine | **Data foundation only** | Archetypes and appearance templates exist; schedules, goals, dialogue, relationship/memory runtime and living NPC population are missing. |
| 10. Crowd & Traffic Simulation | **Missing** | No crowd/traffic runtime identified. |
| 11. Vehicle Engine | **Missing** | No vehicle scripts/scenes in clean production inventory. |
| 12. Interaction Engine | **Partial** | Ray-based player interaction and marker target exist; no reusable world interaction catalogue/feedback framework. |
| 13. Gameplay Engine | **Partial** | One objective and HUD flow exist; mission chains, inventory, skills, economy and progression are not implemented. |
| 14. Narrative Engine | **Missing** | No authored dialogue/conversation, branching narrative or narrative-state service identified. |
| 15. Audio Engine | **Missing** | No audio service, buses, spatial emitters or authored game audio system identified. |
| 16. Presentation Engine | **Partial** | Menu, HUD, map and creator UI exist; final visual system, accessibility coverage and full responsive/device QA remain. |
| 17. Persistence Engine | **Partial** | Atomic local save/recovery and tests exist. Save schema is v1; broader world, inventory, mission-chain, NPC and migration coverage is absent. |
| 18. Content & Update Engine | **Partial** | Content pack validation/signing/install foundations and app updater exist. Publishing configuration, stable signing, full release channel and device-tested update path are missing. |
| 19. Online & Multiplayer Engine | **Not started** | No network session, authoritative state, matchmaking or progression-gated multiplayer implementation. |
| 20. Platform & Input Engine | **Partial** | Platform service and merged touch/hardware input exist. Keyboard/mouse/gamepad parity, lifecycle and target-device acceptance remain. |
| 21. Diagnostics & Quality Engine | **Partial** | Automated tests, CI and diagnostic render tools exist. No consolidated runtime telemetry/benchmark suite or device acceptance evidence. |

## Critical blockers to first complete app

1. **Approved player character and animation:** capsule is still the in-game visual; all reviewed candidate character assets remain unapproved.
2. **A real first district:** blockout/road architecture must become one cohesive, navigable, art-directed district with collisions, landmarks, lighting, sound and a clear playable route.
3. **NPC interaction:** at least one production-quality NPC with authored appearance, animation, dialogue/interaction and persistent mission response.
4. **A complete first mission:** multi-step objective/state flow, feedback, completion, reward/progression and save/resume.
5. **Persistence contract:** stable IDs and versioned save envelope covering player, mission, checkpoint, settings and future domain state, with migrations.
6. **Input/platform acceptance:** keyboard/mouse and gamepad parity alongside touch; actual Android and Windows testing.
7. **Release/update readiness:** stable signing, publisher key, HTTPS manifest host, release metadata, compatible APK verification and physical Android install/update testing.
8. **Production content systems:** interiors, vehicle, audio, crowd/traffic, broader world simulation and multiplayer are later expansion gates, not prerequisites to the first narrow playable release unless explicitly included in that release definition.

## Integration decision

Do not create a second competing service layer. The project already has clear service ownership for session, platform, input, save and updates. The next core implementation should strengthen the existing runtime with **stable domain IDs and a typed event contract**, then route mission/player/save interactions through it incrementally.

### First integration chain
`InputIntent → PlayerController → InteractionTarget → MissionDirector → SaveService → HUD`

Acceptance for this chain:
- IDs are validated and stable; no display text is used as identity.
- An interaction produces one domain event with a documented payload.
- The mission state changes once, emits a state update and persists.
- Reload restores mission state and checkpoint.
- HUD reflects restored and newly changed state.
- Duplicate interaction, invalid target and save failure fail safely.
- Existing test suite and clean Godot import remain green.

## Next execution order

1. Add stable ID/event contracts without duplicating current autoload services.
2. Integrate the first mission chain and expand automated tests around the end-to-end state transition.
3. Implement a reusable NPC interaction/dialogue slice against those contracts.
4. Replace the capsule only after an approved character asset passes visual, rig and animation gates.
5. Turn the district blockout into a single finished vertical-slice environment; then add reusable interiors and vehicles.
6. Complete release signing/manifest configuration only after the publisher identity and hosting destination are explicitly settled.
7. Validate APK installation and update on a real Android device; validate Windows export and play loop.

## Audit limits

This is a source-tree and source-code audit, not a runtime/device certification. “Missing” means no implementation was identified in the audited clean project inventory; “partial” means code exists but full end-to-end or production acceptance is not established. No production branch files were changed.
