# GOOD AND EVIL — Persistence, Cloud Save & Content Delivery Specification

**Status:** Proposed implementation contract; not runtime-implemented or tested  
**Applies to:** Unreal Engine 5 target, Android and Windows first  
**Parent:** [Master Technical Architecture](../foundation/MASTER_TECHNICAL_ARCHITECTURE.md)

This document turns the high-level persistence and content-delivery architecture into implementable contracts. It does not imply that an Unreal project, backend, cloud account, or build worker currently exists.

## 1. Product guarantees

1. A player who has installed the required base story content can play the supported single-player story offline.
2. Story progress is saved locally without requiring an account or network connection.
3. A second device can obtain progress only after the first device has successfully synchronised it to the player's account.
4. The interface always distinguishes **saved on this device** from **synced to account**.
5. A failed sync, interrupted download, app crash, or failed content update must not destroy the last known-good save or installed content.
6. Purchased entitlements are verified by the trusted platform/backend; a local save or editable client file is never proof of ownership.
7. Optional content must not silently become a dependency of the base story.
8. No feature is described as available until its implementation and recovery path have been tested on supported devices.

## 2. Data ownership boundaries

| Data domain | Primary authority | Offline behaviour |
|---|---|---|
| Story choices and chapter progress | Local device while offline; account sync service after accepted sync | Read/write locally |
| Player settings and accessibility | Local device, optionally synced | Fully available |
| Inventory earned in single-player | Local device, then revisioned sync | Available locally |
| Purchases and paid entitlements | Platform store / trusted entitlement service | Cached access only, subject to expiry and revalidation rules |
| Downloaded content files | Local content manager, validated against signed manifest | Available while installed and compatible |
| Multiplayer results and shared economy | Authoritative server only | Not writable offline |
| Optional likeness feature data | Separate consent-controlled subsystem | Not needed for story play |

Account identity, local player profile, save records, entitlement records and content files must remain separate data domains. A user must be able to delete optional likeness data without deleting story progress.

## 3. Local save format and transaction model

### 3.1 Save envelope

Every save snapshot must include:

- save_id: stable identifier for the save slot.
- account_binding: nullable account identifier; never use this as authentication.
- schema_version: integer for migration.
- game_build: semantic build/version identifier.
- content_requirements: required pack IDs and compatible version ranges.
- revision: monotonically increasing local revision.
- parent_cloud_revision: last cloud revision confirmed by this device, if any.
- created_at_utc and updated_at_utc.
- payload_hash: integrity check for the canonical payload.
- payload: domain-separated game state.

The payload must not contain passwords, access tokens, payment credentials, raw facial captures, or other unnecessary personal data.

### 3.2 Atomic write

Use a transactional write pattern:

1. Serialize and validate a candidate snapshot.
2. Write it to a temporary file in the save directory.
3. Flush and close the file.
4. Verify the written payload hash and schema.
5. Atomically promote it to the active snapshot where the platform filesystem supports this.
6. Retain at least one previous known-good snapshot.
7. Update the save index only after promotion succeeds.

If promotion fails, keep the previous active snapshot and surface a recoverable message. Do not clear the previous snapshot first.

### 3.3 Save cadence

- Save at explicit story milestones and after consequential choices.
- Save after inventory/property transactions and other important state changes.
- Use bounded periodic checkpoints during longer play sessions.
- Save on safe lifecycle transitions where possible, but never rely only on an app-close callback.
- Avoid writing large world/asset caches into the critical progression record.

### 3.4 Recovery

On startup, validate the active snapshot. If invalid, inspect the retained previous snapshot and recovery journal. Offer a clear recovery path and preserve the damaged file for diagnostics only when the player has opted into diagnostics and retention is justified. Never silently replace a newer save with an older one.

## 4. Cloud synchronisation protocol

### 4.1 Device state

Each device maintains:

- device_id: random installation identifier, not a hardware fingerprint.
- local_revision.
- last_confirmed_cloud_revision.
- last_successful_sync_utc.
- pending_change_set.
- sync_state: offline, queued, uploading, downloading, conflict, synced, or error.

The UI must show the last successful sync time and explain when progress exists only on the current device.

### 4.2 Sync sequence

1. Authenticate the player through the approved account system.
2. Upload the local save envelope, parent cloud revision and validated change set over authenticated transport.
3. Server validates account ownership, schema, build compatibility, payload size, content requirements and revision ancestry.
4. If the submitted parent revision matches the current cloud head, accept the new revision.
5. If the cloud head has advanced, compare the changes using domain-specific merge rules.
6. Return either an accepted cloud revision, a safely merged revision, or a conflict response with recoverable snapshot identifiers.
7. Device downloads and validates the confirmed cloud snapshot.
8. Device atomically stores it and updates its sync cursor only after validation succeeds.

Retries must be idempotent. A repeated request with the same operation ID must not duplicate inventory grants, purchases or progression rewards.

### 4.3 Conflict rules

Never apply generic last-write-wins to consequential story state.

- **Independent settings:** merge per setting, with a deterministic timestamp/tie-break rule.
- **Story branches and irreversible choices:** preserve both branches as separate recoverable snapshots; ask the player to select the intended continuation. Never combine mutually exclusive choices.
- **Chapter completion:** accept only validated completion records; do not infer completion from a client timestamp alone.
- **Inventory:** reconcile stable item-instance IDs and validated transaction records; never add the same grant twice.
- **Property/ownership:** reconcile from validated transaction history, not totals supplied by a client.
- **Achievements:** merge as a set of validated records.
- **Entitlements:** re-query the trusted platform/backend; do not merge from save payloads.
- **Settings and non-critical cosmetics:** use domain-specific deterministic merge rules.

A conflict must never delete either source snapshot. The player should be able to defer the decision and continue from a clearly identified local snapshot where safe.

### 4.4 Device transfer truth

Device B cannot access Device A's unsynchronised offline progress. The game must say so plainly before a player changes devices or reinstalls. Provide an explicit **Sync now** action when online, plus a last-sync timestamp. Do not imply that signing into an account automatically uploads progress that is still trapped on an offline device.

### 4.5 Account loss and deletion

Document account recovery separately from local save recovery. Account deletion must follow a defined data-retention/deletion policy and must not falsely promise that platform purchase records can be erased by the game. Local saves should remain playable where legally and technically possible, with account-bound features clearly disabled.

## 5. Downloadable content (DLC) and optional content packs

### 5.1 Pack categories

- **Base story:** minimum required content to play the core offline story.
- **Location/expansion packs:** optional authored regions, missions and story expansions.
- **Visual/audio packs:** optional higher-resolution assets, language audio or other large media.
- **Accessibility/language packs:** optional resources that must not be paywalled when they are required for an accessibility commitment.
- **Event packs:** time-bounded content with explicit expiry/offline rules.

Do not split a required story dependency into a paid pack after players have already acquired the base story.

### 5.2 Signed manifest

Each release manifest must include:

- Stable pack_id and semantic pack_version.
- Target platform, architecture and engine compatibility.
- Minimum base-game version and supported save-schema range.
- Required dependencies and incompatible packs.
- Compressed download size and expected installed size.
- File/chunk hashes and publisher signature.
- Localisation and accessibility metadata.
- Entitlement reference, if the pack is paid.
- Release channel, publication time and deprecation policy.

The client must verify the manifest signature using a pinned trusted public key. A TLS connection alone is not sufficient proof that a pack is authentic.

### 5.3 Install transaction

1. Show the player the pack description, download size, expected installed size and required free space.
2. Verify compatibility and entitlement before download.
3. Download resumably into a staging directory.
4. Verify every chunk and the complete package hash/signature.
5. Validate dependencies and save compatibility.
6. Activate by atomic directory/manifest switch.
7. Retain rollback metadata and the previous compatible pack until the new pack passes validation.
8. Report installed version and available storage.

A failed or interrupted update must leave the previous working pack usable. Never overwrite the only working copy in place.

### 5.4 Storage management

- Distinguish downloaded, installed and temporary staging sizes.
- Never remove base-story files automatically to make room.
- Let players remove optional packs with a clear warning about what content will become unavailable.
- Keep save data independent of pack files.
- Preserve small metadata needed to identify missing pack dependencies.
- Check free space before starting and during large downloads.

### 5.5 Offline and entitlement rules

- Once a pack is installed and validated, offline access follows its published licence and entitlement policy.
- Paid entitlement checks may require periodic online revalidation; communicate the rule before purchase.
- Do not promise permanent offline access unless the entitlement model and platform rules actually support it.
- Base story access must not depend on a subscription or online check unless that is explicitly part of the product and disclosed before purchase.

## 6. Security and reliability controls

- Use authenticated, encrypted transport for account and content operations.
- Never embed server secrets or signing private keys in the game client.
- Keep content-signing private keys outside the repository and build logs.
- Validate all save and manifest fields before deserialisation or activation.
- Apply strict file-size, path and decompression limits to prevent malformed packages and path traversal.
- Treat local save files as untrusted input; integrity hashes detect corruption but do not establish authority.
- Rate-limit sync endpoints and enforce account/device limits.
- Keep privacy-minimised audit records for sync, entitlement and content-release decisions.
- Provide rollback and incident procedures for compromised manifests or defective packs.

## 7. Optional facial likeness feature boundary

This is a separate optional feature, not a dependency of character creation, story progression or account access.

- It must not be offered as a face-recognition or identity-verification feature.
- Do not collect or process a minor's facial image for this feature. Any future release requires an age-appropriate product and legal review before eligibility is defined.
- For eligible users, require clear, specific consent before any capture or processing.
- Prefer on-device processing; if remote processing is ever proposed, disclose the processor, data location, retention, deletion and security arrangements before consent.
- Do not use captures for model training, analytics, advertising or unrelated purposes.
- Provide a working delete/replace flow and document backup/log retention limits.
- Store only the minimum derived character data needed for rendering; keep it separate from account credentials and story saves.
- Never make purchase a condition for privacy rights or deletion.
- Do not ship until privacy, security, age-suitability, platform-policy and legal reviews are complete.

## 8. Player-facing status language

Use clear, non-technical language:

- **Saved on this device** — the local save completed.
- **Synced to your account** — the server confirmed the revision.
- **Waiting to sync** — local progress is safe here but not available on other devices yet.
- **Sync needs attention** — two different progress histories need a decision.
- **Pack verified and installed** — integrity and compatibility checks passed.
- **Update paused** — the previous installed pack remains active.

Never use “Backed up” or “Synced” before the server confirms success.

## 9. Acceptance tests required before release

### Local saves
- Save during normal play, then force-stop the app; latest committed progress recovers.
- Simulate interrupted write; previous known-good snapshot remains loadable.
- Corrupt the active snapshot; recovery path identifies a valid prior snapshot.
- Upgrade across each supported save-schema migration.
- Confirm caches can be deleted without deleting progression.

### Cross-device sync
- Device A saves offline; Device B must not see the new progress.
- Device A reconnects and syncs; Device B can then retrieve the confirmed revision.
- Two devices make independent changes; safe changes merge deterministically.
- Two devices make incompatible story choices; both snapshots remain recoverable and the player is asked to choose.
- Retry the same sync operation; no duplicate grants or transactions occur.
- Revoke a session; stale credentials cannot sync.

### Content delivery
- Interrupt a download at multiple points; resume without corrupting installed content.
- Corrupt a chunk or signature; reject it and preserve the previous version.
- Insufficient storage; refuse before destructive changes.
- Missing dependency or incompatible save schema; do not activate the pack.
- Roll back a defective pack; base story and saves remain usable.
- Remove an optional pack; save data and base story remain intact.

### Privacy and likeness
- Story mode remains fully usable when likeness is unavailable or declined.
- Deletion removes the supported likeness data and reports any documented retention exception.
- No raw capture is found in saves, telemetry or ordinary logs.
- Age eligibility and consent rules are enforced before the feature can be accessed.

## 10. Implementation gate

This specification is ready for engineering review, not a claim of implementation. Runtime work begins only after the Unreal build environment and backend ownership decisions are verified. Implement in this order:

1. Local save envelope, atomic write, recovery and automated tests.
2. Offline story progression against local saves.
3. Authenticated cloud revision protocol and conflict handling.
4. Content manifest verification and transactional pack installation.
5. Entitlement integration and optional pack UX.
6. Facial-likeness feature only after a separate privacy/age/legal approval.

No placeholder service, fake sync indicator, mock entitlement or unverified download state may be presented as production-ready.
