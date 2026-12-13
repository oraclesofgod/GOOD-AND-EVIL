# GOOD AND EVIL — Backend Service Contracts

**Status:** Proposed provider-neutral interface contract; not deployed or runtime-tested  
**Target:** Unreal Engine 5 client; Android and Windows first  
**Related:** [Master Technical Architecture](MASTER_TECHNICAL_ARCHITECTURE.md), [Persistence & Content Delivery Specification](PERSISTENCE_AND_CONTENT_DELIVERY_SPEC.md)

This document defines the boundary between the game client and online services. It deliberately does not select a backend vendor, create a cloud project, or claim that any endpoint exists. The client must depend on these contracts, not on vendor-specific SDK calls spread throughout gameplay code.

## 1. Service topology

Logical services may initially be deployed together as a modular backend. They do not need to become separate microservices.

| Service boundary | Responsibility | Authority |
|---|---|---|
| Identity adapter | Sign-in session validation and account subject mapping | Identity provider |
| Player profile | Player profile metadata and device registrations | Backend |
| Save API | Revisioned save upload, download and conflict responses | Backend accepts revisions; offline client owns unsynced progress |
| Entitlements API | Verify owned game/content entitlements | Platform store plus trusted backend |
| Content catalogue | Publish compatible pack metadata and signed manifests | Release pipeline |
| Content delivery | Deliver immutable pack files/chunks | Object storage/CDN, verified by client |
| Diagnostics intake | Optional, minimised crash/performance reports | Backend policy and player consent |
| Multiplayer authority | Future shared-world and competitive state | Server only; excluded from initial offline story scope |

A first release may use one API deployment and one database, but these boundaries and data ownership rules remain explicit.

## 2. Client integration boundary

Unreal gameplay code must call typed game-facing interfaces such as:

- IIdentitySession
- IPlayerProfileService
- ILocalSaveRepository
- ICloudSaveTransport
- IEntitlementProvider
- IContentCatalogue
- IContentTransfer
- IDiagnosticsConsent

Gameplay systems must not directly depend on a vendor's database client, authentication SDK, object-storage SDK or payment SDK. Platform-specific sign-in and purchase flows live behind adapters. Offline story play must work when every online adapter is unavailable.

All service calls must support cancellation, bounded timeouts, retry classification and structured errors. Retry only transient failures; do not retry authentication denial, invalid data, incompatible versions or revoked entitlements indefinitely.

## 3. API conventions

Proposed API base path: /v1.

- HTTPS only.
- JSON for control-plane requests and responses.
- Opaque identifiers; do not expose database row IDs as public contracts.
- UTC timestamps in RFC 3339 format.
- Explicit schema and API versions.
- Pagination for collection responses.
- Request correlation ID on every operation.
- Idempotency key for operations that may be retried.
- Bounded request/response sizes and strict server-side validation.
- No secrets in URLs, client logs or crash reports.
- No client-supplied account ID is trusted as proof of identity; derive account subject from the validated session.

Standard error envelope:

    {
      "error": {
        "code": "SAVE_REVISION_CONFLICT",
        "message": "The cloud save changed on another device.",
        "retryable": false,
        "correlation_id": "opaque-request-id"
      }
    }

The message is safe for display only after localisation and product review; clients should branch on stable error codes, not message text.

## 4. Identity and device registration

The backend accepts a short-lived access token issued by the selected identity provider. The backend validates issuer, audience, signature, expiry and required claims. The game must never send a password to the save or content API.

### Proposed endpoints

- POST /v1/devices — register or refresh an installation record.
- GET /v1/player/profile — retrieve the signed-in player's profile metadata.
- DELETE /v1/devices/{device_id} — revoke an installation registration.

A device ID is a random installation identifier, not a hardware fingerprint. Device registration is not a second authentication factor and must not be treated as proof that a device is trusted forever.

Do not select an identity provider until account recovery, age suitability, data export/deletion, regional availability, platform support and operating cost have been reviewed.

## 5. Cloud save API

### Proposed endpoints

- GET /v1/saves/{slot_id}/head — return the current cloud revision and compatible metadata.
- GET /v1/saves/{slot_id}/revisions/{revision_id} — retrieve one immutable snapshot.
- PUT /v1/saves/{slot_id}/revisions/{operation_id} — submit a candidate snapshot with its parent cloud revision.
- GET /v1/saves/{slot_id}/conflicts/{conflict_id} — retrieve conflict metadata and recoverable snapshot identifiers.
- POST /v1/saves/{slot_id}/conflicts/{conflict_id}/resolution — submit the player's selected continuation or an approved merge decision.

### Upload request (illustrative)

    {
      "schema_version": 1,
      "game_build": "0.0.0",
      "device_id": "opaque-installation-id",
      "parent_cloud_revision": "revision-or-null",
      "local_revision": 42,
      "operation_id": "unique-retry-stable-id",
      "content_requirements": [],
      "payload_hash": "sha256-hex",
      "payload": {}
    }

### Accepted response

    {
      "status": "accepted",
      "cloud_revision": "opaque-revision-id",
      "accepted_at": "2026-01-01T00:00:00Z"
    }

### Conflict response

    {
      "status": "conflict",
      "conflict_id": "opaque-conflict-id",
      "cloud_head_revision": "revision-b",
      "submitted_revision": "revision-a",
      "resolution_required": true
    }

The server must enforce account ownership, payload size limits, supported schema versions, build compatibility, revision ancestry, idempotency and rate limits. Store accepted revisions immutably. A resolution creates a new revision; it must not overwrite or erase either conflicting source revision.

Do not expose a generic endpoint that accepts arbitrary client-selected progression totals, paid currency balances or purchase claims.

## 6. Content catalogue and delivery API

### Proposed endpoints

- GET /v1/content/catalogue?platform={platform}&build={build} — list compatible packs and versions.
- GET /v1/content/packs/{pack_id}/manifest — retrieve the signed manifest.
- POST /v1/content/packs/{pack_id}/download-session — request a short-lived download session after compatibility and entitlement checks.
- GET against the returned immutable object/chunk URLs — transfer content from storage/CDN.

The catalogue is discovery metadata, not authority to install. The client verifies the manifest signature and all file hashes before activation. Download URLs must be short-lived and scoped to the requested immutable object. Never put permanent storage credentials in the game.

A manifest must identify pack ID/version, platform/architecture, base-game compatibility, save-schema range, dependencies, conflicts, compressed and installed sizes, chunk hashes, complete package hash, signature, localisation/accessibility metadata and entitlement reference where relevant.

Content delivery must be resumable and must not activate a partially downloaded pack. The content pipeline remains separate from executable code/plugin delivery.

## 7. Entitlements and purchase verification

### Proposed endpoints

- POST /v1/entitlements/verify — validate a platform purchase token/receipt through the platform's approved server-side verification process.
- GET /v1/players/me/entitlements — return the current entitlement view for the authenticated player.

The client may display a cached entitlement state while offline, but it must not mint or modify entitlements. The server must validate purchase evidence with the relevant platform and handle refunds, revocations and duplicate notifications idempotently.

No payment provider, store integration or paid pack is selected by this document. Platform policies, age requirements, refunds, taxes and regional availability require review before commerce is enabled.

## 8. Data model boundaries

Logical entities (physical schema is a later implementation decision):

- PlayerAccount: internal subject, account status and timestamps.
- PlayerProfile: public game profile settings, separate from credentials.
- DeviceInstallation: random installation ID, platform, app build, last-seen and revocation state.
- SaveSlot: owner, slot ID, current revision pointer and schema metadata.
- SaveRevision: immutable snapshot metadata, payload reference/hash, parent revision and creation time.
- SaveConflict: source revisions, conflict type, status and resolution revision.
- Entitlement: player subject, product ID, platform, verification status and source transaction reference.
- ContentPack: stable pack ID and release metadata.
- ContentRelease: immutable version, manifest, signature and compatibility range.
- SyncOperation: idempotency key, operation status and result reference.

Do not store raw facial images in these entities. If a future approved likeness feature exists, it must have a separate data model, consent record, retention schedule and deletion workflow.

## 9. Security, privacy and abuse controls

- Validate tokens and authorise every resource against the authenticated account subject.
- Enforce least-privilege service credentials and separate production/staging environments.
- Keep signing keys and platform verification secrets in managed secret storage, never source control.
- Rate-limit by account and endpoint; apply payload and download-session quotas.
- Validate all client data as untrusted.
- Protect against replay with idempotency keys and immutable transaction references.
- Avoid collecting precise location, contact lists, advertising IDs or hardware fingerprints for ordinary saves.
- Define data retention, export, deletion, backup expiry and incident response before launch.
- Collect diagnostics only under a clear, age-appropriate consent policy.
- Do not ship social/multiplayer endpoints until moderation, reporting, blocking, abuse response and server-authority controls are ready.

## 10. Operational requirements

Before a backend can be called production-ready, it needs:

- Separate development, staging and production environments.
- Database backup and tested restore procedure.
- Migration and rollback strategy.
- Service health checks and privacy-minimised metrics.
- Alerting for sync failures, elevated latency, failed entitlement verification and content delivery errors.
- Request correlation across client, API and storage.
- Key rotation and credential revocation procedures.
- Documented incident and defective-content rollback procedures.
- Cost limits and usage alerts before public launch.

## 11. Provider selection gate

Evaluate candidate providers against the same checklist:

1. Supported regions and data residency options.
2. Age-appropriate account and contract eligibility.
3. Authentication and account recovery.
4. Database transactions, backups, restore and export.
5. Object storage/CDN, signed URLs and resumable transfers.
6. Server-side functions and secret management.
7. Security certifications, breach process and retention.
8. Android/Windows client integration and SDK maintenance.
9. Pricing at realistic active-player, storage and bandwidth levels.
10. Exit path and data portability.

Do not create a provider account, connect repository credentials, enable billing or deploy player data until the provider and its terms have been reviewed and explicitly approved.

## 12. Implementation sequence and proof

1. Define C++/Blueprint-facing Unreal interfaces and mock-free offline behaviour.
2. Implement and test local save repository independently of the backend.
3. Build a small contract test suite for save API request/response validation.
4. Select an eligible backend provider and implement identity plus save endpoints.
5. Test two-device sync, conflict preservation, revocation and recovery.
6. Implement signed content catalogue and staged content installation.
7. Integrate platform entitlement verification only when commerce is approved.
8. Run load, security, privacy, backup-restore and failure-injection tests.

**Acceptance rule:** an interface definition or passing local contract test does not prove a deployed service works. Only tests against a running, approved environment count as backend integration evidence.
