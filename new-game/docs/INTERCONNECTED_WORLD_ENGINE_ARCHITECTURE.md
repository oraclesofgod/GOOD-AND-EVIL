# GOOD & EVIL — Interconnected World Engine Architecture

**Status:** Architectural decision established; implementation and integration are staged behind contract tests.
**Date:** 2026-12-22
**Destination:** Clean Godot project under `new-game/`
**Authority:** This document records the product architecture. It does not claim that every engine described below is implemented.

## 1. Foundational principle

GOOD & EVIL is to be a reusable, systemic world, not a collection of thousands of separately scripted people, animals, weather reactions and events.

Build domain engines that own reusable rules and expose stable contracts. Populate them with authored assets, profiles, templates, configuration and data. A new person, goat, weather pattern, occupation or world event should reuse the relevant engine capabilities instead of reimplementing the underlying system.

**Engines are distinct modules, not one giant manager.** They coordinate through versioned data contracts, typed commands and published domain events. Avoid circular dependencies and hidden direct state mutation.

## 2. Engine map and ownership

### 2.1 World Orchestrator
Coordinates world lifecycle, service availability, simulation ticks, loading/unloading regions and cross-engine scheduling. It does not own the domain rules of the engines it coordinates.

### 2.2 Entity Engine — foundation for living entities
Owns the common living-entity identity and lifecycle model:
- stable entity ID, entity/species type and profile reference;
- life stage, age progression and lifecycle state;
- needs, capabilities, traits, health/status abstractions and relationships;
- location, ownership/household affiliation and persistence identity;
- common spawn/despawn and lifecycle contracts.

Humans, human NPCs, goats and other animals are entity specialisations. A goat is created from a species definition, compatible asset set and behaviour profile; it is not a one-off hand-coded creature. Non-living props and vehicles may later use a separate general World Object contract rather than being incorrectly forced into the living-entity model.

### 2.3 Character Engine — human specialisation
Builds on Entity for human characters:
- independently authored male and female base mesh/rig families;
- face, body, skin, hair, clothing, footwear and accessory compatibility;
- appearance profiles, customization, identity persistence and preset generation;
- animation, locomotion presentation, posture and expression interfaces;
- supported life-stage presentation and parent/offspring appearance inheritance rules.

Male and female foundations must not be produced by merely toggling one model or duplicating the legacy Rebel character. Shared tools and interfaces are welcome; the authored foundations, asset compatibility and deformation must be independently validated. A common rig is allowed only after measured compatibility tests.

### 2.4 Behaviour and NPC Engine
Provides decision-making and schedules to entities:
- needs-driven and context-aware decisions;
- occupation, role, routine, destination and activity profiles;
- personality, social relationships, dialogue and interaction choices;
- perception, threat/comfort/weather responses and group behaviour;
- simulation fidelity tiers for nearby, regional and distant populations.

NPC is a behavioural role, not a separate species or duplicate character foundation. A human NPC is an Entity using Character capabilities and NPC behaviour. Animal behaviour can use species-specific decision profiles without inheriting human character presentation.

### 2.5 Time Engine
Owns authoritative world time:
- accelerated/in-game clock and calendar;
- day/night, sunrise/sunset and seasonal progression;
- configurable simulation rate, with the proposed default of 4 real-world hours per 24-hour game day (one game hour per 10 real minutes), pending playtest acceptance;
- controlled offline progression with bounded catch-up and explicit pause/foreground policies;
- deterministic time queries and scheduled time boundaries.

The proposed rate is a tuning default, not a hard-coded assumption. Store it in versioned world configuration and expose deterministic test controls. Story sequences may request scoped time-scale overrides, but must restore the world rate safely.

### 2.6 Event Engine
Owns event lifecycle and coordination:
- typed event definitions, conditions, triggers, priority and duration;
- event publication, subscription, ordering and deduplication;
- consequences, cancellation, cooldowns and persistence policy;
- deterministic event history where required for saves and replay.

The Event Engine announces and coordinates occurrences. It does not become the owner of weather, character AI or clock state.

### 2.7 Environment Engine
Owns environmental state and presentation:
- weather states and transitions, rain intensity, wind, cloud cover and storms;
- lighting/sky response, visibility, wetness and environmental audio cues;
- thunder/lightning conditions and presentation;
- environmental effects exposed through stable world-state contracts.

### 2.8 Population and Reproduction Engine
Owns population-level rules:
- households, family links, parentage and generational identity;
- configurable reproduction eligibility, probability, timing and population limits;
- birth/new-entity lifecycle, inherited traits and appearance-profile generation;
- age progression, migration, population balancing and persistence;
- simulation budgets and safe handling of unloaded/distant populations.

Birth and family simulation are in-world game systems. They must be configurable, age/lifecycle-aware, privacy-safe and consistent with the game's content rating. Do not create unbounded population growth.

### 2.9 World, Spawn and Location Engine
Owns world regions, spawn points, placement constraints, density budgets, region activation and location-specific population templates. It requests entities from the relevant engines rather than constructing bespoke people or animals itself.

## 3. Cross-engine examples

### Time, weather and human response
1. Time Engine advances the world clock and publishes a time-boundary event.
2. Environment Engine updates sky, lighting and environmental state from the authoritative clock and its weather simulation.
3. Event Engine coordinates a rain/storm occurrence with intensity, location, duration and lifecycle.
4. Behaviour Engine evaluates each relevant entity's capabilities, current activity, shelter access and available equipment.
5. Character/Animation and Species presentation systems enact appropriate responses (for example, opening an umbrella, seeking shelter or changing gait).
6. Audio and world presentation respond to rain, thunder, lightning and surface conditions.
5. Character presentation activates an umbrella only for a compatible equipped character; other entities may seek shelter or continue according to their profile and context.
6. Movement/activity systems apply appropriate pace and route changes.
7. Thunder and lightning are coordinated from storm conditions; they are not guaranteed for every rain event.
8. When the weather state changes, affected systems transition back through the same contracts.

### Reusable animal population
1. World/Spawn requests an animal of a selected species for a region.
2. Entity Engine creates a stable identity from the species and entity definitions.
3. Species assets and appearance profile resolve through the asset catalogue.
4. Species behaviour supplies movement, needs and context reactions.
5. Population Engine tracks lifecycle, household/herd links and persistence.

### Families and new generations
1. Population rules evaluate eligible in-world entities and simulation conditions.
2. A reproduction event is validated against configured limits and lifecycle rules.
3. Entity Engine creates a new identity and lifecycle record.
4. Character Engine derives a supported appearance profile from approved inheritance rules and available assets.
5. Time Engine advances the new entity's life stage; Behaviour Engine supplies age-appropriate routines as capabilities become available.
6. Save/persistence records relationships and state so the population remains coherent after reload.

## 4. Shared contracts and engineering rules

- Stable IDs and versioned resource/data schemas; no identity derived from frame time.
- Typed event envelopes with event ID, schema version, world timestamp, source entity/system, region, payload and correlation ID where needed.
- Explicit ownership: each engine is authoritative for its own state.
- Deterministic seeds for reproducible generation, tests and save restoration.
- Bounded simulation work, population caps, region LOD and offline catch-up limits.
- Asset manifests declare species/rig/body-family compatibility, licence, scale, materials, animations and platform variants.
- Save migrations are explicit; events are not replayed accidentally after loading.
- Missing assets or unsupported combinations fail visibly and safely; no silent substitution with placeholder content.
- Cross-engine integration tests verify cause and effect, not merely that each module loads.
- Profile/template data is not proof of finished 3D content; visual and runtime acceptance remain separate gates.

## 5. Implementation sequence

1. **Contract foundation:** entity IDs, world-state snapshots, typed event envelope, deterministic clock and save/persistence boundaries.
2. **Entity + Character:** living-entity lifecycle; distinct male/female human foundations; appearance and rig compatibility contracts.
3. **Behaviour/NPC:** needs, schedules, role profiles, perception and context response; human NPCs consume Character assets.
4. **Time + Event + Environment:** clock boundaries, weather state machine, event scheduling and lighting/weather presentation.
5. **World/Spawn + Population:** region placement, density budgets, animal species profiles, households and lifecycle simulation.
6. **Reproduction + generational systems:** bounded family/offspring lifecycle, inherited profiles, age progression and persistence.
7. **Content expansion:** add species, occupations, outfits, weather patterns, events, districts and activities through templates and reviewed assets.

Each phase requires unit/contract tests, integration tests, profiling and Godot runtime captures before promotion. Implement in coherent batches; do not expand content counts to hide missing engine capabilities.

## 6. Current exclusions and acceptance boundary

- The legacy Rebel character is not the source mesh or design foundation for the new Character Engine.
- The existing Ara single-protagonist look-development workflow is an isolated experiment only. Its output cannot satisfy the male/female engine requirement and must not be promoted as the new foundation.
- Existing NPC appearance-profile generation is useful data groundwork, not a complete NPC/Entity Engine.
- Existing world clock, event, NPC and environment modules must be inventoried and compared before reuse; names or partial scripts do not prove complete engine behaviour.
- No engine in this document is marked complete merely because its architecture is specified.
- Production integration remains gated by source comparison, implementation contracts, tests and user acceptance.


## Runtime implementation addendum (2026-12-23)
- `EnvironmentState` autoload consumes `TimeEngine.phase_changed` and exposes validated weather/day-phase state plus presentation-facing lighting, visibility and wetness values.
- `WorldEvents` autoload schedules bounded world events against the authoritative Time Engine and applies validated `weather.change` events through Environment.
- Event lifecycle is deterministic by scheduled world-time then stable event ID; duplicate IDs, past times, invalid weather and invalid intensity are rejected.
- This implementation does not yet render weather, alter actual scene lights, play weather audio, drive NPC shelter/umbrella actions, persist the event queue or simulate seasons.


## NPC execution and environment context implementation addendum (2026-12-23)
- `NPCGoalExecutor` consumes semantic goals from `NPCLifeRuntime`, resolves the nearest compatible `NPCActionTarget`, assigns its world position to the actor's `NavigationAgent3D`, and follows a valid navigation path using the NPC `CharacterBody3D`.
- At arrival, the target receives the semantic action request and returns bounded need effects; the life runtime validates and applies them before reevaluating the NPC's goals.
- `NPCEnvironmentReactionRuntime` maps `EnvironmentState` weather/day-phase data into context tags. Profiles can express required-all and any-of context gates, enabling a shelter goal when either rain or storm is present.
- This is a reusable execution path, not proof of completed daily routines. A baked navigation region, authored world targets, animation blending, shelter/umbrella interactions, and rendered weather effects remain required for full in-world acceptance.

## NPC locomotion-to-animation bridge addendum (2026-12-23)
- Added `NPCAnimationBridge` to the shared NPC actor. It subscribes to `NPCGoalExecutor.locomotion_state_changed` and maps movement/stationary states to authored `Walk`/`Idle` clips when those clips exist in an AnimationPlayer, or to matching states in an AnimationTree state machine.
- The bridge is intentionally asset-aware: absent AnimationTree/AnimationPlayer resources or absent named clips do not trigger invented placeholder animation. The current shared dialogue actor has no approved production visual rig/animation graph, so this is a connection contract; visible animation acceptance still requires authored character assets and in-engine visual review.
- A dedicated regression test checks Idle/Walk dispatch against a test AnimationPlayer. The navigation test's typed-profile setup was corrected and the subsequent full clean validation passed (run `51204335982`).

## NPC movement, animation and identity integration — verified 2026-12-23
- Fixed a goal-notification defect: the life runtime previously re-emitted the same semantic goal on every clock tick, causing the executor to reset its navigation target/path before arrival. It now emits only when the goal/action identity changes, including an explicit empty goal when a goal is cancelled.
- `NPCGoalExecutor` now completes the NavigationAgent3D path/action integration test with stable goals; action targets apply validated need effects back to the life runtime.
- `NPCAnimationBridge` consumes executor locomotion state and selects authored Idle/Walk states from AnimationPlayer or AnimationTree when those resources and states exist.
- `NPCLifeRuntime` binds the shared Entity Engine ID into `NPCDialogueActor.npc_id`, preventing split identity between dialogue and entity registration.
- Clean validation run `51204335982` passed all configured steps on staging commit `b083a1d4ec921509591cfce1a6f7a21b5e09035c`, including clean import, Time/Event/Environment, Entity Registry, NPC needs/life/navigation/animation/weather context, Species and independent Character foundation contracts, live animal registration, updater, appearance/assembly, save/resume, missions, input/player/camera/controls, recovered asset imports, content/runtime security, main-scene startup, district geometry and diagnostic capture/upload.
- CI validation is not visual or device acceptance. The legacy hero and district remain review-only candidates; actual approved male/female meshes/rigs, animation graph, weather visuals/audio, animal art/behaviour, population/reproduction, and production Android update acceptance remain open.

## Persisted world-clock integration addendum (2026-12-23)
- `TimeEngine` now restores a timestamped world-clock snapshot from `SaveService` on startup and saves on application pause/close.
- Offline catch-up is bounded by both the configured four-real-hour ceiling and one in-game day at the active rate; backward system-clock movement produces no catch-up.
- SaveService validates the clock snapshot and includes a clock-only save in its atomic recovery model. Deterministic snapshot restoration is covered by the Time Engine and local-save tests.
- Clean validation run `51205052995` passed all configured checks on staging head `aa3f655ba1a1774259502e939f765e508365bc29`. This validates code/contract behaviour only; real Android pause/resume, unexpected process termination and population/NPC offline reconciliation remain separate acceptance work.

## Population and reproduction runtime foundation — verified 2026-12-23
- Added `PopulationProfile` for versioned human/animal demographic policy: species/entity kind, life-stage thresholds, reproductive age window, reproduction mode, gestation, cooldown, regional population cap and daily birth cap.
- Added `PopulationService` autoload. It validates members against EntityIdentity, EntityDefinition and EntityRegistryService; advances age/cooldowns from authoritative TimeEngine deltas; emits life-stage transitions; and removes members when their entity unregisters.
- Reproduction requests validate parent species/profile/region, age, sex compatibility for sexual reproduction, cooldown, daily birth budget, pending-birth capacity and regional population cap. Gestation emits a one-shot `offspring_ready` spawn request with stable parent IDs and deterministic inherited traits. A World/Spawn consumer must create and register the actual child actor through `complete_birth`.
- `NPCLifeRuntime` and `SpeciesLifeRuntime` now accept optional population profile/region/age/sex/household/trait configuration and register/unregister configured members. No default population profile is assigned to unapproved placeholder actors.
- Clean validation run `51205913094` passed all configured steps on staging commit `6d35630c002e4932f84759c1ae9dcb69d1ac74d4`, including the bounded population/reproduction regression, NPC navigation/animation/weather context, Time/Event/Environment, entity/species/character contracts, updater/save/mission/input/control, recovered asset import, content integrity/runtime and district diagnostics.
- Remaining: population snapshot persistence/migrations, World/Spawn consumer and actual offspring scene creation, species-specific authored reproduction/feeding/locomotion, household/relationship/social simulation, population LOD/performance tests, and real-device acceptance. The engine emits spawn requests; it does not generate placeholder meshes.

## Population persistence, streaming and offline NPC reconciliation — verified 2026-12-23
- `PopulationService` now serializes active and dormant population members plus pending births into the atomic `SaveService` snapshot. Member records include stable entity/species/region identity, authored population profile path, age, life stage, household/parent links, inherited traits, reproduction cooldown and the world-time checkpoint used for offline reconciliation.
- Region actor unload removes only the live actor reference and preserves its dormant population record. `register_member` reattaches a returning actor to that record; regional population counts include active, dormant and pending members so streaming cannot silently erase residents or bypass regional caps. `retire_member` is the explicit permanent-removal path for future death/destruction systems.
- Pending offspring are saved with their due world time and are replayed as spawn requests after restore until `complete_birth` successfully registers an actual actor. No child scene or visual asset is fabricated by PopulationService.
- `NPCLifeRuntime` restores need state against the same behaviour profile and applies elapsed authoritative world time in game hours. Clock catch-up remains bounded by TimeEngine's offline policy.
- Save recovery accepts either NPC-state records or a population runtime snapshot (or both), validates member time checkpoints/profile paths and rejects duplicate member/offspring identities. Invalid writes preserve the last valid save.
- Clean validation run `51209273136` passed on staging commit `10a297d5a31c0bfd37ca1d395db29943a8c428bc`, including NPC offline need restoration, population unload/reactivation, pending birth replay, population save/load/recovery and all configured gameplay/updater/content/geometry regressions.
- Population snapshots now autosave every 60 real seconds while dirty, and save immediately on application pause/close. The interval is bounded and avoids repeated writes while the population state is unchanged.
- Remaining: World/Spawn consumer with approved human/animal scenes, actual offspring visual/rig/animation assets, deeper relationship/household simulation, species-specific reproduction and long-run population performance/device acceptance.
