# GOOD AND EVIL — First Living District Art Direction

Status: approved production direction; asset integration in progress.

## Visual target

The district must read as a grounded, contemporary open-world game environment. The target reference is a realistic third-person street scene with convincing architecture, vegetation, vehicles, people, road surfaces, lighting and atmospheric depth. The reference image is an art-direction target, not evidence of implemented content.

Do not ship another low-poly asset set as the final district. Do not mix visibly incompatible stylized and realistic asset families.

## Asset acceptance

Every candidate asset must pass all of these checks before placement:

- A clear source page and a licence that permits use in this project.
- A usable glTF/GLB or a reproducible conversion path.
- Correct real-world scale, origin and ground contact.
- Coherent PBR materials; no missing external texture dependencies.
- Useful silhouette and surface detail at the intended gameplay camera distance.
- A mobile-appropriate polygon and texture budget, with a lower-detail option for distant instances.
- Collision geometry that is simpler than the render mesh and stable for player movement.
- No unverified attribution, licence, or provenance claims.

Preferred public-domain source: Poly Haven (CC0). Its library provides realistic models, PBR materials and HDR environments. Select individual assets only after inspecting their actual geometry, texture payload, scale and suitability; a source library being CC0 does not make every asset suitable for this game.

## District asset groups

Build and review these groups as one coherent set:

1. Architecture: a small family of contemporary homes and street-facing buildings with believable proportions, rooflines, windows, doors and facade variation.
2. Roads and hard surfaces: asphalt, concrete, kerbs, driveways, footpaths, painted markings and drainage details using consistent PBR response.
3. Vegetation: high-quality hero trees and shrubs, plus cheaper instanced/LOD variants for distance.
4. Street dressing: poles, lamps, signs, bins, fences, walls and other grounded details.
5. Vehicles: a small number of coherent parked and moving vehicle models.
6. Characters: a believable player model and a limited, varied set of NPCs with suitable animation rigs.

## Mobile rendering policy

- Landscape-first; test touch controls and camera framing on physical phones.
- Keep texture sizes and draw calls under control; use compressed textures where the pipeline supports them.
- Use LODs and distance-based visibility for high-cost assets.
- Use instancing for repeated vegetation and small props.
- Bake or precompute lighting where it materially reduces mobile GPU cost.
- Keep shadow casting selective; reserve high-resolution shadows for nearby important objects.
- Provide scalable quality tiers rather than assuming every device can render the highest settings.
- Record frame pacing, memory use and thermal behaviour on target hardware before calling a visual milestone complete.

## Milestone gates

**Gate A — asset audit:** shortlist and inspect the complete coherent asset family; record source, licence, file size, triangle count, texture dimensions, scale and intended LOD.

**Gate B — hero block:** review the generated modular architecture, trees and street dressing in one complete native Godot street block. Review at gameplay camera distance, not isolated asset previews.

**Gate C — material and lighting pass:** tune exposure, surface response, shadows and atmospheric depth against the whole block. Avoid adding post-processing that hides weak assets.

**Gate D — living street:** add a small, purposeful set of vehicles, street props and NPCs only after the static environment passes.

**Gate E — device acceptance:** test the same build on representative Android and iPhone hardware; record quality-tier performance and control behaviour.

A gate is not complete because the code compiles. It requires visual inspection and evidence from the target device.

## Current known gap

The native Godot project now contains desktop and mobile district GLBs assembled from the recorded Poly Haven source assets, plus matching collision manifests. The assets passed structural import checks, but the complete running scene has not yet passed visual acceptance or physical-device review. Do not describe the district as photorealistic or as a finished, accepted milestone until that review is complete.
