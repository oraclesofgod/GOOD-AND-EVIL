# GOOD AND EVIL — Protagonist Hero Character Production Brief

**Status:** Production specification — asset not yet created  
**Target engine:** Godot 4.x  
**Primary target:** Android and iOS, landscape; desktop supported  
**Source of truth:** `oraclesofgod/GOOD-AND-EVIL`, GitHub  
**Reference:** User-approved image, `Golden Hour City Mission.png`, plus the user-provided Gangstar 4 gameplay image as a presentation-quality benchmark only.

## 1. Non-negotiable visual identity

Create one original, believable young adult Black male protagonist. Preserve the approved rear-view identity:

- Short-cropped hair.
- Black hoodie with a large, clean, unmistakable white cross on the back.
- Dark fitted jeans with visible but restrained chain detailing.
- White sneakers.
- A subtle wrist accessory.
- Natural human proportions and a grounded, confident everyday stance.

The character must read clearly as the central hero at normal third-person gameplay distance. His silhouette, clothing, cross and footwear must remain legible under daylight, golden-hour and night lighting. Do not replace the design with a generic stock character, a plain grey outfit, or a texture-only approximation of the hoodie.

The supplied reference establishes the rear view. The artist must design coherent front, rear, left, right and three-quarter views without inventing a different character. The face should be original and consistent across views; it must not imitate a real person.

## 2. Required visual deliverables

Before final modelling, provide a consistent turnaround sheet:
- Front, back, left profile, right profile and front three-quarter.
- Neutral A-pose, matching scale and proportions in every view.
- Clear material callouts for hoodie, cross, denim, chains, shoes, hair and wrist accessory.
- Close-up views of the hoodie construction, hands, footwear and face.

Final model quality requirements:
- Believable anatomy and body proportions.
- Properly modelled hands, fingers, ears, face, hair and footwear.
- Hoodie with real volume, cuffs, hood, seams and natural folds; the cross must be clean geometry or a properly authored material detail, not a blurry decal.
- Jeans with convincing fit, folds, seams and restrained chain geometry.
- Shoes with distinct sole, upper and laces.
- Clean topology around shoulders, elbows, hips, knees, wrists, neck and face for deformation.
- High-quality PBR materials with sensible roughness and normal detail. No plastic-looking skin, muddy textures, obvious AI artefacts, fused fingers, broken accessories or floating clothing.

## 3. Game-ready technical delivery

Deliver editable source plus engine-ready exports:
- Native source project/file from the modelling package.
- Rigged FBX and GLB exports; GLB is the preferred Godot integration format.
- Separate, clearly named texture maps: base colour, normal, roughness and metallic/AO where appropriate.
- One humanoid skeleton with a clean, consistent rest pose and sensible bone naming.
- Root motion must be either consistently included or consistently excluded and documented. The initial Godot controller should retain code-driven movement unless root motion is deliberately validated.
- Animation clips embedded or supplied separately with clear names and loop settings.

Mobile-conscious targets (artist may propose a justified alternative before production):
- Hero LOD0 target: approximately 35k–70k triangles, with clean LOD1 and LOD2 reductions.
- Texture sets: 2K maximum for the initial mobile hero; use material atlases where practical.
- Avoid excessive material slots, transparent layers and expensive shader dependencies.
- Keep the silhouette and face/clothing readability when LODs switch.
- Deliver a scale note so the character imports at a consistent real-world height in Godot.

## 4. Required animation set

Minimum polished, in-place clips:
1. Idle — relaxed breathing and subtle natural weight shift.
2. Walk forward — convincing foot planting, no visible sliding at normal speed.
3. Run forward — distinct run cycle, stable upper body and believable stride.
4. Start/stop transitions or sufficiently smooth blending between idle, walk and run.
5. Turn left/right or a turn-in-place solution suitable for the controller.
6. Jump and land.
7. Basic interaction/acknowledgement animation.

All clips must share the same skeleton, scale, rest pose and naming convention. Test transitions, not just isolated animation previews. No foot skating, limb collapse, clothing penetration that is obvious at gameplay distance, or broken shoulder/hip deformation.

## 5. Godot integration contract

The asset must:
- Import cleanly into the current Godot project without missing textures, broken materials or animation warnings.
- Expose the expected animation library/tracks and a stable skeleton.
- Work with the existing player controller and third-person camera without changing the approved character identity.
- Face the intended forward direction and use a documented root/origin.
- Support camera framing that makes the protagonist the visual focal point: full upper-body and outfit readability, sensible screen-space height, no excessive distance, clipping or camera collision.
- Retain responsive mobile movement and camera controls.
- Be tested in the actual district scene under at least daylight and golden-hour lighting.

## 6. Acceptance gates — no premature sign-off

The character is **not accepted** merely because a GLB imports or an idle animation plays.

All gates must pass:

### A. Identity and appearance
- [ ] Matches the approved outfit and rear-view identity.
- [ ] Front, back, both profiles and three-quarter views are coherent.
- [ ] Face, hands, hair, hoodie, cross, jeans, chains and shoes have finished detail.
- [ ] No visible AI-generation defects or placeholder parts.
- [ ] Character is visually dominant and clearly readable in the gameplay camera.

### B. Deformation and animation
- [ ] Skeleton and skin weights inspected at shoulders, elbows, wrists, hips and knees.
- [ ] Idle, walk, run, turn, jump/land and interaction clips play.
- [ ] Blending is smooth; feet plant correctly; no obvious mesh collapse or clipping.

### C. Engine and device performance
- [ ] Imports into Godot with materials and clips intact.
- [ ] LODs work and do not visibly break the design.
- [ ] No missing-resource errors.
- [ ] Stable gameplay performance is measured on a representative Android device before final acceptance.
- [ ] Desktop and mobile control/camera framing are checked.

### D. Handover and rights
- [ ] Editable source, exports, textures and animation files delivered.
- [ ] Written confirmation that the project may use, modify and distribute the asset in the game, including commercial distribution if the game later becomes commercial.
- [ ] Third-party base meshes, textures, fonts or other dependencies disclosed with their licences.
- [ ] No unlicensed marketplace or scraped assets.

## 7. Production sequence

1. Approve the turnaround design against the supplied reference.
2. Build and review the high-quality character model and materials.
3. Rig, skin and animate the same approved model.
4. Export and run the Godot import/animation checks.
5. Integrate into the player controller and tune the hero-centred camera.
6. Test in the actual district and on a representative phone.
7. Sign off only after every acceptance gate passes.

## 8. Explicit exclusions

- Do not substitute another generic marketplace character.
- Do not claim a concept image is a playable 3D model.
- Do not claim auto-rigging alone proves animation quality.
- Do not spend time polishing the old placeholder character as though it were the final hero.
- Do not expand the city or add more NPCs to distract from an unaccepted protagonist.
- Do not describe the result as complete until the asset is present in the repository and verified in gameplay.

**Current honest state:** the repository still contains a generic placeholder character. This document defines the target and acceptance standard; it does not mean the final character asset has been produced.
