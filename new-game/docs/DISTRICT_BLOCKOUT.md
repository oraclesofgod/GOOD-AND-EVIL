# District Blockout — Integration Test

Status: diagnostic geometry only; NOT final environment art and NOT visually approved.

## Saved development checkpoint — 14 December 2026

The active work is the Godot clean rebuild on `production/godot-clean-rebuild`.

- Last confirmed commit: `76fce87fb517b7429a03925c6c4dbf555de6385e`.
- The curved road network generator is integrated into `scenes/world/district_blockout.tscn`.
- The current layout includes a gently curving principal street, a cross street forming a four-way junction, and a narrower local connector forming a T-junction.
- Road surfaces now have explicit upward normals and corrected junction triangle winding.
- The two validation workflows for this exact commit completed successfully: clean-project validation and Godot clean-rebuild validation.
- The buildings are still four simple rectangular test masses. They are not designed, modelled, textured, or approved as final buildings.
- There is no approved in-game screenshot of this district yet, and no Android-device visual validation has been performed.

This is the exact stopping point. Continue from this branch and commit; do not restart the district, revert the curved roads, or treat the existing cubes as finished buildings.

## Immediate next production phase: buildings

The next pass is to replace the four test masses with a coherent set of authored architectural buildings that belong to the street layout. Do not merely add windows to the existing cubes and call the buildings complete.

The building set must establish:

- distinct building identities and silhouettes, with varied heights, widths, setbacks and rooflines;
- believable ground-floor entrances and street-facing frontage;
- coherent facade construction, including wall depth, window recesses, frames, lintels/sills and material variation;
- appropriate upper-floor rhythm and restrained architectural detail;
- corner-building treatment at junctions, with entrances and sightlines that respect pedestrian movement;
- roof forms, parapets and rooftop service details where appropriate;
- collision that follows the actual building footprint without blocking public sidewalks;
- consistent scale relative to the player, street widths and future vehicles;
- a shared visual language across the district without making every building a copy.

The first building set should be designed as a small, coherent neighbourhood rather than unrelated decorative objects. Give the main street a clear frontage hierarchy; let the corner plots respond to the four-way and T-junctions; reserve space for later street furniture, lighting, drainage, signs, trees and parking.

## Quality and asset rules

- The current primitive buildings remain diagnostic only.
- Do not label procedural facade detail or simple geometry as final realism.
- Prefer authored, properly licensed source assets and materials for final hero buildings.
- Keep source assets at quality; use LODs, texture streaming and platform-specific import settings for performance rather than silently reducing the art target.
- Keep Android and Windows in the same world design; platform-specific optimisation must not remove meaningful architectural features from mobile.
- Do not introduce paid assets or services without approval.
- Keep all changes inside `new-game/` on `production/godot-clean-rebuild`; do not touch the legacy release branch or preserved Unreal branch.

## Road-network design requirements

The district must read as a believable connected neighbourhood, not a single straight road or a repetitive rectangular grid. The current generator is an initial diagnostic implementation of this direction, not a finished road system.

- a principal street with gentle curves or sweeping bends;
- a real four-way junction with continuous, readable road surfaces;
- a T-junction feeding a narrower side street;
- secondary streets that change direction and connect into the network;
- varied street widths and corner radii appropriate to the street hierarchy;
- sidewalks and curb returns that remain continuous around junctions and curves;
- pedestrian crossing opportunities at suitable junctions;
- building plots arranged around the street edges, with usable corner lots and clear sightlines.

Road segments must not leave gaps or collision lips. Curves must be smooth enough for player traversal and future vehicle handling. The present generator still needs visual inspection and collision traversal tests before approval.

## Layout principles

1. Establish the connected street graph before final building placement.
2. Design road centre-lines and widths before building footprints.
3. Keep pedestrian paths continuous through junctions and around corners.
4. Use a clear road hierarchy: broader primary streets and narrower local streets.
5. Avoid a perfect grid; vary block sizes, bends, setbacks and footprints with intention.
6. Keep navigation readable through sightlines, landmarks and distinct street character.
7. Reserve space for traffic, parking, street furniture, drainage and environmental storytelling without cluttering the playable route.

## Validation gates

Before calling the district complete, verify:

- road and sidewalk continuity at every junction and bend;
- no gaps, raised overlaps or collision seams;
- player movement and camera clearance through each turn;
- readable sightlines at junction approaches;
- a connected pedestrian route;
- future vehicle turning clearance without claiming vehicle gameplay is implemented;
- building scale, entrances, facade depth and collision against the actual player;
- lighting and material response in a real Godot render;
- Android and Windows performance and visual parity on representative hardware.

A successful headless CI run proves project validation only. It does not prove visual quality, Android hardware performance, or final-art approval.


## Verified road-junction geometry checkpoint — 15 December 2026

- Exact source commit rendered and tested: `e463719daeb2efe8789d44964ee88a951a9df0fd`.
- Full Godot clean-rebuild validation passed: [run 49434423114](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49434423114).
- The validation includes clean Godot 4.4.1 import, appearance/assembly regression tests, platform/content-manifest tests, content-pack integrity and archive-safety tests, deterministic streaming-pack builder tests, main-scene startup, and the district junction/pedestrian geometry test.
- Road generator now segments sidewalks around junction clearance zones, adds six collision-backed corner pavement pads across the four-way and T-junctions, and generates 35 pedestrian-crossing stripe meshes. Dashed centre-line markings are suppressed around junction/crossing areas.
- A tagged actual Godot render was captured using Compatibility/Mesa software rendering. It confirms the new junction/crossing geometry is present. This is a diagnostic render, not Android hardware evidence and not approved final art.
- Visual review confirms the district remains a primitive blockout: four plain building masses, a capsule player and simple materials. These are explicitly NOT_APPROVED. The next environment-art phase must replace the building masses with a coherent authored architectural set; do not disguise the blockout with superficial facade details.
- Remaining gates include visual cleanup of sidewalk/corner transitions, collision traversal, authored buildings and street furniture, approved hero character, and real Android/Windows hardware validation.


## 15 December 2026 — architectural candidate implementation (validation pending)

- Replaced the four identical scene-authored box placeholders with a separate architecture-candidate generator attached to the district Buildings node.
- The current study creates four distinct building silhouettes/heights and varied facade studies: masonry bodies, plinths, string courses, cornices/parapets, shopfront glazing and entries, upper-floor windows with lintels/sills/jambs, selected balcony treatment, and simple rooftop service forms.
- Each generated building has a footprint collision shape. This is intended to improve architectural scale, facade rhythm and street-frontage evaluation before commissioning or creating final art.
- Added `tests/test_district_architecture_candidate.gd` and a CI step to verify four distinct candidates, collision footprints and a minimum amount of authored mesh-part geometry.
- **Validation is pending.** The previous passing CI run predates this architecture change; do not infer that the new GDScript or scene integration has passed import, test or render.
- The candidate uses primitive mesh construction and simple materials. It is not final photorealistic art, does not have approved PBR texture sets, and is NOT_APPROVED for production. The next review must inspect the actual Godot render and correct any scale, frontage, collision, intersection or visual defects before proceeding.
