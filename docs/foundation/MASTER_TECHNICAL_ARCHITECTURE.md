# GOOD AND EVIL — Master Technical Architecture

**Version:** 1.0  
**Status:** Proposed architecture; engine migration gated by proof  
**Target platforms:** Android and Windows PC first; iOS later.

---

## 1. Architecture goals

- Deliver one coherent game across Android and PC.
- Support offline-first single-player story mode.
- Preserve progress locally and synchronise it across devices when online.
- Simulate a living world without rendering every entity continuously.
- Support multiple physical regions and authored realities.
- Prepare multiplayer foundations without exposing unverified multiplayer.
- Stream optional content packs safely.
- Deliver in-engine cinematics and event reconstructions.
- Scale fidelity and simulation cost to device capability.
- Keep production source, assets, licences, builds and test evidence traceable.

## 2. Engine decision and boundary

**Selected target:** Unreal Engine 5 is the production target, subject to the technical proof in [Engine Decision Record](ENGINE_DECISION_RECORD.md).

The current repository contains a Godot 4.4 clean project on the visual-foundation-reset line. That project is preserved as a recovery/reference baseline. It must not be deleted or overwritten as part of planning. Migration begins only after the Unreal proof passes and a migration plan identifies reusable assets, systems and data.

Unreal is the runtime engine, not the whole service architecture. Online services, account identity, cloud saves, commerce and downloadable-content delivery may use separate backend services. Their provider and operating costs must be selected deliberately.

## 3. Logical engine families

These are modular domains with clear interfaces, not a requirement to create dozens of separate executables or microservices.

### 3.1 World systems
- **Time Engine:** world clock, calendars, time scale, offline elapsed-time policy.
- **World Engine:** region registry, world state, streaming boundaries and environmental rules.
- **Reality Engine:** reality profiles, transitions, local physics/time/audio rules and narrative access conditions.
- **Environment Engine:** weather, lighting, day/night and environmental state.
- **Event Engine:** event creation, validation, history and consequence records.

### 3.2 Population and behaviour
- **Character Engine:** player and NPC identity/state.
- **Behaviour Engine:** goals, schedules, needs, decisions and bounded autonomy.
- **Population Simulation:** near, regional and distant simulation levels.
- **Interaction Engine:** context-sensitive interactions, objects, seating, traversal and dialogue triggers.
- **Animation & Expression:** locomotion, reactions, facial performance and animation state.

### 3.3 Player and progression
- **Player Identity Engine:** appearance, outfit, equipment and optional likeness metadata (not raw facial image storage).
- **Story Engine:** chapters, missions, branching conditions and narrative state.
- **Progression Engine:** skills, milestones, relationships and unlock conditions.
- **Inventory & Property:** items, storage, ownership and persistence.
- **Economy & Commerce:** in-game economy separated from platform purchases and entitlements.

### 3.4 Online and persistence
- **Local Save Service:** durable local save slots, snapshots, schema versioning and recovery.
- **Cloud Sync Service:** authenticated upload/download, conflict detection and restore.
- **Multiplayer Authority:** server-authoritative state, validation, matchmaking and session lifecycle.
- **Entitlement Service:** server-validated ownership of purchased content.
- **Content Delivery Manager:** manifest, download, integrity, install, update and rollback.
- **Telemetry & Diagnostics:** privacy-minimised crash/performance signals and opt-in diagnostics.

### 3.5 Presentation and delivery
- **Visual/Rendering Pipeline:** materials, lighting, animation, level of detail and platform scalability.
- **Audio Engine:** spatial audio, dialogue, ambience, music and accessibility controls.
- **Dialogue & Narrative Presentation:** subtitles, voice, branching presentation.
- **Cinematic Engine:** authored sequences, camera direction and event reconstruction.
- **Platform Input & UI:** touch, keyboard/mouse, controller, safe areas and UI scaling.
- **Update & Compatibility:** version checks, patching, content dependencies and migration.

## 4. Engine coordination and contracts

A lightweight Engine Coordination Layer owns shared event contracts and lifecycle ordering. Modules communicate through typed interfaces and versioned messages, not direct untracked references.

Examples:
- `WorldTimeAdvanced`
- `NpcScheduleChanged`
- `WorldEventRecorded`
- `PlayerStateChanged`
- `StoryMilestoneCommitted`
- `ContentPackInstalled`
- `SaveSnapshotCreated`
- `CloudSyncConflictDetected`
- `RealityTransitionRequested`

Every event that can affect persistent progression must have a stable identifier, timestamp or world-time coordinate, source, schema version and validation status. Event replay must be deterministic where practical; nondeterministic systems must store enough authoritative outcome data to prevent contradictory reconstructions.

## 5. Simulation model

### 5.1 Multi-fidelity simulation

- **Near field:** fully active agents with navigation, animation, interaction and perception.
- **Regional field:** simplified state machines, schedules, travel estimates and bounded interactions.
- **Distant field:** scheduled state transitions and aggregate updates.
- **Inactive/offline field:** bounded catch-up using elapsed time, last known state and event rules.

Only simulation that affects the player's world, persistent assets, important relationships or story should be advanced while inactive. Avoid simulating every second of every NPC life.

### 5.2 Offline time

Offline simulation must be bounded by explicit rules:
- Maximum catch-up duration.
- Which NPC schedules advance.
- Which resources or businesses advance.
- Which events can occur without player presence.
- Which events are prohibited without active gameplay.
- How conflicting or impossible state transitions are resolved.

The client clock is not trusted for multiplayer, purchases or security-sensitive decisions. Single-player offline time may use local clock plus monotonic/session safeguards, with clear limits on clock manipulation.

### 5.3 Event history and cinematic reconstruction

The Event Engine records validated outcomes and relevant context. The Cinematic Engine receives an event package containing actors, locations, actions, timing, camera constraints and known unknowns. It must never fabricate details as if they were observed facts. Where the record is incomplete, present a stylised summary rather than a false literal reconstruction.

## 6. Save and cross-device synchronisation

### 6.1 Local-first save
- Save story progress locally so the installed story works offline.
- Use versioned, validated save schemas.
- Write atomically and retain recoverable snapshots.
- Keep critical progression separate from caches and downloaded assets.
- Provide a visible save indicator and clear error recovery.

### 6.2 Cloud synchronisation
When online and authenticated:
1. Device submits a signed-in account's save revision and local change set.
2. Service validates schema, account ownership and revision.
3. Service compares known revisions and detects divergence.
4. Compatible changes are merged by domain-specific rules.
5. Irreconcilable conflicts preserve both recoverable snapshots and ask the player to choose or use a safe resolution.
6. Device B retrieves the latest confirmed cloud revision.

A device cannot receive unsynchronised progress from another device while that source device remains offline. UI must state the last successful sync time.

### 6.3 Conflict policy
Do not blindly apply “last write wins” to branching story state, purchases, inventory or irreversible decisions. Use domain-specific merge rules. Entitlements are server-authoritative; local cache is not proof of purchase.

## 7. Downloadable content architecture

Each content pack has a signed/versioned manifest containing:
- Pack ID and semantic version.
- Platform and engine compatibility.
- Dependencies and conflicts.
- Download size and installed size.
- Content hash/signature.
- Localisation and accessibility data.
- Entitlement/pricing reference where applicable.
- Save-schema compatibility.
- Minimum base-game version.

Download pipeline: discover → explain size/requirements → check storage and entitlement → download resumably → verify integrity → stage install → activate atomically → retain rollback metadata. A failed update must not corrupt the base game or existing saves.

Content packs are data/assets and authored game content, not arbitrary executable code. Code plugins and platform binaries require separate security and release review.

## 8. Multiplayer architecture

Multiplayer is designed as a future online service, not peer-to-peer authority. Server authority owns competitive outcomes, inventory transactions, progression unlocks and shared-world state.

Foundations:
- Account/session identity separated from local player profile.
- Server-side validation for critical actions.
- Versioned network messages.
- Reconnect and session recovery.
- Matchmaking based on appropriate progression/skill dimensions.
- Anti-cheat threat model.
- Moderation, blocking and reporting before social features ship.
- Privacy-minimised telemetry.
- Load, latency and abuse testing.

Access is gated by combined story progress, skills and character development. The initial single-player release must not expose inactive or fake multiplayer UI.

## 9. Cinematic & Visual Explanation System

The default implementation is in-engine:
- Sequencer-authored story cinematics.
- Runtime camera/animation direction.
- Dialogue and audio integration.
- Event-history reconstruction.
- Reality transitions.
- Platform-specific quality presets.

Prerecorded video may be bundled for scenes where engine rendering is impractical. AI video generation may assist approved offline content production but is not required at runtime. Generated content must pass narrative, rights, continuity and technical review.

## 10. Facial likeness and privacy architecture

The paid face-likeness feature is optional and isolated behind a service boundary. It must not be required for account access or gameplay.

Technical/privacy requirements:
- Prefer local processing where quality and device capability permit.
- If remote processing is necessary, obtain explicit informed consent and explain the processor, retention, purpose and deletion policy.
- Minimise raw-image retention; delete source captures after processing unless a clearly justified, separately consented workflow requires retention.
- Do not use images for model training or unrelated analytics without separate valid permission.
- Provide replacement/deletion and support data export where applicable.
- Apply age-appropriate safeguards and guardian/consent requirements where required.
- No face recognition, identity verification or surveillance use.
- Conduct privacy, security and legal review before implementation or release.

Privacy safeguards apply to all players regardless of purchase status.

## 11. Android and PC platform strategy

### 11.1 Shared foundation
Shared game rules, content identifiers, progression, narrative state and save schema. Platform-specific adapters handle input, UI, graphics, storage, networking and platform commerce.

### 11.2 Android
- Touch-first controls and adaptive UI.
- Device capability detection and scalable presets.
- Thermal, memory, storage and battery-aware budgets.
- Background/foreground lifecycle and interrupted-download recovery.
- Android packaging, signing, install/update and store policy compliance.
- Physical-device test matrix; emulator tests supplement but do not replace devices.

### 11.3 PC
- Keyboard/mouse and controller.
- Configurable resolution, aspect ratio, graphics quality and input.
- Scalable rendering and streaming.
- Graceful handling of varied GPU/driver/memory configurations.
- Installer/update/uninstall and save-path validation.
- PC minimum/recommended requirements based on measured performance.

### 11.4 Performance profiles
Use scalable quality tiers rather than a single visual setting. The exact device matrix and numeric frame-time/memory targets are defined and updated in the Production & Quality Standard after benchmark captures. Do not publish unsupported minimum specifications.

## 12. Build and development infrastructure

The production workflow must minimise manual work on the user's personal PC.

Required infrastructure:
- GitHub as source control and review record.
- Remote build workers or a managed build machine with the licensed Unreal Engine toolchain.
- Pinned Unreal version, Android SDK/NDK/JDK and build dependencies.
- Automated asset validation, project validation, packaging and smoke tests.
- Protected signing credentials and release provenance.
- Build artifacts with checksums and version metadata.
- Automated PC and Android packaging; physical-device testing remains a distinct evidence requirement.
- Reproducible build instructions and recovery procedure.

**Access constraint:** having GitHub integration does not itself provide the Unreal Editor, licensed Marketplace/Fab assets, Android signing keys, GPU build capacity or physical test devices. Before implementation depends on a capability, verify the actual connected tool, credential, licence and build environment. Never claim an engine build or device test succeeded unless its output is available.

## 13. Security and data boundaries

- Treat the client as untrusted for online state and purchases.
- Keep secrets out of source control and client packages.
- Validate all server inputs.
- Encrypt transport and protect account sessions.
- Minimise personal data and diagnostic collection.
- Separate account identity, game profile, save data and commerce entitlements.
- Maintain backup, deletion and incident-response procedures.
- Review third-party SDKs and asset licences.

## 14. Observability and reliability

Capture privacy-minimised crash reports, performance counters, download failures, save/sync outcomes and service health. Diagnostics must identify build, platform, device class and content version. Players need understandable error messages and safe recovery actions.

## 15. Migration and implementation order

1. Inventory and preserve current repository, branches, assets, signing identity and working builds.
2. Establish remote Unreal toolchain access and licence/resource availability.
3. Build a minimal Unreal proof project with one representative character, environment, input and packaging path.
4. Package and test on Android and PC; record performance, stability and workflow friction.
5. Decide migration scope based on measured results.
6. Establish modular core contracts and save format.
7. Deliver a polished vertical slice.
8. Add offline simulation, cloud save, content delivery and cinematics in tested increments.
9. Introduce multiplayer only after single-player persistence and security foundations are stable.

## 16. Architecture acceptance

No module is accepted solely because a class, blueprint or service exists. It must have:
- Defined responsibility and contract.
- Data ownership and persistence rules.
- Error and recovery behaviour.
- Performance budget.
- Tests and evidence.
- Security/privacy/licence review where applicable.
- A documented integration point.

This architecture is ambitious by design but modular in delivery. We will not build every subsystem at once.
