# HERO, CAMERA AND TOUCH-CONTROL RECONCILIATION — AUDIT 06

Date: 2026-12-21  
Scope: read-only comparison of the clean production staging foundation against the gameplay milestone candidate. No gameplay source or assets were migrated by this audit.

## Repositories and exact refs inspected

Repository: `oraclesofgod/GOOD-AND-EVIL`

- Clean production staging branch: `audit/clean-production-source-register`
- Clean project root: `new-game/`
- Gameplay milestone candidate: `work/milestone-01-gameplay-delivery`
- Candidate files inspected:
  - `game/scripts/hero_visual.gd`
  - `game/scenes/hero.tscn`
  - `game/scripts/hero_controller.gd`
  - `game/project.godot`
- Clean foundation files inspected:
  - `new-game/scripts/player/player_controller.gd`
  - `new-game/scripts/input/mobile_touch_controls.gd`
  - `new-game/scripts/camera/third_person_camera.gd`
  - `new-game/project.godot`

## What the candidate genuinely contributes

1. A rigged hero visual loader that selects desktop or mobile GLB at runtime, searches for an AnimationPlayer, indexes imported clips, aligns model height/feet to the gameplay origin, and drives locomotion/social actions.
2. A scene with a dedicated CharacterBody3D capsule, VisualRoot, CameraRig and SpringArm3D.
3. A camera-relative movement controller with walk/run/jump, contextual raycast interaction, vehicle entry/exit, mobile input hooks and camera smoothing.
4. The previously inspected desktop/mobile GLBs contain one skinned mesh and skeleton, 15 named materials and 25 animation clips, including locomotion, jump/fall, wave, sitting and vehicle/riding clips.

These are useful candidate components, not a drop-in complete player system.

## Integration defects and acceptance gaps

### 1. Animation state edge cases

- The visual driver only clears its active action on completion for the social-action lock and the landing action. A one-shot jump animation can finish while the actor is still airborne; if no fall clip is recognized, the active action can remain `jump` and prevent replay, leaving a held final pose. The candidate does have a fall clip in the inspected GLB, but the no-fall and import-name fallback paths still need explicit tests.
- The importer recognizes clips by substring. This is convenient but can select unintended clips if future asset packs add similarly named variants. Final integration should use an explicit clip-alias map with required/optional validation.
- Missing core clips currently produce a warning in one path rather than a hard acceptance failure. Production hero assets should fail closed in automated acceptance, not silently ship incomplete animation.
- No Godot import/playback test has yet established that the binary GLBs import, their skeleton tracks bind correctly, and every intended animation plays without errors.

### 2. Visual grounding and camera

- Feet alignment derives bounds from MeshInstance3D AABBs and node transforms. It does not yet prove animated foot contact, absence of floor penetration, correct facing direction, or correct framing at runtime.
- The candidate hero scene uses a 1.82 m capsule and a camera target at 1.15 m, with a shoulder offset. This is a reasonable starting geometry, not proof of full-body framing or camera non-clipping.
- The candidate controller smooths camera yaw/pitch and aims the camera in `_process`; actual device and desktop capture tests are still required for camera collision, occlusion, fast rotation and zoom limits.
- The clean foundation's camera and player controller are separate scripts with a different input/movement contract. They must not be combined by copying isolated functions; one authoritative camera-relative basis and one movement-intent contract must own the final frame update.

### 3. Touch-input integration

- The clean touch control emits look and pinch signals and synthesizes movement/action InputMap events. The candidate hero controller instead exposes direct methods such as `set_mobile_move_vector`, `add_mobile_camera_delta`, `request_mobile_jump`, and `set_mobile_run`.
- These interfaces are not directly compatible. A single input-intent adapter/router is required so joystick, touch buttons, mouse/keyboard and gamepad feed the same actions without duplicate ownership or contradictory release behaviour.
- The clean touch surface currently exposes pause, sprint, interact and jump plus a left-side joystick and right-side look/pinch. It does not yet implement the full requested contextual action set (sit, wave, vehicle controls, flight, etc.); these should be surfaced contextually rather than crowding every action onto the default HUD.
- Multi-finger ownership, simultaneous joystick/look/action input, action release when fingers leave in different orders, orientation/resolution changes and physical gamepad coexistence need automated tests on Android hardware.

### 4. Scene and service dependencies

- The candidate hero controller types its vehicle dependency as `GoodAndEvilVehicle`; vehicle scripts/scenes and their service dependencies must migrate as a complete dependency group.
- The candidate uses input actions including `move_*`, `run`, `jump`, `interact`, and optional `social_wave`. The clean foundation currently has its own `GameInput.ensure_actions()` contract. These action maps need one canonical registry.
- Save-service paths and names differ between branches (`/root/SaveService` versus `/root/GoodAndEvilSaveService` in the clean project configuration). The final player must use the canonical save service rather than preserve a stale hard-coded singleton path.

## Renderer decision requiring explicit validation

The clean production project currently declares Godot 4.4 GL Compatibility for desktop and mobile. The gameplay candidate declares Forward+ on desktop and Mobile renderer on mobile. This is a material project-level difference, not a safe file-level merge.

Decision gate:
- Keep the clean baseline renderer until a dedicated Android/PC render comparison has been run on representative hardware.
- Test lighting, shadows, material fidelity, transparency, post-processing, memory and frame pacing on both target classes.
- Select the highest-quality renderer combination that actually passes the agreed hardware/performance acceptance; do not claim Forward+ mobile support solely because the project setting exists.

## Required reconciliation architecture

1. One authoritative player actor/controller and movement-intent interface.
2. One input router translating keyboard, mouse, gamepad and multi-touch into the same semantic intents.
3. One camera rig owning yaw, pitch, zoom and collision, with movement derived from the same camera basis.
4. One animation state machine with explicit aliases, transition rules, interrupt policy and completion handling.
5. One contextual interaction/action registry for social, seating, vehicle and later flight actions.
6. One canonical save-service interface and vehicle interface.
7. Desktop/mobile hero assets registered as approved variants only after import, rig, animation, visual and performance tests pass.

## Required tests before integration acceptance

- Import both GLBs in a clean Godot 4.4.1 project and instantiate both variants.
- Assert mesh, skeleton, materials, animation player and required clip aliases.
- Play every required clip and verify animation completion/loop policy.
- Exercise jump-to-fall-to-land transitions, including missing optional clips.
- Verify foot grounding, character scale, facing, camera framing and camera collision.
- Rotate camera through full yaw range while moving in every direction.
- Simultaneously operate joystick, look, pinch and action buttons; test all finger-release orders.
- Verify keyboard/gamepad/touch coexistence and contextual action availability.
- Run the same acceptance scene on Android and PC; record actual frame pacing and memory.

## Current decision

**Candidate accepted for further controlled validation, not yet approved for migration.** The GLB assets and gameplay code are materially valuable, but the interfaces, animation edge cases, save/vehicle dependencies, renderer setting and device-level acceptance must be reconciled first. No source branch was merged, rewritten or deleted.
