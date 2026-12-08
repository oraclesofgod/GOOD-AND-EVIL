# GOOD AND EVIL — Production Visual Foundation Reset

Status: **ACTIVE RESET — NOT YET VISUALLY ACCEPTED**

Working branch: `production/visual-foundation-reset`

## Why this reset exists

The earlier prototype direction drifted into repeated upgrades of a low-detail character and a geometry-generated street. That approach does not satisfy the agreed reference and is not an acceptable production foundation.

This reset does not erase history. It separates experimental work from the production direction and establishes explicit acceptance gates before further expansion.

## Freeze decisions

1. Freeze `prototypes/threejs/` and `prototypes/godot/`. They remain available for reference, but no new production features are to be added there.
2. Freeze `production/rebuild-foundation` as historical work. Do not use it as the active work branch.
3. Keep `game/` on this reset branch as a candidate native project only. Its code may be salvaged after review; its current visuals are not approved.
4. Disable the previous CI workflow that generated the district from `build_golden_hour_district.py`. That generator creates a blockout-style environment and is not an approved final-art pipeline.
5. Preserve source assets, branches, and commit history needed for provenance and rollback. Remove obsolete runtime prototypes from the active branch rather than keeping them beside the production game.

## What the repository audit actually found

- The candidate Godot project contains a player controller, shoulder-camera rig, mobile control scenes, mission/save systems, and a visual loader designed for rigged GLB characters.
- The hero GLBs exist, but their visual identity, materials, animation quality, rig deformation, provenance, and Android performance have not been approved by an in-game visual review.
- The hero loader deliberately leaves the visual root empty if the model is missing. The capsule in the hero scene is a physics collider, not an intended visible protagonist. A visible capsule/mannequin is never an acceptable final character.
- The district runtime expects desktop and mobile GLBs, but the expected district files are absent from the inspected branch.
- The previous CI run was a pull-request run. The district-generation job was explicitly skipped for pull requests, while the smoke test still ran and expected the missing district. The smoke test then failed. The log also records null-texture import warnings for the hero models and a failed hero/camera/touch initialization assertion. This is not a passing build and must not be described as one.
- The district generator uses procedural geometry. Even if it produces a file, that alone does not make the environment visually acceptable.

## Visual acceptance contract

### Protagonist

The approved protagonist must be a convincing, original, fully modelled young adult Black male character, with:
- The agreed black hoodie and prominent white cross on the back.
- Dark denim, restrained chain detail, white sneakers, and subtle wrist accessory.
- Believable face, hair, skin, clothing folds, fabric response, footwear, and body proportions.
- A clean rig and deformation at shoulders, elbows, hips, knees, neck, and face.
- Natural idle, walk, run, turn, jump, land, and interaction animation.
- Front, rear, profile, three-quarter, and normal gameplay-distance visual reviews.

The character is not accepted based on file size, successful import, or a thumbnail. The actual in-engine model and animation must be inspected.

### First district

The first district is compact but art-directed as one believable contemporary tropical/coastal neighbourhood:
- Distinct, detailed residential and commercial architecture.
- Real walls, gates, balconies, windows, roofs, doors, and surface details.
- Proper roads, lane markings, pavements, curbs, drains, and street furniture.
- Convincing vegetation, palms, gardens, and landscaping.
- Vehicles, pedestrians, distant skyline, and meaningful landmarks.
- PBR materials, coherent scale, deliberate lighting, shadows, reflections, and atmosphere.

Primitive boxes, flat-colour facades, repeated placeholder buildings, and procedural greybox geometry may be used privately for collision/layout tests only. They must never be presented as the finished district or used to claim the visual milestone is complete.

### Camera and interface

The third-person camera must frame the character as the clear subject, with responsive look/zoom, collision-aware camera behaviour, and controls suitable for touch. The HUD must be legible, polished, and composed for mobile screens.

## Asset acquisition and provenance

Every proposed asset must be reviewed before integration. Record:
- Exact source and creator.
- Licence and redistribution rights.
- Whether attribution is required.
- Original source files and export settings where available.
- Runtime formats, texture sizes, LODs, and mobile variant.
- Any modifications made for this project.

Prefer a coherent professional asset family over a mixture of unrelated packs. Do not assume a marketplace listing, a free download, or an AI-generated asset grants redistribution rights.

No asset enters the active scene merely because it downloads or imports successfully.

## Technical acceptance gates

1. **Asset gate:** visual review and licence/provenance approval for the hero and each environment asset family.
2. **Import gate:** clean Godot import with no missing textures, broken materials, skeleton errors, or missing animation clips.
3. **Visual gate:** in-engine captures of the hero and complete district at gameplay distance and close-up.
4. **Gameplay gate:** movement, camera, touch controls, interactions, and one complete playable encounter work together.
5. **Android gate:** installable build runs on the Pixel 6a; frame time, memory, loading, thermal behaviour, and touch usability are measured.
6. **Release gate:** no placeholder visuals, critical errors, missing assets, or unverified claims.

## Immediate next work

- Review the existing hero GLBs visually and verify their full licence/provenance. If they do not meet the approved character brief, replace them rather than polishing a near-match.
- Source and compare coherent, high-quality environment asset families. Inspect actual model previews and licences before downloading large packs.
- Build one art-directed street composition from approved assets; do not invoke the old procedural district generator.
- Correct the CI design so it tests the assets actually supplied to the build. A workflow that skips asset creation and then tests for those missing assets is invalid.
- Produce a real Android build and visual capture before declaring the foundation successful.

## Definition of done

The reset is complete only when the actual in-game result visibly approaches the supplied reference, the player character is approved, the district is coherent and inhabited, core controls work, and the Android build passes real-device testing.

A document, code commit, successful asset download, or geometric demo is not completion.
