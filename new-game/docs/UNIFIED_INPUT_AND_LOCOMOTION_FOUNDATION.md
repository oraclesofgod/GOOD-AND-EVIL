# GOOD AND EVIL — Unified Input & Locomotion Foundation

## Design objective

One input frame must be able to represent multiple simultaneous intentions. Movement, camera look, run, jump, interact, social actions and vehicle/aircraft controls must not compete for a single global touch slot.

The input system is divided into three layers:

1. **Device adapters** — Android touch, physical gamepad, keyboard/mouse and future iOS input.
2. **Action router** — owns pointer IDs, action state, press/release edges, context priority and conflict resolution.
3. **Gameplay intent** — player locomotion, camera, interaction, vehicle and aircraft controllers consume the same normalized intent frame.

No gameplay controller should read raw Android pointer events directly.

## Input frame

Each physics tick receives a stable snapshot:

- Move axis: normalized 2D vector.
- Look delta: 2D vector accumulated since previous physics tick.
- Zoom delta: scalar accumulated since previous physics tick.
- Run: held state.
- Jump: pressed edge plus optional held state if later required.
- Interact: pressed edge.
- Social action: typed one-shot request.
- Brake / accelerate / steer: context-specific axes or held states.
- Flight pitch / roll / yaw / throttle: aircraft-only context.
- Device source and pointer ownership metadata for diagnostics.

Pressed edges are consumed once. Held states persist until the originating device releases or is cancelled. Losing one touch pointer must not clear another pointer's action.

## Touch ownership rules

- Movement pad owns only its assigned pointer IDs.
- Camera pad owns one-finger look and two-finger pinch using its own pointer IDs.
- Action buttons own their press/release lifecycle independently.
- Pointer release, OS interruption, focus loss and scene change must clear only the affected pointer/action.
- A pointer may not be silently reassigned from movement to camera or from camera to a button.
- UI controls must use safe-area-aware responsive layout and never overlap critical screen edges.
- Mouse emulation must not be mistaken for a second simultaneous touch.
- Touch input is not serialized as gameplay state.

## Locomotion state machine

Required states:

- Idle
- Walk
- Run
- JumpTakeoff
- JumpAirborne
- JumpLanding
- SocialAction
- Seated
- VehicleControl
- AircraftControl

Transitions are explicit. For example:

- Walk/Run + Jump pressed => JumpTakeoff.
- Run + Jump pressed => forward leap with inherited planar momentum.
- JumpTakeoff => JumpAirborne when grounded contact is lost.
- JumpAirborne => JumpLanding when floor contact is reacquired.
- JumpLanding => Walk/Run/Idle based on remaining movement intent.
- Sit interaction => Seated only after a valid seat anchor accepts and aligns the character.
- Vehicle entry => VehicleControl only after the vehicle grants a valid seat.
- Aircraft entry => AircraftControl only after aircraft context activation.

Social actions must declare whether they require idle, allow locomotion blending, or can be cancelled. A wave may be blended with slow locomotion only if the selected animation supports it.

## Camera and movement contract

- Camera input is applied before movement direction is derived for that physics frame.
- Movement uses the camera's horizontal forward/right basis.
- Camera pitch does not tilt ground locomotion into the floor or sky.
- Camera smoothing is an implemented parameter, not an unused exported setting.
- Camera framing tracks a stable upper-body target with distance and pitch limits.
- Running, jumping and landing must preserve full-body framing; the camera must not snap to the road or clip the protagonist.
- Camera look and movement are independent input channels and must work concurrently.

## Running jump

A running jump is not a vertical impulse alone.

At takeoff:
- Capture the character's current planar velocity.
- Add a controlled forward impulse in the current movement direction when a run jump is requested.
- Clamp the resulting planar speed to an authored limit.
- Apply a vertical impulse from the jump profile.
- Blend to a dedicated takeoff/airborne/landing animation sequence.

In air:
- Apply gravity and limited air steering.
- Avoid sudden direction reversal from camera orbit.
- Keep visual root motion and physics root motion consistent; do not apply both to the same displacement.

At landing:
- Detect floor contact and landing velocity.
- Blend to locomotion according to remaining velocity and input.
- Use floor snapping and collision tolerances to prevent floating or foot penetration.

All numerical values are tuning parameters validated against the actual rig and animation set; do not invent final values before the character is integrated.

## Sitting / anywhere-suitable interaction

Sitting is implemented through authored seat anchors, not arbitrary mesh guesses.

A seat anchor declares:
- Interaction point and approach direction.
- Sit transform.
- Stand transform / exit direction.
- Seat category and allowed character profiles if needed.
- Occupancy state and authority owner.
- Optional animation profile.

A suitable chair, bench or designed ledge can provide an anchor. The player may request interaction when in range; the system checks reachability, occupancy, navigation and collision clearance before aligning the character.

## Vehicle and aircraft contexts

Vehicle and aircraft control contexts replace only the relevant movement actions, not the whole input router. Camera look and menu actions remain independently available where appropriate.

The context must expose an explicit action map, HUD layout, enter/exit rules, collision ownership and camera behavior. Aircraft-specific design references from the Unreal experiment are conceptual input requirements only; no Unreal source is copied into Godot.

## Required tests before integration acceptance

1. Four camera-yaw cardinal directions produce correct movement vectors.
2. Camera look changes while movement remains held.
3. Run press/release does not cancel movement.
4. Jump pressed during run produces a forward leap.
5. Jump pressed while idle produces a normal vertical jump.
6. Two camera pointers pinch without consuming the movement pointer.
7. Releasing one of three pointers leaves the other two active.
8. Interact edge fires once even if the button remains held.
9. Focus loss clears all stale touch state safely.
10. Vehicle context cannot leave player movement stuck after exit.
11. Sit action rejects occupied or obstructed seat anchors.
12. Camera maintains full-body framing across walk, run, jump and landing.
13. Keyboard/gamepad and touch produce the same gameplay intent frame.

## Non-goals

- No fixed gesture-only fighting-game control scheme.
- No silent Android installer or bypass of Android user consent.
- No arbitrary sit placement on every polygon without safe alignment.
- No claim that flying, sitting-anywhere or running leap is complete until its controller, animation, tests and runtime evidence exist.
