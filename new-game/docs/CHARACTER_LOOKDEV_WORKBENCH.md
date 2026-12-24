# Character Look-Development Workbench

Status: approved development workflow; no shader or character asset in this document is approved for production.

## Purpose

Keep character appearance research, shader experiments, approved materials, source assets, and production character assets separate. A visual experiment must never silently become a shipped character material.

## Directory contract

All paths below are under `new-game/`.

```text
art/
  characters/
    source/                 # Original licensed source meshes and textures; immutable
    workbench/              # DCC working files, sculpt/retopo, texture authoring
    candidates/             # Imported candidate characters awaiting review
    approved/               # Only accepted production character assets
  materials/
    skin/
      experiments/          # Experimental skin shaders and parameter presets
      approved/             # Versioned production skin materials
    eyes/
      experiments/
      approved/
    hair/
      experiments/
      approved/
    fabric/
      experiments/
      approved/
  references/
    characters/             # Reference register, links, notes; no unlicensed media redistribution
    materials/
    lighting/
  lookdev/
    scenes/
      skin_stage.tscn       # Neutral head/skin comparison scene
      eye_stage.tscn        # Eye close-up and reflection scene
      full_character_stage.tscn
    profiles/               # Named light rigs and render settings
    captures/               # Tagged review captures, never source-of-truth assets
    reports/                # Review sheets and performance results
  tools/
    lookdev/                # Import checks, capture and comparison helpers
```

## Required workbench scenes

1. **Skin Stage** — neutral head turntable, close-up camera, calibrated neutral key/fill/rim lighting, shadow toggle, roughness and SSS controls, and repeatable skin-tone presets.
2. **Eye Stage** — sclera, iris, cornea/highlight response, pupil scale, eyelid fit, lashes and close-up inspection.
3. **Full Character Stage** — full-body proportions, face identity, hair, clothing, material transitions and animation under the same named lighting profiles.
4. **Lighting Stage** — daylight, overcast, warm indoor, cool indoor, night/street and mixed-colour light tests.

The scenes must use the same candidate asset and material versions so comparisons are meaningful.

## Reference handling

Each reference gets a short record containing: title/creator, source URL, date accessed, what is visibly demonstrated, what is only claimed by its author, licence/permission status, engine/version, and GOOD AND EVIL relevance. Store links and notes; do not copy third-party shader code, textures, scans or models into production without confirming licence and attribution requirements.

The Reddit skin-shader video is a **research reference only**. It demonstrates live material controls, skin roughness/colour, subsurface scattering, close-up skin detail, eye presentation and multiple lighting setups. The before/after image is a separate community comment and is recorded as a separate reference, not attributed to the video author.

## Review and acceptance gates

Every candidate receives a tagged review capture with asset ID, material version, lighting profile, render backend, resolution and device/GPU where measured.

Review in this order:
- Geometry and anatomy: silhouette, facial planes, eyelids, lips, ears, hands and proportions.
- Surface: skin texture scale, roughness variation, specular response, pore detail and believable SSS.
- Eyes: correct placement/depth, wet line, iris detail, corneal reflections and eyelash integration.
- Hair and clothing: silhouette, strand/card response, fit, seams, folds and material separation.
- Lighting: neutral and varied light rigs; no single beauty-light-only approval.
- Animation: expressions, blinking, head turns and body movement without deformation artifacts.
- Performance: desktop and Android measurements at target quality settings; record GPU frame time, memory and shader cost.

A shader pass cannot compensate for weak geometry, poor textures, incorrect eye placement, weak hair, or bad animation. A close-up beauty render is not sufficient approval.

## Promotion rule

Experiment -> reviewed candidate -> approved material/asset -> production integration.

Promotion requires a review report, provenance/licence record, reproducible scene, and successful import/runtime checks. Experimental files stay out of production scenes. Do not overwrite the currently rejected/placeholder protagonist with an unreviewed candidate.

## First implementation sequence

1. Create the folder structure and a tagged Skin Stage scene.
2. Reproduce a baseline using Godot 4.4.1 StandardMaterial3D before custom shader work.
3. Add controlled skin roughness, normal/microdetail and SSS comparisons.
4. Build the Eye Stage and validate the eye geometry/material separately.
5. Compare custom shader approaches only after baseline captures exist.
6. Validate on Android and PC; keep quality tiers explicit rather than silently lowering visual quality.
7. Only then select a production shader/material path and connect it to approved male and female character foundations.
