# Hero Asset Drop

The production hero scene is wired to load the approved character from:

`res://assets/hero/good_and_evil_hero.glb`

Place the final, licensed GLB at that exact path. The visual loader instantiates it beneath `Hero/VisualRoot` and drives the imported animation clips from the existing movement controller. There is deliberately no visible fallback model.

## Export contract

For an Ara 3D export, use:

- Format: GLB
- Export type: rigged + animations
- Skeleton: game rig (65 bones, Mixamo names)
- Rest pose: A-pose
- Include at least: Idle, Walk-loop, Run-loop and Jump
- Include Land if available
- Use the highest detail level that passes the Android memory and frame-time budget
- Keep the feet at ground level and the character at the documented metre scale

The importer maps clip names by their action words, so loop suffixes and normal naming variations are accepted. The loader will report missing required clips rather than silently substituting another animation.

## Character approval remains separate from technical import

A successful GLB import is not automatic visual approval. The protagonist must still match the approved design:

- Original young adult Black male face and short-cropped hair
- Black hoodie with a clearly visible, prominent white cross on the back
- Dark denim with restrained chain detail
- White sneakers and subtle wrist accessory
- Convincing skin, fabric, hair and footwear materials
- Correct silhouette and deformation from front, rear, side and gameplay camera views

If the character builder cannot produce the exact hoodie and cross, do not accept a near-match as final. The garment and emblem must be authored and fitted to the rig before approval.

## Validation

After adding the GLB, run the Godot import and runtime smoke workflow. Then inspect the actual character in the third-person camera, check idle/walk/run/jump transitions and profile on Android. Keep the asset blocked in the manifest until the visual review is explicitly passed.

## Source and licence record

Record the source project, generator/version, asset licence, any custom garment work and the final export settings alongside the approved asset. Do not commit an unlicensed or unreviewed character.
