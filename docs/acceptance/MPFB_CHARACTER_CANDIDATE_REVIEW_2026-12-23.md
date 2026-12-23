# GOOD & EVIL — MPFB Character Candidate Review

Review date: 2026-12-23  
Source workflow: [#51343936072](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51343936072)  
Artifact: `good-and-evil-mpfb-dual-character-accessory-candidates` (artifact ID `17667327024`)  
Review target: staging branch `audit/clean-production-source-register`

## Decision

**Both candidates remain GENERATED_CANDIDATE / NOT_APPROVED. Neither is integrated into the playable project.**

The current exports establish that the male and female foundations can be generated with attached modular parts and a skinned rig. They do not establish production character readiness.

## Verified GLB structure

| Check | Male | Female |
|---|---:|---:|
| GLB nodes | 60 | 60 |
| Skin objects | 1 | 1 |
| Skeleton joints | 53 | 53 |
| Mesh objects | 6 | 6 |
| Body morph targets | 2 | 2 |
| Animation clips | 0 | 0 |

The six mesh objects in each full candidate are the body plus clothing, hair, eyes, eyebrows and eyelashes. The two morph targets are on the body mesh; the accessory meshes do not expose equivalent morph targets in these exports.

## Visual review

- Full-body, portrait and rig diagnostic renders were inspected for both sexes.
- Clothing and hair attachments are present in the combined candidates. The male candidate uses `short01`; the female candidate uses `braid01`.
- The diagnostic renders remain static pose previews on a dark technical background. They are not representative of the intended in-game camera, lighting, materials or final character quality.
- No locomotion or facial animation clips are included.
- The presence of a 53-joint skin is not proof that the rig maps correctly to the project's player/NPC animation contract.

## Blocking acceptance tests

1. Import both GLBs in the target Godot project and verify skeleton hierarchy, bone names/rest transforms, skin binding and mesh bounds.
2. Retarget and play the project's locomotion/action set; verify root motion policy and foot contact.
3. Run deformation poses for shoulders, elbows, wrists, hips, knees, ankles, spine and neck; inspect clothing intersections and body clipping.
4. Verify male/female body-specific shape changes and ensure the female and male bases remain independent rather than one being a duplicated/retargeted body.
5. Test morph target behavior and define which customization controls they actually support; two targets are not a complete face/body creator.
6. Validate modular hair/clothing swaps, attachment transforms, material slots, skinning and mobile performance.
7. Re-render in the actual game camera, lighting and environment before visual approval.

## Integration gate

Do not copy these candidates into production assets, wire them as the player hero, or mark the character creator complete until the blocking tests pass and the user accepts the resulting in-game visuals.

## Next execution

Build an automated Godot import/rig contract test and a repeatable deformation/animation evaluation scene for both foundations. Then regenerate improved review renders with a useful camera framing and game-like lighting. Keep this work on staging.


## Import-validator hardening — 2026-12-23

The Godot candidate validator was strengthened on staging in commit `bf6c662d3f7cbaca8b91b99a1556d212ca3df049`. It now records mesh/surface/material counts, skeleton and bone counts, unique bone names, explicit Skin resources, resolved Skeleton3D paths, morph channels and AnimationPlayer clip counts. It fails structural checks for missing geometry, missing/undersized skeletons, duplicate bone names, missing Skin resources or unresolved skeleton paths. It emits explicit NOT VERIFIED warnings when animation clips or morph channels are absent.

The clean-project validation workflow for this revision completed successfully: [run #51351615417](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51351615417). The dedicated MPFB dual-character regeneration/import workflow is still running: [run #51351607109](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51351607109). Its result must be checked before claiming that the stricter GLB checks pass against newly regenerated male and female candidates.

This validator is an import/rig-structure gate only. It does not prove deformation quality, retargeted animation, clothing fit, face customization or visual approval.
