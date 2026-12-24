# GOOD AND EVIL — Hero Asset Availability Check
Date: 2026-12-21
Source branch: `work/milestone-01-gameplay-delivery`.
Status: binary presence/size check only; no Godot import or visual acceptance yet.

## Verified source assets

| Asset | Repository path | Approximate size | Result |
|---|---|---:|---|
| Desktop hero | `game/assets/hero/good_and_evil_hero.glb` | 10.86 MB | Present; GitHub returned binary base64 content with a GLB `glTF` header prefix |
| Mobile hero | `game/assets/hero/good_and_evil_hero_mobile.glb` | 7.05 MB | Present; GitHub returned binary base64 content with a GLB `glTF` header prefix |

These are not missing files, so the hero scene's empty-visual fallback may be due to path mismatch, import metadata, or a different branch/project context. The current evidence does not establish which. The files have not yet been imported by Godot in the clean destination project.

## Required next validation

1. Transfer both exact binary assets into the clean project without recompression or renaming.
2. Verify GLB header, declared total length, JSON chunk, buffer chunk, embedded/external dependencies, mesh/skeleton node hierarchy, animation clip names, skin weights and material references.
3. Import with the target Godot 4.4.1 desktop and mobile renderer settings; inspect import warnings and animation library names.
4. Instantiate the actual hero scene and verify skeleton binding, full-body camera framing, foot contact, idle/walk/run/jump/land transitions, and Android memory/performance.
5. Keep original source branch and exact asset paths recorded for provenance; do not replace these assets with a capsule or silently substitute another rig.

## Acceptance status

Binary files exist and their approximate sizes are known. Rig compatibility, animation completeness, licensing/provenance, visual quality and runtime performance remain unverified.