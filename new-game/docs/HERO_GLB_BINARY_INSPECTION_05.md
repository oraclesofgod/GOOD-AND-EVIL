# Hero GLB binary metadata inspection — 2026-12-21

## Source and method
Inspected the actual base64-encoded GLB source assets from `work/milestone-01-gameplay-delivery`, not a generated illustration or image-search result. Parsed the GLB v2 JSON chunk metadata directly from the binary payload.

## Verified desktop hero metadata
File: `game/assets/hero/good_and_evil_hero.glb`
- GLB magic: `glTF`
- GLB version: 2
- Header-declared file size: 10,683,520 bytes
- One mesh, one skin/skeleton.
- 15 named materials, including skin, eyes, shoes, trousers, hoodie, watch and boots.
- 25 named animation clips:
  Idle, Crouch idle, Walk, Run, Walk backwards, Strafe left, Strafe right, Jump, Fall, Wave, Cheer, turn-left/right clips, full turn, Drive car, Sit (passenger), Ride bicycle, Ride motorcycle, Ride horse (trot), Paddle canoe, Paddle kayak, Row boat, Drive boat (helm).
- Animation channels: 70 per clip.
- Skeleton includes standard humanoid joints, hands/fingers, legs, feet and head.

## Verified mobile hero metadata
File: `game/assets/hero/good_and_evil_hero_mobile.glb`
- GLB magic: `glTF`
- GLB version: 2
- Header-declared file size: 6,932,832 bytes; decoded payload length matches the GLB header.
- One mesh, one skin/skeleton.
- Same 15 named materials.
- Same 25 named animation clips and 70 channels per clip.

## What this establishes
The source branch contains a real skinned humanoid hero asset with a broad set of locomotion, social, jump, sitting and vehicle-related clips, plus a smaller mobile GLB. This is materially better than the clean foundation's capsule placeholder and is a strong candidate for migration.

## What this does not yet establish
- Successful import in the clean production project.
- Correct clip naming after Godot import and compatibility with `hero_visual.gd`'s normalized lookup.
- Correct root motion, retargeting, skin weights, bone orientation, animation transitions, foot contact or visual quality in the live camera.
- Desktop/mobile frame time, memory, draw calls or GPU performance.
- Female foundation/body/head/hair/outfit asset availability. The inspected hero asset has one humanoid mesh and one skin; it is not evidence of a distinct female character foundation.
- Asset provenance/licensing approval.

## Acceptance gate
Import both GLBs into the clean project with Godot 4.4.1, instantiate them in the actual gameplay scene, and run a capture/test pass for full-body camera framing, feet grounding, idle/walk/run transitions, forward run-jump, wave, sit, vehicle pose, and mobile performance. Keep modular male/female foundations as a separate asset-completeness gate; do not represent this single hero mesh as both distinct character foundations.
