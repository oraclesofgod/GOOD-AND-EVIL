# GOOD & EVIL — Golden Hour District Masterplan

Status: DESIGN BASELINE — NOT A BUILT OR APPROVED ENVIRONMENT
Branch: recovery/production-baseline
Date: 2026-12-19

## 1. Purpose and boundary

Golden Hour District is the first playable urban location, not the whole game world. It must feel like a believable, lived-in district with a clear identity and a navigable street structure. It must not define or constrain later rural, coastal, industrial, interior, international or fictional locations.

This document is a design and implementation contract. It is not evidence that the district geometry, materials, lighting, collision or gameplay already exist. Existing frozen and rebuild GLBs remain untouched candidate references.

## 2. Design direction

The target is a contemporary West African-inspired urban district presented with premium, grounded realism. The location should feel recognisable without copying a specific real street or reducing the setting to stereotypes.

Core visual qualities:
- A coherent neighbourhood with a recognisable centre and readable edges.
- Buildings with varied, intentional massing: mixed-use low-rise frontage, selected taller corner buildings, residential compounds, civic/community architecture and a distinctive landmark.
- Continuous street-facing architecture along important pedestrian routes; avoid long empty green verges and isolated repeated boxes.
- Curved streets and properly designed junctions, not a uniform grid of identical blocks.
- Believable road hierarchy: one primary avenue, secondary connecting streets and slower local access lanes.
- Finished sidewalks, kerbs, drains, crossings, driveways, street lighting, signs, planting and street furniture integrated into the architecture.
- A controlled skyline and background transition; no generic wall of identical towers.
- Golden-hour light must reveal materials and street depth, not hide unfinished geometry in darkness.

## 3. Spatial structure

Use a 320 m × 320 m planning envelope as a working reference only. Final bounds may change after authored street and building design. Coordinates below describe zones, not exact mesh placements.

A. Arrival / primary avenue
- A legible entry road with a clear forward view and a strong first impression.
- Continuous mixed-use frontage on both sides.
- Street activity and pedestrian detail should establish scale.
- The avenue should bend or change alignment gently rather than read as an endless ruler-straight strip.

B. Central junction / neighbourhood heart
- A memorable multi-direction junction with corner buildings that address the intersection.
- Crossing geometry and pedestrian space must be designed together.
- The junction should make navigation intuitive and provide a natural location for NPC activity and events.

C. Civic landmark
- A distinctive church/community landmark with a forecourt and a readable approach.
- Landmark architecture must be visually identifiable from the street, not merely a trigger hidden inside a generic building mass.
- The location can support a story objective but must not make the whole game or district a religious environment.

D. Residential streets
- Smaller-scale residential frontage with varied setbacks, gates, walls, porches and planted edges.
- Provide quiet routes that contrast with the primary avenue.
- Avoid repeated identical house modules without meaningful variation.

E. Commercial / service edge
- Shops, workshops and everyday services with readable entrances and canopies.
- Service access, parking/lay-bys and loading must not obstruct pedestrian paths.
- Use signage and props as authored scene elements, not random decoration.

F. District edge / transition
- The world boundary must be disguised through believable continuation, terrain, vegetation, distant structures or road transitions.
- Do not leave a large empty green plate around a small cluster of buildings.
- Future links to other real-world locations must be possible through a world/location architecture, not by pretending this first district is the entire world.

## 4. Street and movement principles

- Create at least one curved primary route and multiple non-identical junction conditions.
- Design road width, sidewalk width, curb radius, crossing placement and building setbacks as one coordinated system.
- Keep sightlines readable at third-person character height and vehicle height.
- Include pedestrian routes that remain continuous through corners and crossings.
- Separate vehicle circulation from pedestrian gathering areas where needed.
- Every major street segment should have a reason to exist: destination, connection, landmark, service or residential access.
- Avoid collision boxes that are guessed independently of the final authored building footprints. Collision must be generated from or checked against the approved source geometry.

## 5. Architecture and asset standards

No final building may be a plain diagnostic primitive or an unreviewed repeated box. Each authored building family must have:
- A defined architectural role and silhouette.
- Proper facade composition, openings, roofline and ground-floor treatment.
- Consistent material response and scale.
- Visible entrances and street-facing details where appropriate.
- A documented source and licence/provenance record.
- Collision that matches the visible structure.
- A mobile optimisation/LOD plan that preserves silhouette and material identity.

Do not replace the current district GLBs in place. New desktop and mobile candidates must be stored separately until review and acceptance.

## 6. Lighting and material direction

- Establish a physically coherent late-afternoon sun direction and sky contribution.
- Use PBR materials with controlled roughness and realistic variation; avoid flat single-colour surfaces.
- Preserve readable shadow detail and facade colour.
- Add local practical lighting only where fixtures and use cases justify it.
- Review the same scenes in daylight and golden-hour conditions so the art does not depend on one flattering time of day.

## 7. Gameplay readiness

The district layout must support:
- On-foot navigation and third-person camera framing.
- Vehicle routes and turning radii without blocking pedestrian space.
- NPC navigation and gathering locations.
- Mission destinations, interaction points and discoverable side activities.
- World time and event changes without rebuilding the map.
- Future expansion to additional real and fictional locations.

These systems are design requirements, not claims of current implementation.

## 8. Required review evidence before promotion

For each new desktop and mobile candidate, capture:
1. Aerial overview showing the complete street structure.
2. Arrival avenue at player eye height.
3. Reverse avenue view.
4. Central junction from at least two corners.
5. Landmark approach and forecourt.
6. Residential street.
7. Commercial frontage close-up.
8. District edge and transition.
9. Protagonist scale/framing on the primary avenue.
10. Mobile performance and visual review in an actual Android build.

The same camera positions, lens, time of day and exposure must be used for candidate comparisons. Blender renders are diagnostic only; Godot captures and Android device evidence are required for acceptance.

## 9. Promotion gates

A candidate may only be promoted when:
- The street plan is coherent and navigable.
- Architecture is varied, authored and complete at street level.
- Materials, lighting, sidewalks, crossings and environmental details are reviewed.
- Visual collision alignment is checked.
- Desktop and mobile variants preserve the intended identity.
- Asset provenance/licensing is documented.
- Godot runtime review passes.
- Android profiling and device review pass.
- The user has reviewed the tagged evidence and accepted the result.

## 10. Explicit non-goals

- Do not call the existing frozen or rebuild GLB the finished district.
- Do not generate a procedural blockout and present it as final architecture.
- Do not add random props to disguise weak street planning.
- Do not optimise away visual identity before a quality baseline exists.
- Do not claim Forward+, premium lighting, Android performance or playable completeness without direct evidence.
- Do not alter the frozen production branch or merge PR #21 as part of this design task.

## 11. Immediate build sequence

1. Produce a street-plan drawing with primary avenue, curved connections, junctions, landmark, residential and commercial zones.
2. Review the plan before modelling.
3. Author a small set of complete architectural families and one fully finished street segment.
4. Validate that segment in Godot from player eye height before scaling it across the district.
5. Build the remaining district from accepted authored assets, not diagnostic primitives.
6. Create a separately named mobile candidate and run the full evidence gate.


## First street-plan drawing

The first schematic street-plan drawing is committed at `RECOVERY/golden-hour-district-street-plan.svg` (commit `99a54e4f9573c1a0347028583f1cb811250f591d`). It establishes the curved primary avenue, two major junctions, north/south local connectors, residential quarters, commercial frontage, civic landmark and forecourt, arrival point and district green edges. It is a spatial concept only, not a surveyed or to-scale engineering plan and not built geometry. Before modelling, review road widths, corner radii, pedestrian continuity, block proportions and vehicle turning paths against the gameplay camera and vehicle scale.
