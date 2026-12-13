# GOOD AND EVIL — Interaction Language Standard

**Status:** Foundational design standard; implementation is staged behind Unreal compile and device verification.
**Applies to:** Android touch, Windows keyboard/mouse, future controller support, gameplay HUD and contextual interactions.
**Branch:** `production/unreal-clean-start`

## 1. Product principle

GOOD AND EVIL uses an expressive, context-aware interaction language rather than copying a conventional virtual gamepad. Gestures are used when they make an action more direct or expressive. Buttons remain available when precision, discoverability, accessibility or repeated activation makes them the better choice.

Novelty is not a goal by itself. Every interaction must be learnable, predictable, reversible where practical, and comfortable during extended play.

## 2. The adaptive touch surface

The default mobile layout is a clean, unobstructed gameplay canvas with two adaptive touch fields:

- **Movement field (left):** A floating, recentering thumb field. The first touch establishes a temporary origin; dragging expresses direction and intensity. Releasing returns to neutral. The field must not require the thumb to remain inside a permanently drawn joystick.
- **View field (right):** Dragging rotates the camera. Sensitivity, inversion and optional acceleration are configurable. Camera input must not steal a deliberate interaction that has already captured the touch.
- **No fixed screen halves as a permanent law:** Layout adapts to safe areas, aspect ratio, handedness and accessibility settings. The initial implementation may use left/right zones as a fallback, but the final input router must support configurable regions and touch ownership.
- **Touch identity:** Each active pointer is tracked independently. A pointer is captured by one interaction until it ends or is safely cancelled; it must not unexpectedly switch from movement to camera or vice versa.

## 3. Contextual action grammar

The game should favour a small set of reusable interaction patterns over a crowded screen of permanent buttons:

- **Tap:** Select, confirm, inspect or perform a low-risk contextual action.
- **Press and hold:** Reveal or enter a contextual interaction state; show a clear progress/hold affordance when duration matters.
- **Directional swipe:** Choose among a small set of clearly previewed contextual actions, such as an interaction direction or traversal choice. Never make an irreversible or high-consequence action depend on an ambiguous swipe alone.
- **Drag:** Continuous movement, camera look, object placement or other analogue actions where appropriate.
- **Two-finger gesture:** Reserved for deliberate global functions such as map/overview navigation only after usability testing. Do not overload it or require it for essential actions.
- **Context ring / action constellation:** When several nearby actions are valid, a short hold can reveal a compact radial or spatially arranged set. The player drags toward a labelled/iconic choice and releases to confirm. The layout must avoid covering the target and must support a button/list alternative.
- **Dedicated action control:** Use a visible, adaptive control when the action needs timing, repeated precision, accessibility support or reliable discoverability (for example, jump when traversal context makes it relevant).

## 4. Context and intent resolution

An interaction candidate is available only when its gameplay conditions are valid. Candidate selection considers target visibility, distance, line of sight, current movement state, current interaction state and player intent.

Priority order:
1. Explicitly captured UI interaction.
2. A valid interaction the player is deliberately aiming at or holding.
3. Contextual action candidates within the authored interaction range.
4. Ordinary movement and camera input.

Never trigger an interaction merely because a finger passed over a control region. Show the target/action before commitment when ambiguity exists. Provide a cancel path and prevent duplicate activation from one gesture.

## 5. Movement and traversal

- Movement is analogue and omnidirectional, relative to camera yaw, with a stable neutral zone and smooth return to idle.
- Do not make forward/backward movement depend on unintuitive screen-direction conventions.
- Traversal actions (jump, climb, vault, sit, stand) are context-gated by animation, reachability and world collision; do not infer them from a swipe alone.
- Where two or more traversal choices are valid, preview the options and let the player choose with a contextual gesture or explicit alternative control.
- Camera and movement remain independently controllable, with options for one-handed and left-handed layouts.

## 6. Discoverability and learning

- First-use hints are short, contextual and dismissible; teach the gesture at the moment it becomes useful.
- Show a subtle gesture trace/ghost only when it clarifies an unfamiliar action. Do not leave permanent tutorial clutter on screen.
- Settings include a practice/test area so players can try gestures without story consequences.
- Every gesture has a consistent visual vocabulary, timing threshold and cancellation behaviour.
- Avoid gesture-only critical paths. Every essential action has an accessible alternative.

## 7. Accessibility and personalisation

Settings must be designed as a first-class system, not an afterthought:
- Left/right handed layout and adjustable touch zones.
- Camera sensitivity, vertical sensitivity and inversion.
- Gesture thresholds and hold duration where safe.
- Optional fixed movement pad and optional visible action buttons.
- UI scale, contrast, reduced motion and haptic/audio cue preferences.
- Remappable desktop keys and future controller mappings.
- No essential action requires rapid repeated tapping or complex multi-finger coordination.

## 8. Input architecture requirements

The implementation must separate raw device input from gameplay intent:

1. **Device adapters** collect touch, mouse, keyboard and controller events.
2. **Pointer/touch router** tracks pointer identity, capture, cancellation, safe areas and ownership.
3. **Gesture recogniser** emits semantic gestures with thresholds and confidence; it does not directly execute gameplay.
4. **Context resolver** checks world state and produces valid action candidates.
5. **Intent/action layer** requests a gameplay action through validated interfaces.
6. **Feedback layer** previews, confirms, cancels and reports the result consistently.

Gameplay actions must be callable from multiple input methods. Do not embed game rules inside touch handlers. Gesture recognition should be deterministic and testable without a physical device.

## 9. Performance and reliability

- Avoid per-frame allocations in touch routing and gesture recognition.
- Keep input responsive under frame-rate variation; use time-based thresholds rather than frame counts.
- Handle touch cancellation, app suspension/resume, focus loss, orientation changes and safe-area changes.
- Prevent stuck movement after interruption or pointer loss.
- Do not let UI overlays accidentally pass input through to the world.
- Instrument input latency and dropped/cancelled pointer events during device testing.

## 10. Validation gates

**Gate I — Interaction prototype:** gesture grammar documented; pointer ownership/cancellation tests; deterministic recogniser tests; no gameplay side effects in raw input handlers.

**Gate II — Usability:** first-time players can discover movement, camera and contextual actions; test both handedness layouts and button alternatives.

**Gate III — Device:** test on representative Android touchscreens across aspect ratios and performance tiers; verify app pause/resume, rotation policy, multi-touch and accessibility settings.

**Gate IV — Parity:** Windows keyboard/mouse provides equivalent action access; future controller support maps to the same gameplay intent layer.

A gate is not passed by a source-code check alone. It requires the corresponding test evidence.

## 11. Current implementation boundary

The existing native character code contains an early two-zone touch experiment: left-side drag movement and right-side camera drag. It is not the final interaction system. It currently lacks a visible control/feedback layer, adaptive layout, configurable settings, contextual action resolver, gesture recognition, accessible alternatives and Unreal/device verification. Preserve it only as a temporary input experiment until the layered architecture is compiled and tested.

## 12. Design review questions

Before adding an interaction, ask:
- Is the action discoverable without a permanent button?
- Does the gesture express the player's intent more clearly than a button?
- Can the player cancel it safely?
- What happens when another finger is already controlling the camera or movement?
- Is there an accessible alternative?
- Does the interaction behave consistently on small and large screens?
- Can the same gameplay action be triggered through keyboard/mouse and controller?
