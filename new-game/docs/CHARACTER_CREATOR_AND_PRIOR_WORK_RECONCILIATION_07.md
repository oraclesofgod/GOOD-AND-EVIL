# Character Creator and Prior-Work Reconciliation — 2026-12-21

Status: **AUDIT CORRECTION RECORDED — CREATOR EXISTS, BUT IS NOT PRODUCTION-WIRED**

Branch audited: `audit/clean-production-source-register`
Base project: `production/godot-clean-rebuild` (clean production foundation)

## Correction to the previous progress report

The clean foundation already contains a character-creation slice. The earlier summary that discussed only the character appearance data model and modular assembler was incomplete: it did not explicitly identify the live creator UI and preview scripts. This document corrects that omission.

Existing files:
- `scripts/character_creation/character_creator.gd`
- `scripts/character_creation/creator_preview.gd`
- `scenes/character_creation/character_creator.tscn`
- `scripts/character/character_appearance.gd`
- `scripts/character/character_asset_definition.gd`
- `scripts/character/character_asset_catalog.gd`
- `scripts/character/character_assembler.gd`
- `tests/test_character_appearance.gd`

The creator is a genuine interactive UI, not an empty folder. It offers:
- Masculine, feminine and neutral body-frame choices.
- Stature scale slider (0.90–1.10).
- Four face presets.
- Six facial sliders: jaw width, cheek fullness, eye spacing, eye size, nose width and lip fullness.
- Five skin-tone swatches.
- Three hair styles and five hair-colour swatches.
- Four outfit choices/colours.
- Randomise, local save and load actions.

## What is actually functional today

- The controls update a 2D drawn silhouette/proportion study.
- The appearance Resource validates its current schema and serialises appearance choices.
- Save/load writes and reads a local Resource at `user://player_appearance.tres`.
- Automated tests validate the appearance Resource, metadata catalogue and fail-closed assembly preconditions.
- The creator scene can be opened directly as a scene.

## What is not yet connected or accepted

1. **Not in the player journey:** `project.godot` boots directly into `scenes/world/vertical_slice_world.tscn`. That world instantiates `scenes/player/player.tscn`; neither scene references the character creator. No first-run creation gate or in-game character-edit entry is wired.
2. **No real-time 3D creator preview:** `creator_preview.gd` explicitly labels itself a diagnostic 2D proportion study and draws shapes with Control drawing commands. It does not preview the skinned 3D player.
3. **No production character in the active player scene:** `player.tscn` still contains a blue development capsule. The appearance Resource is not consumed by that player scene/controller.
4. **Body-frame is not a distinct gender foundation:** the current schema stores an enum (masculine/feminine/neutral), but the current creator has no separate approved male/female rig or body mesh selection. The preview only changes silhouette widths.
5. **Facial controls are not actual morphs:** the six facial values affect the 2D study only. There is no imported blend-shape, bone, mesh-part or morph-target binding.
6. **Body proportions are incomplete:** the Resource contains shoulder, torso and leg scales, but the current UI does not expose them; there are no approved muscle/physique or body-shape morph targets.
7. **Appearance options do not assemble assets:** the creator changes style IDs and colour values, but no production head/hair/outfit scenes are registered and loaded by this creator. The current test deliberately uses `UNBUILT_ASSET.tscn` metadata and tests validation only.
8. **Profile is not persisted through the main save service:** the creator writes its own local Resource file. No verified player-runtime handoff, save migration or multiplayer profile contract has been proven on this branch.
9. **Creator tests do not exercise the UI:** no automated scene test currently proves that the creator opens, controls update, profile save/load round-trips, or the chosen profile appears on the in-game character.
10. **No final art acceptance:** the current player capsule and 2D preview are not acceptable substitutes for the intended realistic character.

## Prior character work found in the legacy source history

The previous production branches and their documentation contain additional character work that must not be lost:

- A reproducible original male protagonist recipe with high-detail desktop and reduced-detail mobile GLB exports, authored hoodie and prominent white cross on the back, dark trousers and light footwear. The documented source pipeline pins its generator and records MIT/CC0 provenance; generated exports remain candidates pending visual approval.
- A separate desktop/mobile hero GLB pair with one skinned mesh, one skin and 25 animation clips (idle, crouch, walk, run, backward walk, strafing, jump, fall, wave, cheer, turns, and multiple vehicle/ride actions). This is one male-style hero asset, not a complete male/female character system.
- An earlier MPFB male/female dual-character evaluation. Both candidates imported, but neither was approved: the male was generic and lacked locomotion clips; the female had visibly detached/duplicated head/hair geometry. Neither should be promoted unchanged.
- Character appearance schema, asset definition/catalog and a fail-closed modular assembler.
- Earlier documentation describes a later schema-3 concept with explicit `foundation_id` values (`male`/`female`) and foundation-specific body/head/hair/outfit IDs. **That schema-3 description is not the current audited clean branch implementation**: the active clean branch file is schema version 2. This is a migration/reconciliation gap, not evidence that the current creator supports the full dual-foundation system.

## Required production character system

### A. Two real foundations
- Separate male and female authored body/rig foundations, not one mesh with a gender label or a scaled silhouette.
- Each foundation needs a compatible skeleton profile, head/face geometry, body proportions, skinning and animation retargeting.
- Preserve distinctive body-shape options without reducing either foundation to one stereotyped preset.
- Validate shoulder, torso, waist/hip, limb and stature variation against mesh deformation and clothing fit.

### B. Face and appearance editor
- True 3D preview with front, profile and three-quarter inspection; rotate and zoom without losing the character.
- Face presets plus real facial morph targets/compatible modular geometry for jaw, cheeks, eyes, brow, nose, lips and other authored features.
- Skin tone, eye colour, brows, facial hair where supported, hair style/colour, outfits, footwear and accessories.
- Hairline, scalp and head attachments must be checked for gaps, floating pieces and clipping.
- Every choice must update the 3D preview immediately and survive save/load.

### C. Body and stature editor
- Stature with a safe authored range; proportion controls for shoulders, torso, waist/hips and limbs.
- Strength/physique development should be a separate progression system tied to gameplay (for example gym/training), not a destructive creator reset.
- Validate animation, collision capsule, camera framing and clothing intersections at the minimum/maximum supported values.

### D. Runtime and save integration
- Versioned profile with explicit foundation ID, asset IDs, morph values, colours, outfit/accessory slots and schema migration.
- One validated profile is consumed by creator preview, player spawn, NPC creation where appropriate, save/load and future multiplayer replication.
- Fail closed when an asset is missing or incompatible; never silently replace a selected foundation with a different body.
- First-run flow must route to creator before playable entry; later edits must be available from a safe in-world/menu location.

### E. Visual and technical acceptance
- Approved front/profile/three-quarter/full-body renders for both foundations.
- Close-up face inspection under neutral and gameplay lighting.
- Idle, walk, run, jump, landing, wave and interaction animation review.
- Deformation and outfit intersection tests at body-shape extremes.
- Godot import/scene smoke tests, save/load migration tests, mobile memory/performance checks and real Android screenshots.
- No candidate asset is accepted based only on import success or a metadata test.

## Broader prior-work audit items to keep on the migration ledger

The character gap is one example of why the whole prior-project inventory must be reconciled. Continue explicit coverage of:
- World clock and bounded offline simulation; locations and event bus.
- NPC identity, population, life schedules, household, work, social memory, reactions and ambient pedestrian behaviour.
- Vehicle and aircraft input contexts, seat/ride interactions and contextual action arbitration.
- Story progression gates for multiplayer, skills and character development.
- Mission/event systems and interaction prompts.
- In-app critical update policy, signed manifest, APK hash/package/version/signer checks, native Android bridge and install-result verification.
- Content packs, deterministic build, integrity validation, rollback and safe activation.
- Desktop/mobile renderer profiles, asset LODs, camera/animation/performance acceptance.
- Landing page, branding, app icon, save continuity and release identity.

These items must be reconciled against actual source files, scenes, data assets, autoloads, tests and build workflows—not marked complete because a design document mentions them.

## Immediate next implementation gates

1. Keep this audit branch isolated and record the creator gap in the acceptance matrix.
2. Reconcile current schema v2 against the earlier schema v3 design before writing migration code.
3. Select and correct approved male/female 3D foundations; do not use the known-defective evaluation exports.
4. Integrate the selected hero/character assets into the clean project with provenance, then prove import and animation playback.
5. Replace the 2D study with a real 3D preview and bind every creator control to actual geometry/morph/material/asset slots.
6. Connect first-run creation, in-game editing, runtime character spawn and the main save service.
7. Add UI-level tests and real Android visual acceptance before declaring the creator complete.

## Current decision

The creator is **partially implemented, not production-ready**. The appearance data contract and UI skeleton are useful existing work to preserve, but the 2D preview, capsule player, disconnected save and absent approved dual foundations block acceptance. No user-facing release claim should imply that players can already create a fully realised, realistic male or female character.
