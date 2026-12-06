# GOOD AND EVIL — Android Preview Review
Date: 2026-12-06
Reviewed build: Android arm64 debug APK from commit c7c5c8e
Evidence: user-provided 33-second Pixel 6a screen recording, current Godot scenes/scripts, Android export log.

## Verdict

The build is a meaningful technical proof of concept, not a premium-game preview. The character is the strongest element and should be preserved as a candidate while its rig, animation clips and materials receive a proper audit. The current environment, display presentation, locomotion and touch interface do not meet the agreed target.

## Observed blockers

1. **Display and framing:** the recording shows the 16:9 game view occupying only a narrow central region of a portrait recording, with an early orientation/framing change. This is not acceptable for a mobile game. The project now explicitly requests landscape orientation and an expanded viewport. Device validation is still required.
2. **World scale and continuity:** the current generator describes a short road corridor with sidewalks, a small number of repeated low-rise buildings and one landmark. Runtime collision uses a bounded ground slab. The recording shows a visible void/edge and no convincing connected lower district or vertical circulation. This is a blockout, not a complete city.
3. **Architecture:** repeated façade modules do not yet read as complete buildings. Roofs, side/rear treatment, ground transitions, block-to-block variation, street intersections, distant skyline and continuous collision/terrain need an authored rebuild.
4. **Locomotion:** the controller translates the body independently of the imported character's gait. The visual system selects named clips but did not match clip playback speed to travel speed or play a landing transition. The first corrective pass now uses a slower walk, a distinct run, gait playback-rate matching and an optional landing clip. Foot planting, foot IK, root-motion review and exact clip verification remain open.
5. **Jump:** the original physics arc was modest and did not guarantee a corresponding jump/land animation. The first corrective pass increases the jump arc and uses a landing clip when present. It is not accepted until observed in motion.
6. **Touch UI:** the original joystick and action targets were small for a phone. The first corrective pass enlarges them and adjusts their spacing. Camera-look interaction and multi-touch must still be tested on the Pixel 6a.
7. **Stability:** the recording shows visual framing changes and some scene irregularities. It does not, by itself, prove a process crash. Capture Android runtime logs and frame-time data before classifying it as a crash or GPU instability.

## Corrective work committed in this pass

- Explicit landscape orientation and expanded viewport.
- Replace the visible default engine boot splash with a neutral dark boot background; custom game identity is configured as the project icon.
- Larger joystick and action controls.
- Slower walk speed, distinct run speed, higher jump arc, gait playback-rate adjustment and landing animation support.

These changes are a first corrective pass, not acceptance of the build.

## Production milestones

### A. Mobile presentation
- Verify landscape lock and full usable-screen coverage on Pixel 6a and common 19.5:9 / 20:9 displays.
- Validate safe areas, camera touch zone, joystick reach and simultaneous movement/look/jump inputs.
- Finish a polished, responsive HUD with no clipping or letterboxing.

### B. Character and movement
- Inspect every animation clip in the actual rig and verify naming, duration, looping and retargeting.
- Build a locomotion state machine for idle, walk, run, start/stop, turn, jump, fall and land.
- Add foot contact/IK and tune movement speed against stride length.
- Validate camera follow, shoulder offset, rotation sensitivity and collision obstruction.

### C. City rebuild
- Replace the bounded floating street slab with continuous terrain and a connected street/block layout.
- Build complete buildings with roofs, interiors or convincing window depth, side/rear elevations, proper foundations and collision.
- Add intersections, alleys, sidewalks, ramps/stairs and believable transitions between elevation levels.
- Establish a skyline and distant city mass so the player never sees the edge of the world.
- Add lighting variation, signage, street furniture, vegetation and environmental detail without repeating the same façade pattern.

### D. Stability and performance
- Collect Android logs and reproduce the reported flicker.
- Measure frame time, memory and thermal behaviour on the target device.
- Profile draw calls, mesh complexity, shadows, texture memory and overdraw.
- Add LOD, culling and mobile-specific quality settings where measurements justify them.

### E. Game systems and presentation
- Only after A–D pass: build the opening sequence, title/menu flow, save flow, NPC schedules, traffic, interactions and meaningful choice systems.
- Keep the game identity independent of Elohim branding so the technology can support a family of separate simulation titles.

## Acceptance rule

A green export or successful import is not visual acceptance. Each milestone must be inspected in motion on a representative Android device. Do not label the game complete until the character, environment, controls, performance and core gameplay meet the intended quality bar.

## Connected-city rebuild now in progress

A second environment pass has replaced the single road corridor with a connected first-district layout:

- Three east-west streets and two north-south streets, with six junctions and crossings.
- A continuous 320 m ground field rather than an isolated road platform.
- Additional residential frontages, corner buildings, a church plaza, street lamps, trees and a distant skyline.
- Linked source mesh data for repeated architectural modules to reduce duplicated geometry in the exported GLB.
- A wider overview render plus a separate street-level review render.
- Runtime ground and building collision dimensions are being aligned to the regenerated layout.

The generated desktop/mobile GLBs and their review renders still need to complete and pass inspection. This is not yet accepted as a finished city.
