# Candidate Game Project — Status

Status: **CANDIDATE ONLY — VISUAL FOUNDATION NOT APPROVED**

This `game/` directory is the clean native-project candidate carried into `production/visual-foundation-reset`. It is not yet the approved production foundation.

## Retain for review

- Third-person character controller and shoulder-camera rig.
- Mobile touch-control scenes and input routing.
- Interaction, mission, checkpoint, and local-save systems.
- GLB visual loader and asset manifest structure.

These systems must be tested in the context of the approved character and environment before they are accepted.

## Blocked

- Hero GLBs: pending visual inspection, full licence verification, animation/deformation review, and Android profiling.
- District GLBs: missing from the audited branch.
- Procedural district generator: frozen and not approved for final art.
- CI smoke test: currently failing; do not call the candidate build healthy.
- Android package and Pixel 6a performance: not yet demonstrated by this audit.

## Important distinction

The capsule in `scenes/hero.tscn` is a physics collider. The visible character is loaded from the configured GLB path. If the GLB is absent or fails to load, the visual root remains empty by design. Do not substitute a visible capsule or generic mannequin and call it the protagonist.

The candidate project may be rebuilt or reorganised if its current structure prevents the approved visual result. Existing code is not entitled to survive merely because it exists.
