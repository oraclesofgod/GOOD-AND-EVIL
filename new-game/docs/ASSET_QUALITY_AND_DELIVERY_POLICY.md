# GOOD & EVIL — Asset Quality and Content Delivery Policy

Status: approved production direction; implementation and device budgets pending.

## Quality-first decision

GOOD & EVIL will not impose an arbitrary small download-size ceiling that forces visibly weak hero characters, clothing, environments, materials, animation or audio. The artistic target comes first. If achieving the approved result requires larger source assets, higher-resolution textures, more detailed meshes, additional animation data or optional content packs, the project may carry that cost.

This is not permission to waste storage or memory. File size alone is not a quality metric. Every asset must earn its cost through visible or audible improvement, correct deformation, better animation, richer world detail, or another measurable player benefit.

## Source assets and runtime variants

- Preserve high-quality, editable source masters outside the shipped runtime where appropriate.
- Export production runtime assets from those masters with documented provenance and reproducible settings.
- Keep enough texture resolution and geometric detail to support close-up character views and the intended gameplay camera.
- Use platform-appropriate texture compression, mesh LODs, mipmaps, streaming and batching where they preserve the approved image.
- Do not down-res, decimate or simplify an asset solely to hit an arbitrary package-size target.
- Do not ship unused source files, duplicate textures, editor-only data or unreferenced content in the base install.

## Quality tiers

Quality tiers may change rendering cost and resource residency, but they must preserve the same art direction and authored asset identity.

- High-end Windows can use the highest approved texture, shadow, geometry and effect settings supported by the target PC.
- Android quality levels must be validated on actual devices. Use suitable texture formats and scalable settings; preserve the same character models, materials and animation intent.
- Optional high-resolution texture or district packs may be delivered separately when they materially increase install size. The base game must remain coherent and playable without optional packs.
- A device may use a lower runtime LOD or shadow distance when necessary, but the result must remain visually intentional and must not substitute primitive or placeholder assets for the production art.

## Budgets are guardrails, not artistic ceilings

We still measure install size, patch size, peak RAM/VRAM, texture residency, load times, frame time, battery and thermal behavior. These measurements guide streaming, caching, LOD selection and content packaging. They must not silently lower the source-art standard.

If a target device cannot sustain the approved experience, record the limitation and make an explicit platform/support decision. Do not disguise a failed benchmark by quietly downgrading the art.

## Approval gate

An asset is approved only after:
1. visual inspection at close-up and gameplay distance;
2. material, lighting and silhouette review in Godot;
3. rig, deformation and animation checks where applicable;
4. provenance and licence recording;
5. package-size and runtime-memory measurements;
6. representative Windows and Android validation.

No asset becomes production-approved merely because it imports or renders once.
