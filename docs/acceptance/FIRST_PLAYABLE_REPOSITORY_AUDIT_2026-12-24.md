# GOOD & EVIL — First Playable Repository Audit and Decision Register

Date: 2026-12-24
Audited ref: `audit/clean-production-source-register`
Audited source commit: `54021245069d51e2b5f528433c89df4fbe51e22a`
Blueprint: [FIRST_PLAYABLE_PRODUCTION_BLUEPRINT.md](../production/FIRST_PLAYABLE_PRODUCTION_BLUEPRINT.md)
Status: **SOURCE AUDIT IN PROGRESS — no production integration or promotion**

## Executive finding

The clean project already contains substantially more first-playable logic than a blank foundation: a character creator journey, saved appearance schema, player controller/camera/input, NPC behaviour and appearance factories, population services, dialogue, world orchestration, district layout and save infrastructure.

However, the first playable loop is **not yet complete**. The decisive gap is the bridge from saved character data to an approved, animated 3D player, and from NPC population profiles to approved animated NPC actors in a navigable authored district.

The existence of a scene/script or a passing unit test is not proof of the full player journey. The current creator explicitly labels its preview as a silhouette study with final 3D assets pending; the player scene still uses a development capsule according to the creator integration record; the procedural human factory generates primitive diagnostic geometry; the vertical-slice world scene currently instances the player, HUD, mission marker and district blockout but does not visibly instance a populated NPC group.

## 1. File-level findings and decisions

| Area / files | Evidence | Decision |
|---|---|---|
| Character specification: `new-game/docs/CHARACTER_CREATION_SPEC.md` | Requires distinct authored male/female foundations, compatible rigs, creator/gameplay profile parity and visual acceptance. | **RETAIN** as quality contract. |
| Creator: `scripts/character_creation/character_creator.gd`, `scenes/character_creation/character_creator.tscn` | Full UI controls, male/female/neutral choice, appearance profile persistence, save and ENTER WORLD journey exist. Preview is a 2D proportion study, not 3D. | **RETAIN + REPAIR** preview and asset binding; verify all control ranges and save/error paths. |
| Creator integration record: `docs/CHARACTER_CREATOR_INTEGRATION_08.md` | Confirms schema-v3 profile/save integration and startup routing; explicitly records no 3D preview, capsule player and missing GLB mapping. | **RETAIN** completed profile journey; **REPAIR** runtime 3D bridge. |
| Character assembler: `scripts/character/character_assembler.gd` | Validates catalog/rig metadata and instantiates modular scenes, but sets each mesh Skeleton path via relative path from mesh to skeleton. This assumption must be tested against real imported scenes; it does not yet prove skin/bone compatibility. | **RETAIN + REPAIR** with explicit rig mapping and imported-asset tests. |
| Human foundation: `scripts/character/human_foundation_factory.gd` | Builds BoneAttachment3D primitive capsules/spheres/boxes. Clearly diagnostic, not production human art. | **RETAIN only for diagnostics; REPLACE** for final player/NPC visuals. |
| Player factory/controller: `scripts/character/player_character_factory.gd`, `scripts/player/player_controller.gd`, `scenes/player/player.tscn` | Player controller already handles movement, camera, touch look/zoom, interaction and saved appearance data. Creator integration record says the visible player is still a development capsule; controller loads appearance as data only. | **RETAIN + REPAIR** to instantiate approved 3D appearance and drive animation. |
| NPC appearance: `scripts/character/npc_appearance_profile.gd`, `scripts/character/npc_appearance_assembly_plan.gd`, `scripts/character/npc_visual_factory.gd` | Reusable profile and factory exist. Current factory calls the primitive HumanFoundationFactory; metadata records identity/role/age/wardrobe but does not create final authored wardrobe/hair meshes. | **RETAIN profile/assembly contracts; REPLACE visual output** after character asset approval. |
| NPC behaviour: `scripts/behaviour/npc_behaviour_engine.gd`, `npc_behaviour_preset_factory.gd`, `npc_goal_executor.gd`, `npc_life_runtime.gd`, `npc_animation_bridge.gd` | Behaviour profiles, need/goal selection and runtime/animation bridge foundations exist. | **RETAIN + INTEGRATE** through one NPC actor runtime; validate real navigation and animation in world. |
| NPC dialogue: `scripts/dialogue/npc_dialogue_actor.gd`, `npc_dialogue_definition.gd`, `npc_dialogue_director.gd`, `scenes/npc/npc_dialogue_actor.tscn` | Dialogue actor/definition/director and HUD flow exist; test coverage is present. | **RETAIN**; connect to spawned NPC actors and test actual in-world interaction. |
| Population: `scripts/population/population_engine.gd`, `population_profile.gd`, `household_engine.gd`, `relationship_engine.gd` | Population, household and relationship foundations exist; resident presets data exists. | **RETAIN + REPAIR** actor spawn and bounded resident simulation integration. |
| World population bridge: `scripts/world/world_population_spawn_bridge.gd` | Handles due offspring spawning through approved actor scene catalog; this is not by itself a general ambient resident population director. | **RETAIN** for population lifecycle; **ADD/COMPLETE** general initial resident spawn pipeline. |
| World: `scenes/world/vertical_slice_world.tscn`, `district_blockout.tscn`, world orchestrator/spawn/region scripts | Scene composes player, HUD, marker, mission director and district blockout. No explicit NPC population scene is instanced in the inspected vertical-slice scene. | **RETAIN** orchestrator and district contracts; **REPAIR** scene composition, resident spawn and authored district art. |
| Input/camera: `scripts/input/*`, `scripts/camera/*`, player controller and tests | Hybrid mobile input routing, camera orbit/follow and player movement foundations have tests. | **RETAIN**; complete end-to-end Android touch, PC keyboard/mouse and gamepad acceptance. |
| Save/time/environment/events | Local save service, time engine, environment engine and world event engine are present with tests. | **RETAIN**; test integrated player/NPC/world round-trip rather than only isolated services. |

## 2. Important correction to the milestone map

The prior roadmap described character selection as a future feature. That is imprecise: **the selection and creator interface already exist**. What remains is completing its 3D preview and binding the saved appearance to an approved playable 3D character.

Similarly, NPC logic is not absent. Behaviour, dialogue, population and visual-profile foundations exist. What remains is the real authored NPC asset pipeline, one coherent actor/navigation/animation integration, and visible NPC population in the first district.

This distinction prevents us from rebuilding existing systems unnecessarily.

## 3. Current gate assessment

| Gate | Status | Reason |
|---|---|---|
| A1 Blueprint / architecture | **BASELINE DOCUMENTED; implementation audit ongoing** | Blueprint created; full audit/decision register still being completed. |
| A2 Male/female asset readiness | **BLOCKED** | Male accessory fit rejected; female static fit provisional; neither approved. |
| A3 Animation/customisation | **PARTIAL / BLOCKED** | Creator schema and controls exist, but real 3D morph mapping, animation retargeting and deformation are unverified. |
| B1 Character creator/selection | **PARTIAL** | UI, selection, profile persistence and first-run route exist; no accepted 3D preview/player asset parity. |
| B2 Player/camera/controls | **FOUNDATION PRESENT; INTEGRATION PARTIAL** | Controller/camera/input code and tests exist; selected 3D character and device acceptance remain open. |
| C1 NPC visual population | **BLOCKED** | NPC profile/factory exists but currently outputs primitive foundation geometry; no approved authored NPC set. |
| C2 NPC behaviour/interaction | **PARTIAL** | Behaviour and dialogue foundations exist; actor/nav/animation integration in the live world not accepted. |
| C3 District/integrated simulation | **PARTIAL** | Orchestrator, blockout and world systems exist; no final district art or visible populated world acceptance. |
| D1 Build/device acceptance | **NOT VERIFIED** | Development APK export passed; this is not physical-device gameplay acceptance or production release. |

## 4. Immediate technical work, in dependency order

1. **Character runtime contract:** inspect `player_character_factory.gd`, asset catalog/definitions, creator preview, player scene and assembler together. Specify one appearance-to-3D pipeline used by both preview and gameplay.
2. **Candidate rig evaluation:** add an automated Godot evaluation scene for imported male/female candidates. Validate explicit skeleton mapping, required bones, skin binding, animation retargeting, repeatable deformation poses, attachment bounds and game-camera renders. Do not integrate until visual and technical acceptance pass.
3. **Creator parity:** replace the 2D silhouette-only preview with the same approved 3D assembly used in gameplay; ensure male/female choices load compatible catalogues and persisted profile data.
4. **Player spawn:** replace development capsule only after asset approval; bind animation state to movement and verify save/restore.
5. **NPC actor composition:** define one NPC actor scene contract combining stable identity, approved visual assembly, CharacterBody3D/NavigationAgent3D, animation bridge, behaviour runtime and dialogue interface.
6. **Resident population:** distinguish initial ambient/resident spawning from offspring lifecycle. Spawn a bounded varied first population from deterministic authored presets and valid district destinations.
7. **World composition:** instance and activate NPC population in the vertical-slice world; ensure navigation mesh/regions and destination markers exist and test stuck/failed path recovery.
8. **Integrated acceptance:** test character selection → world entry → movement → NPC encounter → dialogue → save → restart → restore on PC and Android.

## 5. Change safety

- All work remains on `audit/clean-production-source-register`.
- Do not merge PR #26 or promote staging to `production/godot-clean-rebuild`.
- Do not integrate either MPFB candidate until it passes the stated acceptance gates and the user accepts its in-game visual result.
- Do not replace the existing creator/profile/save logic with a new parallel implementation.
- Keep legacy assets excluded unless the existing source comparison decision register explicitly changes with provenance and acceptance evidence.
- Each implementation change must be followed by relevant automated validation and a clear PASS/FAIL/NOT VERIFIED record.

## 6. Audit completeness

This document is an evidence-based first pass over the central scripts, scenes and specifications for the first playable loop. It is not yet a claim that every file in the 206-file `new-game` subtree has been line-by-line audited. The remaining pass must inspect the supporting definitions, resources, autoload wiring, test harness, district navigation data and workflow commands before any broad integration change.
