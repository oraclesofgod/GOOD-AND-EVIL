# GOOD & EVIL — First Playable Runtime Pipeline Audit

Date: 2026-12-24  
Branch: `audit/clean-production-source-register`  
Scope: direct inspection of player, creator, character assembly, NPC visual, population spawn and vertical-slice scene contracts.

## Execution 1 — Character runtime contract

**Observed source facts**
- `PlayerCharacterFactory.create_from_appearance()` maps masculine/feminine appearance profiles to `HumanFoundationFactory`, which currently emits the procedural diagnostic body. It preserves profile and face-feature metadata, but those face values are not yet mapped to authored facial geometry.
- `CharacterAssembler` validates asset metadata, scene existence, Node3D roots and non-empty MeshInstance3D nodes. It then assigns each mesh's skeleton path. It does not independently prove imported skin/bone compatibility, deformation quality or retargeted animation.
- `CharacterAssetDefinition` carries rig family, skeleton profile, compatible body frames, scene path and provenance. The contract is suitable as a gate, but metadata correctness alone is not asset acceptance.
- `creator_preview.gd` explicitly describes itself as a diagnostic proportion study. The creator UI also says final 3D character art is pending.
- `player.tscn` still contains a `DevelopmentVisual` capsule. The controller loads and validates saved appearance data, but the scene does not yet instantiate the selected character factory result.

**Decision:** retain the profile, catalog and assembler architecture; do not promote the procedural human or provisional imported candidates to final character art. Add imported-scene rig/deformation acceptance before replacing the player capsule.

## Execution 2 — NPC actor and appearance contract

**Observed source facts**
- `NPCVisualFactory.create_actor()` accepts identity-bearing engine-generated profiles and emits a rig-attached procedural diagnostic human. It preserves role, age-band, wardrobe and identity metadata.
- The visual factory does not currently attach authored wardrobe/hair/face asset scenes. Therefore profile variety is not equivalent to visibly distinct final NPC art.
- `NPCLifeRuntime` registers identity, connects world time, maintains needs/goals and can register population membership. It is a reusable runtime component, not a complete actor scene by itself.
- `WorldSpawnCoordinator` requires an authored PackedScene, valid identity/definition and exactly one supported life runtime; it handles registration and rollback.
- `NPC_ACTOR_SCENE_CONTRACT_02.md` defines a dialogue-capable CharacterBody3D with VisualRoot and NavigationAgent3D integration points, but explicitly does not claim a populated pedestrian ecosystem or baked navigation.

**Decision:** preserve the life, identity, dialogue and spawn contracts. The next integration should be one reusable NPC actor scene that composes these existing systems, with approved authored visuals and tested navigation/animation.

## Execution 3 — Population and world composition

**Observed source facts**
- `WorldPopulationSpawnBridge` specifically converts due births into actors via an approved scene catalog, deferring safely if the catalog or scene is unavailable. It is not an initial ambient-resident director.
- `vertical_slice_world.tscn` instances the district blockout, player, HUD, mission marker/director and world orchestrator. Its `WorldActors` root is present, but no general resident-population director or explicit ambient NPC population scene is instanced there.
- `WorldOrchestrator` binds time, environment, events, entity registry, population, households and relationships, and reports whether required services are ready. It intentionally does not invent or activate unapproved actor assets.

**Decision:** retain offspring lifecycle and world orchestration. Add a separate bounded initial-resident spawn pipeline using authored NPC actor-scene catalog entries and district-approved spawn locations. Do not overload the birth bridge with ambient population responsibilities.

## Execution 4 — Automated validation evidence

Latest workflow runs inspected for the staging head:
- Clean Godot project validation, run `51496268455`: **PASS**. The workflow completed import/boot and 49 validation stages, including character appearance/assembly, NPC navigation and animation bridges, population/spawn integration, dialogue, player controls, world orchestration and district diagnostics.
- Godot clean rebuild validation, run `51496268437`: **PASS**. Includes independent male/female procedural foundation tests and saved appearance-to-3D foundation assembly tests. These prove the current diagnostic foundation pipeline, not final authored character quality.
- Legacy hero compatibility audit, run `51496268440`: **PASS**. This is a compatibility/import audit, not approval to reuse excluded legacy art.
- Android development export, run `51496268450`: **IN PROGRESS** at inspection. All setup and validation steps were complete; APK export was still running. No installable artifact is claimed from this inspection.

## Execution 5 — First playable blockers confirmed

1. No approved final male/female 3D character assets.
2. Creator preview is still 2D diagnostic; gameplay player still shows a development capsule.
3. The modular assembler has not yet passed imported-skin deformation and retargeting acceptance with approved assets.
4. NPC visual output is still the procedural diagnostic foundation.
5. The vertical slice has a WorldActors root but no general initial-resident population composition.
6. No complete device-accepted character-selection-to-NPC-dialogue gameplay run is established by the automated workflow results.

## Execution 6 — Safe next implementation boundary

The next code change should not replace assets or bypass approvals. It should add a repeatable imported-character acceptance harness that:
- loads each candidate PackedScene through the existing catalog/assembler contracts;
- validates the expected skeleton profile and required bone map;
- checks every skinned mesh has a valid skeleton binding and non-empty mesh;
- applies deterministic test poses/animation clips and records deformation/attachment diagnostics;
- emits explicit machine-readable PASS/FAIL results and tagged renders for review.

Only candidates that pass technical checks and visual review may proceed to creator/player/NPC integration. After that, implement the distinct initial-resident spawn director and compose the accepted NPC actor scene into the vertical-slice world.

## Safety boundary

All findings and work remain on the staging/audit branch. PR #26 remains draft and unmerged. Production source, release signing and production updater remain untouched. No placeholder, diagnostic mesh, unapproved candidate or development APK is represented as a finished release.
