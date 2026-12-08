# GOOD AND EVIL — Candidate Native Game Project

Status: **CANDIDATE — NOT VISUALLY APPROVED**

This directory contains the current Godot native game project. It is the active implementation, but its visual and gameplay acceptance gates are still open.

## What exists

- Godot 4.4 project configuration and a composition-root scene.
- Third-person character controller and shoulder-camera rig.
- Mobile joystick, camera-look, run and jump input scenes.
- Interaction prompt, mission director, objective HUD and local save service.
- A GLB visual loader with desktop and mobile protagonist assets present, pending visual and animation approval.
- A district loader with desktop and mobile Golden Hour District GLBs and matching collision manifests present, pending in-game visual and device approval.

These are candidate systems. They still require import, runtime, gameplay and Android verification.

## What does not yet exist as an approved deliverable

- An approved protagonist matching the agreed character brief.
- An approved custom hoodie, cross garment, denim, shoes, face and hair.
- An approved, coherent, detailed first district.
- A completed pedestrian and traffic simulation.
- A verified Android package or Pixel 6a performance result.
- A complete playable narrative encounter.

The current hero GLBs remain **pending visual and animation approval**. The district GLBs are present and structurally validated, but the running environment has not passed visual or physical-device acceptance. A missing hero model intentionally leaves the visual root empty; the physics capsule is collision only and must never be shown as the protagonist.

## Frozen material

- The former browser-based and legacy Godot prototypes have been removed from the active branch. The native Godot project is the sole active game runtime.

## Development rule

The production target is a detailed, believable third-person living district, as defined in `docs/PRODUCTION-RESET-AND-ACCEPTANCE.md`. We build from inspected, licensed, art-directed assets. We do not polish the old blockout into a pretend final environment.

A code commit, asset import, or green static check is not proof that the game is visually complete or playable.
