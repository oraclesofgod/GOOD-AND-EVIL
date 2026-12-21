# GOOD AND EVIL — Candidate Native Game Project

Status: **CANDIDATE — NOT VISUALLY APPROVED**

This directory contains the clean Godot candidate carried into the production visual reset. It is not yet the accepted production foundation and it is not a completed playable district.

## What exists

- Godot 4.4 project configuration and a composition-root scene.
- Third-person character controller and shoulder-camera rig.
- Mobile joystick, camera-look, run and jump input scenes.
- Interaction prompt, mission director, objective HUD and local save service.
- A GLB visual loader designed to receive a separately approved rigged character.
- A district loader designed to receive a separately approved authored environment.

These are candidate systems. They still require import, runtime, gameplay and Android verification.

## What does not yet exist as an approved deliverable

- An approved protagonist matching the agreed character brief.
- An approved custom hoodie, cross garment, denim, shoes, face and hair.
- An approved, coherent, detailed first district (candidate desktop/mobile GLBs exist but remain blocked pending visual and collision acceptance).
- A completed pedestrian and traffic simulation.
- A verified Android package or Pixel 6a performance result.
- A complete playable narrative encounter.

The current hero GLBs remain **pending**. The district runtime GLBs are not present. A missing model intentionally leaves the visual root empty; the physics capsule is collision only and must never be shown as the protagonist.

## Frozen material

- `game/tools/build_golden_hour_district.py` is a historical blockout generator. It uses primitive geometry to assemble a district and is not approved for final art.
- `prototypes/threejs/` and `prototypes/godot/` are frozen historical experiments.
- The earlier engine-feasibility workflow is archived on this branch; it must not build or publish the old prototype.

## Development rule

The production target is a detailed, believable third-person living district, as defined in `docs/PRODUCTION-RESET-AND-ACCEPTANCE.md`. We build from inspected, licensed, art-directed assets. We do not polish the old blockout into a pretend final environment.

A code commit, asset import, or green static check is not proof that the game is visually complete or playable.
