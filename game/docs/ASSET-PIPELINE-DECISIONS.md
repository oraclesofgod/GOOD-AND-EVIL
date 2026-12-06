# Asset Pipeline Decisions — GOOD AND EVIL

Status: **SOURCE AUDIT / EVALUATION — NO HERO OR DISTRICT ASSET APPROVED**

## Character: reject false equivalence

The legacy Three.js asset fetcher downloads “Casual Man” from vinish.dev. The source page describes it as a 13,816-triangle, 17-bone rigged model with painted face and idle/walk/run clips, under CC BY 4.0. Its licence requires credit.

This is a potentially useful background-NPC test asset, but it is not automatically suitable for the lead protagonist. It does not arrive as the approved custom hoodie/denim/cross character and its face/material detail must be judged in the actual game. The old fetch script is not proof that the current hero GLBs derive from it.

Source: https://vinish.dev/free-3d-models/people

## Character authoring candidates

### MakeHuman / MPFB — candidate base-mesh pipeline

MakeHuman's official licensing page says its core graphical assets are CC0; the application and MPFB source code have separate AGPL/GPL licences. Exported models based only on the core assets can be used and modified under the asset terms. Third-party additions keep their own licences.

Official references:
- https://www.makehumancommunity.org/about/license.html
- https://www.makehumancommunity.org/makehuman/faq/can_i_sell_models_created_with_makehuman.html

This is a legally promising starting point for an original character, but a default MakeHuman export is not the final visual target. It would still need a custom face pass, high-quality skin/hair, authored hoodie/denim/shoes, clean rigging, animation, texture work and visual review. Do not call the pipeline approved until an in-game result proves the quality.

### Mixamo — optional animation evaluation only

Adobe's official FAQ states that Mixamo is free with an Adobe ID and allows characters and animations in video games. Do not redistribute raw Mixamo character/animation files as standalone assets. Its terms are distinct from CC0 and must be checked at the point of use.

Official reference: https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html

Mixamo is not a substitute for authoring the protagonist. Do not make the project's success depend on the user manually obtaining or operating a separate service.

### MetaHuman — not the default path for this project

Epic says MetaHumans may be used with other engines under the applicable Unreal Engine licence. That permission does not guarantee a one-click Godot export or a successful transfer of all facial rigs, grooms, materials and animation controls.

Official reference: https://www.metahuman.com/license

Given the available development hardware and the need for a reliable Godot/Android pipeline, MetaHuman is an evaluation option only—not a committed dependency. No Unreal Engine installation is assumed.

## Environment: use real authored assets, not the old blockout

Poly Haven publishes its models, materials and HDRIs under CC0 and permits redistribution and commercial use. This is useful for high-quality PBR surfaces, lighting and selected environmental props. It does not by itself provide a complete coherent contemporary city district.

Official references:
- https://polyhaven.com/license
- https://docs.polyhaven.com/en/faq

The environment must be built from a curated, coherent asset family. Every building, gate, road, pavement, vehicle, tree, lamp and landmark must be inspected in context. Use authored architecture assets and detailed modular kits; do not reconstruct the city from primitive boxes and then call it realistic.

## Resource and device policy

- Do not require the user's 4 GB RAM PC to run Unreal Engine or large local authoring tools.
- Use remote CI for reproducible imports, static checks and builds where practical.
- Keep the source asset package, licence evidence and runtime export separate.
- Use LODs, texture budgets, instancing and culling for Android only after the high-quality source is approved.
- Benchmark on the Pixel 6a. Do not assume that a 35 FPS prototype counter proves the final game will perform.
- No asset is approved solely because it is free, downloadable or easy to import.

## Next acceptance action

Inspect the existing GLBs' embedded metadata and actual rendered appearance; compare them with the required character brief. If provenance or quality cannot be demonstrated, quarantine them from runtime and replace them. In parallel, curate a small, coherent environment asset family and render it as one complete street composition before expanding the district.
