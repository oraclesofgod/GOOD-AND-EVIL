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
| A8 | Content updater and runtime delivery | Partially verified | Signed data-only pack installer, activation/recovery, runtime registry, catalog service and guarded GLB loader exist. Latest clean rebuild passed. End-to-end downloaded model-to-visible-game integration and content publishing remain. |
| A9 | First complete Android APK | Blocked by release gates | Development APK export and artifact integrity/signature verification passed on staging revision `a4b58b3d`. Artifact #126 is available; it is development-signed, not production. Production signing, publication and real-device acceptance remain. |

## Delivery target B — Full GOOD AND EVIL game

| ID | Milestone | Current status | Completion evidence / remaining gate |
|---|---|---|---|
| B0 | Engineering foundation and architecture | In progress | Core services, registries, save/input systems and CI exist. Architecture integration and full acceptance remain. |
| B1 | Production character foundations | Not started | Distinct authored male and female 3D foundations, facial/body morphs, rigs, materials and animation validation are required. |
| B2 | NPC ecosystem | In progress | Role/age/behaviour presets exist as data. Production assets, visual variation, animation and AI behaviour remain. |
| B3 | World and district ecosystem | In progress | District templates and road/layout foundations exist. Runtime template consumers, approved detailed environment assets, terrain, landmarks and multiple districts remain. |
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

Working branch: `audit/clean-production-source-register` (no production merge authorised). Current follow-on implementation: `da4e18c889dd64e041f65d79c488183c879f1f7a` (district layout consumer and atomic replacement CI pending).

Latest verified revision: `a4b58b3d367e03a55102607e6ffdbb1f2cb610e2`.
- Clean Godot rebuild validation: **passed**, run #517.
- Android development build: **passed**, run #126; native updater bridge, Godot import/validation, Android export, APK integrity/signature verification and artifact upload completed.
- Development artifact: `GOOD-AND-EVIL-Android-Development-126`, 27,228,595 bytes; SHA-256 `298247b622d2a546a593b8016825e1933e61ccde3acc66178b1a6f4b602620d1`; expires 2027-01-21.
- Previous GLB fixture correction revision `956e2348`: clean rebuild #515 and Android build #124 both passed.
- Maven Central mirror added in `a4b58b3d` after transient HTTP 429 failures; subsequent clean rebuild and Android export passed.
- Runtime registry test confirms malformed and external-URI GLBs are rejected and a self-contained GLB loads successfully (verified at `a4b58b3d`).
- Added `ContentModelSpawner` as a reusable bridge from an activated pack's indexed GLB to a positioned Node3D in a live scene. Clean rebuild #522 passed; its test verifies parent, instance name and transform.
- Added `DistrictContentAssembler` for validated multi-model district placements with all-or-nothing rollback if any required GLB is unavailable. Clean rebuild #529 and Android development build #138 passed on `ddb45b53`.
- Added `DistrictContentLayoutConsumer` to the actual district scene. It reads a signed-pack JSON layout, resolves its template through `ContentCatalogs`, validates safe relative GLB paths and finite transforms, then stages the entire replacement district before swapping it in. The content updater now notifies matching live district consumers immediately after pack activation.
- Documented the schema at `new-game/docs/district-content-layout.md`. The vertical slice expects pack `district_market_v1` and `districts/market/layout.json`; no such production pack has yet been published.
- Latest integration commit `da4e18c8` is under clean rebuild and Android validation (clean rebuild #548; Android dev #157).
- Catalog service test passed; content-pack builder/signature Python suite passed 8 tests; district road-network and architecture-candidate tests passed.
- Existing diagnostic output still logs two out-of-tree Node path errors in the platform test and a resource-in-use warning after runtime registry tests; these did not fail CI and remain cleanup items.
- No production merge, production signing, or production release has occurred. The development artifact must not be treated as the permanent APK.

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
