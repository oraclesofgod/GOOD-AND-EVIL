# Player Character Creation — Production Specification

Status: creator interface and diagnostic preview implemented; production character assets and 3D assembly are still pending. The production direction now requires two distinct character foundations: male and female.

## Player experience

On a new game, the player chooses a male or female character foundation, then creates a protagonist rather than being locked to one generic face/body. Each foundation must be a genuinely distinct authored 3D body model, not one neutral mesh with only a gender toggle or different clothing. The first-run default for either choice must be a complete, high-quality authored character.

## Character foundations

- **Male foundation:** its own authored body mesh, proportion range, facial options, skinning/deformation review and compatible clothing set.
- **Female foundation:** its own authored body mesh, proportion range, facial options, skinning/deformation review and compatible clothing set.
- Each foundation must be evaluated independently for silhouette, anatomy, topology, rig weighting, facial structure and animation deformation.
- The two foundations may share animation concepts and retargeting tools, but must not be assumed to share an identical skeleton or bind pose. A common skeleton profile is allowed only after measured validation proves compatibility.
- Body customisation must offer meaningful, safe-to-deform choices. Depending on the authored asset, examples include stature, shoulder/torso/waist/hip proportions and muscle definition. These are player-controlled creative options, not a judgement about an ideal body.
- Every selectable combination must be deliberately supported by the mesh, morph targets, rig and clothing. Do not expose controls that the asset cannot represent cleanly.

## Initial feature groups

1. **Foundation selection:** male or female authored character foundation, with its own compatible asset catalogue.
2. **Body:** stature and curated proportion controls, with separate validated ranges per foundation.
3. **Fitness appearance:** supported muscle-definition and physique morphs, distinct from gameplay attributes and controlled by the player.
4. **Face:** selectable face/head presets and a curated set of adjustable facial features.
5. **Skin:** a considered range of skin tones with material calibration under neutral and gameplay lighting.
6. **Hair:** selectable hairstyles, hairline variants where supported, and colour options.
7. **Clothing:** starter outfits and later unlockable or optional cosmetic sets, with explicit foundation/rig compatibility.
8. **Identity/preset:** save/load of a local appearance profile, plus randomise for non-paid combinations.
9. **Preview:** current milestone is a diagnostic proportion study. Production preview target is neutral studio lighting, close face view, three-quarter view, full-body view and gameplay-camera preview.

The feature list is an art/rig scope, not a promise that every possible combination will be supported. We will curate compatible combinations so the character remains visually sound.

## Fitness and gym progression

The gym is intended as a real gameplay activity, not a decorative room. Training can develop gameplay attributes such as strength, stamina and exercise proficiency over time. The character's visible physique may also respond gradually through authored, foundation-specific morph targets.

- Gameplay fitness attributes and cosmetic body shape must be separate data. A player must not need a particular appearance to gain an attribute or succeed in gameplay.
- Training effects must be gradual, bounded, reversible and grounded in the character's selected foundation and supported morph range.
- The player retains control over appearance. Training should not force a single body ideal or unexpectedly overwrite a saved appearance.
- Gym routines, progression rates, rest/recovery and any gameplay trade-offs belong to the separate fitness system specification.
- Clothing and all supported body morphs must be deformation-tested together. If an outfit cannot support a morph range, constrain the compatible range or provide a correctly fitted outfit variant.

## Asset and rig strategy

- Create two distinct base character meshes, one male and one female, with their own explicit asset-family IDs.
- Give each foundation an explicit rig family and skeleton profile. Reuse a shared profile only after both rigs pass the same animation and deformation suite.
- Prefer modular heads, hair and clothing that declare compatibility with a specific foundation/rig family.
- Use morph targets/blend shapes for facial and body adjustments only when validated by the model/export pipeline.
- Maintain a compatibility manifest for every modular part and morph set.
- Test deformation, clipping, facial silhouette, hair/cloth intersections and animation on representative presets from both foundations.
- Use level-of-detail meshes and material budgets for gameplay; retain higher detail for close creator previews where device budgets allow.
- No old prototype character, rig, mesh, texture, animation, scene or resource UID may be reused.

## Facial performance and monetisation boundary

The core game includes the facial expressions and dialogue performance needed for story comprehension and emotional continuity.

Advanced facial customisation or enhanced synchronisation can be considered as a clearly labelled optional premium feature after the base system is proven. It must not be required to follow the narrative, access missions or receive core gameplay. Purchases must be transparent and deterministic; no paid randomised rewards or loot boxes.

## Acceptance criteria

- Both foundations have separate, complete, imported and visually reviewed 3D character candidates.
- Character creator preview and gameplay use the same saved appearance data.
- Foundation selection is persisted and controls which compatible asset catalogue is available.
- Facial and body adjustment controls are persisted in the appearance profile and reflected by the 3D preview.
- Fitness attributes and appearance morph values are stored separately.
- Every exposed option combination passes a compatibility/deformation check.
- Face and body remain recognisable under creator and gameplay lighting.
- Hair and clothing do not visibly detach, clip excessively or break during locomotion and supported body morphs.
- Player can save, reload and edit appearance without losing story progress.
- Default preset for either foundation is visually complete and requires no purchase.
- UI works on touch and desktop input, with readable controls on phone landscape.
- Actual Godot captures are tagged and reviewed before approval.
