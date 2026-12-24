# Input router wiring and regression status — 2026-12-21

## Changes applied on the isolated audit branch

- Added `scripts/input/input_intent_router.gd` as the `InputIntent` autoload.
- The router merges the hardware InputMap movement vector with a separate touch movement vector and clamps the result to unit length.
- Touch actions are tracked independently from keyboard/gamepad state. Releasing a touch action cannot release a hardware action still held.
- Press edges from touch are buffered and consumed once by gameplay.
- Player movement, sprint, jump and interaction now consume the shared router.
- The mobile touch surface sends analog movement and action intent directly to the router; it no longer calls `Input.action_press/release`.
- Touch look and pinch zoom remain separate camera signals.
- The touch joystick preserves Godot's forward-negative-Y convention.
- App/window focus loss clears touch movement, button ownership, look pointers and pinch state.
- HUD pause handling now consumes the same router action so the on-screen Pause control is not a decorative no-op.

## Automated checks added

The platform/manifest test now checks:
- Forward-negative-Y touch movement convention.
- Combined touch + hardware movement and unit-speed clamp.
- Hardware-held action remains active independently of touch release.
- Touch-held action works without hardware input.
- No action remains active when both sources are released.

## Validation evidence

- A clean-project workflow passed at commit `b92c4cd6aed8d9ed4a632459ac369f36b6d44999`; this validated the then-current shared router and regression tests.
- Full Godot clean rebuild validation was still running at the time of this note.
- Subsequent commits added pause routing, the joystick axis convention regression, and focus-loss cleanup. Those later commits require their own successful full validation before acceptance.
- No real Android multi-touch test has yet been performed. Automated import/tests do not establish correct behavior on a physical device.

## Remaining acceptance work

1. Add explicit synthetic multi-pointer lifecycle tests, including focus loss and pointer release ordering.
2. Validate simultaneous movement + camera + run + jump + interact on a real Android device.
3. Add action-context arbitration for seated, vehicle and aircraft modes; the current router is a shared base, not the final context system.
4. Add social actions (wave/sit) as typed action requests with explicit locomotion transition rules.
5. Ensure all pause/menu overlays have clear resume and quit actions; current pause toggles the scene tree and changes the HUD label but does not yet provide a full pause menu.
6. Complete character visual/animation integration before claiming locomotion quality.

## Status

**Partially wired; automated clean-project pass exists for an earlier revision; latest changes pending full validation.** This is not a claim of finished controls or release readiness.
