# GOOD AND EVIL — Migration Dependency Audit 01
Date: 2026-12-21
Status: source inspection only; no migration performed.

## Hero controller and visual dependency audit
Source: `work/milestone-01-gameplay-delivery`.

- `game/scenes/hero.tscn` wires `scripts/hero_controller.gd` and `scripts/hero_visual.gd`, plus a dedicated shoulder camera rig. The scene itself contains only a collision capsule for physics; the visible character is expected to be loaded from a rigged GLB.
- `hero_visual.gd` expects `res://assets/hero/good_and_evil_hero.glb` and `res://assets/hero/good_and_evil_hero_mobile.glb`. It deliberately leaves VisualRoot empty if these files are missing. Both assets, their animation clips, import settings and provenance must be verified before this scene can be accepted.
- Required animation names are normalized from imported clips. Core clips expected: idle, walk, run and wave; jump/fall/land and social actions are optional but used when available. Clip naming and root-motion/loop behaviour need validation against the actual GLBs.
- `hero_controller.gd` references `GoodAndEvilVehicle`, so the vehicle script and vehicle scenes are dependencies if the full controller is migrated. Its interaction methods and social-action API must remain compatible with the visual script.
- Hero scene uses a capsule collision shape as a physics collider. That is acceptable as invisible collision, not as the visible character model.

## NPC/world dependency audit
Source: `recovery/production-baseline`.

- `npc_agent.gd` depends on `NPCLifeDirector`, `NPCRegistry`, `WorldClock`, `NPCHouseholdDirector`, `NPCSocialDirector`, `NPCWorkDirector`, and a `NavigationAgent3D` child. It also expects authored destination nodes in the `npc_destinations` group.
- `npc_population_director.gd` validates authored NPC scenes and requires each to have a `GoodAndEvilNPCAgent` root, a Skeleton3D and MeshInstance3D, a stable ID, and a life profile whose `identity.visual_scene` matches the scene path.
- `world_clock.gd` depends on `GoodAndEvilWorldEventBus` and persists to `user://world_clock.cfg`. Its offline catch-up is capped, but saving/loading and device-clock manipulation policy still need tests.
- `location_registry.gd` also depends on `GoodAndEvilWorldEventBus`; it registers PackedScenes and emits location lifecycle events.
- The inspected clean milestone project autoload list includes `GoodAndEvilSaveService` and `ResourceUpdateManager`, but does not declare the world/NPC singleton names used by the recovery scripts. The recovery scripts cannot be copied in isolation; either the complete autoload service set must be migrated and registered, or dependencies must be injected through explicit service references.
- NPC agent and population director are not yet a complete simulation. Schedules, household/work/social/life directors, registry, navigation regions, destination markers, authored NPC scenes, and population definitions must all be included and tested together.

## Character assembly dependency audit
Source: `integration/unified-production-foundation`.

- `CharacterAssembler` requires a character root, one shared Skeleton3D, a populated `CharacterAssetCatalog`, compatible rig family/skeleton profile, valid modular PackedScenes, and matching body-frame/foundation metadata.
- `CharacterAssetDefinition` requires explicit provenance IDs and resource paths. Definitions alone do not supply approved meshes or prove the rig is compatible.
- Assembly is designed to validate the complete replacement set before removing current modular parts. Preserve this fail-closed behaviour.
- Male/female foundations are explicit metadata, but actual distinct body, head, hair, outfit assets and animation compatibility must be verified; metadata alone does not satisfy the requested character creator.

## Migration order and acceptance gates
1. Verify actual hero GLBs and their import/animation data, then migrate hero scene/controller/visual as one coherent unit with vehicle dependencies either included or cleanly decoupled.
2. Migrate world event bus and world clock, then location registry and NPC registry, then the NPC life/household/work/social directors, then NPC agent/population director, and finally authored NPC scenes, navigation and destination content.
3. Migrate character appearance/catalog/definition/assembler as one package with real source assets and provenance. Run resource, rig, body-frame, and male/female compatibility tests.
4. Integrate only after all dependencies are present and autoload names are explicit. Avoid hidden global singleton assumptions.
5. Run Godot import, headless tests, scene boot, and actual Android/PC runtime tests. CI success alone does not validate animation feel, touch concurrency, camera framing, NPC behaviour, or device performance.

## Current decision
Do not transplant any of these subsystems yet. Their dependency sets are now explicit enough to guide the next file-by-file inventory. Missing GLB verification and unresolved NPC/world singleton contracts are hard blockers, not optional polish.