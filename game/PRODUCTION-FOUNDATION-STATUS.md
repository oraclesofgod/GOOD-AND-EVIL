# Candidate Game Project — Status

Last updated: 2026-12-08

Status: **NATIVE PROJECT EXISTS — MILESTONE 1 NOT YET ACCEPTED**

## Current runtime

- Godot 4.4.1 native project rooted at `game/`.
- Main scene: `scenes/game_root.tscn`.
- Android package: `com.elohims.goodandevil`.
- Android build 68 exported at version 0.1.3 / version code 5 and passed package/signature checks. The 860,935,538-byte APK has not passed physical-device installation or runtime verification and is not approved for distribution.

## Assets present

- Desktop and mobile protagonist GLBs.
- Desktop and mobile Golden Hour District GLBs.
- Desktop and mobile district manifests.
- Environment lighting resource and source assets.
- Mobile district resource patch v1 was validated by mounting it in Godot and loading the mobile GLB and manifest. It contains 50 building positions.

Presence and successful import do not constitute visual acceptance. The protagonist, environment, materials, animation, camera and mobile controls still require an in-game quality review.

## Update system

- `ResourceUpdateManager` is registered as the game's autoload and is responsible for resource-pack updates.
- The standalone APK `update_checker.gd` is not registered and points to a stale manifest on another branch. It is not a reliable APK update mechanism.
- The PCK release and checksum are published. On-device download, verification, installation and restart have not yet been proven.
- Some failure branches in the current resource updater only write to the Godot error log. A failed patch operation can therefore be difficult to diagnose from the phone UI.

## Release-size issue

The Android export log shows both desktop and mobile GLB variants and their imported texture resources being included in the Android package. The resulting APK is 821 MiB. The Android export preset needs platform-specific exclusions so the phone build does not carry desktop-only assets.

## Acceptance blockers

1. Verify and, if necessary, repair the resource updater against the currently installed APK.
2. Exclude desktop-only GLBs and unused environment source files from Android packaging.
3. Confirm the complete mobile district loads and all intended buildings are visible on-device.
4. Approve protagonist appearance, materials, rig, animation and locomotion in actual gameplay.
5. Verify touch controls, camera, collision, interaction, save/load and the first playable encounter.
6. Confirm stable performance on the target Android device.

A green workflow, a valid PCK, or a signed APK is not proof that the milestone is complete.
