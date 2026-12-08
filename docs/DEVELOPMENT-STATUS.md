# Development Status

Last updated: 2026-12-08

## Source of truth

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Active game branch: `milestone/01-city-environment`
- Native project: `game/` (Godot 4.4.1)
- The browser/Three.js prototype and legacy Godot prototype have been removed from the active branch and default branch. The default `main` branch now serves only the compatibility README and legacy Android update manifest.

## Verified deliverables

- Desktop and mobile Golden Hour District GLBs and matching manifests are present in the native project.
- Desktop and mobile protagonist GLBs are present; visual quality and animation acceptance remain open.
- District resource patch v1 was exported, mounted and structurally validated. It contains the mobile district scene and manifest, with 50 building positions. Published PCK size: 23,978,224 bytes.
- Android APK v0.1.5, version code 7, was built and published in release `android-apk-v0.1.5-71`.
- APK size: 255,517,011 bytes (approximately 243.6 MiB). Package: `com.elohims.goodandevil`. The persistent signing certificate SHA-256 is `eaa8606cbf5d0e9f6b455dd3a833565bdad287b7ebd3921f5e700cb7848f777a`.
- CI verified Godot project import and smoke test, APK ZIP integrity, package identity, version code/name, signing certificate and exclusion of desktop-only GLBs. Physical-device installation and gameplay have not yet been verified.

## Update failure — diagnosed

The last app version confirmed installed on the user's phone was v0.1.1 / version code 2.

That old app's `GoodAndEvilUpdateChecker`:
- Fetches `https://raw.githubusercontent.com/oraclesofgod/GOOD-AND-EVIL/main/game/update/update_manifest.json`.
- Silently ignores non-200 responses. The manifest was missing from `main`, so the update check had no usable release information.
- Opens a full APK URL in the browser; it cannot install a PCK resource patch.

The old v0.1.1 APK was signed with a temporary per-build Android Debug certificate. The v0.1.5 APK uses the persistent project certificate. These certificates differ, so Android will reject an in-place update. The old private debug key was generated on an ephemeral CI runner and was not retained; it cannot be reused to sign a compatible update.

The legacy manifest has now been restored on `main` and points to v0.1.5. Its release notes explicitly warn that the old app must be uninstalled before the new APK is installed. Uninstalling clears local app data.

## New update architecture

- `ResourceUpdateManager` is the sole in-app updater in the current native project.
- It checks the resource-pack manifest, downloads to app-private storage, verifies SHA-256, mounts the PCK and preserves saved progress.
- The v0.1.5 base APK already contains district patch v1; the updater records base patch version 1 so it does not ask the user to download the same 23 MB content again.
- Download, checksum, mount and install failures now produce user-visible error dialogs.
- Future content-only updates can be delivered as PCK resource patches. Code or engine changes still require a new APK.

## Milestone 1 disposition

**The district asset patch and bootstrap APK are built and published. Milestone 1 as a visually accepted, playable game milestone is not complete.**

Remaining acceptance work:
1. Complete the one-time migration from the legacy v0.1.1 app to v0.1.5.
2. Verify the mobile district in the actual Android runtime.
3. Review protagonist appearance, animation, locomotion, camera and touch controls in-game.
4. Verify collisions, interactions, save/load and the first playable encounter.
5. Complete real-device stability and performance review.

Do not label Milestone 1 complete until the actual Android game passes these acceptance gates.
