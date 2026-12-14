# Rendering Strategy and Visual Quality Plan

Status: platform-specific renderer profiles configured; device approval pending.

## Renderer direction

This project is not choosing Compatibility simply because it is lightweight.

- **Desktop: Forward+** — high-quality desktop rendering profile.
- **Android: Mobile** — Godot's renderer designed for mobile GPUs, with a richer feature set than Compatibility while keeping mobile constraints in view.
- **Compatibility:** not the default target. It may be considered only as a separately validated fallback if a target device cannot run Mobile reliably.

Godot allows a desktop rendering method and a mobile-specific rendering method to be configured separately in the same project. The clean project is configured accordingly. This is preferable to forcing Forward+ on every phone: Forward+ is the desktop high-end renderer, while Mobile is the renderer intended for modern mobile hardware.

A renderer setting is not a performance guarantee. Some Android devices may lack suitable Vulkan support or have unstable drivers; others may run Mobile but require quality-tier adjustments. We will define the supported-device floor from actual tests rather than pretending all phones are equivalent.

## Correct engine comparison

Godot is not limited to weak visuals. Its 3D quality depends on the renderer, assets, materials, lighting, animation, scene design, shaders and target hardware. The difference from Unreal is not simply a switch labelled "extra effects": the engines have different rendering pipelines, feature coverage, tooling and performance characteristics.

Godot supports physically based materials, normal maps, custom shaders, fog, glow, tonemapping and custom full-screen post-processing. More advanced built-in features vary by renderer. Forward+ supports the broadest advanced feature set; Mobile offers a mobile-oriented subset; Compatibility prioritises broad hardware reach over advanced 3D effects. Custom effects can approximate selected missing effects, but do not automatically reproduce the same quality, stability or cost as a native pipeline feature.

## Benchmark gate

Create one controlled benchmark scene using only new-generation assets. Keep geometry, camera, textures, lighting intent and quality settings comparable. Test:
- Android Mobile renderer on the actual target phone(s);
- Forward+ on the target Windows PC/GPU class;
- Compatibility only if a specific device-compatibility case justifies testing it.

Record:
- average and 1% low frame rate / frame time;
- GPU and CPU frame time where measurable;
- memory use and loading time;
- battery/thermal behavior during a sustained session;
- shadow quality, material response, reflections, ambient occlusion, fog and transparency;
- visual stability, driver issues and artifacting.

The visual review must compare real captures from the same scene. No renderer is approved merely from a feature checklist.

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

## Quality-first asset policy

The project has explicitly rejected an arbitrary small package-size ceiling as a reason to weaken production art. High-quality source masters, detailed character assets, high-resolution textures and richer environment content are permitted when they create a meaningful visible improvement. File size is a trade-off we may accept; it is not a substitute for quality. Runtime memory, loading, thermal and frame-time budgets still matter and must be managed through texture formats, mipmaps, streaming, LODs, batching and optional content packs—not by quietly degrading the authored art. See [Asset Quality and Content Delivery Policy](ASSET_QUALITY_AND_DELIVERY_POLICY.md).
