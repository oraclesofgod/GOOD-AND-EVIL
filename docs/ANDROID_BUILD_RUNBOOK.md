# Android build and release runbook

This file is the persistent operational record for GOOD AND EVIL Android builds.
Update it whenever a failure is diagnosed or a release gate changes.

## Canonical pipeline

- Workflow: `.github/workflows/android-build.yml`
- Engine: Godot 4.4.1 stable; matching 4.4.1 Android export templates.
- Java: Temurin 17.
- Android SDK: API 24 and API 35; build-tools 35.0.0; NDK 23.2.8568313.
- Android package: `com.elohims.goodandevil`.
- Signing certificate SHA-256: `eaa8606cbf5d0e9f6b455dd3a833565bdad287b7ebd3921f5e700cb7848f777a`.
- Build branch: `work/milestone-01-gameplay-delivery`; do not merge to main without explicit approval.
- Build trigger: update `game/BUILD_ANDROID` with a commit message containing `[BUILD_ANDROID]`.
- Landing-only trigger: include `[LANDING_ONLY]` as well. This selects Android preset `Android`, version code 10 / version 0.1.8 and the landing smoke test.
- Full-game trigger: omit `[LANDING_ONLY]`; this selects `Android Full Game`, version code 11 / version 0.1.9 and the foundation smoke test.

## Required release gates

1. Godot headless project import and the appropriate smoke test.
2. APK export, ZIP integrity and APK signature verification.
3. Package ID, version code/name, expected signing certificate and ABI checks.
4. Android API 24 install and launch.
5. ARM64 native ELF validation and APK alignment.
6. Android API 35 install and launch.
7. APK size policy and checksum recorded before publishing.

Never publish a build that fails an application-level gate. An emulator boot/ADB timeout is an infrastructure failure until proven otherwise; inspect emulator logs and retry the failed job rather than changing application code to hide it.

## Known code failure and proven fix

Godot rejected `class_name GoodAndEvilSaveService` because the same name was already registered as an autoload singleton:

`Class "GoodAndEvilSaveService" hides an autoload singleton.`

The proven fix was to remove the redundant `class_name` declaration from `game/scripts/save_service.gd`, leaving the autoload singleton as the sole owner of that name. Do not reintroduce the duplicate declaration.

## Known CI infrastructure failure

The API 35 emulator has intermittently failed to finish booting; the runner then reports ADB disconnects / `Timeout waiting for emulator to boot`. The most recent landing attempt passed import, smoke test, export, signing, API 24 launch and ARM64 checks, but did not create the API 35 launch sentinel. This is not evidence of an application crash. Keep API 35 as a release gate; use a stable emulator target and animation settings, and inspect runner logs before attributing the failure to the app.

## Landing APK size regression

A landing-only export unexpectedly produced a 499,678,938-byte APK (about 476.5 MiB), despite the landing preset selecting only `res://scenes/landing_page.tscn`. It included large district texture imports and three architecture-specific Godot native libraries. This package is NOT suitable as the lightweight update and must not be distributed.

A hard 150 MiB landing APK budget is enforced in the workflow. The diagnostic APK artifact is withheld unless this budget passes. Investigate export dependency closure and preset filtering before attempting another landing release. Do not delete or downscale visual assets merely to conceal an export-filter problem.

## Signing and compatibility rules

- Preserve the existing signing keystore and all four GitHub Actions secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- Never regenerate the release key for an update build.
- Keep package ID and certificate fingerprint unchanged.
- Keep minimum Android API compatibility explicit in the export preset; test API 24 as the Android 7.0 floor.
- Record APK byte size and SHA-256 for every published release.

## Workflow efficiency

- Reuse the pinned Godot engine and export-template versions; cache these downloads using a versioned cache key.
- Prefer rerunning failed jobs when the source commit is unchanged. Do not repeat a successful export merely because a later emulator service failed.
- Keep landing-only and full-game artifacts distinct. Never send a large preview URL as a substitute for a size-verified APK.


## CI acceleration and export-preset recovery

- The Android workflow caches the pinned Godot 4.4.1 binary and 4.4.1.stable export templates with Actions cache key `godot-4.4.1-${runner.os}-android-templates-v1`; cache misses download the pinned assets, cache hits reuse them.
- The isolated landing project's Android preset is kept aligned with the known-good Android preset structure from the main project. If export reports generic preset configuration errors, inspect the verbose export log and compare preset keys before changing SDK/signing configuration.


- The landing mini-project must include the Android application icon declared by the main project. Keep `config/icon` and `assets/branding/good_and_evil_icon.svg` in sync; a passing scene smoke test alone does not validate Android preset configuration.
