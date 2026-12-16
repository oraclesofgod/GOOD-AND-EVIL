# Android In-App Updater — Integration Audit

Status: **NOT INTEGRATED — SOURCE CANDIDATES REQUIRE CORRECTION AND VALIDATION**

Target: `integration/unified-production-foundation`

Audit source: `fix/android-fileprovider-mobile-validation` at `ecbf6414a813a7af739761df0262800f6d66d7fd`, with signing workflow candidate from `fix/persistent-android-signing`.

## Findings

1. **Manifest contract mismatch.** The candidate `update_checker.gd` requires `sha256` (64 hex characters) and `file_size_bytes` (positive integer), but the candidate `game/update/update_manifest.json` contains neither field. The checker therefore rejects that manifest before download.
2. **Download URL validation mismatch.** The checker only accepts URLs beginning with `https://github.com/oraclesofgod/GOOD-AND-EVIL/releases/download/`, while the candidate manifest uses GitHub's `/releases/latest/download/` form. That URL fails the check even if integrity fields are added.
3. **No verified release artifact in the current audit.** The updater branch's manifest points to a release download, but the audited source did not establish that a matching signed APK release asset exists or that its checksum and byte size are generated from that exact artifact.
4. **Native installer integration is a separate build dependency.** The Kotlin FileProvider installer plugin requires its Gradle AAR build, Godot export-plugin registration, merged-manifest validation, and Android runtime tests. Copying only the GDScript checker would leave the install bridge unavailable.
5. **Signing is not proven configured.** The workflow expects four GitHub Actions secrets for the keystore, passwords and alias. Repository code cannot prove those secrets exist or that the configured keystore matches the installed app's signing identity. No signing secret or key material was read.
6. **The candidate updater branch is not a safe merge base.** It differs substantially from the integration branch, including renderer/project settings, gameplay scripts, assets and export configuration. Do not merge the branch wholesale or replace the current project root with it.
7. **Update channels must remain separate.** The Android APK updater replaces the installed application with explicit Android user approval. Downloadable world/content packs must use a separate signed manifest and resource installer; they must not be conflated with APK installation.

## Required implementation gates

- Define one strict manifest schema and test valid, missing-field, malformed-hash, invalid-size, unsupported-host and version-downgrade cases.
- Generate the release manifest from the exact APK artifact after build/signing, including SHA-256 and byte size; publish the APK and manifest atomically.
- Make URL policy and release URL format agree, using an allow-listed HTTPS host/path and redirect policy.
- Confirm Internet permission and the native installer plugin are included in the actual exported APK.
- Verify the merged Android manifest, FileProvider authority/path configuration, APK package ID, version code, certificate fingerprint and ABI contents.
- Verify signing identity continuity against the existing installed build before any update is offered. Never rotate or fabricate signing credentials.
- Exercise update check, download progress, interruption/retry, integrity rejection, Android permission flow, install cancellation and successful update on supported Android versions.
- Keep the mandatory-update gate fail-closed only when the service is reachable and a valid supported update can be offered; provide a safe recovery path for unavailable or malformed update metadata.
- Implement and test content-pack delivery independently.

## Current acceptance

The integration branch's Godot candidate import and character contract workflows pass. Those checks do **not** validate this updater candidate. No updater code has been copied into the active project and no APK build or physical-device installation is claimed.
