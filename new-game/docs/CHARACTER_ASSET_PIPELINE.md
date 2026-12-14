# Character Asset Pipeline — Production Contract

Status: metadata and compatibility gate implemented; no production character meshes, rigs, or modular scenes are included yet.

## Asset families

The first authored character family must share one deliberately designed rig/skeleton profile:

- **Body base:** authored body-frame variants with consistent scale, origin, bind pose, naming and deformation conventions.
- **Head:** compatible head meshes with matching neck seam, facial landmark positions and supported facial morph targets.
- **Hair:** separate meshes or groom cards authored against the head/attachment sockets; every style declares its compatible rig family and body-frame coverage.
- **Outfit:** modular clothing authored against the same skeleton profile, with documented skin weights and clipping review.
- **Materials:** calibrated skin, eye, hair and fabric material profiles; colour choices must not replace proper roughness, normal, specular and subsurface decisions.
- **Animation:** shared retargeting contract and validation clips for idle, walk, run, turn, jump, sit/stand and interaction poses.

## Metadata required for every asset

CharacterAssetDefinition records:
- stable asset_id (must match the appearance profile option);
- asset type (BODY, HEAD, HAIR, OUTFIT);
- rig_family and skeleton_profile;
- supported body-frame IDs;
- production PackedScene path;
- provenance_id linking to the asset's source, author, licence and permitted use;
- LOD group.

The catalog rejects missing metadata, duplicate IDs, unknown selections, wrong asset types and incompatible body-frame combinations. A separate resource validation confirms that each referenced scene exists and is a PackedScene. Metadata passing is not proof of visual quality or successful deformation.

## Authoring and validation gates

1. Lock a clean base mesh, proportions, skeleton hierarchy, scale and bind pose before creating variants.
2. Produce a neutral material and lighting test scene before approving skin/hair material response.
3. Validate head/neck seams, eye placement, facial morph range and hairline attachment.
4. Validate clothing skin weights and intersections through the full locomotion/interaction test set.
5. Review all exposed combinations; curate the option matrix rather than permitting arbitrary combinations that visibly break.
6. Build LODs and texture budgets from measured Android/desktop tests, not guessed device tiers.
7. Capture real Godot renders with project, engine version, commit, device/renderer and diagnostic/approved status visible.

## Naming and compatibility rules

- IDs are stable API: changing an ID requires an appearance-profile migration.
- Rig family and skeleton profile are explicit; similarly named assets are not assumed compatible.
- Body-frame support is declared by each asset, not inferred from its filename.
- A profile may only select registered assets of the correct type.
- Asset provenance is mandatory; no unlicensed third-party or legacy prototype asset is accepted.
- If a combination fails deformation or visual review, remove it from the selectable catalog rather than adding a runtime patch.

## Current boundary

This pipeline establishes a machine-checkable contract. It does not generate or supply a hero mesh, rig, hair, clothing, textures, facial blend shapes, animations or a finished character creator preview. Those require original authored 3D assets and actual engine validation.
