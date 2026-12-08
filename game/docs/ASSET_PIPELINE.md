# GOOD AND EVIL — Production Asset Pipeline

This document defines the acquisition, import and acceptance path for the clean rebuild. Assets are not accepted because they look impressive in a store thumbnail; they must pass close-up inspection, gameplay animation, Godot import and mobile performance testing.

## Hero: high-fidelity source, game-ready runtime

### Primary quality route to evaluate

Evaluate MetaHuman Creator inside Unreal Engine 5.6 or newer as a high-fidelity human-authoring candidate, while keeping Godot as the game runtime. Epic states that MetaHumans may be used with any engine or creative software under the applicable Unreal Engine licence. The former web Creator is being retired on 5 November 2026; new character authoring is now centred in Unreal Engine.

Official references:
- MetaHuman Creator: https://dev.epicgames.com/documentation/en-us/metahuman/metahuman-creator
- MetaHuman licensing and cross-engine FAQ: https://www.metahuman.com/license
- MetaHuman for Maya and related tools: https://www.metahuman.com/download

**Production caveat:** cross-engine permission does not mean a one-click Godot export or guarantee that every rig, groom, facial control and material will survive conversion. Treat MetaHuman as a source-authoring candidate. The game deliverable remains a tested, optimized, rigged GLB scene with the approved identity, compatible skeleton, retargeted gameplay clips and documented rights. If faithful export cannot be achieved, do not silently downgrade the face; evaluate another professional character pipeline.

### Hero acceptance
- Original young adult Black male face with believable skin response and coherent facial proportions.
- Approved identity: black hoodie with a large white cross on the back, dark denim, restrained chain detail, white sneakers and wrist accessory.
- Clean topology and deformation at shoulders, elbows, hips, knees, neck and face.
- Consistent skeleton/rest pose; no broken skin weights or foot sliding.
- Separate LODs and mobile-appropriate textures; hair/groom must be profiled on target hardware.
- Clips: idle, walk, run, turn, jump, land and interaction; blend transitions tested in motion.
- Front, rear, profile and three-quarter close-ups plus normal third-person gameplay-distance capture.
- Editable source, exported GLB, texture sources, licence record and import settings retained.

## Godot import standard

Godot's official documentation recommends glTF 2.0 (.glb/.gltf) for 3D scenes. FBX is also supported through ufbx in Godot 4.3+, but glTF is the preferred handoff.
- Official format/import guide: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
- Keep source files outside runtime folders; commit approved exports under game/assets/.
- Import complete scenes with skeletons, materials and animations—not isolated OBJ meshes for animated characters.
- Check scale, forward axis, skeleton mapping, material channels, normal-map convention, animation names and root motion.
- No asset enters the active scene until its manifest entry, licence and acceptance checks are complete.

## Environment sourcing and authoring

The district must read as one coherent real place, not a collage of unrelated packs. Build an asset family around the approved golden-hour street: architecture, gates/walls, road and markings, pavements/curbs, vegetation, street furniture, vehicles, distant skyline and atmosphere.
- Poly Haven (CC0 PBR materials, HDRIs and models): https://polyhaven.com/
- ambientCG (CC0 materials and HDRIs): https://ambientcg.com/
- Kenney (CC0 utility/game assets; not a substitute for the hero): https://kenney.nl/assets
- Quaternius (check each pack's licence and visual style): https://quaternius.com/

These sources are not automatically approved for the hero or premium close-up environment. Review each individual asset; reject low-poly or mismatched packs rather than mixing them into the scene.

## Mobile quality and performance gate
- Profile on a representative Android device, not only in the desktop editor.
- Use LODs, sensible texture resolutions, atlases/material consolidation and culling.
- Profile frame time, memory, draw calls, shader compilation and loading stutter.
- Keep a high-quality source asset and a tested mobile runtime variant.
- Never accept a lower-quality substitute simply to make the build run.

## Asset retirement policy
- The former browser and legacy Godot prototypes have been removed from the active branch after confirming they are not runtime dependencies.
- Their commit history remains available for recovery; neither prototype is mounted by the native game.
- Preserve production source assets and provenance. Retire obsolete generators and experiments from the active branch rather than keeping them beside the runtime project.
- New assets enter the clean game/assets/ tree only after review and approval.