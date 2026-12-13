# UE 5.9 Native Source Audit — Pass 1

**Date:** 2026-12-13  
**Branch:** `production/unreal-clean-start`  
**Scope:** Static source/configuration review of the current native game module.  
**Not a result:** This is not an UnrealBuildTool compile, Editor launch, package, or device test.

## Changes made during this audit

1. Added the explicit `Components/SafeZone.h` include to `GoodAndEvilInputSettingsWidget.cpp`. The file constructs a `USafeZone`; relying on unrelated transitive includes was unsafe.
2. Reduced the touch-gesture lane's right boundary from 73% to 66% of viewport width. The previous lane could overlap the default camera-stick interaction area (centred around 82% with a 28%-wide interaction region), allowing a camera drag to be interpreted as a gesture. This is a conservative separation; physical-device tuning is still required.

## Source/configuration checks

- Project descriptor pins Unreal Engine 5.9 and enables Enhanced Input and Chaos Vehicles.
- Runtime module dependencies include Core, CoreUObject, Engine, InputCore, EnhancedInput, ChaosVehicles, UMG, Slate, SlateCore and ApplicationCore.
- Game and Editor target rules are present.
- Default game mode and game instance are configured.
- Character input actions/mapping context are created as transient runtime UObjects; they are not yet Editor-authored assets.
- Input device family detection calls the engine input-device subsystem. Epic's API documents the subsystem and the most-recently-used hardware-device query.
- Display safe-area metrics are sourced from `GenericPlatform/GenericApplication.h`, which is included; Epic documents `FDisplayMetrics` and its `TitleSafePaddingSize` fields there.
- Touch handlers use `UInputComponent::BindTouch`; the engine API documents this binding.
- Touch HUD and settings panel both explicitly include `Components/SafeZone.h` after this audit fix.
- Interactions are dispatched through a BlueprintNativeEvent interface after a camera visibility trace and eligibility check.
- Game-instance lifecycle handlers clear transient input on focus/background and controller disconnect. Exact override/delegate compatibility remains an Unreal compile-time check.

## Remaining compile/runtime risks

1. **No UE 5.9 UBT/UHT compile has been run.** C++ API names, generated-header/UHT constraints, module dependencies and platform-specific compilation remain unproven.
2. **Runtime virtual joystick asset assumptions remain unverified.** The code assumes the engine default virtual-touch asset exposes the movement and camera sticks at control indices 0 and 1. Confirm the actual asset layout and emitted keys in Editor/device testing.
3. **Touch safe-area geometry is provisional.** UMG SafeZone wraps the action HUD; the native virtual sticks use display metrics. Confirm inset orientation and placement on real Android devices with cutouts and gesture navigation.
4. **Input-device family switching is polled.** Confirm the target UE 5.9 device subsystem returns useful hardware identifiers on Android/Windows and that UI prompts switch correctly.
5. **Settings persistence and input lifecycle need runtime validation.** Test opening/closing the panel, saving/restarting, touch disabled/enabled, handedness, scale, sensitivity, dead zone, focus loss, suspend/resume and hot-unplug.
6. **No interaction target exists in a test map.** The interface and actor base compile/runtime behavior still need a concrete test actor.
7. **No content assets/map exist.** This audit does not create a playable visual slice.

## Required next proof

On an approved, lawful Unreal 5.9 host:

1. Generate project files and run UnrealHeaderTool/UnrealBuildTool for the Editor target.
2. Resolve compiler/UHT errors from actual logs, not guesses.
3. Open the project in Editor and verify the default game mode, character spawn, camera and input context.
4. Create a small input proof map with one interactable test actor.
5. Verify keyboard/mouse, touch and physical gamepad, including disconnect/resume and settings persistence.
6. Record engine version, commit SHA, build logs and labelled Editor/device evidence.

## Official API references reviewed

- Epic, Input Overview (UE 5.9): https://dev.epicgames.com/documentation/en-us/unreal-engine/input-overview-in-unreal-engine
- Epic, UInputDeviceSubsystem::GetMostRecentlyUsedHardwareDevice: https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/Engine/GameFramework/UInputDeviceSubsystem/GetMostRecentlyU-
- Epic, FDisplayMetrics: https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/ApplicationCore/FDisplayMetrics
- Epic, UInputComponent::BindTouch: https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Runtime/Engine/UInputComponent/BindTouch

**Audit conclusion:** Two source-level issues were corrected. The project is better prepared for the first UE compile, but compile readiness is not certified until Unreal 5.9 UHT/UBT actually succeeds.
