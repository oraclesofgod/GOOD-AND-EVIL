# Production Asset Contract

The rebuilt game accepts authored, licensed, game-ready assets through explicit contracts. No legacy prototype asset is silently reused.

## Hero

Required deliverable: original rigged humanoid GLB plus editable source, texture maps, animation clips, LODs and licence record.

Approved visual identity:
- Young adult Black male protagonist, original face design.
- Black hoodie with a clear, prominent white cross on the back.
- Dark denim with restrained chain detail.
- White sneakers and subtle wrist accessory.
- Consistent front, rear, profiles and three-quarter design.

Required clips: idle, walk, run, turn, jump, land and interaction. One skeleton and consistent scale/rest pose. The game controller expects a scene instance under `Hero/VisualRoot`; it does not fabricate a substitute mesh.

## Environment

The district is authored as a coherent set of modular, textured assets: residential and commercial architecture, road surfaces and markings, sidewalks/curbs, street furniture, vegetation, vehicles and distant skyline. Assets must share a documented scale, material response and art direction.

## Materials and lighting

PBR texture sets must include appropriate base colour, normal and roughness maps, with metallic/AO where justified. Golden-hour, daylight and night lighting are authored as complete lighting setups and reviewed in-game. Wet road appearance requires a deliberate material and lighting treatment, not a dark flat texture.

## Rights and performance

Every external asset must have a source URL, author, licence, attribution requirement and modification/distribution permission recorded. No marketplace asset is accepted without a licence suitable for redistribution in the game. Mobile budgets, LODs, texture sizes and draw-call/material counts are recorded per asset family.

## Acceptance

A model is not accepted merely because it imports. Review silhouette, close-up materials, deformation, animation transitions and normal third-person gameplay distance. Review the complete hero/world/camera/lighting composition in a real-time capture on a representative phone.
