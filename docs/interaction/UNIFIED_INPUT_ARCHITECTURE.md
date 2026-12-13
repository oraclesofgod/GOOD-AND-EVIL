# GOOD AND EVIL — Unified Input Architecture

**Status:** First native Enhanced Input integration committed; awaiting Unreal 5.9 compile and device verification.
**Engine target:** Unreal Engine 5.9.
**Platforms:** Android and Windows first; iOS when its build/signing and device-test route is ready.
**Branch:** `production/unreal-clean-start`.

## 1. Non-negotiable rule

Every supported device expresses the same gameplay intent. Touch, keyboard/mouse and physical controllers must not contain separate copies of movement, traversal, interaction or combat rules.

Raw device events are translated into semantic actions. Gameplay validates and executes those actions once, regardless of their source.

## 2. Input layers

1. **Platform/device layer** — Unreal receives keyboard, mouse, touch and controller input from the operating system.
2. **Device activity layer** — identifies the input family currently being used, observes connection/focus changes and prevents noisy events from rapidly switching prompts.
3. **Mapping layer** — Enhanced Input mapping contexts translate physical controls into named Input Actions.
4. **Touch/gesture layer** — pointer ownership and the portable gesture recogniser translate touch movement into the same semantic actions; gestures do not execute gameplay directly.
5. **Intent/context layer** — checks current player state, target, range, line of sight, traversal feasibility and UI capture before accepting an action.
6. **Gameplay action layer** — performs the accepted action through shared character/gameplay functions.
7. **Feedback layer** — displays context prompts, controller glyphs, touch affordances and accessibility feedback.

Do not let a platform adapter call a world interaction directly.

## 3. Initial Enhanced Input action catalogue

The target semantic catalogue remains the design contract. The first C++ integration currently creates transient runtime Input Action and Mapping Context objects to avoid inventing binary `.uasset` files outside the Unreal Editor. It uses split 1D movement/look actions as an implementation bridge; the final authorable asset set can consolidate these into 2D actions after Editor validation. Physical keys remain mapping data, not gameplay logic.

| Input Action | Value | Initial purpose |
|---|---|---|
| IA_Move | Vector2D | Camera-relative movement |
| IA_Look | Vector2D | Camera yaw/pitch |
| IA_Jump | Boolean | Jump request |
| IA_Interact | Boolean | Contextual interaction request |
| IA_InteractAlternate | Boolean | Secondary contextual choice |
| IA_Cancel | Boolean | Cancel/close current interaction |
| IA_Pause | Boolean | Pause/menu request |
| IA_MenuNavigate | Axis2D or discrete navigation | Menu navigation |

Initial Mapping Contexts:
- **IMC_PlayerOnFoot** — movement, look, jump, interact, cancel and pause.
- **IMC_UI** — menu navigation, confirm, back and focus movement.
- **IMC_ContextualInteraction** — temporary mappings only while a specific interaction is active.

Future contexts such as vehicles or accessibility presets must be added only when their gameplay exists. Context priority and removal must be explicit so menu input cannot leak into the world.

## 4. Baseline physical mappings

- Keyboard: WASD movement; mouse movement camera; Space jump; configurable interaction/cancel/pause keys.
- Gamepad: left stick movement; right stick camera; primary south/bottom face button jump initially; remaining buttons assigned only when actions are designed.
- Touch: adaptive left movement field and right camera field; visible/contextual jump and interaction affordances where needed; gesture recogniser emits semantic requests.
- All bindings must be remappable. Do not infer a universal button glyph from a controller brand or assume every controller has identical layouts.

The existing `DefaultInput.ini` legacy mappings are a temporary compatibility baseline only. They must not be treated as proof of Enhanced Input integration.

## 5. Enhanced Input implementation sequence

**Phase A — Asset and project validation**
- Open the project in the pinned Unreal 5.9 Editor.
- Confirm Enhanced Input plugin activation and module availability.
- The current C++ bridge creates transient `IA_*_Runtime` actions and `IMC_PlayerOnFoot_Runtime` at runtime; replace or migrate these to editor-authored assets once the Unreal Editor toolchain is available.
- Confirm the Player Controller / Local Player receives the intended mapping contexts.
- Compile the current Enhanced Input bridge before removing any remaining legacy config mappings.

**Phase B — Shared character actions**
- Add a single action entry point for movement, look, jump, interact, cancel and pause.
- Bind Enhanced Input actions to those entry points.
- Preserve camera-relative movement and consistent axis normalisation.
- Keep world-state validation outside the device-specific handlers.
- Remove legacy bindings only after equivalent actions compile and pass the proof map.

**Phase C — Touch adapter**
- Current code routes touch movement and camera deltas through the same `ApplyMovementIntent` / `ApplyLookIntent` functions used by Enhanced Input callbacks.
- Current right-side short tap (under 14 px and 280 ms) requests the same contextual interaction handler used by keyboard/controller. The portable tap/hold/swipe/drag recogniser is not yet wired into Unreal.
- Preserve independent pointer capture and cancellation.
- Add adaptive safe-area layout, handedness and visible accessible alternatives before calling touch controls complete.

**Phase D — Device awareness**
- Observe actual input activity, not merely device connection.
- Use a short hysteresis window to prevent prompt flicker.
- On disconnect, focus loss or app suspension, neutralise axes and release held actions.
- Reconnected devices should resume without resetting player progress.
- Keep touch available when a controller is connected.

**Phase E — Settings and glyphs**
- Persist remapping and sensitivity settings through the game's settings layer.
- Provide independent movement/camera dead zones, camera sensitivities, inversion, response curves and optional vibration intensity.
- Display the active device's reliable glyphs; fall back to neutral generic prompts when identity or OS remapping is unknown.
- Do not ship a glyph that contradicts an OS-level custom mapping.

## 6. Controller lifecycle and platform configuration

- Android: Bluetooth controller input is enabled in the project Android runtime settings; test supported Bluetooth and USB-host controller combinations on real devices.
- Windows: test wired and wireless controllers recognised by the OS, plus keyboard/mouse parity.
- iOS/iPadOS: when the platform build phase begins, verify **Allow MFi (Bluetooth) Controllers**, OS remapping behaviour, glyph accuracy and real-device support.
- Connection support depends on the device, OS, controller, adapter and firmware. Never promise universal compatibility.
- System Back/Home/menu events must be handled as platform events, not casually bound to gameplay.

## 7. Safety and usability invariants

- A device disconnect cannot leave movement or an action held.
- A touch pointer captured by UI cannot also move the character.
- A gesture cannot execute a high-consequence action without a clear preview/confirmation path.
- Every essential action has an accessible alternative to a complex gesture.
- Switching input family does not reset or interrupt the current gameplay state.
- Controller vibration is optional and never required to understand feedback.
- Input processing must avoid per-frame allocations and use time-based thresholds.

## 8. Validation gates

**U1 — Editor compile:** project opens and compiles in the pinned UE version; mapping assets load without warnings that affect input.

**U2 — Shared action parity:** movement, camera and jump behave consistently through touch, keyboard/mouse and gamepad.

**U3 — Lifecycle:** connect/disconnect, focus loss, suspend/resume and pointer cancellation do not produce stuck input.

**U4 — Accessibility/settings:** remapping, dead zones, sensitivity, handedness, button alternatives and UI scale are exercised.

**U5 — Platform evidence:** record engine version, build ID, device/OS, controller model, connection type and test outcome for Windows and Android. iOS has a separate signed-device gate.

A source file, config entry or CI text check cannot pass these gates. They require Unreal Editor/build and actual input-device evidence.

## 9. Current implementation boundary

Implemented in source, pending Unreal verification:
- Enhanced Input module dependency and default EnhancedPlayerInput / EnhancedInputComponent classes.
- Transient runtime Input Actions and an on-foot Mapping Context for keyboard, mouse and gamepad movement, camera, jump and interaction.
- Shared character movement/look handlers used by Enhanced Input callbacks and the touch adapter.
- Right-side short touch tap (maximum 14 px drift and 280 ms) requests the same contextual interaction handler used by keyboard/controller.
- A 300 cm visibility trace checks UGoodAndEvilWorldInteractable eligibility before dispatching interaction.\n- AGoodAndEvilInteractableActor provides a Blueprintable base with a configurable interaction range and a ReceiveInteraction event.
- Portable gesture recogniser and semantic analogue-intent helpers with automated tests in GoodAndEvilCore.

Not yet implemented or verified:
- Unreal Editor-authored Input Action/Mapping Context assets and player remapping profiles. Runtime-created mappings are an interim bridge.
- A complete 2D movement/look action contract, device activity manager, controller hot-plug/focus/suspend handling and active-device prompt switching.
- Interaction previews, configurable interaction ranges, target prioritisation, state/permission checks, cancellation flow and actual interactable world actors.
- Portable gesture recogniser wired into Unreal, adaptive safe-area touch UI, visible accessible jump/interact controls and settings.
- Android Bluetooth/USB-host, Windows wired/wireless or future iOS controller tests.
- Unreal compilation, packaged builds or physical touch/controller tests.

Do not describe this as shipped or device-verified until the Unreal compile and platform evidence gates pass.
