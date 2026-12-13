# GOOD AND EVIL — Unified Input Architecture

**Status:** Shared input source foundation plus portable device-state/tuning core committed; awaiting Unreal 5.9 compile and platform verification.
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
4. **Touch/gesture layer** — pointer ownership and the native Unreal gesture adapter classify tap, hold, swipe and drag events; touch requests feed the same semantic gameplay actions. Gestures do not bypass gameplay validation.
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
- Current native handlers route keyboard/gamepad and touch movement/look into shared character functions.
- Jump and interaction are shared character actions across keyboard, controller and the styled UMG touch HUD; settings opens through the same device-aware menu action.
- A reusable Blueprintable interaction actor base and interface exist, but no test-world actor has been placed.

**Phase C — Touch adapter**
- The character activates a runtime clone of Unreal's engine `DefaultVirtualJoysticks` interface on Android/iOS only. Its two analog sticks feed the same Gamepad_LeftX/Y and Gamepad_RightX/Y Enhanced Input mappings used by physical controllers.
- A custom UMG touch HUD supplies styled Jump, Use and Settings buttons. These call the same character-level semantic action entry points as keyboard/gamepad; they do not duplicate gameplay rules.
- The HUD and control settings panel are wrapped in UMG SafeZone widgets. Virtual stick centers use display safe-area padding with conservative normalized fallbacks; sizes respond to viewport height and the player's scale setting.
- Left-handed mode mirrors movement/camera stick placement and the action-button side. The settings panel exposes touch enablement, handedness, control size, camera sensitivity, movement dead zone and vertical inversion. Changes apply immediately and are saved when the panel closes.
- A Settings action is available from the touch HUD, F1 and the gamepad menu/special-right key. Opening settings suspends the gameplay touch overlay and switches to UI-only input; closing restores gameplay input.
- Touch controls are activated on local possession and deactivated on unpossession/end play. The runtime joystick interface is cloned from the engine asset so project-wide engine content is not modified.
- The native Unreal touch adapter classifies tap, hold-start/end, swipe and drag-start/update/end and exposes `OnTouchGestureRecognized`. Tap requests interaction; upward swipe preserves the jump shortcut; other gesture events are exposed for Blueprint gameplay/UI handling. The portable `GestureRecognizer` remains separately tested and is not directly wired into this adapter. The central gesture lane avoids the camera stick but needs real-device usability testing.

**Phase D — Device awareness**
- The native character now polls Unreal's `UInputDeviceSubsystem` for the most recently used hardware identifier and maps its primary device type to Touch, Keyboard/Mouse or Gamepad.
- A Blueprint event, `OnActiveInputFamilyChanged`, is exposed so the future HUD can swap prompts when the active input family changes. The poll interval is 200 ms.
- A portable `InputDeviceState` state machine separately models activity hysteresis, connection changes, suspension and one-shot neutralisation requests; it has automated tests but is not yet wired into the Unreal lifecycle adapter.
- `UGoodAndEvilGameInstance` now receives Unreal controller disconnect notifications and application deactivate/background/reactivate/foreground delegates. Disconnect and loss-of-focus paths flush pressed keys and movement; resume paths neutralise transient state and re-activate the character touch interface.
- `AGoodAndEvilCharacter::CancelTransientInput()` clears the active touch-gesture pointer and held jump state. The touch gesture adapter now respects the persisted touch-controls setting and the settings-menu suspension state.
- Native active-family detection is not the same as a complete connection manager. The portable `InputDeviceState` hysteresis/connection model is still not wired into the Unreal lifecycle adapter, and device-specific reconnect behaviour still requires engine and physical-device verification.
- Reconnected devices must resume without resetting player progress. Touch remains available when a controller is connected.

**Phase E — Settings and glyphs**
- The live Enhanced Input mapping applies axial dead zones to the four gamepad stick axes (0.16 movement, 0.12 look).
- Touch camera sensitivity, movement dead zone, control size, handedness, inversion and touch enablement are exposed through persisted user settings; the legacy tap distance/duration fields remain clamped character tuning properties.
- A portable `InputTuning` helper separately provides radial dead zones, independent look sensitivities and vertical inversion with bounded values; it has automated tests, while runtime player preferences are persisted by `UGoodAndEvilUserSettings`.
- Persisted touch preferences and a runtime settings panel now cover handedness, touch enablement, size, sensitivity, dead zone and vertical inversion. Full keyboard/gamepad remapping profiles, vibration controls/effects and device glyph selection remain outstanding.
- Display reliable device glyphs; fall back to neutral generic prompts when identity or OS remapping is unknown.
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
- Android/iOS native dual-stick adapter plus safe-zone UMG Jump/Use/Settings action HUD; buttons dispatch shared character semantic entry points.
- A 300 cm visibility trace checks `UGoodAndEvilWorldInteractable` eligibility before dispatching interaction.
- `AGoodAndEvilInteractableActor` provides a Blueprintable base with a configurable interaction range and a `ReceiveInteraction` event.
- Native touch gesture adapter with tap/hold/swipe/drag events and shared tap-interaction/upward-swipe-jump requests; portable gesture recogniser and semantic analogue-intent helpers also have separate automated tests.
- Portable `InputDeviceState` with activity hysteresis, disconnect/suspend handling and one-shot neutralisation requests.
- Portable `InputTuning` with radial dead zones, separate look sensitivity and vertical inversion.
- CI registration for the new device-state and tuning tests.

Not yet implemented or verified:
- Broader multi-device pairing policy and platform verification of app lifecycle events. Controller disconnect and app suspend/focus neutralisation are implemented in the custom GameInstance source but still need Unreal compile and platform tests.
- Full keyboard/gamepad remapping profiles, vibration settings and controller glyph-selection UI.
- Unreal Editor-authored Input Action/Mapping Context assets and player remapping profiles.
- A complete 2D movement/look action contract.
- Final bespoke HUD art, icons, animations and interaction feedback.
- Controller remapping UI, saved per-action bindings, vibration effect asset/configuration and physical haptic validation.
- Interaction previews, target prioritisation, state/permission checks, cancellation flow and actual interactable world actors.
- Android Bluetooth/USB-host, Windows wired/wireless or future iOS controller tests.
- Unreal compilation, packaged builds or physical touch/controller tests.

## 10. Contextual vehicle input

The cross-platform vehicle control contract is defined in [VEHICLE_INPUT_STANDARD.md](VEHICLE_INPUT_STANDARD.md). It covers road vehicles, motorcycles, bicycles, optional aircraft and optional watercraft, with touch, keyboard/mouse and gamepad layouts feeding shared semantic actions. Vehicle contexts must activate only after valid possession and must neutralise/remove cleanly on exit, disconnect, focus loss or blocking UI. The vehicle pawns, physics, seat transitions and runtime mapping contexts do not yet exist; this is a design contract, not implemented vehicle gameplay.

Controller remapping and haptics are also specified there. Runtime remapping must use verified UE 5.9 player-mappable Enhanced Input facilities; vibration requires real platform-supported effects and physical-device tests. Neither is currently complete.

Do not describe this as shipped or device-verified until the Unreal compile and platform evidence gates pass.


The gesture recogniser is deliberately restricted to a central safe lane rather than the full camera-stick half of the display. This avoids treating ordinary right-stick camera movement as a swipe/jump gesture. Final lane dimensions still require real-device usability tuning.
