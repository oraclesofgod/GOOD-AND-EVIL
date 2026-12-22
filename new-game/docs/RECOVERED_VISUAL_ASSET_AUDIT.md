# Recovered Visual Asset Audit — 2026-12-15

Status: **RECOVERED INTO ISOLATED REVIEW PACKAGE — NOT APPROVED FOR PRODUCTION**

## What was recovered

The preserved `production/visual-foundation-reset` branch already contained a Godot 4 project under `game/`, including the following binary assets. Their Git blob objects have been reused in this branch under `new-game/assets/recovered_candidate/`; the original branch remains untouched.

- Hero desktop GLB and mobile GLB.
- Golden Hour District desktop GLB and mobile GLB.
- District environment resource and Joburg Central sunset HDRI.
- The original hero/world asset manifest and licence records.

This is a direct recovery of existing project assets, not a conversion from Three.js and not a new procedural recreation.

## Binary structure inspection

The four recovered GLBs were inspected at the glTF container/JSON level before runtime integration.

### Hero candidate

- Desktop GLB: 9,685,552 bytes; mobile GLB: 6,080,572 bytes.
- Both contain one skinned character mesh, one skin/skeleton, 68 scene nodes, 12 material slots, and 11 embedded image textures.
- Both expose 25 named animation clips, including Idle, Walk, Run, Jump, Fall, turns, and interaction/vehicle poses.
- The mesh has 12 material primitives/slots; material names include Skin, Eyes, Shoes, Uniform trousers, Black hoodie, Hood fabric, and White cross applique.
- The source's body texture is named `skin_young_african_male.jpg`.
- The candidate's local bounds are approximately 1.85 m high, subject to confirming imported scale and in-game framing.

These are useful technical signs, not proof of visual quality, identity accuracy, deformation quality, or release suitability. The hero remains unapproved pending multi-view, in-motion and Android review.

### Golden Hour District candidate

- Desktop GLB: 16,975,416 bytes; mobile GLB: 12,405,584 bytes.
- Desktop contains 3,131 nodes, 2,083 mesh-bearing nodes, 1,064 mesh resources, 24 materials, and 28 embedded images.
- Mobile contains 2,601 nodes, 2,083 mesh-bearing nodes, 1,010 mesh resources, 24 materials, and 28 embedded images.
- Named scene content includes asphalt roads, sidewalks, green verges, curbs, lane markings, crosswalks, modular street facades, church nave/spire/plaza, street lamps, trees, planters and skyline elements.
- The asset embeds 2K asphalt, paver, facade, lamp and tree texture maps, including diffuse, normal and roughness/metallic-occlusion maps.
- Desktop bounds span approximately 320 m by 320 m; vertical bounds are approximately 52 m.

The source is a detailed authored district candidate, not a finished open world. Its scene size, draw-call/instance profile, collision setup, materials, visual composition and mobile runtime cost still need review. The source licence lists Poly Haven CC0 assets and project-authored scene elements; attribution/provenance records remain part of the release gate.

## Important acceptance status

The source branch's own records explicitly mark the hero as pending visual and licence review and the district as requiring replacement. Successful GLB import is not visual approval. The old status record also warns that the hero's exact provenance must be checked and that the generated district is still a candidate.

Accordingly:
- The recovered files are isolated from the active runtime scene.
- The capsule/development character remains a diagnostic collider/visual only; it is not being replaced by an unreviewed asset and then called final.
- The old district is available for a controlled in-engine comparison, but is not accepted as the production city.
- The desktop and mobile variants must be checked independently.
- Licence and embedded asset provenance must be reviewed before release.

## Current automated review

`tests/test_recovered_asset_import.gd` checks that both hero variants import with a skinned mesh, skeleton and required locomotion clips, and that both district variants import with substantial mesh inventories.

`tools/render_recovered_hero_candidate.gd` produces front and rear actual-Godot diagnostic renders of the desktop hero. These are tagged as review-only and use the CI Compatibility/Mesa software renderer; they are not Android or production Forward+ approval.

## Next gates

1. Review the actual hero front/rear renders for identity, garment design, face/hair, texture quality and cross placement.
2. Inspect hero animation deformation and foot contact in motion.
3. Review district facades, street composition, church/plaza, vegetation, lighting and ground contact in-engine.
4. Compare desktop/mobile runtime variants for material/texture integrity and performance.
5. Produce tagged Android-device review captures before any production approval.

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


## Clean-project persistence correction — 2026-12-22

The exact binary assets are now persisted under `new-game/assets/recovered_candidate/` in the clean project using the original Git blob objects. The earlier separate compatibility workflow had only hydrated the hero into a temporary evaluation path; it did not itself persist the assets in the clean project. The new package includes both hero variants, both district variants, licence/readme records, the district environment resource and HDRI. A clean-project import regression now checks the four GLBs. This correction makes the package reproducible; it does not change any candidate's review-only status or approve it for active gameplay.
