# GOOD & EVIL — Clean Production Project

This directory is the fresh production project boundary. It is intentionally separate from the recovered prototype in `game/`.

## Non-negotiable boundary

The recovered project is a reference archive, not the starting point for visual production. Do not copy its hero model, district GLBs, scene composition, materials, camera setup, generated geometry, or visual scripts into this project.

## What may be reused

Only independently verified technical knowledge or code may be reconsidered (for example, input-device detection, save-format lessons, build automation, or performance measurements). Every candidate must be reviewed and deliberately reimplemented or ported. Nothing is inherited automatically.

## Production sequence

1. Lock the visual and technical acceptance criteria.
2. Establish a clean Godot project and automated import/render validation.
3. Create and approve a new character visual target.
4. Create and approve a new environment visual target.
5. Integrate movement, camera, touch/gamepad/desktop input.
6. Profile the vertical slice on representative hardware before expanding.

## Acceptance rule

A successful import or startup test proves technical validity only. It does not prove visual quality, asset provenance, animation quality, mobile performance, or production readiness.

No placeholder asset may be presented as a finished feature. Every screenshot must be tagged with project name, engine/version, commit, capture type, and diagnostic/approval status.
