# In-App Application and Content Update Architecture

Status: Required foundation system for GOOD AND EVIL.
Platforms: Android and Windows at first release.

## Product objective

Players should be able to discover, understand, download, and apply supported updates from inside GOOD AND EVIL. They should not need to visit a website, find an APK, download a separate installer, or manually locate a release.

The experience should use a branded, full-screen update capsule with:
- Clear mandatory or optional status.
- Current and target versions.
- A concise reason and release notes.
- Verified download size when available.
- Update and quit actions for mandatory updates.
- Download progress, byte counts where available, network/retry state, and integrity verification.
- Clear recovery messaging if the update cannot be completed.

The capsule is our UI and policy layer. The operating system or platform store remains responsible for application installation where required.

## Separate two update classes

### A. Application updates

These change executable application code, native plugins, engine runtime, or platform package contents. They require the platform's supported installation mechanism.

### B. Content updates

These deliver versioned data and assets such as environments, locations, cinematics, audio, textures, optional story packs, and other non-executable content. They use the game's content delivery system and must not be confused with executable code replacement.

Content packs must declare dependencies, compatibility, size, hash, signature, version, and storage requirements. Packs should support resumable downloads, integrity checks, safe activation, and removal where dependencies permit.

## Android distribution policy

For the Google Play release:
- Integrate Google Play In-App Updates.
- Use the immediate update flow for mandatory compatibility/security/runtime updates. It is full-screen and blocks continued use while the update is completed.
- Use the flexible update flow for optional updates where continued play during download is safe.
- Resume and reconcile an interrupted immediate update when the game returns to the foreground.
- Let Google Play perform the application download, installation, and restart.
- The GOOD AND EVIL capsule should explain the update before invoking the store-managed flow, but must not imitate or bypass Android's system installation confirmation.
- Display exact download size only when verified from trustworthy release metadata; otherwise label it as an estimate or omit it.
- Do not make direct APK self-installation the primary Google Play update path. Google Play restricts REQUEST_INSTALL_PACKAGES to apps whose core purpose qualifies for package installation. A game should not assume it can use this permission simply to bypass the store update flow.

For any separately authorised non-Play Android distribution channel, define a distinct policy and implementation. It may download a signed package in-app and hand off to Android's package installer, but must handle source-trust settings, required user approval, signing continuity, package identity, and install failure. It must never promise silent installation on ordinary consumer devices.

## Windows application updates

Use a separately installed, signed bootstrap launcher/updater:
1. The running game checks the signed release manifest.
2. The branded capsule displays the update information and mandatory/optional policy.
3. The launcher downloads the update over authenticated transport.
4. It verifies manifest signature, package signature, cryptographic hash, version, platform and architecture before activation.
5. It stages the update without overwriting the currently running executable.
6. It closes the game only when ready to switch.
7. It atomically activates the new version where supported, retains a recoverable previous version, and launches the game.
8. The new game reports successful startup to the updater. If startup health checks fail, the updater restores the last known-good version and reports the failure.

The updater must not execute untrusted downloaded scripts or accept unsigned manifests.

## Release manifest and trust

The release manifest is the single source of truth for update availability. It includes:
- Product and channel identifiers.
- Platform, architecture, minimum OS and hardware compatibility.
- Release version and monotonic build number.
- Mandatory/optional classification and minimum supported version.
- Release notes and reason.
- Artifact identifier, size, cryptographic hash and signature metadata.
- Minimum free storage requirement.
- Content-pack compatibility and dependencies.
- Publication time and manifest schema version.

The manifest must be signed. Clients pin the appropriate trust root/public key and reject invalid signatures, rollback attempts, mismatched product IDs, unsupported downgrade paths, and incompatible artifacts. HTTPS alone is not a substitute for signed release metadata.

## UX state machine

The update system must have explicit states:
- checking;
- up-to-date;
- optional update available;
- mandatory update available;
- awaiting user decision;
- downloading;
- paused / offline;
- verifying;
- awaiting platform installation;
- installing;
- restarting;
- post-update health check;
- completed;
- failed with safe retry or recovery.

Every state must have defined transitions, timeout behaviour, telemetry, and user messaging. A mandatory update cannot be dismissed into gameplay, but the player may quit. A temporary network failure must not corrupt the installed game or saved progress.

## Save and progress safety

- Save data is independent of the application binary and content pack cache.
- Application update installation must not erase local story progress.
- Updates must be tested against supported save schema versions.
- Preserve a recoverable save snapshot before migrations that alter persistent data.
- Do not migrate saves until the new build has passed its startup checks.
- Offline story play remains possible when the installed version is within the supported offline policy.

## Security and operations

- No secrets or signing keys in the client or repository.
- Signed artifacts, signed manifests, HTTPS, hash verification, anti-rollback policy, and least-privilege delivery credentials.
- Rate-limited manifest service and CDN-backed artifact delivery.
- Release channels: internal CI, milestone preview, public production.
- Staged rollout and emergency pause/withdraw controls.
- Observability for check failures, download failures, verification failures, install outcomes, startup health and rollback.
- Privacy-minimised telemetry with clear disclosures.

## Acceptance gates

Before public release, prove on representative supported Android and Windows devices:
- Mandatory update blocks gameplay and offers update or quit.
- Optional update does not unnecessarily block gameplay.
- Correct version, notes, status, and size are displayed.
- Slow, interrupted, offline, and resumed downloads behave safely.
- Corrupt, unsigned, wrong-platform, or rollback artifacts are rejected.
- Android Play update uses the supported Play in-app update flow.
- Windows update stages, switches, launches, and recovers safely.
- Application updates preserve saves.
- Content packs install and activate independently of application updates.
- Failed updates leave the last known-good installation playable.
- New users can install the game normally from the selected distribution channel.

## Platform reference

Android Play In-App Updates supports immediate and flexible flows. Immediate updates use a full-screen flow and Play handles download, installation and app restart. Flexible updates permit continued app use during download and require completion handling. See official Android documentation:
https://developer.android.com/guide/playcore/in-app-updates

Google Play Asset Delivery is the preferred candidate for Play-distributed game asset packs where compatible with the selected Unreal packaging and delivery pipeline:
https://developer.android.com/guide/playcore/asset-delivery

The REQUEST_INSTALL_PACKAGES permission is restricted by Google Play policy and must not be assumed available to a game solely to create a custom APK updater:
https://support.google.com/googleplay/android-developer/answer/12085295
