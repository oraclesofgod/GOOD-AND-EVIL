# Rendering Strategy and Visual Quality Plan

Status: renderer not yet approved for production.

## Correct engine comparison

Godot is not limited to weak visuals. Its 3D quality depends on the renderer, assets, materials, lighting, animation, scene design, shaders and the target hardware. The difference from Unreal is not simply a switch labelled "extra effects": the engines have different rendering pipelines, feature coverage, tooling and performance characteristics.

Godot supports physically based materials, normal maps, custom shaders, fog, glow, tonemapping and custom full-screen post-processing. More advanced built-in features vary by renderer. For example, Godot's Compatibility renderer does not provide volumetric fog, screen-space reflections, SDFGI or VoxelGI; Forward+ supports more of these advanced features, while Mobile offers a middle path with a mobile-oriented feature set. Custom effects can approximate selected missing features, but they do not automatically reproduce the same quality, stability or cost as a native pipeline feature.

## Renderer candidates

- **Compatibility:** broadest older-device reach and OpenGL support. Useful fallback candidate; not automatically the best choice for a visually ambitious 3D target.
- **Mobile:** first serious candidate for newer Android hardware and desktop. Supports many advanced effects while targeting mobile GPUs.
- **Forward+:** desktop high-quality profile for supported hardware. Not the Android baseline.

## Decision method

Create one controlled benchmark scene using only new-generation assets. Keep geometry, camera, textures, lighting intent and quality settings comparable. Build and capture it with Compatibility and Mobile on Android, and Forward+ on supported desktop. Record:

- average and 1% low frame rate / frame time;
- GPU and CPU frame time where measurable;
- memory use and loading time;
- battery/thermal behavior during a sustained session;
- shadow quality, material response, reflections, ambient occlusion, fog and transparency;
- visual stability and artifacting.

Select a primary renderer only after reviewing actual captures and measurements. Do not select Compatibility merely because it is the lightest, and do not select Mobile merely because it has more effects.

## Where visual realism comes from

1. Original, well-proportioned character model with a strong face, clothing construction and convincing skin/hair materials.
2. High-quality PBR material sets: albedo, normal, roughness and ambient-occlusion maps where appropriate.
3. Real geometry and silhouette detail; avoid relying on texture alone to make flat architecture appear detailed.
4. Grounded contact, coherent scale, correct shadowing and believable intersections between objects.
5. Natural animation, weight shifts, foot planting and camera behavior.
6. Art-directed lighting, sky, atmosphere, color grading and selective post-processing.
7. Level of detail, occlusion and scene batching/instancing to keep the world within mobile budgets.

## Custom effects policy

We may write shaders and post effects where they materially improve the scene. Each effect must have:
- a visible quality benefit in a controlled comparison;
- a fallback or reduced-cost setting where needed;
- a measured performance budget;
- a documented compatibility check for the selected renderer.

Do not build expensive effects just because they are technically possible. Realism must come from the complete image, not a stack of filters.
