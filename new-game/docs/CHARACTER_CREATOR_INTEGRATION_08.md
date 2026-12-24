# Character Creator Integration Implementation — 2026-12-21

Status: **FOUNDATION WIRING IMPLEMENTED — REALISTIC 3D ART STILL BLOCKED**

Staging branch: `audit/clean-production-source-register`
Latest implementation commit before this record: `ec35da4dfb57292c7c04dc97a62f71867144aa46`

## What was implemented

### Versioned appearance schema v3
- Added an explicit `foundation_id` (`male`, `female`, `neutral`) alongside the legacy body-frame enum.
- Added saved shoulder, torso, hip, arm and leg proportion values.
- Added eye colour.
- Validation rejects a foundation ID that does not match the selected body frame.
- Added schema-v2 dictionary migration: old body-frame selections are mapped to their matching foundation ID; new fields receive safe defaults.
- The creator also migrates an existing schema-v2 `CharacterAppearance` Resource before accepting it.

### Expanded creator controls
- The editor now exposes shoulder, torso, waist/hip, leg and arm proportion controls.
- Eye-colour swatches are available.
- Randomise now covers the additional profile fields.
- Controls feed the existing 2D proportion study and are serialized in the v3 profile.

### Main save-service integration
- `LocalSaveService` now stores the character appearance dictionary inside the same atomic profile file as progress/checkpoint data.
- Saving progress now loads and preserves existing character data rather than replacing the entire file.
- Character profile save/load validates schema version, foundation/body-frame agreement, facial feature ranges, body proportion values and required appearance fields.
- Invalid or unsupported existing save files are not silently overwritten.
- Player controller loads the saved appearance Resource into a typed runtime profile field. This is data/runtime handoff only; the current capsule has not been replaced with the final character mesh.

### Player journey wiring
- Added a startup router: first-time players without a saved profile are sent to character creation; returning players with a valid saved profile enter the world.
- Creator now has an **ENTER WORLD** action which saves first and refuses entry if the main save service cannot read back a valid profile.
- Added an in-world **EDIT CHARACTER** entry in the HUD.
- Character editing currently returns to the world scene after confirmation; seamless preservation of the exact live world state is not implemented.

### Tests added
- Schema-v3 serialization includes explicit foundation ID, new body proportions and eye colour.
- Mismatched foundation IDs are rejected.
- Schema-v2 profiles migrate to schema v3, including female foundation mapping.
- Main save service round-trip test saves a character profile and verifies it can be read back.
- Progress/checkpoint save is tested not to erase the character profile.

## Validation status

- Godot 4.4.1 clean-project validation passed at commit `ec35da4dfb57292c7c04dc97a62f71867144aa46`, including import and appearance/assembly regression.
- Full clean-rebuild validation for the same commit was still running when this document was written. Its platform/save contract test was in progress; content-pack, startup, district and diagnostic stages had not yet completed.
- These automated checks do not prove the UI is visually polished on Android, do not prove multi-touch device behavior, and do not prove final 3D character quality.

## Remaining character blockers

1. The preview remains a 2D proportion study. No real-time 3D model is currently shown.
2. The player scene still contains the development capsule.
3. The appearance profile is not yet mapped to imported GLB blend shapes, bone proportions, materials or modular 3D body/head/hair/outfit scenes.
4. No approved male and female foundations are in the clean project. The MPFB candidates are still technical candidates and must pass Godot import, visual, face, rig, deformation, animation and clothing-fit acceptance before use.
5. The separate 25-animation hero GLB has not yet been imported into the clean project and is not evidence of a working animation controller.
6. The editor still needs responsive layout and real-device touch testing.
7. In-world edit currently reloads the world scene instead of restoring the exact live scene/session state.

## Workflow correction

The previous `.github/workflows/mpfb-character-candidate.yml` was malformed and generated parse failures unrelated to the game scripts. It has been replaced with a smaller valid workflow that generates male and female non-publishing MPFB candidates, checks provenance and GLB structure, imports each with Godot 4.4.1, captures diagnostic views and uploads them as evaluation artifacts. The workflow is for evaluation only; its generated candidates remain explicitly unapproved.

## Acceptance decision

The character creator is now connected to the first-run journey, the main save service and player runtime data contract. It is **not** a finished realistic character system. The decisive next milestone is to obtain two visually acceptable, rig-compatible character foundations, import them, and replace both the 2D preview and player capsule with a shared 3D appearance pipeline. No production release claim should be made until those checks pass.


## First dual-foundation render review — 2026-12-21

The MPFB evaluation workflow completed successfully at source commit `6de8009f7d3e8ea4628b5faa7344675afea0a2a9` (run `50799028324`). The archived candidate package was downloaded and its provenance and Godot diagnostic images were inspected.

Observed facts:
- Both male and female GLB candidates were generated and imported by Godot 4.4.1.
- Each GLB reports two meshes, one skin, 56 nodes and morph targets, but **zero animation clips**.
- Both candidate reports explicitly identify `attachment_profile: clothing-only`. Although hair, eyes, eyebrows and eyelashes are resolved and recorded in provenance, those assets were not attached in this first run.
- The first renders show the expected foundation split and the selected skin/clothing materials. The male outfit has visibly oversized shoulder/sleeve proportions in this render; neither candidate is approved as final art.
- The images are diagnostic framing, not gameplay camera or final presentation. The portrait framing also crops the lower legs, so it is not a full-body approval image.
- The selected asset pack declares CC0 1.0 in its project metadata; retain source and asset provenance with any later approved art.

## Follow-up evaluation now queued by source change

The workflow has been strengthened to generate and compare two profiles for each foundation:
- `clothing-only`: control candidate matching the first run.
- `all-accessories`: attaches eyes, eyebrows, eyelashes, hair and clothing.

It now validates the declared attachment list and provenance per variant, imports all four variants with Godot 4.4.1, and captures separate full, portrait, face and rig diagnostics. This comparison is specifically intended to catch detached/misaligned accessory assets instead of assuming that a successful export means a good character.

The new workflow remains evaluation-only. It does not publish or wire the candidates into the game. The next approval gate is visual comparison plus rig/morph inspection and animation compatibility; zero animation clips means a separate compatible locomotion animation source or retargeting plan is still required.
