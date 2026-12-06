# Protagonist source recipe

This is the reproducible source recipe for the first production-quality protagonist candidate.

## Target identity

- Adult Black male protagonist.
- Short cropped hair and natural facial proportions.
- Black, fitted-but-relaxed hooded sweatshirt with the hood resting down at the nape.
- Prominent white cross fabric applique on the back.
- Dark trousers and light footwear.
- Rigged game skeleton and embedded locomotion animations.

## Generator

Pinned upstream generator: `gustavtk/3d-gen-TU` at commit `3d78dcad462feeeb64db7fe667a7c34105a10a45`.

- Generator source code: MIT.
- Underlying MakeHuman graphical assets: CC0 1.0.
- Generated character exports: CC0 MakeHuman-derived asset terms; the project-authored hoodie and emblem are original project additions.
- The workflow downloads source assets at build time; they are not copied wholesale into this repository.

The workflow applies `patch_ara_hoodie.py` to add the project-specific hood and back emblem, then exports a high-detail desktop model and a low-detail mobile model.

## Acceptance status

The output is a **candidate**, not approved merely because generation succeeds. It must pass:
- GLB structure and animation checks.
- Godot import and scene/script checks.
- Front, rear, side and three-quarter visual inspection.
- In-motion inspection of idle, walk and run.
- Android performance and deformation checks.

If the generated hood, garment folds, face, hair, emblem or footwear fail the visual target, revise the source recipe or replace the asset. Do not approve a lesser look to make the pipeline green.
