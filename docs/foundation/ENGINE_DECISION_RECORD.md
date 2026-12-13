# GOOD AND EVIL — Engine Decision Record

**Decision ID:** ADR-002  
**Date:** 2026-12-13  
**Status:** Godot adopted as the active production implementation route; final lock remains conditional on proof  
**Working branch:** `production/godot-production-migration`

## Decision

Use **Godot 4** as the active engine implementation for the next GOOD AND EVIL production phase.

This is a practical production decision based on the accessible project and automation route, not a reduction in the visual target. The Unreal work remains preserved on `production/unreal-clean-start` as a benchmark and fallback reference. It is not the active dependency while no verified Unreal Editor/build workstation is available.

The Godot route becomes the permanent production engine only after the same quality gates are passed: real asset import, playable character and district, Android and Windows builds, device performance, input coverage, and repeatable automation.

## Why this route

- A clean Godot native project already exists in `game/` on the visual-foundation-reset lineage.
- The project has a concrete composition root, third-person controller, touch-control scenes, camera rig, mission and local-save systems, and a vehicle controller foundation.
- Godot is open source and can be used in a lightweight, automated workflow without first obtaining a proprietary Unreal Editor workstation.
- The user's available PC is not suitable for full-time editor work; the intended workflow remains repository-driven and automated where practical.
- The visual ambition remains unchanged: an authored, convincing protagonist and a detailed, coherent living district—not capsules, mannequins, primitive buildings, or a low-detail substitute.

## What this decision does not claim

- No Godot Editor session, successful import, clean runtime, Android package, Windows package, or physical-device test is certified by this decision.
- Existing hero and district binary assets have not been visually accepted merely because corresponding paths or binary blobs appear in repository history.
- Vehicle controller code is not a complete playable vehicle fleet.
- Touch controls do not by themselves prove wired, wireless, or Bluetooth gamepad support.
- A browser preview is not a native Android/Windows build.

## Preserved Unreal work

Keep `production/unreal-clean-start`, its source, documentation, and issue history intact. Do not delete branches, rewrite history, merge into `main`, or redirect existing Android update/release channels as part of this engine decision.

## Acceptance gates before final engine lock

1. **Project integrity:** pinned Godot version opens/imports the clean `game/` project without unresolved resources or script errors.
2. **Asset integrity:** hero and district assets have verified provenance/licences, clean imports, working materials/rigs/animations, and platform-appropriate variants.
3. **Visual acceptance:** in-engine captures show the approved hero and a coherent first living district at close-up and gameplay distance.
4. **Gameplay:** movement, camera, touch, keyboard/mouse, interaction, local save/load, and one complete narrative encounter work together.
5. **Controller:** wired and Bluetooth gamepad behaviour is tested on supported Android and Windows devices, including reconnect and focus/resume.
6. **Platform builds:** repeatable Windows and Android packages build from the same pinned commit; Android installs and launches on the target phone.
7. **Performance:** frame time, memory, loading, thermal behaviour, and touch usability are measured on the target device.
8. **Automation:** source validation and export steps run reproducibly without requiring the user to operate a desktop editor manually.

If a gate fails, fix the demonstrated blocker or reconsider the route with evidence. Do not silently lower the visual target.

## Asset and licensing policy

Every external asset must have its source, creator, licence, attribution requirement, redistribution permission, modifications, and runtime variants recorded. A free download is not automatically cleared for commercial redistribution.

## Release safety

The default `main` branch and existing Android package identity/update lineage are preserved. No production release manifest, signing key, package identity, or update channel may be changed as part of this migration without a separate tested release-migration plan.
