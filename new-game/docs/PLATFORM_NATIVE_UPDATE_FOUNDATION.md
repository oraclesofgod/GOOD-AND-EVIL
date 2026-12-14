# Platform, Native Integration and Update Foundation

Status: foundational runtime service and manifest structure validator implemented; native bridges, signed delivery and installers are NOT implemented.

## Platform targets

- Android: primary mobile target; Godot Mobile renderer.
- Windows: desktop target; Godot Forward+ renderer.
- iOS: later target; not part of the current release gate.

The engine configuration selects Forward+ for desktop and Mobile for mobile. Renderer selection is a project setting, not proof that any specific device is supported. Actual Android Vulkan/driver, memory, sustained frame-time, thermal and visual checks remain required.

## What is now implemented

- A shared `PlatformRuntime` autoload identifies the current platform and mobile status.
- It reports the running Godot and application versions.
- It creates isolated writable content, staging, backup and cache directories under Godot's `user://` storage.
- A content-manifest validator checks schema version, required metadata, app-version compatibility, monotonic content-manifest version, HTTPS URLs, unique pack IDs, positive sizes/versions and SHA-256 formatting.
- CI runs automated contract tests for the platform service and manifest validator.

These components establish reusable contracts. They do not make network requests, install APKs, verify a cryptographic signature, download or mount packs, or call Android/iOS native APIs.

## Separate release lanes

### Application lane

Changes to Godot, GDScript shipped in the APK, native libraries, Android permissions, package identity or platform shell require a new signed application build. Android package updates require the same signing identity and a valid version-code progression. A sideloaded app can prepare an update and hand off to Android's package installer, but cannot silently replace itself. Store distribution must use the store's supported update path.

Required work still outstanding:
- decide and document the distribution channel (sideload APK, store, or both);
- stable package ID, version-code policy and signing ownership;
- release manifest and authenticated metadata;
- protected signing and reproducible export pipeline;
- native Android lifecycle/permission/install-intent adapter;
- update handoff, cancellation/failure UX and post-install recovery;
- Windows packaging/update policy.

Do not reuse the legacy Android workflow: it targets a different branch and the historical `game/` directory, and its debug signing is not a production release process.

### Content lane

Content packs may contain approved data and assets (scenes, meshes, textures, audio, narrative data and other non-executable game resources). They must not deliver executable native code or scripts to bypass an application update.

Required sequence:
1. Fetch manifest over HTTPS.
2. Authenticate the manifest using a public verification key embedded in the app; keep the signing key server-side.
3. Validate schema, channel, application compatibility and content version.
4. Check pack size and available storage.
5. Download to staging with resumable transfer and bounded retries.
6. Verify exact byte count and SHA-256.
7. Validate pack contents and reject path traversal or unexpected file types.
8. Activate atomically only after validation; preserve the previous known-good pack.
9. Roll back automatically after failed activation and retain offline startup.
10. Record installed pack versions and migrate saves only through explicit, tested schema migrations.

The current validator is only the structural first gate. Signature verification, HTTP transfer, archive inspection, atomic activation, rollback and server hosting remain unimplemented.

## Native Android boundary

Keep Android-specific functionality behind a narrow adapter. The Godot game runtime must not directly own package signing keys or attempt to self-install.

Native adapter responsibilities when implemented:
- app lifecycle and resume handling;
- permission state and user-facing permission requests only when needed;
- safe storage and network status;
- update installer handoff using Android-supported user confirmation;
- deep links and share intents only if later required;
- platform diagnostics without collecting unnecessary personal data.

No custom Android plugin is currently included or validated. Do not label the app a complete native Android application shell yet.

## Save and content compatibility

- Keep save schema versions separate from app version and content pack versions.
- Migrations must be deterministic, tested against representative old saves and recoverable.
- A content update must never silently reset player progress.
- If an update cannot be completed, launch using the last known-good installed content.

## Release gates

No Android/Windows release is approved until the corresponding build is reproducible, package identity and signing are verified, update/install behavior is tested, and real-device/platform acceptance is recorded. CI headless success alone is not a device test.


## Local content-pack integrity and activation layer

The runtime now has a local installer utility that:
- verifies an archive's exact expected byte count and SHA-256;
- inspects archive entry names before extraction;
- allows only approved data/asset file extensions and rejects executable code, native libraries, APK/PCK payloads and Godot scene/resource files;
- rejects absolute paths, parent traversal, drive prefixes, backslash paths and duplicate entries;
- extracts into a staging directory;
- activates staged content by directory rename while preserving the previous active directory as a backup, with a restore attempt if activation fails.

This is a local filesystem layer only. It does not fetch remote data, authenticate the manifest's signature, mount content for the game, or provide a tested Android filesystem guarantee. The content format and resource-loading integration still need a controlled end-to-end vertical-slice test. Never treat a hash delivered by an unauthenticated manifest as proof of publisher authenticity.
