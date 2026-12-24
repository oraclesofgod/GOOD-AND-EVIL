# GOD MODE — Master Architecture and Production Blueprint

Status: architecture baseline; implementation and acceptance are tracked separately.
Repository: oraclesofgod/GOOD-AND-EVIL
Working branch: audit/clean-production-source-register
Engine target: Godot 4.4.1, subject to the existing clean-rebuild validation and platform tests.
Production branch is not modified by this document.

## 1. Mission and non-negotiable rules

GOOD AND EVIL is a premium, mobile-first, cross-platform open-world life/story game. Android and PC are first delivery targets; iOS remains a first-class planned target. The world includes recognisable real-world places, culturally distinct locations, non-urban environments and fictional realities.

Quality rule: no feature is complete because code exists, a scene imports, a template instantiates, or a screenshot looks attractive. Completion requires functional integration, visual review, automated tests, performance evidence and device validation where applicable.

Never promote unlicensed or unreviewed assets, placeholder character meshes, blockout environments or experimental shaders into production.

## 2. Architecture principles

1. Modular monolith first: engines are clearly separated Godot modules with explicit APIs; avoid premature microservices or distributed runtime complexity.
2. Data-driven composition: templates, profiles, stable IDs and authored overrides compose locations, buildings, rooms, NPCs and vehicles.
3. One authoritative owner per domain: no duplicate systems independently owning the same state.
4. Event-driven integration: domain events communicate completed state changes; direct dependencies are explicit and narrow.
5. Deterministic simulation where practical: stable seeds and controlled world-time steps support reproducibility, saves and testing.
6. Offline-first: core story and local progression work without a network connection.
7. Platform adapters: Android, PC and later iOS share gameplay APIs; platform-specific capabilities sit behind adapters.
8. Stream by scope: regions, districts, interiors and asset bundles load according to proximity and memory budgets.
9. Secure updates: app updates and signed content packs remain distinct; no silent installation promise.
10. Evidence-led quality: every production promotion has provenance, review captures, tests and performance records.

## 3. Engine register and domain ownership

| Engine / system | Owns | Does not own |
|---|---|---|
| Core Runtime | Lifecycle, service registration, configuration, capability detection, event bus | Gameplay rules |
| World Orchestrator | World lifecycle, service coordination, simulation scheduling, region activation and cross-engine orchestration | Domain-specific clock, weather, NPC or gameplay rules |
| Time Engine | Authoritative world clock, calendar, day/night and seasonal progression, bounded offline catch-up | Weather state, event consequences or presentation |
| Location Engine | Region, biome, district graph, street/landscape composition, landmarks | Individual building internals |
| Architecture & Building Engine | Building archetypes, modular assembly, entrances, floors, access states | Player progression rules |
| Interior Engine | Floor plans, room graphs, room templates, furniture anchors, interior streaming and state | Exterior district layout |
| Character Engine | Player/NPC identity, profiles, appearance data, body foundations and equipment slots | Animation playback |
| Human Look Development | Skin, eyes, hair, fabric, lighting profiles and material approval pipeline | Character gameplay state |
| Animation Engine | Rig contracts, locomotion, transitions, facial animation, retargeting and animation state | Character identity/profile |
| NPC Intelligence Engine | Schedules, goals, needs, relationships, perception, memory policy and decision state | Rendering or mesh assets |
| Crowd & Traffic Simulation | Population density, pedestrian/vehicle agents, spawn/despawn and traffic flow | Individual NPC identity |
| Vehicle Engine | Vehicle definitions, components, handling, boarding, damage/repair interfaces | Road graph authoring |
| Interaction Engine | Targeting, prompts, interaction contracts, context actions | Mission progression |
| Gameplay Engine | Missions, objectives, inventory, skills, economy, property progression and rewards | Save file mechanics |
| Narrative Engine | Dialogue, story flags, branching encounters, cutscene orchestration | NPC locomotion |
| Environment Engine | Weather states, lighting/sky response, storms, visibility, wetness and environmental state | Authoritative world clock or NPC decisions |
| Event Engine | Typed event lifecycle, scheduling, triggers, ordering, consequences and history | Owning clock, weather, character AI or gameplay state |
| Audio Engine | Emitters, ambience, surface footsteps, room acoustics, mix states and spatial audio | World-time authority |
| Presentation Engine | Camera, HUD presentation, effects, accessibility presentation and visual settings | Domain state ownership |
| Persistence Engine | Versioned saves, migrations, atomic writes, recovery and profile slots | Deciding gameplay outcomes |
| Content & Update Engine | Signed content manifests, pack lifecycle, app-update orchestration and integrity | OS-level silent installation |
| Online & Multiplayer Engine | Identity adapter, sessions, replication, authority, matchmaking contracts and reconnect | Offline story simulation authority |
| Platform & Input Engine | Touch, keyboard/mouse, gamepad, Android/iOS/PC adapters and capability tiers | Gameplay action semantics |
| Diagnostics & Quality Engine | Logs, telemetry opt-in, automated tests, visual/performance captures and acceptance evidence | Production gameplay |

## 4. Shared foundation services

Implement shared services before domain engines grow:
- Stable ID and registry conventions.
- Typed event bus with documented event names and payload schemas.
- Resource/asset registry with provenance and licence metadata.
- Configuration and platform capability service.
- Input intent/action mapping service.
- Interaction target registry.
- Scene/region/interior streaming coordinator.
- Save slot, schema migration and recovery service.
- Audio routing and environment profile interface.
- Diagnostics, structured logging and performance markers.
- Test fixtures and deterministic seed/time controls.

Avoid a global singleton for every subsystem. Autoload only genuinely application-wide services; inject or explicitly pass narrower dependencies.

## 5. High-level dependency graph

Core Runtime and Diagnostics underpin all domains.

- Platform & Input -> Core Runtime; emits platform-independent action intents.
- World -> Core Runtime, Persistence; publishes time/weather/world-state events.
- Location -> Core Runtime, Asset Registry, Streaming; consumes location profiles and world state.
- Building -> Location, Asset Registry, Interaction; publishes building access and entry events.
- Interior -> Building, Streaming, Asset Registry, Interaction, Persistence.
- Character -> Asset Registry, Persistence; provides identity/profile data to Animation and NPC Intelligence.
- Animation -> Character rig contract, Presentation; consumes movement/action state.
- NPC Intelligence -> Character, World, Location, Interaction, Gameplay; publishes intent/action requests, not direct visual transforms.
- Crowd & Traffic -> NPC Intelligence, Location, Vehicle, Streaming.
- Vehicle -> Asset Registry, Input, Interaction, Physics; consumes road/traffic interfaces.
- Gameplay -> Interaction, Character, World, Narrative, Persistence; owns progression outcomes.
- Narrative -> Gameplay, Character, Audio, Presentation.
- Audio -> World, Location, Interior, Vehicle, Character, Presentation.
- Presentation -> all read-only presentation interfaces; must not become a hidden state authority.
- Content & Update -> Platform, Core Runtime, signed manifest verifier and Persistence compatibility checks.
- Online -> explicit adapters for identity/session/replication; offline gameplay must not depend on it.

Circular dependencies are prohibited. Where two domains need to communicate, use a narrow interface or event contract.

## 6. Canonical data contracts

All persistent/domain objects should have:
- Stable string ID (not array index or display name).
- Schema version where persisted.
- Template/archetype ID where applicable.
- Data profile plus authored overrides.
- Asset references by stable logical ID, not hard-coded machine paths.
- Provenance/licence record for external source assets.
- Validation function and deterministic test fixture.

Core contracts to define in code:
- WorldProfile, WorldClockState, WeatherState.
- RegionProfile, LocationProfile, DistrictDefinition, RoadGraph.
- BuildingDefinition, BuildingAccessState, FloorPlan, RoomDefinition.
- RoomTemplate, RoomLayoutVariant, FurnitureAnchor, FurnishingDefinition.
- CharacterIdentity, CharacterAppearanceProfile, CharacterFoundation, RigContract.
- NPCArchetype, NPCSchedule, NPCGoal, RelationshipRecord, NPCMemoryPolicy.
- VehicleDefinition, VehicleComponentSet, VehicleHandlingProfile.
- MissionDefinition, ObjectiveState, InventoryState, SkillProgress, EconomyTransaction.
- AudioEnvironmentProfile, LightingProfile, PerformanceTier.
- SaveEnvelope, ContentManifest, AppReleaseManifest.

Use typed GDScript resources/classes for stable contracts where useful; use dictionaries only at flexible authoring boundaries with strict validation.

## 7. Template and variation architecture

The same authoring pattern should serve:
- Character archetype + identity seed + appearance overrides.
- District template + location profile + deterministic layout seed + authored landmarks.
- Building archetype + façade kit + floor plan + material/style profile.
- Room function + layout variant + style profile + furnishing anchors + object overrides.
- Vehicle class + authored model + component configuration + handling profile.
- Audio/lighting profile + time/weather/environment state.

Variation must preserve structural validity, walkable clearances, gameplay affordances and location identity. Procedural generation is controlled and reproducible; hero locations, mission spaces and important vistas remain authored.

## 8. Art and technical pipeline

Required production areas under new-game/art:
- characters/source, workbench, candidates, approved
- materials/skin, eyes, hair, fabric each with experiments and approved
- world/source, kits/architecture, kits/streets, kits/landscape, buildings
- world/interiors/rooms and world/interiors/furniture
- world/locations and world/landmarks
- vehicles/source, candidates, approved
- audio/source, candidates, approved
- lookdev/scenes, profiles, captures, reports
- provenance/licences and asset manifests

Do not move or duplicate existing assets blindly. Audit current assets and preserve provenance. The new directory contract is the target for newly authored production assets; migration is incremental and tracked.

Required review stages: isolated asset inspection, neutral look development, in-context scene review, animation/interaction validation, Android/PC performance review, production promotion.

## 9. Delivery sequence

### Milestone A — Master architecture baseline
- Engine register and ownership.
- Dependency graph and no-cycle rule.
- Data contracts and ID/schema conventions.
- Asset pipeline and folder contract.
- Test/acceptance framework.
- Existing system inventory and gap matrix.

### Milestone B — Core runtime foundations
- Typed event bus and service boundaries.
- Stable IDs and resource registry.
- Platform capabilities and input intents.
- Diagnostics and deterministic test controls.
- Save envelope/schema migration contract.
- Streaming coordinator interface.

### Milestone C — First integrated world slice
- One representative street block with authored curved road/junction.
- One complete building exterior and enterable interior.
- Seven room functions with multiple authored variants and furniture-slot substitution.
- One inspectable scooter asset and in-world drivable integration.
- One approved player character candidate and one distinct NPC candidate.
- One NPC routine and a complete mission.
- Day/night lighting and basic weather state.
- Surface/room-aware audio.
- Save, quit, resume and persistent unlock/object state.

### Milestone D — Expansion and simulation
- More districts and location profiles including Nigerian, international and fictional settings.
- More building/room/vehicle families.
- Crowd and traffic scaling.
- Richer NPC memory/relationships and world events.
- Advanced weather, environmental simulation and story systems.

### Milestone E — Online and release maturity
- Multiplayer session and authority design.
- Signed content packs and app update deployment.
- Android, PC and iOS release pipelines.
- Real-device performance and reliability validation.

## 10. Acceptance and evidence gates

Every engine milestone must provide:
1. Code and documented public API.
2. Unit tests for domain rules and invalid input.
3. Integration test with at least one dependent engine.
4. Deterministic reproduction fixture where applicable.
5. Visual or interaction capture where the domain is visible.
6. Performance measurements on target platforms where relevant.
7. Known limitations and explicit not-yet-done list.

A green CI run proves only the checks it ran. It does not prove artistic approval, device performance, store readiness or end-to-end gameplay.

## 11. Existing foundation audit — known starting point

The staging project already contains partial foundations including:
- Godot 4.4 project with Forward+ desktop and Mobile renderer setting.
- Core autoloads for platform runtime, content/app updates, session, save and input intent.
- Main menu/startup routing and a vertical-slice player/HUD.
- Local save service with atomic-write/recovery work and regression tests.
- Character appearance/profile data and 12 NPC archetype templates.
- Seven district composition templates.
- World map overlay and one simple mission objective.
- Android native updater bridge and coordinator, with release signing/manifest configuration still outstanding.

These are partial foundations, not complete engines. The player visual is still a development capsule; production-quality male/female character assets, populated NPCs, finished city kits, enterable interiors, production vehicles, full mission, audio simulation and device acceptance remain outstanding. Re-audit source before implementation; do not infer completion from this list.

## 12. Immediate next execution tasks

1. Inventory all existing new-game scripts, scenes, autoloads, tests and workflows against the engine register.
2. Produce an implementation gap matrix with file paths and current evidence.
3. Define and implement the smallest shared contracts first: stable IDs, domain event names/payloads, platform capability interface and save envelope migration strategy.
4. Add automated architecture checks for forbidden dependency directions and duplicate ownership.
5. Run clean Godot import and existing tests; fix regressions before adding new engine features.
6. Select one vertical-slice dependency chain and implement it end-to-end rather than creating empty engine shells.

## 13. Operating mode

GOD MODE combines Forge execution, Apex creative ambition and engineering discipline. Continue through authorised tasks without unnecessary approval pauses. Report verified commits, tests, screenshots and blockers honestly. Never claim background work, physical-device validation or production completion without evidence.
