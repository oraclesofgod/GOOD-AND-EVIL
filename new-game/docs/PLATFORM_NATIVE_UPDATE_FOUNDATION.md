# GOOD & EVIL — Platform, Native Integration and Update Foundation

Status: authenticated update and streaming package foundations implemented; production deployment remains gated on key provisioning, end-to-end tests and device validation.

## Runtime platform service

The PlatformRuntime autoload identifies supported platforms, reports app/engine versions and creates writable user-data locations. It is not a native Android permission, package-install or lifecycle bridge.

## Manifest trust and network delivery

The update coordinator accepts a manifest envelope containing an exact UTF-8 payload string and Base64 RSA/SHA-256 signature. Only the pinned public key is shipped in the app; the private key must remain in a controlled signing environment. A valid signature is required before a manifest can authorise a content-pack download. Pack downloads are streamed to disk with HTTPRequest.download_file and checked against the authenticated exact byte count and SHA-256.

## GAE streaming content-pack format

ZIP is no longer the runtime extraction format. GAE v1 consists of:
1. Eight ASCII bytes: GAEPACK1.
2. Eight-byte little-endian unsigned integer: UTF-8 JSON index length.
3. JSON index with format_version and entries. Each entry has a relative path, positive size_bytes, contiguous offset and SHA-256.
4. Concatenated raw asset bytes.

The extractor reads the bounded index, validates paths, extensions, offsets and hashes, then copies payloads in 64 KiB chunks while hashing each output file. No full asset is materialised in memory. The 16 MiB index ceiling bounds metadata parsing only; it does not cap asset quality or total pack size. The outer package is independently checked against the signed manifest before extraction. The index must cover the payload exactly without gaps or overlapping ranges.

Only data/assets are allowed. Script, native code, executable, APK/PCK and Godot scene/resource files are rejected.

## Staging, activation and recovery

Extraction refuses to merge into an existing staging directory and removes partial staging on failure. Activation writes a recovery journal before moving directories, preserves previous active content in a backup, and switches staged content into place. Recovery restores the backup if interrupted after moving the old active directory but before the new one becomes active. Backups are retained; automatic deletion is not implemented.

The journal is a local crash-recovery aid, not a cryptographic trust boundary. Ambiguous or malformed states are preserved for manual recovery.

## Still required before production use

- Provision and pin the real publisher public key and operate an independent private-key signing process.
- Add a deterministic pack-builder tool and publish-format documentation for asset authors.
- Add authenticated end-to-end HTTP tests, cancellation/retry/backoff, storage-space checks and network lifecycle handling.
- Integrate recovery at application startup and define pack-specific active/staging/backup paths.
- Integrate validated data/assets into runtime loading and offline startup.
- Validate filesystem rename and crash recovery on actual Android and Windows devices.
- Test large packages and representative asset sizes on target hardware; the index bound is metadata-only and is not a small download cap.
- Test Android/Windows exports and signature interoperability with pinned Godot 4.4.1 export templates.

This is an implementation foundation, not a production update service.


## Deterministic GAE pack authoring

Build a data-only pack from a directory of approved assets:

```bash
python new-game/tools/build_content_pack.py ./approved_pack_assets ./district_intro.gae
```

The builder prints the final package byte size and SHA-256 for inclusion in the signed manifest. It refuses to overwrite an existing output unless `--force` is supplied. The package index and payload are deterministic for identical paths and file bytes. It reads and writes asset payloads in 64 KiB chunks and never needs to load an entire source asset into memory. The runtime remains the final independent validator.
