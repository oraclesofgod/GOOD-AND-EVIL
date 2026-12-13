# GOOD AND EVIL — Vehicle Input and Control Standard

**Status:** Approved input design contract; portable semantic vehicle-input model, mapping-validation core, seat/possession lifecycle contract and first road-car control adapter are committed. Unreal vehicle pawns, Enhanced Input contexts and runtime behaviour are not yet implemented.
**Engine target:** Unreal Engine 5.9.
**Platforms:** Android and Windows first; iOS when its platform build route is ready.

## 1. Core rule

Vehicles use the same semantic input pipeline as on-foot gameplay. A device mapping produces an action; the active gameplay context decides what that action means. Do not duplicate vehicle physics or gameplay rules for touch, keyboard/mouse and gamepad.

Entering a vehicle activates its context. Exiting, being ejected, losing possession, opening a blocking menu or losing focus must remove/suspend that context and neutralise held throttle, steering, brake and flight inputs. No input may remain stuck after a disconnect.

Vehicle support is not complete until actual vehicle pawns, possession/seat transitions, Enhanced Input contexts, HUD prompts, physics tuning and platform tests exist.

## 2. Shared semantic action vocabulary

- Move/steer horizontal
- Move/steer vertical
- Throttle
- Brake
- Reverse
- Handbrake
- Gear up / gear down (only if the selected transmission model exposes gears)
- Vehicle primary / secondary interaction
- Look / camera orbit
- Camera reset / rear view
- Exit vehicle
- Horn / bell
- Lights / indicators where the vehicle and game design support them
- Flight yaw, pitch, roll and throttle for aircraft
- Boat throttle, steering and reverse for watercraft

Actions not supported by a vehicle type remain unavailable; do not show dead controls.

## 3. Contexts and control behaviour

### On foot
- Keyboard: WASD movement, mouse camera, Space jump, E interact; all remappable.
- Gamepad: left stick movement, right stick camera, configurable face buttons for jump/interact.
- Touch: adaptive movement/camera zones and contextual action buttons.

### Cars and road vehicles
- Keyboard: A/D steer, W accelerate, S brake/reverse, Space handbrake, mouse camera; bindings remappable.
- Gamepad: left stick steer, right trigger accelerate, left trigger brake/reverse, face/bumper button handbrake, right stick camera. Exact face/bumper assignment remains remappable and prompts must reflect the actual binding.
- Touch: left steering wheel/steering zone; right-side accelerator and brake pedals; contextual handbrake and camera controls. Pedal size and side must be adjustable and safe-area aware.
- Automatic transmission is the accessible default. Manual gears are optional only if gameplay actually implements them.

### Motorcycles and bicycles
- Steering and throttle/brake remain separate semantic actions.
- Gamepad: left stick steering; triggers throttle/brake; right stick camera.
- Touch: steering zone plus throttle/brake controls, with an optional simplified assisted-balance mode.
- Do not require players to perform simultaneous complex gestures to stay upright. Balance assistance and accessibility alternatives must be available.
- Motorcycle and bicycle handling are separate tuning profiles, not a single copied physics setup.

### Aircraft, if included in the playable world
- Keyboard: configurable pitch, roll, yaw and throttle axes; default bindings must be discoverable and remappable.
- Gamepad: left stick pitch/roll or the selected flight scheme, triggers or shoulder controls for throttle, and configurable yaw; provide alternate schemes because controller layouts vary.
- Touch: separate flight stick and throttle slider/controls, plus clearly visible landing/exit actions where relevant.
- Flight assists and sensitivity curves must be configurable. Do not activate aircraft controls until an aircraft is actually possessed.
- Aircraft availability, flight physics, camera, takeoff/landing and world boundaries require a separate gameplay implementation gate.

### Boats, if included
- Steering and throttle/reverse use a watercraft-specific context.
- Provide touch steering and throttle controls, gamepad analogue steering/triggers and keyboard alternatives.
- Water handling must be tuned separately from cars.

## 4. Input context lifecycle

Required contexts:
- IMC_PlayerOnFoot
- IMC_UI
- IMC_VehicleRoad
- IMC_Motorcycle
- IMC_Bicycle
- IMC_Aircraft (only when aircraft gameplay is implemented)
- IMC_Watercraft (only when watercraft gameplay is implemented)
- IMC_ContextualInteraction

The vehicle controller/possession system owns activation and removal. Use explicit priorities. A vehicle context must not coexist with on-foot movement bindings in a way that drives both pawns. UI contexts take precedence while a blocking menu is open.

On entry: validate seat/ownership, neutralise stale input, activate the matching vehicle context, refresh prompts and set camera mode.
On exit: neutralise all vehicle axes, remove the vehicle context, restore on-foot context and refresh prompts.
On disconnect/focus loss: neutralise all axes immediately; retain vehicle/game state and require deliberate input after resume.

## 5. Calibration, accessibility and feedback

- Independent steering, camera and flight sensitivity.
- Separate movement/steering and camera dead zones.
- Optional response curves and steering assist.
- Invertible vertical camera and flight axes.
- Touch layout handedness and UI scale.
- Remappable bindings per semantic action and input device.
- Optional vibration toggle and intensity; no gameplay information may rely only on vibration.
- Generic glyph fallback if the exact device/binding cannot be identified.
- Context prompts update when the player enters/exits a vehicle or changes active input device.

## 6. Controller remapping requirements

Use Unreal Enhanced Input's supported player-mappable key/profile facilities after verifying the exact UE 5.9 API in Editor. Do not mutate a live Mapping Context ad hoc as a substitute for player remapping.

A remap operation must:
1. Identify a semantic action and current mapping context.
2. Capture one new physical key/button.
3. Reject invalid, reserved system and duplicate bindings unless the user explicitly chooses a supported swap.
4. Show conflicts before applying.
5. Persist the player's mapping profile.
6. Restore defaults and recover from invalid/corrupt profiles.
7. Refresh glyphs/prompts from the effective mapping, not a guessed controller brand.
8. Provide keyboard/mouse, gamepad and touch alternatives for essential actions.

## 7. Vibration / haptics requirements

Vibration is optional and off/on plus intensity must be user-configurable. Haptics are feedback only, never the only signal for danger, success, navigation or accessibility-critical events.

Use platform-supported Unreal force-feedback/haptic pathways and authored effect assets appropriate to each platform. Check platform capability before playing an effect. Respect OS/controller restrictions, avoid continuous high-intensity effects, and stop effects on pause, disconnect, focus loss and application suspension. If no supported device/effect exists, fail silently and preserve visual/audio feedback.

A settings toggle alone does not constitute working vibration. Acceptance requires an Unreal-compiled implementation, authored effect assets, supported-device tests and proof that the setting actually suppresses/adjusts output.

## 8. Acceptance gates

- V1: on-foot to vehicle entry/exit switches exactly one gameplay context and never leaves stuck input.
- V2: car, motorcycle and bicycle controls work through touch, keyboard/mouse and gamepad.
- V3: aircraft and watercraft are tested only if their gameplay is implemented.
- V4: remapping persists, handles conflicts, restores defaults and updates prompts.
- V5: vibration toggle/intensity controls real supported haptic output and safely stops on lifecycle events.
- V6: Android and Windows physical-device tests; iOS has a separate signed build and device gate.
- V7: Unreal 5.9 Editor compile and packaged build evidence.

Record engine version, build ID, device/OS, controller model, connection type, effective bindings and test result. Source checks and portable unit tests are not substitutes for Editor compilation or physical-device tests.

## 9. Unreal vehicle engine foundation

The project descriptor now enables Epic's `ChaosVehiclesPlugin`, and the game module declares the `ChaosVehicles` dependency. This selects the standard Chaos wheeled-vehicle route for the first car rather than inventing a custom vehicle physics solver. Epic's UE 5.9 setup guidance identifies the required vehicle assets: a vehicle skeletal mesh, physics asset, animation blueprint, vehicle pawn, wheel classes and engine torque curve. The movement component and wheel setup must be configured against the actual imported vehicle skeleton and wheel-bone names.

This repository change is project configuration only. It has not yet been opened in Unreal Editor or compiled with UnrealBuildTool. The plugin's availability and exact UE 5.9 module/API compatibility must be confirmed by the real editor/toolchain before any runtime vehicle class is added. No vehicle mesh, wheel assets, physics asset, animation blueprint, torque curve or drivable map is present yet. See Epic's [Chaos Vehicles setup guide](https://dev.epicgames.com/documentation/unreal-engine/how-to-set-up-vehicles-in-unreal-engine?lang=en-US).

## 10. Current implementation boundary

The repository currently has an on-foot Enhanced Input source bridge, a touch HUD/settings panel, portable device-state and input-tuning tests, controller lifecycle source, a bounded portable vehicle-input model, a controller-binding validation model with bounded versioned binary serialisation, a portable vehicle seat/possession state machine with passenger access, driver/pilot gating, focus-loss neutralisation and forced-exit handling, and separate portable road-car, motorcycle, bicycle and aircraft control adapters. The road-car adapter has speed-sensitive steering and standstill-gated reverse; the two-wheel adapters have speed-sensitive steering, separate throttle/brake values and bounded optional balance-assist output. The vehicle session now exposes `EffectiveRoadControl`, which applies those controls only when the player is fully occupying a road vehicle's driver seat; passengers, transition phases and non-road vehicle sessions receive neutral road-car output. Vehicle input, profile persistence-format, vehicle-session lifecycle, road-car seat-authority, motorcycle, bicycle and aircraft control tests are registered in the portable CMake test suite. The road-car adapter's initial portable core CI run 49143445746 passed on Ubuntu and Windows. The later seat-authority integration run 49143672724 also passed its Configure, Build and Test steps on Ubuntu and Windows. The latest Chaos Vehicles configuration commit 75cee13073c19fff4b676083bc87cec52437f526 passed both project-structure validation and portable-core CI.

Not yet implemented: Unreal vehicle pawns/physics, actual Unreal seat and possession transitions, vehicle-specific Enhanced Input contexts, vehicle touch layouts, live Unreal player-mappable integration, key-capture UI, platform profile file storage/encryption, vibration settings/effect assets, Unreal Editor compilation, packaged builds or physical controller/haptic tests. The road-car adapter is a portable control-value calculation only; it does not yet drive a Chaos vehicle or define a complete handling/physics model. Do not claim vehicle or full controller support is shipped until these gates pass.


## 11. First road vehicle production specification

The first actual drivable car is governed by [FIRST_ROAD_VEHICLE_PRODUCTION_SPEC.md](../vehicles/FIRST_ROAD_VEHICLE_PRODUCTION_SPEC.md). It defines asset provenance, the required skeletal mesh/Physics Asset/wheel/torque/animation assets, UE 5.9 Editor authoring order, shared touch/keyboard/gamepad controls, handling acceptance, mobile performance gates and evidence requirements. The clean-start branch currently has no Content directory or vehicle assets, so the next real dependency is a licensed, structurally suitable vehicle asset package and a verified UE 5.9 Editor/build environment. This is deliberately a production gate, not a claim that a car is already playable.


## 12. Portable two-wheel control foundation

`TwoWheelVehicleControl.h` adds distinct motorcycle and bicycle control-value adapters. Both reduce steering response as speed rises, keep throttle and service braking separate, and provide a bounded optional balance-assist value so touch users are not forced into complex balancing gestures. The bicycle adapter treats throttle as pedal effort and does not expose reverse or handbrake output. Automated portable tests cover both categories, speed response, wrong-category rejection and tuning bounds. This does not implement motorcycle/bicycle meshes, Chaos two-wheel physics, suspension, wheel contact, runtime balance simulation or device input. Those remain Unreal Editor and physical-device gates.


## 13. Portable aircraft control foundation

`AircraftControl.h` preserves independent pitch, roll, yaw, throttle and brake channels, applies bounded sensitivity settings and a conservative control-authority damping factor, and rejects non-aircraft input. Portable tests cover axis separation, expected scaling, wrong-category rejection and tuning bounds. This is not an aircraft pawn or flight simulation: aerodynamics, lift/drag, stall behaviour, engine response, takeoff/landing, camera, flight HUD and device-specific flight layouts remain unimplemented and require the verified Unreal engine route.
