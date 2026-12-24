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


## Latest regenerated candidate review — 2026-12-23

Source revision: `bf6c662d3f7cbaca8b91b99a1556d212ca3df049`  
Import/regeneration workflow: [run #51351607109](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51351607109) — completed successfully.  
Latest evaluation artifact: `good-and-evil-mpfb-dual-character-accessory-candidates` (artifact ID `17670693480`, 110,460,227 bytes).

The latest workflow regenerated both foundations and completed its Godot 4.4.1 import-test stage successfully. This upgrades the result from an unverified import assumption to a successful automated import check for this run. It still does not constitute animation, deformation, in-game, or visual acceptance.

### Independent visual verdict

All 48 diagnostic renders in the latest artifact were reviewed: 24 male and 24 female renders, covering full-body, portrait, face and rig views across the accessory-isolation profiles.

| Area | Male | Female |
|---|---|---|
| Base body presentation | Not approved; diagnostic T-pose and basic clothing only | Not approved; diagnostic T-pose and basic clothing only |
| Hair attachment | **Fail** — combined render visibly shows hair detached/floating above the head | Static preview appears attached; not yet validated under movement |
| Eye attachment | **Fail** — combined/isolated renders show eye geometry detached from the face | Static preview appears aligned; not yet validated under movement |
| Clothing | Not approved — one basic blue branded T-shirt and jeans; no footwear visible | Not approved — one basic blue branded T-shirt and jeans; no footwear visible |
| Animation/deformation | Not demonstrated; exports contain zero animation clips | Not demonstrated; exports contain zero animation clips |

**Decision:** reject the male all-accessories assembly in its current state. Do not use its current hair/eye attachment transforms. The female assembly is the stronger static attachment candidate, but it is only a provisional fit candidate—not an approved hero, NPC, or creator preset. Neither body is accepted for production or player use.

### Why the overall character gate remains closed

- A successful Godot import proves the files can be imported, not that they deform correctly.
- The 53-joint skeleton structure is not yet mapped to the project's final animation contract.
- The two body morph targets do not constitute the required face/body customization system.
- No locomotion/action clips were exported.
- No game-camera lighting/material review or gameplay-distance inspection has passed.
- The male hair and eye failures are visible in the actual combined renders and must be fixed at the source attachment stage, not hidden by camera placement.

### Next required work

1. Correct male hair and eye attachment transforms at the MPFB generation/source stage; regenerate and inspect face, portrait and full-body views.
2. Preserve the female result as a comparison baseline, then validate hair, eyes and clothing under head/neck and full-body movement.
3. Add repeatable Godot deformation poses and retargeted locomotion/action tests for both body-specific foundations.
4. Establish separate male/female body-shape controls and validate their mesh response; do not infer gender-specific anatomy quality from the labels alone.
5. Re-render in the actual game camera, with representative game lighting, footwear and a more suitable clothing set.
6. Keep both candidates outside the playable build until the tests pass and the resulting visuals are accepted.

No candidate was promoted or integrated by this review.


## Latest staging validation — 2026-12-23

Source revision: `1ef10b4d6ac61e75819ca962fd8e23c971cb6fec`.

The following workflows completed successfully on this exact revision:

- [Clean project validation #51353188729](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51353188729): all listed engine, character assembly, NPC, world, input, updater, content, district and startup checks passed.
- [MPFB dual-character evaluation #51353188771](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51353188771): both foundations regenerated, all accessory-isolation variants imported into Godot, and diagnostic renders produced.
- [Android development build #51353188773](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/51353188773): development APK export and upload passed. This is not a production-signed release or a physical-device update acceptance result.

The latest original-foundation and district diagnostic images were captured from this staging revision. The original procedural male/female foundations remain primitive technical geometry; the district remains a blockout. Neither is approved as final art.

### Gate status after these runs

- Candidate generation: PASS.
- Godot import/structural validation: PASS.
- Accessory-isolation render generation: PASS.
- Male combined hair/eye visual fit: FAIL; do not use current transforms.
- Female combined static fit: provisional only.
- Animation retargeting and deformation: NOT VERIFIED.
- Character creator to in-game asset parity: NOT VERIFIED.
- Final character visual approval: NOT APPROVED.
- District final-art approval: NOT APPROVED.
- Production APK / physical-device updater acceptance: NOT VERIFIED.

These successful CI runs do not change the candidate approval state. No candidate was promoted or integrated, and production remains untouched.

### Immediate next implementation gate

Build a Godot evaluation scene that loads each candidate independently, maps its skeleton to an explicit project rig profile, drives a controlled pose suite, and captures the same face/three-quarter/full-body views. The test must fail on missing required bones, unresolved skin bindings, non-finite transforms, detached accessory bounds beyond documented tolerances, or animation tracks that target no mapped bones. Run the suite on both foundations and keep the female static-fit candidate as a comparison baseline. Only after this gate should candidate assets be considered for creator integration.
