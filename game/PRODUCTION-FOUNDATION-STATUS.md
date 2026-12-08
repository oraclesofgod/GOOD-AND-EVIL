# Candidate Game Project — Status

Last updated: 2026-12-08

Status: **NATIVE PROJECT AND BOOTSTRAP APK BUILT — MILESTONE 1 NOT YET ACCEPTED**

## Current runtime

- Godot 4.4.1 native project rooted at `game/`.
- Main scene: `scenes/game_root.tscn`.
- Android package: `com.elohims.goodandevil`.
- Android release v0.1.5 / version code 7 was exported, signed and published.
- APK size: 255,517,011 bytes (approximately 243.6 MiB).
- Persistent signing certificate SHA-256: `eaa8606cbf5d0e9f6b455dd3a833565bdad287b7ebd3921f5e700cb7848f777a`.
- The build passed Godot import/smoke validation, APK ZIP integrity, package/version checks, signature verification and the mobile-only asset exclusion gate. No physical-device install or gameplay test has been completed.

## Update failure and migration

The user's installed v0.1.1 / version code 2 app was built with a temporary Android Debug signing key generated on an ephemeral GitHub runner. The key was not retained. The current v0.1.5 build uses the persistent project signing certificate, so Android cannot install it over that old app as an in-place update.

The old app's updater is an APK-notice script, not a resource patch installer. It fetches the manifest from the default `main` branch, silently ignores HTTP failures, and opens a full APK download in the browser. The manifest was missing from `main`; it has now been restored and points to the v0.1.5 APK. The manifest warns that the old app must be uninstalled before the new APK is installed. Uninstalling clears local app data.

The v0.1.5 APK includes the current mobile district and the new resource updater. It is the one-time bootstrap to the persistent signing key and patch-capable runtime.

## Asset and update state

- Desktop and mobile protagonist GLBs are present; visual and animation acceptance remain pending.
- Desktop and mobile district GLBs and collision manifests are present.
- District patch v1 passed structural PCK mount/content validation: 2,425 root children and 50 building positions.
- The v0.1.5 base APK already contains the exact mobile district GLB from patch v1. The updater's base patch version is set to 1, preventing a redundant 23 MB re-download.
- The new updater reports network, checksum, mount and install failures on-screen.
- Android export excludes the 676,951,984-byte desktop district GLB and desktop protagonist GLB. The previous 821 MiB package was caused primarily by including that desktop district model in the Android build.

## Acceptance blockers

1. Complete the one-time legacy signing-key migration.
2. Confirm the mobile district is visible and correctly grounded in the actual Android runtime.
3. Approve protagonist appearance, materials, rig, animation and locomotion in gameplay.
4. Verify touch controls, camera, collision, interaction, save/load and the first playable encounter.
5. Confirm stable performance on the target Android device.

A successful workflow or structurally valid asset is not proof of visual acceptance or completed gameplay.
