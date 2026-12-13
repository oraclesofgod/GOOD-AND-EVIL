# UE 5.9 Native Source Audit — Pass 2

Date: 2026-12-13  
Branch: `production/unreal-clean-start`

## Scope

This pass continued the static review of the native touch HUD, settings panel, input lifecycle, and mobile layout code after the first audit. It is source inspection only; it does not establish Unreal Header Tool, Unreal Build Tool, Editor, packaging, or device compatibility.

## Correction made

The custom touch HUD's `PositionButton` helper was passing x/y/width/height-like values directly to `UCanvasPanelSlot::SetOffsets(FMargin)`. Canvas slot offsets are edge coordinates (left, top, right, bottom). The previous values could therefore produce incorrect or negative slot dimensions and misplaced action buttons.

The helper now computes all four edges explicitly for both left- and right-handed anchors. The intended button width and height are preserved, and the bottom/right or bottom/left spacing is scaled consistently.

Commit: `9cf544247c23f506e2a8459126e7250e0acf2712`.

## Verified by source inspection

- Touch HUD action buttons call the shared character jump, interact, and settings entry points.
- Settings controls persist touch enablement, handedness, UI scale, camera sensitivity, movement dead zone, and vertical look inversion on panel close.
- Movement dead zone is applied in the touch movement path.
- Camera sensitivity and vertical inversion are applied in the touch look path.
- Settings menu suspends gameplay touch controls while open and restores them on close.
- The central gesture lane is kept away from the outer camera-stick interaction zone by the preceding touch-lane correction.
- Input cancellation clears transient gesture state, stops jump, and consumes pending movement input on focus/device lifecycle events.

## Remaining risks — not certified

- The default engine virtual joystick asset's control order and emitted key mappings are assumed, not verified in an Unreal Editor session.
- The runtime-created Enhanced Input actions/mapping context and all exact UE 5.9 APIs still require UHT/UBT compilation.
- Touch safe-area calculations and UMG geometry need viewport testing on devices with cutouts and gesture navigation.
- Sensitivity/dead-zone interaction with the engine virtual-stick axis modifiers needs hands-on tuning.
- Device-family detection, Bluetooth/wired gamepad hotplug, settings persistence, and gesture behavior need Android and Windows runtime tests.
- No actual map, imported character mesh, animation assets, or placed interaction actor is present in the clean Unreal content tree.
- No Unreal Editor launch, compile, cook, package, physical install, or performance test has occurred.

## Next acceptance gate

Run a lawful UE 5.9 installation on a suitable, licensed host; compile the project with UHT/UBT; open an Editor test map; verify the touch HUD geometry and input lifecycle in PIE; then package and test on a physical Android device and Windows. Portable CMake tests and repository structure checks are supporting checks only.
