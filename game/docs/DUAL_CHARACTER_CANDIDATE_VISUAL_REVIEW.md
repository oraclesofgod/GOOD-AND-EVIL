# Dual Character Candidate Visual Review

Status: **BOTH CANDIDATES IMPORT; NEITHER IS APPROVED**

Source: GitHub Actions run [49360486637](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49360486637), commit `3427d04e51f69bcbeb99a32602d6e5f41e5bfb11`.
Artifact: `good-and-evil-mpfb-dual-character-candidates` (male and female GLBs, provenance reports, actual Godot diagnostic renders).

## Verified technical facts

- Both separately generated MPFB evaluation GLBs exist and passed the prior Godot import/render workflow.
- Male candidate: 18,815,428 bytes; female candidate: 19,390,176 bytes.
- Both exports contain 6 mesh objects, one skin/skeleton with 53 joints, and no animation clips.
- Both candidates use separate male/female macro profiles and different starter clothing assets from the CC0 system asset pack.
- These are technical evaluation candidates only. They are not installed in the active game, not registered in the runtime asset catalog, and not production-approved.

## Visual review findings

- The male diagnostic shows a fully clothed but generic A-pose candidate. The face/hair detail and clothing identity are not at the requested premium level; there are no locomotion clips.
- The female diagnostic shows an obvious detached/duplicated head-or-hair assembly above the face. This is a blocking visible defect, not a small polish issue.
- The current generator's provenance lists skin, eyes, eyebrows, eyelashes and hair, but its explicit attachment loop only adds clothing. The generated hierarchy still contains several extra head-part meshes, so the source of those parts and their transforms must be traced rather than assumed correct.
- Neither render demonstrates the requested close, detailed face quality, separate face variation assets, or reliable modular face/body assembly.
- The two candidate exports happen to have the same joint count, but that does not prove their bone hierarchy, bind pose, weights or deformation compatibility are equivalent.

## Required correction before either model can be integrated

1. Inspect the MPFB source hierarchy and the exported GLB node/mesh transforms for both foundations.
2. Identify the exact source object causing the female duplicate geometry; correct its attachment and transform at source, not with a runtime offset patch.
3. Add structural checks that reject disconnected head-part geometry and compare head/eye/hair bounds against the body head region.
4. Produce face close-ups, three-quarter views, full-body views and animation/deformation captures for each foundation.
5. Add locomotion clips and validate skin weights, facial/physique morph targets and outfit intersections independently.
6. Only then author the reference-matched Godot creator UI around the approved assets.

Do not port these two evaluation GLBs into the active game or mark them approved. The active game's existing hero GLB remains pending visual and licence review and is not a substitute for the distinct male/female foundation requirement.
