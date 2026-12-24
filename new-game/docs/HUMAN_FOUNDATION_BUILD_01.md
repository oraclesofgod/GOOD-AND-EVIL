# Original Human Foundation Build 01

Status: **procedural 3D foundation implemented; high-detail character art not yet approved.**

## What is now built

- Separate male and female foundation identities and distinct body proportion parameters.
- A shared semantic Skeleton3D hierarchy with pelvis, spine, chest, neck, head, shoulders, upper/lower arms, hands, thighs, calves and feet.
- BoneAttachment3D-mounted mesh components for body, clothing, hair cap, facial markers, hands and footwear.
- Runtime creation from appearance data including stature, shoulder/hip proportions and skin/clothing colours.
- An NPC visual factory that consumes existing engine-produced identity/role/age/body-frame profiles and returns a 3D actor retaining that identity.
- Automated tests for foundation construction, rig presence, mesh assembly, role identity and gender-specific foundation selection.
- A tagged Godot render for technical visual review.

## Boundaries

This is an original procedural geometry foundation and a rig/assembly integration milestone. It is **not** the final realistic protagonist or final NPC art. It does not yet contain production-quality facial topology, deformation-ready skinned clothing, authored animation clips, hair groom systems, high-resolution materials, LODs, or final wardrobe collections. No asset from the rejected previous repository is referenced.

The next art-production pass must replace/refine the procedural mesh parts with independently authored, retopologised and rigged male/female character assets while preserving this runtime contract. The NPC visual factory remains the bridge from the Entity/NPC/Population engines into those approved assets.
