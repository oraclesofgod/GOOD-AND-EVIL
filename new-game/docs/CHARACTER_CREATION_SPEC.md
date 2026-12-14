# Player Character Creation — Production Specification

Status: creator interface and diagnostic preview implemented; production character assets and 3D assembly are still pending.

## Player experience

On a new game, the player enters a dedicated character-creation flow before the main story. They can build a protagonist rather than being locked to one generic face/body. The first-run default preset is a complete, high-quality authored character, so the game remains ready to play without forcing the player through every option.

## Initial feature groups

1. **Body foundation:** supported body base/presentation, stature and proportion controls within deformation-safe limits.
2. **Face:** selectable face/head presets and a curated set of adjustable facial features.
3. **Skin:** a considered range of skin tones with material calibration under neutral and gameplay lighting.
4. **Hair:** selectable hairstyles, hairline variants where supported, and colour options.
5. **Clothing:** starter outfits and later unlockable or optional cosmetic sets.
6. **Identity/preset:** save/load of a local appearance profile, plus randomise for non-paid combinations.
7. **Preview:** current milestone is a diagnostic proportion study. Production preview target is neutral studio lighting, close face view, three-quarter view, full-body view and gameplay-camera preview.

The feature list is an art/rig scope, not a promise that every possible combination will be supported. We will curate compatible combinations so the character remains visually sound.

## Asset and rig strategy

- Commission or create one coherent original character base and a compatible rig family.
- Prefer modular heads, hair, clothing and body components that share topology/rig conventions.
- Use morph targets/blend shapes for facial and body adjustments only when validated by the model/export pipeline.
- Maintain a compatibility manifest for each modular part.
- Test deformation, clipping, facial silhouette, hair/cloth intersections and animation on representative presets.
- Use level-of-detail meshes and material budgets for gameplay; retain higher detail for close creator previews where device budgets allow.
- No old prototype character, rig, mesh, texture, animation, scene or resource UID may be reused.

## Facial performance and monetisation boundary

The core game includes the facial expressions and dialogue performance needed for story comprehension and emotional continuity.

Advanced facial customisation or enhanced synchronisation can be considered as a clearly labelled optional premium feature after the base system is proven. It must not be required to follow the narrative, access missions or receive core gameplay. Purchases must be transparent and deterministic; no paid randomised rewards or loot boxes.

## Acceptance criteria

- Character creator preview and gameplay use the same saved appearance data.
- Facial adjustment controls are persisted in the appearance profile and reflected by the current diagnostic preview.
- Every exposed option combination passes a compatibility/deformation check.
- Face and body remain recognisable under creator and gameplay lighting.
- Hair and clothing do not visibly detach, clip excessively or break during locomotion.
- Player can save, reload and edit appearance without losing story progress.
- Default preset is visually complete and requires no purchase.
- UI works on touch and desktop input, with readable controls on phone landscape.
- Actual Godot captures are tagged and reviewed before approval.
