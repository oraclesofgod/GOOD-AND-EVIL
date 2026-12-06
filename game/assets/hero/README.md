# Hero Asset Intake — Approval Pending

The candidate Godot scene loads the character from:

- Desktop: `res://assets/hero/good_and_evil_hero.glb`
- Mobile: `res://assets/hero/good_and_evil_hero_mobile.glb`

The visual loader instantiates the selected GLB under `Hero/VisualRoot`. The capsule in the hero scene is a physics collider only. It must never be rendered or substituted as the protagonist.

## Required visual identity

- Original young adult Black male face with believable proportions and short-cropped hair.
- Black hoodie with a clearly visible, prominent white cross on the back.
- Dark denim with restrained chain detail.
- White sneakers and subtle wrist accessory.
- Convincing skin, hair, fabric, footwear, and clothing folds.
- Consistent silhouette and deformation from front, rear, side, three-quarter, and gameplay camera views.

## Required technical deliverables

- Rigged GLB with a consistent skeleton and rest pose.
- Idle, walk, run, turn, jump, land, and interaction clips.
- Proper skin weights and natural deformation.
- Verified materials and texture maps.
- Desktop and mobile LOD/runtime variants.
- Editable source project, export settings, and complete licence record.

## Approval

A successful import or a generated preview is not visual approval. The actual character must be inspected in the running third-person game and profiled on Android. The asset remains blocked in `asset_manifest.json` until all required checks have evidence.

## Rights

The existing provenance claims are unverified. See `LICENSE.md`. Do not distribute or approve the existing GLBs until their upstream sources and redistribution rights have been established.
