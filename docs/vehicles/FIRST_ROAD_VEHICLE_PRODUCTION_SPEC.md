# GOOD AND EVIL — First Road Vehicle Production Specification

**Purpose:** Define the first real drivable vehicle slice for Unreal Engine 5.9 without pretending a portable input model is a playable vehicle.
**Status:** Production specification only. No vehicle art, imported assets, Unreal pawn, map or packaged build is present yet.
**Target platforms:** Windows and Android first. iOS is a later platform gate.

## 1. First vehicle scope

Build one grounded, road-legal passenger car as the first vehicle. It must be usable in a compact, controlled test area before being placed in the open world. The first slice proves entry/exit, driver authority, camera, handling, braking/reverse, touch controls, keyboard/mouse and gamepad. It does not attempt traffic AI, damage, customisation, multiplayer or a full vehicle roster.

The first car should be an original GOOD AND EVIL design or a properly licensed asset. Do not copy a recognisable proprietary vehicle model, logo or livery.

## 2. Required source asset package

The selected asset must include, or allow us to author lawfully:

- A vehicle skeletal mesh with documented wheel bone names and sensible origin/forward axis.
- A matching Physics Asset with a stable chassis body and appropriate collision shapes.
- Four correctly oriented wheel meshes or wheel geometry suitable for Chaos wheel classes.
- A clear front/rear axle and wheelbase measurement.
- A usable interior/cockpit mesh if first-person vehicle camera is part of the chosen slice; otherwise defer cockpit detail.
- Textures/materials with documented source licence, texture dimensions and permitted modification/distribution.
- A source licence that explicitly permits commercial game distribution and modification, if applicable.
- Source files or an editable interchange format plus exported Unreal-ready assets.

Reject assets with unclear licence, missing skeletal wheel structure, broken scale/orientation, excessive hidden geometry, or dependencies that cannot be redistributed.

## 3. Unreal assets to author

Create and verify in Unreal Editor 5.9:

1. Imported vehicle skeletal mesh.
2. Physics Asset, with collision checked in the Physics Asset editor.
3. Front and rear Chaos wheel classes with measured radius, width, suspension and steering configuration.
4. Engine torque curve asset with a documented initial tuning profile.
5. Transmission setup; automatic transmission is the default.
6. Vehicle Animation Blueprint for wheel rotation, steering, suspension and optional visual effects.
7. AGoodAndEvilRoadVehiclePawn (or Blueprint child) based on the verified UE 5.9 Chaos wheeled vehicle pawn/component API.
8. Vehicle camera with collision-aware follow, adjustable orbit and a reset/rear-view action.
9. Vehicle interaction/seat component that uses the existing portable session authority model.
10. Dedicated road-vehicle Enhanced Input context and vehicle HUD.
11. A small test map with a level, safe run-off area, turning space and a simple ramp/curb test.

Do not write native Chaos pawn code until the pinned UE 5.9 headers and plugin module are available to compile against. Verify the exact class names, constructors and input APIs in that engine version.

## 4. Control contract

All devices drive the same semantic vehicle actions:

- Steering: signed analogue value, with speed-sensitive steering response.
- Throttle: 0 to 1.
- Brake: 0 to 1.
- Reverse: deliberate low-speed selection; never engage reverse while travelling forward at speed.
- Handbrake: independent from service brake.
- Camera look/reset and exit: contextual actions.

Default device presentation:

- Touch: left steering wheel/zone; right accelerator and brake pedals; handbrake and camera controls placed in a reachable secondary cluster. Respect safe areas, handedness and UI scale.
- Gamepad: left stick steering, right trigger throttle, left trigger brake, remappable handbrake, right stick camera.
- Keyboard/mouse: A/D steering, W throttle, S brake/reverse behaviour, Space handbrake, mouse camera.

Do not display controls unsupported by the current vehicle. Prompt glyphs must reflect the active input family and effective remapping.

## 5. Handling and safety acceptance

- Vehicle remains grounded and stable at rest.
- Steering is progressive and reduces appropriately at higher speed.
- Acceleration, braking and reverse are separate behaviours.
- Reverse cannot abruptly engage at road speed.
- Handbrake is distinct from normal braking.
- Suspension and wheel contact behave plausibly over the test surface.
- Camera avoids clipping through the vehicle and nearby geometry.
- Entry/exit is blocked when no valid seat/vehicle exists.
- Passengers cannot drive; only the validated driver seat receives control.
- Entry, exit, pause, focus loss, disconnect and vehicle destruction neutralise inputs correctly.
- No stuck throttle, steering or brake after reconnect/resume.

Initial numeric tuning is provisional until the actual mesh dimensions, mass distribution, wheel radius and suspension geometry are measured. Do not tune against arbitrary guessed dimensions.

## 6. Mobile and desktop performance

The same gameplay rules must work on Android and Windows, but rendering budgets may differ. Use scalable vehicle materials, texture LODs, mesh LODs, shadow settings and effects. Avoid requiring expensive real-time reflections or excessive transparent materials for the car to look acceptable.

Measure frame time, memory, shader compilation, load time and package size on the target Android device and a representative Windows machine. Do not declare mobile readiness based only on editor viewport performance.

## 7. Evidence gates

- **RV0 — Asset provenance:** licence and source files checked; mesh structure and dimensions documented.
- **RV1 — Import:** mesh, wheel bones, Physics Asset and materials verified in UE 5.9 Editor.
- **RV2 — Pawn:** Chaos movement component, wheel setup and torque curve compile and run in the test map.
- **RV3 — Driving:** throttle, steering, braking, reverse, handbrake and camera verified with keyboard/mouse and gamepad.
- **RV4 — Touch:** safe-area-aware mobile steering and pedals work without obstructing the view.
- **RV5 — Lifecycle:** driver/passenger authority, entry/exit, focus loss and disconnect tests pass.
- **RV6 — Packaging:** Windows and Android packages launch and pass the vehicle test on physical devices.

Every capture/log must identify commit, engine version, build ID, platform and whether it is an editor test, running package or physical-device test. Portable unit tests and static repository checks cannot satisfy RV1–RV6.

## 8. Current blocker and next implementation order

The clean-start branch currently has no Content/ directory or imported vehicle assets. Therefore the next real dependency is a lawfully distributable, structurally suitable vehicle asset package plus a working UE 5.9 Editor/build environment. Once both exist, implement in this order: import and validate the asset; create wheel/physics/torque assets; compile a minimal Chaos pawn; wire the existing driver-authorised road control adapter; add device-specific HUD; test and package.

Until that chain is verified, keep the work at specification and portable-core level. Do not fabricate an Unreal screenshot, playable car, APK or completion claim.
