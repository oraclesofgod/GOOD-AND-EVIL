# Character System Port — Frozen Foundation Integration

Status: **PORTED AS NON-ACTIVE FOUNDATION MODULES — RUNTIME VISUAL ACCEPTANCE PENDING**

Source: `production/godot-clean-rebuild` at `0668d6a6bf923837d92394a94b618cdcf201a980`.

Destination: `game/` project on `integration/unified-production-foundation`.

## Modules added

- `scripts/character/character_appearance.gd`: versioned, serialisable appearance choices and validation.
- `scripts/character/character_asset_definition.gd`: metadata and compatibility contract for authored character parts.
- `scripts/character/character_asset_catalog.gd`: duplicate-ID, asset-type, body-frame and foundation compatibility checks.
- `scripts/character/character_assembler.gd`: fail-closed modular assembly staging and skeleton-path assignment.
- `tests/test_character_appearance.gd`: appearance serialization, range validation, catalog compatibility and fail-closed assembly checks.

These modules are added under unique paths. They do not replace the existing hero controller, hero scene, visual loader, save service, input map or mobile controls. The new character classes have no autoload registration and are not yet connected to the active game scene.

## Deliberately not ported

The newer branch's current `character_creator.tscn` uses `creator_preview.gd`, which explicitly describes itself as a diagnostic 2D proportion study and not the final 3D character. It is not being presented as the requested face/body creator and is not connected to the active game. The requested creator must be built around approved, imported 3D male/female character foundations, with a dominant 3D face/body preview, small selectable variation rail and separate controls panel.

## Required validation

The candidate import workflow runs the new character contract test after the existing foundation smoke test. Passing that test proves data/metadata contracts only. It does not prove approved character geometry, rig deformation, visual fidelity, animation, or Android performance.

## Duplicate policy

No existing script was deleted. The four modules occupy a distinct `scripts/character/` namespace and remain dormant until the asset and runtime integration gates pass. A future cleanup pass must trace all scene/resource references and rerun the full project tests before removing obsolete implementations.

## Follow-up integration recorded

- `game/scripts/save_service.gd` stores the appearance profile in the existing progress configuration under `character/appearance_profile`, with a getter and validated setter.
- `CharacterAppearance` exposes progress save/load helpers. Loading validates a candidate profile before applying its values, and the character contract test includes a persistence round-trip.
- `game/project.godot` selects Forward+ for desktop and the Mobile renderer profile for mobile. Actual device rendering/performance remains untested.
- Appearance profile schema is version 3. It stores an explicit `foundation_id` (`male` or `female`), a foundation-specific body asset ID, and distinct foundation-specific head, hair and outfit IDs.
- Version-2 profiles are migrated on load: explicit feminine body-frame selections map to the female foundation; masculine and old neutral-default profiles map to the male foundation. The legacy neutral default is normalised to the male-compatible frame.
- Character asset metadata requires an explicit male/female foundation ID. Catalog validation rejects assets registered to the wrong foundation even when their body-frame range overlaps.
- Automated tests cover profile persistence, valid male/female catalogs and cross-foundation rejection. These are compatibility contracts; they do not prove that production male/female meshes or scenes have been approved.
- Latest candidate import run `49700816805`: Godot import and scene/script validation passed, but the run was cancelled before the character appearance/assembly test step. It is **not** counted as a full pass.
- Latest production contract guard `49700816792`: passed.

## Visual candidate audit

The separate MPFB male/female evaluation exports reviewed on 2026-12-16 remain marked `NOT_APPROVED`. The male export is a generic clothed A-pose rather than the required close-up premium character. The female export contains visibly detached head/hair geometry. Neither export has animation clips. The female defect must be corrected in the source asset hierarchy/export process, not hidden with a runtime position offset.

Before either asset can enter production, require: source hierarchy inspection; corrected and structurally validated head/eye/hair alignment; close-up, three-quarter and full-body captures; locomotion/deformation validation; outfit intersection checks; and explicit visual approval.

These results are automated integration checks and an asset audit only. Android device rendering, Windows runtime behaviour, final male/female character assets, rig deformation and the reference-matched 3D creator remain unaccepted pending visual and device validation.
