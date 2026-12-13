# GOOD AND EVIL — Physical Controller Support Standard

**Status:** On-foot Enhanced Input source mappings and lifecycle foundation committed; runtime remapping, haptics and platform validation remain outstanding.
**Platforms:** Android, Windows, and iOS when the project enters its Apple build phase.

## 1. Requirement

A player may use a compatible physical controller as their primary input device. Controller support is not restricted to desktop. The same gameplay actions must be reachable through touch, keyboard/mouse and gamepad without separate gameplay rules.

Support is intended for:
- Android: compatible wired USB controllers and compatible Bluetooth controllers.
- Windows: compatible wired USB and wireless controllers exposed through the operating system.
- iOS/iPadOS: compatible controllers supported by the device and OS, including supported Bluetooth controllers; wired support depends on the device connection path and OS support.

Compatibility is not universal. Controller model, operating-system version, connection method, USB host support, Bluetooth profile, firmware and Unreal platform configuration can affect recognition. Do not promise every controller works on every device.

## 2. Common gameplay actions

The controller maps into the same semantic gameplay actions as every other input method.

Initial baseline:
- Left stick: analogue movement, camera-relative.
- Right stick: camera look.
- Bottom face button / primary south button: jump in the initial baseline.
- D-pad: menus and selection navigation when menu UI is implemented.
- Menu / view buttons: pause or navigation only after platform-safe behaviour is designed.
- Triggers, bumpers, stick clicks and remaining face buttons: reserved for future actions and user remapping.

This is a starting layout, not a permanent restriction. Final mapping must be configurable and contextual. Avoid hardcoding a console-brand assumption into gameplay logic.

## 3. Input mode awareness

The game should detect the most recently used active input family:
- Touch
- Keyboard and mouse
- Gamepad

When the active family changes:
- Update interaction hints and button prompts.
- Show the correct platform/controller glyphs where available.
- Do not interrupt movement or cancel an in-progress interaction merely because a device was briefly touched.
- Keep all essential actions available without requiring a settings restart.
- Avoid rapid UI flicker when devices emit background or noisy input.

If multiple devices are connected, do not assume that the last connected device is the active one. Use actual player input activity and an intentional timeout/hysteresis policy.

## 4. Connection lifecycle

Handle controller connection, disconnection, reconnection, focus loss and app suspension safely.

- If a controller disconnects during play, neutralise its axes and release held actions so movement or other input cannot remain stuck.
- Keep the current game state and progress intact.
- Offer a calm prompt to reconnect or switch to touch/keyboard where appropriate.
- Reconnected devices must restore input without requiring a full game restart where the platform supports hot-plug.
- Never interpret an OS-level Back/Home/system event as an ordinary gameplay action without explicit platform design and testing.
- Controller vibration is optional, configurable and never required to understand gameplay.

## 5. Android requirements

- Enable and verify Unreal's **Allow Bluetooth Controllers** project setting for Android.
- Test wired USB controller input on devices with suitable USB host/adapter support.
- Test Bluetooth connection and reconnection on representative Android devices.
- Review Android system-key handling so Back/Menu events do not cause accidental gameplay actions.
- Confirm axis ranges, stick dead zones, triggers, face buttons and D-pad events on actual hardware.
- Controller input must coexist with touch input; players may use both.

The project setting and hardware tests must be verified in the pinned Unreal Editor/toolchain before claiming Android support is shipped.

## 6. Windows requirements

- Support standard controller input delivered through Windows and Unreal's input layer.
- Test common controller families and generic devices rather than assuming one vendor.
- Support hot-plug, multiple-device selection policy, axis calibration, dead zones and button remapping.
- Preserve keyboard/mouse as a full alternative.
- Provide input glyphs based on the active controller where reliable device identification is available; otherwise use a neutral generic gamepad glyph.

## 7. iOS requirements

- Enable and verify Unreal's **Allow MFi (Bluetooth) Controllers** setting for the relevant Apple targets.
- Use the OS-supported controller input and mapping path.
- Respect OS-level custom button mappings when presenting button prompts. Do not display a fixed button glyph that contradicts the user's remapped binding.
- Verify wired controller support only for device/adapter combinations officially supported by the relevant Apple hardware and OS.
- Test controller attach/detach, background/resume, glyph accuracy, and supported controller families on real Apple devices.
- iOS packaging and signing are a separate platform build gate; documenting controller support does not establish that an iOS build route exists.

## 8. Settings and accessibility

Controller settings must include:
- Left/right stick sensitivity.
- Independent horizontal and vertical camera sensitivity.
- Invert look options.
- Stick dead-zone calibration (separate for movement and camera).
- Vibration toggle and intensity where supported.
- Button remapping for gameplay actions.
- Optional movement/camera response curves.
- Clear current-device and connection status.

No essential action may depend on a specific controller brand or an unchangeable button layout.

## 9. Architecture

Raw hardware input must feed a shared action layer:
1. Platform input adapter receives device events.
2. Input-device manager identifies the active input family and connection lifecycle.
3. Mapping layer translates device-specific controls into semantic actions.
4. Gameplay intent/context layer validates the requested action.
5. UI feedback layer displays the correct prompts and glyphs.

Touch gestures, keyboard/mouse and gamepad must not each implement separate copies of gameplay rules. Use Unreal Enhanced Input mapping contexts and modifiers for runtime remapping, dead zones and context-sensitive mappings once the project is opened and validated in the pinned engine.

## 10. Unreal player-mappable integration route

The UE 5.9 input architecture supports separate, dynamically activated Mapping Contexts for modes such as walking and driving. The official UE 5.9 Lyra settings guidance also uses registered PlayerMappableInputConfig assets, with mappings registered in player settings and activated only when their feature/context is active.

The current source-created transient Input Actions are not yet a complete player-mappable asset configuration. Before a live remapping menu is implemented:

1. Move gameplay Input Actions and Mapping Contexts into real Editor-authored assets; give each remappable action a stable mapping name and PlayerMappableKeySettings metadata.
2. Register the appropriate PlayerMappableInputConfig(s) with the local player's Enhanced Input user settings.
3. Build the remapping UI against the active key profile and its mapping names, not raw display strings.
4. Use the supported user-settings mapping operation and query its failure/conflict result before applying a change.
5. Save through the engine's supported user-settings persistence path, then rebuild the local player's control mappings and refresh prompts.
6. Test reset-to-default, duplicate/conflicting keys, multiple profiles, controller hot-plug and platform-specific keys.

The public API references for UEnhancedInputUserSettings, UEnhancedPlayerMappableKeyProfile, and FMapPlayerKeyArgs are documented by Epic. Some API pages currently surfaced for these types are versioned 5.5/5.8 rather than 5.9; exact signatures and persistence calls must therefore be checked against the pinned UE 5.9 headers during the first licensed Editor build. Do not copy an older API signature into production code without that check.

Useful official references:
- [UE 5.9 Input Overview](https://dev.epicgames.com/documentation/en-us/unreal-engine/input-overview-in-unreal-engine)
- [UE 5.9 Lyra Input Settings](https://dev.epicgames.com/documentation/en-us/unreal-engine/lyra-input-settings-in-unreal-engine)
- [Enhanced Input User Settings API](https://dev.epicgames.com/documentation/unreal-engine/API/Plugins/EnhancedInput/UEnhancedInputUserSettings)
- [MapPlayerKey API](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/EnhancedInput/UserSettings/UEnhancedInputUserSettings/MapPlayerKey)

## 11. Acceptance gates

**Gate C1 — Mapping:** movement, camera and jump mappings are present and validated by UnrealBuildTool/Editor.

**Gate C2 — Windows:** wired and wireless controller tests, keyboard/mouse parity, hot-plug and remapping.

**Gate C3 — Android:** wired USB and Bluetooth tests on real devices; verify project settings, dead zones, system keys, coexistence with touch and reconnect behaviour.

**Gate C4 — iOS:** supported Apple controller tests, correct OS-remapped glyphs, connection lifecycle and signed device build.

**Gate C5 — Usability:** first-time players can discover controls; settings are accessible; no controller is mandatory.

A configuration entry or source-code assertion alone does not pass a gate. Record controller model, OS version, connection type, engine version, build ID and test outcome.

## 12. Vehicle control scope

Vehicle controller requirements are defined in [VEHICLE_INPUT_STANDARD.md](VEHICLE_INPUT_STANDARD.md). The intended contexts cover cars/road vehicles, motorcycles, bicycles, optional aircraft and optional boats, with separate touch, keyboard/mouse and gamepad layouts. No vehicle pawn, vehicle physics, seat transition or vehicle mapping context has been implemented yet. Do not describe driving, riding or flying controls as available.

## 13. Current implementation boundary

The character currently creates a transient Unreal Enhanced Input Mapping Context in source, mapping keyboard/mouse and generic gamepad left/right sticks, jump, interact and settings into shared character handlers. `Config/DefaultInput.ini` also retains legacy compatibility mappings. The runtime mapping context and exact UE 5.9 APIs have not been compiled or validated in Unreal Editor.

This remains source-level foundation only. It has not been compiled in Unreal or tested with physical controllers. Android Bluetooth configuration is present in project config but still needs Editor/device verification; iOS MFi configuration awaits the Apple build phase. Active-device family detection and disconnect/focus neutralisation source exist, but robust hot-plug verification, prompt/glyph handling, runtime remapping UI/profile persistence, haptics and calibration settings are not complete.
