# GOOD AND EVIL — MPFB Candidate Visual Review 09
Date: 2026-12-21
Workflow run: 50800469935
Commit: d29788b6189c99cd9869a4eea26bec45a831e4ee
Artifact: good-and-evil-mpfb-dual-character-accessory-candidates
Artifact SHA-256: 190396e238d377823bf87a29470fbe1e832df2d30fd64940b024f42799a29f32

## Result

The four-way evaluation completed successfully:
- male / clothing-only
- male / all-accessories
- female / clothing-only
- female / all-accessories

All four GLBs were imported by Godot 4.4.1 and diagnostic renders were captured. All four provenance records explicitly state `GENERATED_CANDIDATE` and `NOT_APPROVED`.

## Visual review findings

1. These are generic MPFB/MakeHuman technical candidates and are not the previously accepted in-game protagonist reference.
2. Clothing-only variants have no attached hair, eyes, eyebrows or eyelashes. The all-accessories variants attach these five asset categories, but this does not make them production-ready.
3. The male all-accessories face diagnostic visibly shows a detached/poorly aligned hair/attachment presentation behind the head. This is a clear accessory integration failure in the captured diagnostic.
4. The female all-accessories render has hair attached, but the overall model, outfit, proportions and presentation remain generic and do not match the desired protagonist direction.
5. The blue casual outfit is a technical asset-pack selection, not approved GOOD AND EVIL costume design.
6. The generated models have no animation clips. Their provenance records confirm zero animation clips; morph targets exist, but actual facial/body customisation and deformation quality are not validated.
7. The full-body and portrait diagnostic renders are evaluation captures, not in-game camera or lighting approval.

## Decision

**Reject all four candidates as protagonist replacements. Do not wire them into the playable hero.**

They may remain as isolated technical test assets for:
- male/female foundation separation,
- accessory attachment experiments,
- morph-target and import pipeline diagnostics.

They are not NPC approvals either. No production character role is assigned to these candidates.

## Correct hero direction

The visual source of truth remains the earlier in-game protagonist look supplied by the user in the reference video, with the explicit requirement to improve realism substantially. Preserve that identity and overall direction while upgrading anatomy, face, skin, eyes, hair, clothing, materials, animation and in-world presentation.

The separate earlier hero GLBs with 25 animation clips remain the strongest known technical hero-asset candidate, but they are not yet approved: import, visual match to the reference, rig/deformation, animation playback, provenance/licensing and mobile performance must still be verified.

## Next acceptance gates

1. Import the earlier desktop and mobile hero GLBs into the clean Godot 4.4.1 project without altering the source binaries.
2. Capture tagged full-body, face, idle, walk, run, jump and vehicle animation diagnostics from the actual imported hero.
3. Compare those captures with the user's video reference and record gaps; do not silently substitute the MPFB candidates.
4. Establish a realistic upgrade path for the existing hero: high-quality face/skin/hair/materials and clothing, physically credible proportions, foot-contact animation, and a distinct female counterpart.
5. Only after visual and technical review, connect approved 3D assets to the character creator's saved profile and runtime assembler.

## Evidence boundary

The successful workflow proves generation, Godot import and diagnostic capture for the four evaluation GLBs. It does not prove production visual quality, animation readiness, facial customisation, modular interchangeability, runtime performance or user approval.
