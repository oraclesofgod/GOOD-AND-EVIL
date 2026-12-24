# GOOD AND EVIL — NPC Runtime Dependency Audit 02
Date: 2026-12-21
Source branch inspected: `recovery/production-baseline`.
Scope: source-level dependency audit. No NPC source has been migrated.

## Verified runtime dependencies

| Script | Direct singleton/service references | Required runtime content |
|---|---|---|
| `npc_agent.gd` | `NPCLifeDirector`, `NPCRegistry`, `NPCSocialDirector`, `WorldClock`, `NPCHouseholdDirector`, `NPCWorkDirector` | Authored `CharacterBody3D` NPC scene; `NavigationAgent3D`; stable ID; validated life profile; navigation mesh; destination nodes in group `npc_destinations` |
| `npc_population_director.gd` | `NPCRegistry` | Authored NPC PackedScenes rooted in `GoodAndEvilNPCAgent`, containing `Skeleton3D` and `MeshInstance3D`; visual scene path must match profile identity |
| `npc_life_director.gd` | No external singleton required in inspected body | Valid schedule, role, personality traits and optional visual identity; persists social memories/relationships |
| `npc_household_director.gd` | `NPCLifeDirector` | Stable household IDs, home destination IDs and member profiles |
| `npc_social_director.gd` | `NPCRegistry`, `NPCLifeDirector` | Registered agent instances with positions and current activities; pair cooldown and relationship persistence |
| `npc_work_director.gd` | `NPCLifeDirector` | Registered job records, workplace destination IDs and capacity |
| `world_clock.gd` | `GoodAndEvilWorldEventBus` | Time persistence and bounded offline catch-up; publishes time events |
| `location_registry.gd` | `GoodAndEvilWorldEventBus` | Registered PackedScenes and parent node for active location lifecycle |

## Important integration blockers

1. This is a singleton-coupled system, not a set of standalone scripts. The clean project's autoloads do not currently register all the legacy singleton names. A complete service registration/refactor is required before importing these agents.
2. The exact `NPCRegistry` and `GoodAndEvilWorldEventBus` file paths were not resolved in this pass. Guessed paths returned 404; they must be found from the source tree rather than guessed or fabricated.
3. NPC movement cannot be accepted without authored destination markers and a baked/valid navigation region. A script-only migration would produce stationary or pathless residents.
4. NPC population validation deliberately rejects primitive stand-ins. Preserve that fail-closed rule; authored character scenes and their skeleton/mesh assets are mandatory.
5. The household, work and social directors persist data separately. Migration needs save-versioning, corruption recovery, and a coordinated identity policy so NPC IDs remain stable across releases.
6. `GoodAndEvilWorldClock` currently derives offline catch-up from the system wall clock. The production policy must handle device clock changes and bounded catch-up deterministically before this becomes a player-facing world-time authority.

## Migration decision

Do not cherry-pick or copy these files individually. Migrate the NPC/world simulation as one dependency-closed package after locating the missing registry/event-bus scripts, their project autoload declarations, NPC scenes, navigation assets, destination markers and authored profile data. Keep the clean project's existing save service as the candidate persistence authority, with explicit adapters or a versioned migration; do not allow multiple unrelated save authorities to silently diverge.

## Acceptance gates

- All singleton references resolve through a documented autoload contract or injected service references.
- NPC registration/unregistration is safe across spawn, despawn, scene unload and failed spawn.
- A real authored NPC scene passes skeleton/mesh/profile validation.
- NPCs navigate between authored home/work/social destinations on a valid navigation region.
- Schedule transitions, social interactions, household membership, job capacity and stable identities have automated tests.
- Save/restore and offline clock behavior are tested, including malformed data and wall-clock rollback.
- No placeholder NPC visuals are accepted as final content.