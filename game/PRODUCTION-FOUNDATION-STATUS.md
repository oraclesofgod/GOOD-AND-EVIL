# Candidate Game Project — Status

Status: **CANDIDATE ONLY — VISUAL FOUNDATION NOT APPROVED**

## Retained for technical review

- Third-person controller and shoulder-camera rig.
- Mobile touch-control scenes and input routing.
- Interaction, mission, checkpoint and local-save systems.
- GLB visual loader and asset-manifest structure.

None is accepted as production-ready until it passes project import, runtime, gameplay and Android tests.

## Visual blockers

- Hero GLBs: present in the repository but not visually inspected in the actual game, not proven to be the required custom character, and not accompanied by a complete, verified source chain.
- Environment: no approved district GLBs are present in the audited tree.
- The current Blender district generator creates an art blockout from primitive geometry. It is frozen and cannot be accepted as final art.
- Custom hoodie, cross garment, clothing details, face, hair and animation quality remain unapproved.
- Android package and Pixel 6a performance have not been demonstrated.

## Provenance caution

A legacy Three.js asset-fetch script downloads a separate model called “Casual Man” from vinish.dev under CC BY 4.0. The current repository does not prove that the two hero GLBs in `game/assets/hero/` are derived from that model. Do not transfer that credit or licence record to the hero GLBs without verifying their embedded metadata and exact derivation.

The existing hero licence note previously mentioned other source claims. Those claims are not backed by the required source files and evidence in this branch. They remain unverified.

## Capsule distinction

The capsule in `scenes/hero.tscn` is a physics collider. It is not a character model and must not be rendered or presented as the protagonist.

## Acceptance

The candidate becomes the production foundation only after an approved character and authored district are integrated, tested in motion, and validated on a representative Android device.
