# Character Asset Pipeline — Production Contract

Status: metadata and compatibility gate implemented; no production character meshes, rigs, or modular scenes are included yet. Production requires two distinct character foundations.

## Asset families

Maintain two independently authored character families:

- **Male foundation:** its own body base, head/face data, proportion and physique morph set, rig family, skeleton profile and compatible clothing matrix.
- **Female foundation:** its own body base, head/face data, proportion and physique morph set, rig family, skeleton profile and compatible clothing matrix.

Do not treat one shared neutral mesh with a gender switch as the completed two-foundation solution. Do not assume the two foundations have identical skeletons. A shared skeleton profile or animation rig is acceptable only after topology, bone hierarchy, bind pose, scale, weights and representative animation deformations have all been verified.

Within each foundation, asset families include:

- **Body base:** authored mesh with stable scale, origin, bind pose, naming and deformation conventions.
- **Head/face:** compatible head mesh or validated facial morph data, matching neck seam and facial landmarks.
- **Physique morphs:** bounded, named body-shape and muscle-definition blend shapes authored and tested for that foundation.
- **Hair:** separate meshes or groom cards authored against head/attachment sockets; every style declares foundation and rig coverage.
- **Outfit:** modular clothing authored against the declared skeleton and supported body-morph range, with documented skin weights and clipping review.
- **Materials:** calibrated skin, eye, hair and fabric material profiles; colour choices do not replace proper roughness, normal, specular and subsurface decisions.
- **Animation:** validation clips for idle, walk, run, turn, jump, sit/stand and interaction poses. Shared clips require retargeting/deformation proof on both foundations.

## Metadata required for every asset

CharacterAssetDefinition records:
- stable asset_id (must match the appearance profile option);
- asset type (BODY, HEAD, HAIR, OUTFIT or a separately defined morph-profile type);
- foundation_id (male or female);
- rig_family and skeleton_profile;
- supported body-frame and morph-profile IDs;
- production PackedScene path or explicit morph-resource path;
- provenance_id linking to the asset's source, author, licence and permitted use;
- LOD group.

The catalog rejects missing metadata, duplicate IDs, unknown selections, wrong asset types, foundation mismatches and incompatible rig/body-morph combinations. A separate resource validation confirms that each referenced scene/resource exists. Metadata passing is not proof of visual quality or successful deformation.

## Fitness morph contract

- Visual physique changes use authored blend shapes/morph targets on the selected foundation; never scale arbitrary bones or vertices at runtime as a substitute for authored anatomy.
- Keep gameplay fitness attributes (for example strength and stamina) separate from cosmetic morph weights.
- Morph weights must have explicit safe ranges and be tested at minimum, midpoint and maximum values.
- Each outfit must declare the body-morph ranges it supports. The creator/runtime must constrain incompatible combinations rather than allowing visible clipping.
- Morph changes must be gradual when driven by gameplay progression, bounded, reversible and saved independently from fitness attributes.
- Player-selected appearance must not be silently overwritten by training progression.

## Authoring and validation gates

1. Lock and document separate male and female base meshes, proportions, scale, skeleton hierarchy and bind pose.
2. Decide whether each foundation uses a distinct rig family or a validated common profile; record evidence, not assumptions.
3. Produce neutral material and lighting test scenes for both foundations.
4. Validate head/neck seams, eye placement, facial morph range and hairline attachment for both.
5. Validate physique morphs at their full supported ranges and test clothing intersections at those same ranges.
6. Validate clothing skin weights and intersections through the full locomotion/interaction test set on both foundations.
7. Review all exposed combinations; curate the option matrix rather than permitting arbitrary combinations that visibly break.
8. Build LODs and texture budgets from measured Android/desktop tests, not guessed device tiers.
9. Capture real Godot renders with project, engine version, commit, device/renderer and diagnostic/approved status visible.

## Naming and compatibility rules

- IDs are stable API: changing an ID requires an appearance-profile migration.
- Foundation ID, rig family and skeleton profile are explicit; similarly named assets are not assumed compatible.
- Body-frame and morph support are declared by each asset, not inferred from filenames.
- A profile may only select registered assets compatible with its selected foundation.
- Asset provenance is mandatory; no unlicensed third-party or legacy prototype asset is accepted.
- If a combination fails deformation or visual review, remove it from the selectable catalog rather than adding a runtime patch.

## Current boundary

This pipeline establishes a machine-checkable contract. It does not generate or supply production hero meshes, rigs, hair, clothing, textures, facial/physique blend shapes, animations or a finished 3D creator preview. Those require authored 3D assets and actual engine validation.


## Runtime assembly regression coverage — 2026-12-21

The clean validation suite now includes a runtime assembly smoke test. It creates temporary test-only PackedScenes containing simple mesh fixtures, registers them as body/head/hair/outfit slots, builds a character root with a shared Skeleton3D, and calls the same NPC profile-to-assembly entry point used by the runtime contract. It verifies that all four parts attach, each mesh resolves a path to the shared skeleton, and a subsequent incomplete replacement is rejected without removing the previously assembled set.

These primitive meshes exist only as automated test fixtures; they are not production character art and must never be exposed as player/NPC visuals. The test verifies scene loading, slot assembly, skeleton path assignment and transactional replacement behaviour. It does not validate skin weights, actual bone deformation, facial/physique morphs, animation retargeting, clothing clipping or final visual quality.
