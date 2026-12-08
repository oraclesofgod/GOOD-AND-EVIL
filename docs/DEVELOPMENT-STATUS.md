# Development Status

Last updated: 2026-12-08

## Source of truth

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Active work branch: `milestone/01-city-environment`
- Native project: `game/` (Godot 4.4.1)
- The former Chrome/Three.js prototype and legacy Godot prototype have been removed from this active branch. Their history remains in Git.

## Current deliverables

- Desktop and mobile Golden Hour District GLB assets and matching manifests are present in the native project.
- Desktop and mobile protagonist GLBs are present; visual quality and animation acceptance remain open.
- The Android district resource pack (patch v1) was exported, mounted and structurally validated. It contains the mobile district scene and manifest, with 50 building positions. Published PCK size: 23,978,224 bytes.
- Android APK build 68 exported successfully as package `com.elohims.goodandevil`, version `0.1.3`, version code `5`, signed with the persistent project certificate.
- APK build 68 is 860,935,538 bytes (approximately 821 MiB). It has not been installed over the user's existing app or verified on a physical Android device. It is not an acceptable update download.

## Update architecture and diagnosis

- `ResourceUpdateManager` is the only update manager registered in `game/project.godot`. It checks the resource-pack manifest and installs a verified PCK into the app's user data directory without modifying save data.
- The separate `update_checker.gd` is not registered as an autoload. It points to a stale manifest on a different branch and is not the active update path.
- The published resource-pack manifest advertises patch v1 and its SHA-256. The PCK itself passed the headless Godot mount and content checks.
- The updater has not yet been exercised end-to-end on the user's phone. A successful CI export is not proof that the in-app download completed on-device.

## Milestone 1 disposition

**The district resource patch is prepared and structurally validated. Milestone 1 as a playable, visually accepted game milestone is not complete.**

Remaining acceptance work includes:
1. Verify the patch updater from the currently installed Android app, including download, checksum, install and restart.
2. Confirm the complete mobile district is visible in the actual Android runtime.
3. Review the protagonist, locomotion, camera and touch controls in-game.
4. Verify collisions, interactions, save/load and the first playable encounter.
5. Complete a real-device stability and performance review.

Do not publish the 821 MiB APK as the update. The resource patch is the intended small-content update path when the installed app contains the compatible resource updater.
