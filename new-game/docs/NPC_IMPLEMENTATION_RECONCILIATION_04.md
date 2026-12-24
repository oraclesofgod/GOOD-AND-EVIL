# NPC implementation reconciliation — 2026-12-21

## New source evidence
The recursive tree for `work/milestone-01-gameplay-delivery` contains:
- `game/scenes/npc.tscn`
- `game/scripts/npc_controller.gd`
- `game/tests/npc_runtime_test.gd`
- `.github/workflows/npc-smoke-test.yml`

The NPC scene uses `GoodAndEvilDistrictNPC`, a `CharacterBody3D` with a capsule collider and a `VisualRoot` running the shared `hero_visual.gd`. The controller follows configured waypoints, pauses at them, exposes a greet interaction, and requests the wave social animation. The smoke test checks scene instantiation, collision layers, group registration, visual loading, character scale/grounding and greeting animation. The workflow hydrates LFS assets, imports with Godot 4.4.1 and runs this test alongside camera/world tests.

## Architectural difference
This is not the same architecture as `recovery/production-baseline`'s `GoodAndEvilNPCAgent` + `NPCRegistry` + life/household/social/work/reaction/population directors. The gameplay milestone's NPC controller is a simpler waypoint-driven district pedestrian. It does not implement the richer resident identity, household, job, schedule, memory, social relationship and off-screen simulation contracts.

## Decision
Preserve both capabilities, but unify them behind one NPC actor contract:
1. A shared NPC actor base owns stable identity, visual rig, animation state, collision and interaction interface.
2. A lightweight pedestrian brain handles ambient waypoint traffic and low-cost local behaviour.
3. A resident/life profile and director layer extends selected NPCs with household, schedule, work, social memory, relationships and long-range/off-screen simulation.
4. The population director spawns either role through one validated scene/profile schema and the central registry.
5. All behaviours use the same movement, navigation, animation and interaction APIs; no duplicate parallel NPC actor classes in the final architecture.

## Required tests before acceptance
- Instantiate both ambient pedestrian and named resident scenes.
- Verify shared rig loads and required animation names exist.
- Verify identity uniqueness, registration/unregistration and scene teardown.
- Verify navigation targets and waypoint arrival without wall/floor penetration.
- Verify greeting interaction and animation state transitions.
- Verify schedule/household/work/social state persistence and deterministic offline catch-up.
- Verify distant NPC simulation is bounded and does not spawn every resident at full frame rate.
- Verify malformed profiles/scenes fail closed with actionable diagnostics.

No NPC code or assets were migrated by this audit. Source branches remain unchanged.
