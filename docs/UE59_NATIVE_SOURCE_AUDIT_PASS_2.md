# UE 5.9 Native Source Audit — Pass 2

Date: 2026-12-13  
Branch: `production/unreal-clean-start`

## Scope

This pass continued static review of the native touch HUD, settings panel, input lifecycle, and mobile layout code. It is source inspection only; it does not establish Unreal Header Tool, Unreal Build Tool, Editor, packaging, or device compatibility.

## Touch HUD offset review — correction to the audit

An attempted change to `PositionButton` was made in commit `9cf544247c23f506e2a8459126e7250e0acf2712`, based on an incorrect interpretation that `FMargin` always represented four independent edges.

Epic's `UCanvasPanelSlot::SetOffsets` documentation explicitly says offsets can represent position and size, or margins depending on the anchor points. Here the slot uses identical minimum and maximum anchors, so the four values are position (left/top) and size (right/bottom). The original implementation's position-and-size form was appropriate.

The attempted change was therefore reverted in commit `cebe87fd048a0511fc23b700e5c4049a8033999b`. The earlier statement that this was a confirmed geometry bug was incorrect. The final code restores the original fixed-anchor position/size offsets. Actual visual placement remains unverified until tested in Unreal.

Reference: Epic's [UCanvasPanelSlot::SetOffsets documentation](https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/UMG/Components/UCanvasPanelSlot/SetOffsets?application_version=5.5).

## Other source observations

- Touch HUD action buttons call shared character jump, interact, and settings entry points.
- Settings controls cover touch enablement, handedness, UI scale, camera sensitivity, movement dead zone, and vertical look inversion.
- Settings menu suspends gameplay touch controls while open and restores them on close.
- Input cancellation clears transient gesture state, stops jump, and consumes pending movement input on focus/device lifecycle events.
- The central gesture lane was narrowed in the previous audit to reduce overlap with the camera-stick interaction zone.

## Remaining risks — not certified

- The default engine virtual joystick asset's control order and emitted key mappings are assumed, not verified in an Unreal Editor session.
- Runtime-created Enhanced Input actions/mapping context and exact UE 5.9 APIs still require UHT/UBT compilation.
- Touch safe-area calculations and UMG geometry need viewport testing on devices with cutouts and gesture navigation.
- Sensitivity/dead-zone interaction with engine virtual-stick axis modifiers needs hands-on tuning.
- Device-family detection, Bluetooth/wired gamepad hotplug, settings persistence, and gesture behavior need Android and Windows runtime tests.
- No actual map, imported character mesh, animation assets, or placed interaction actor is present in the clean Unreal content tree.
- No Unreal Editor launch, compile, cook, package, physical install, or performance test has occurred.

## Next acceptance gate

Run a lawful UE 5.9 installation on a suitable, licensed host; compile the project with UHT/UBT; open an Editor test map; verify touch HUD geometry and input lifecycle in PIE; then package and test on a physical Android device and Windows. Portable CMake tests and repository structure checks are supporting checks only.
