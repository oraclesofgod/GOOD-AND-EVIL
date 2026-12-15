# Recovered Visual Asset Audit — 2026-12-15

Status: **RECOVERED INTO ISOLATED REVIEW PACKAGE — NOT APPROVED FOR PRODUCTION**

## What was recovered

The preserved `production/visual-foundation-reset` branch already contained a Godot 4 project under `game/`, including the following binary assets. Their Git blob objects have been reused in this branch under `new-game/assets/recovered_candidate/`; the original branch remains untouched.

- Hero desktop GLB and mobile GLB.
- Golden Hour District desktop GLB and mobile GLB.
- District environment resource and Joburg Central sunset HDRI.
- The original hero/world asset manifest and licence records.

This is a direct recovery of existing project assets, not a conversion from Three.js and not a new procedural recreation.

## Important acceptance status

The source branch's own records explicitly mark the hero as pending visual and licence review and the district as requiring replacement. Successful GLB import is not visual approval. The old status record also warns that the hero's exact provenance must be checked and that the generated district is still a candidate.

Accordingly:
- The recovered files are isolated from the active runtime scene.
- The capsule/development character remains a diagnostic collider/visual only; it is not being replaced by an unreviewed asset and then called final.
- The old district is available for a controlled in-engine comparison, but is not accepted as the production city.
- The desktop and mobile variants must be checked independently.
- Licence and embedded asset provenance must be reviewed before release.

## Next gates

1. Import all recovered GLBs and HDRI with the pinned Godot version.
2. Inspect hero identity, rig, skeleton, animation clips, material/texture integrity and framing.
3. Inspect district architecture, complete street composition, scale, collision, lighting and texture integrity.
4. Compare the desktop and mobile variants and verify no broken external dependencies.
5. Produce tagged, actual Godot render captures and run Android-device review before any production approval.

## Source records

Recovered from `production/visual-foundation-reset` at baseline commit `25cb3348262cec1174105774eadd18cd70623ac6`.

- `game/assets/asset_manifest.json`
- `game/assets/hero/README.md`
- `game/assets/hero/LICENSE.md`
- `game/assets/world/golden_hour_district/LICENSE.md`
- `game/PRODUCTION-FOUNDATION-STATUS.md`
- `game/docs/ASSET-PIPELINE-DECISIONS.md`
- `game/docs/DEVICE-REVIEW-2026-12-06.md`

The asset manifest's original pending/blocked statuses are preserved. No asset approval is inferred by this recovery.
