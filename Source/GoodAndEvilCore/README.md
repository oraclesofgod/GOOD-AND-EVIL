# Portable Save Core

This is the first independently buildable C++ foundation for GOOD AND EVIL. It is deliberately engine-agnostic so its file-format and recovery behaviour can be tested before an Unreal Engine project/build worker is available.

## Build and test

Requires CMake 3.16+ and a C++17 compiler.

    cmake -S Source/GoodAndEvilCore -B build/good-and-evil-core
    cmake --build build/good-and-evil-core --config Release
    ctest --test-dir build/good-and-evil-core --output-on-failure

## Current behaviour

- Writes a versioned binary envelope around an opaque game-state payload.
- Stores schema version, local revision, parent cloud revision, payload length and CRC-32.
- Rejects payloads larger than 64 MiB.
- Writes a temporary file before promoting it to the active path.
- Retains one previous snapshot and can recover it when the active snapshot is unreadable or fails validation.
- Leaves a damaged active file untouched during recovery.

## Explicit limitations

- CRC-32 detects accidental corruption; it is not cryptographic authentication, tamper protection or proof of entitlement.
- The implementation does not encrypt saves.
- It does not yet perform OS-level durable flush/fsync, and filesystem rename guarantees vary by platform. The two-rename promotion sequence has a recoverable backup but is not a fully atomic transaction across sudden power loss.
- It stores opaque payload bytes; gameplay serialization, schema migrations and domain-level validation are not implemented here.
- It is not yet wrapped in Unreal UObjects, FArchive, platform save APIs or a game module.
- Cloud sync, conflict resolution and content delivery are not implemented by this library.

Do not ship this core as a finished player save system until platform-specific crash-consistency, storage lifecycle, migration and device tests pass.


## Portable semantic gesture recogniser

`GestureRecognizer` is an engine-independent input primitive for the interaction system. It tracks pointer identities independently and classifies tap, hold, swipe, drag-start/update/end and cancellation events. Swipe events preserve the complete movement vector; the recogniser does not impose a fixed up/down/left/right action mapping.

The recogniser:
- Uses elapsed milliseconds and movement thresholds rather than frame counts.
- Emits hold-start once and a separate hold-end event.
- Distinguishes continuous drag from a completed swipe.
- Ignores duplicate active pointer IDs and unknown pointer events.
- Supports explicit cancellation so interrupted touches do not become accidental taps.
- Emits semantic events only; it does not execute gameplay or resolve world targets.

Build and run the new `GestureRecognizerTests` target through the same CMake/CTest commands above. These tests prove portable classification logic only. They do not prove Unreal integration, touch-screen behaviour, usability, input latency or Android device compatibility.

The Unreal character's existing two-zone touch code remains a temporary experiment. The portable recogniser is not yet wired into Unreal's input router or UI.


## Portable semantic input intents

`InputIntent` defines engine-independent source and gameplay-action identifiers for touch, keyboard/mouse and gamepad. Its analogue normalisation helper applies a configurable radial dead zone, rescales the remaining range and clamps the vector magnitude so diagonal input does not exceed the unit circle. Non-finite device values are neutralised.

The helper is deliberately small: it does not select the active device, execute gameplay, resolve contextual interactions or replace Unreal Enhanced Input. It is a shared, testable primitive for adapters to use after the engine-side input architecture is implemented.

The `InputIntentTests` target covers dead-zone behaviour, rescaling, diagonal normalisation, over-range values and invalid floating-point input. Passing these portable tests does not prove Unreal integration or physical-device compatibility.


## Portable vehicle input and controller binding validation

`VehicleInput` defines bounded semantic vehicle axes and buttons, vehicle categories, capability profiles and neutralisation that preserves the active vehicle category. `VehicleSession` adds a portable seat/possession lifecycle contract: it gates controls until a driver/pilot seat is occupied, neutralises inputs during transitions, and returns neutral controls for passengers. `ControllerMappingProfile` validates per-device bindings and supports replace/remove/reset operations. It serialises profiles into a bounded, versioned binary format and rejects malformed, truncated, unsupported, duplicate or reserved-key data without replacing the current in-memory profile.

`VehicleInputTests` exercises axis sanitisation (including non-finite values), trigger bounds, neutralisation, vehicle capability differences, binding conflict/persistence rules, seat validation, driver/pilot gating and transition neutralisation on the portable C++ test matrix.

This is not a live Unreal remapping system: the portable library can encode/decode profile bytes, but it does not write them to platform storage, encrypt/authenticate them, provide a key-capture UI, or apply accepted mappings through UE 5.9 Enhanced Input player-mappable settings. This lifecycle model does not perform Unreal possession, collision/seat validation, camera changes, Enhanced Input context activation or vehicle physics; those engine-side systems are not implemented.

`RoadVehicleControl` is the first road-car control adapter above the semantic input model. It attenuates steering as speed rises, keeps throttle/brake/handbrake distinct, and only accepts reverse near a standstill. It rejects non-road vehicle input and sanitises tuning and non-finite speed values. It produces control values only; it is not vehicle physics, a drivable Unreal pawn, a transmission, or a substitute for engine/device testing.


## Portable motorcycle and bicycle control adapters

`TwoWheelVehicleControl` provides separate motorcycle and bicycle semantic adapters. Both attenuate steering response as speed rises, keep throttle and service brake independent, and expose a bounded optional balance-assist lean value. The bicycle adapter treats throttle as pedal effort and does not expose reverse or handbrake output. Both reject the wrong vehicle category and sanitise non-finite speed/tuning values. These are control-value calculations only: they are not Chaos vehicle physics, a two-wheel pawn, suspension/balance simulation, or proof of runtime handling.


## Portable aircraft control adapter

`AircraftControl` preserves separate pitch, roll, yaw, throttle and brake channels, applies bounded per-axis sensitivities and a configurable conservative control-authority damping factor, and rejects non-aircraft vehicle input. It produces bounded control values only; it is not an aircraft pawn, aerodynamic model, flight controller, takeoff/landing system or playable aircraft.
