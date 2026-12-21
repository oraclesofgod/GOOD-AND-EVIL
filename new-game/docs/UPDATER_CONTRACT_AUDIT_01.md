# GOOD AND EVIL — Updater Contract Audit 01
Date: 2026-12-21
Source candidates inspected: `feature/permanent-in-app-updater` and `fix/android-fileprovider-mobile-validation`.
Status: no updater code migrated; no APK built.

## Confirmed contract mismatch

- The permanent-updater GDScript looks up the Android singleton named `GoodAndEvilAndroidUpdater`.
- The FileProvider validation plugin declares its Godot Plugin v2 metadata name as `GoodAndEvilInstaller` and its Kotlin `getPluginName()` also returns `GoodAndEvilInstaller`.
- Therefore the GDScript singleton lookup and the inspected native plugin name do not match. The bridge cannot be treated as wired until one canonical name is chosen and both sides are updated together.
- The GDScript requires methods including `get_version_code`, `get_signing_cert_sha256`, `get_apk_package_name`, `get_apk_version_code`, `get_apk_signing_cert_sha256`, `can_install_packages`, `open_unknown_source_settings`, and `install_apk`.
- The inspected Kotlin plugin exposes `getNetworkStatus`, `canInstallPackages`, `getLastInstallError`, `openInstallPermissionSettings`, and `installApk`. Its public method names and capitalization do not satisfy the GDScript's required method list.
- The GDScript and Kotlin permission method names differ (`open_unknown_source_settings` vs `openInstallPermissionSettings`). The bridge contract needs an explicit method mapping or a single consistent API.

## FileProvider contract requiring verification

- The Android manifest declares provider class `com.elohims.goodandevil.updater.GoodAndEvilUpdateFileProvider`, authority `${applicationId}.updater.fileprovider`, and XML resource `@xml/good_and_evil_file_paths`.
- Kotlin calls `FileProvider.getUriForFile` using the same authority, which is consistent at the authority-string level.
- The provider class implementation, XML resource contents, Gradle dependency, plugin packaging metadata, and merged application manifest must still be checked together. The current source snippets do not prove that these resources are packaged or that the provider resolves at runtime.
- `installApk()` launches Android's package installer UI; it does not and must not silently bypass Android user confirmation. Its Boolean return currently reports that the intent was prepared/launched on the UI thread, not that installation completed.

## Security and release gates

1. Choose one plugin singleton name and one method contract. Add a startup self-test that reports each missing native method clearly.
2. Use one signed manifest schema containing package ID, version code/name, APK URL, byte size, SHA-256, signing certificate SHA-256, release channel, minimum supported version, and critical/mandatory policy.
3. Verify downloaded APK size and SHA-256 before handing it to Android. Verify package ID, version code, and signing certificate from the APK itself, not only manifest declarations.
4. Keep the installed app's signing certificate and package ID stable. A mismatched signer or package must block the update.
5. Test permission denied/granted, missing APK, interrupted download, checksum mismatch, wrong package, wrong signer, stale version, no network, provider resolution, and successful user-confirmed install on a real Android device.
6. Treat a launch of the installer UI as `installation_requested`, not `installation_succeeded`. Detect the new version on next launch to confirm completion.
7. Critical policy must be server-driven but cannot override Android platform consent or falsely promise silent installation.

## Decision

Do not reuse the current updater GDScript and Kotlin plugin as-is. They are not API-compatible. Consolidate them behind a documented bridge contract and prove the merged Android manifest/provider resources in a signed device build before declaring the in-app updater complete.