# Recovered Asset Visual Review — 15 December 2026

Status: visual review checkpoint; recovered hero and district remain isolated candidates. Neither is approved production art or integrated into the live gameplay scene.

## Source control and validation

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Active branch: `production/godot-clean-rebuild`
- Review source commit: `07cbaf81c398d4f8ad4328fc4f76b975c20e45ef`
- Godot version: 4.4.1
- Full clean-rebuild validation: [run 49520896823](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49520896823) — passed.
- Clean-project validation: [run 49520896948](https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/49520896948) — passed.
- Both render pipelines captured actual Godot Compatibility/Mesa software renders. These do not establish Android/Windows hardware performance or Forward+ visual parity.

## Recovered protagonist candidate

Files:
- `assets/recovered_candidate/hero/good_and_evil_hero.glb` — desktop.
- `assets/recovered_candidate/hero/good_and_evil_hero_mobile.glb` — mobile.

Verified intake:
- Rigged human model with a Skeleton3D and AnimationPlayer.
- 12 material slots and embedded textures.
- 25 imported animation clips.
- Required Idle, Walk, Run and Jump clips are present in the import contract.
- Front and rear Godot review renders are stored in the `good-and-evil-recovered-hero-review` workflow artifact.

Visual assessment:
- The model is a meaningful improvement over the capsule placeholder and has a recognisable human form, dark clothing, shoes and a white cross on the rear garment.
- The model is still a candidate. Face, garment tailoring, material response, proportions and overall authored identity need further refinement to meet the project's premium character standard.
- Front/rear still renders do not prove animation quality. Foot contact, deformation, transitions, side/three-quarter views and gameplay-distance presentation remain unreviewed.
- Do not integrate into the live player scene or call it final until motion and visual review pass.

## Recovered First Living District candidate

Files:
- `assets/recovered_candidate/world/golden_hour_district/district.glb` — desktop.
- `assets/recovered_candidate/world/golden_hour_district/district_mobile.glb` — mobile.
- `assets/recovered_candidate/world/golden_hour_district/environment.tres`
- `assets/recovered_candidate/world/golden_hour_district/sunset_jhbcentral_2k.hdr`

Verified intake:
- Both desktop and mobile GLBs import successfully.
- Desktop candidate contains 2,083 MeshInstance3D nodes.
- Imported bounds are approximately 320 m × 320 m × 52.57 m. The terrain base is much larger than the playable blocks and initially caused poor review framing.
- The asset includes connected road blocks and junctions, crosswalk markings, modular facade assemblies, ground-floor shopfronts, a church/plaza feature, street lamps, trees and distant skyline masses.
- Asset provenance is recorded in the adjacent `LICENSE.md`; the cited source assets are CC0.
- Actual Godot overview and street-level renders are stored in the `good-and-evil-recovered-district-review` workflow artifact.

Visual assessment:
- The street-level render confirms real facade modules, windows, doors, shopfronts, road markings, lamps, trees and the church landmark are present. This is materially more developed than the primitive four-building blockout.
- The first review exposed an imported terrain/verge material that rendered as bright mint. The imported StandardMaterial3D albedo was inspected; the isolated review instance now applies the intended restrained dark-green tone based on the source art brief.
- That material correction is a review-only override. It does not modify the recovered GLB or the live gameplay scene.
- The latest review cameras frame the playable blocks more tightly and use a separate street-level view.
- The district is still NOT_APPROVED: some facade assemblies are repetitive and overly bright, the skyline masses are simplistic, the terrain is an expansive flat base, and there is no integrated traffic, pedestrian simulation or gameplay presentation.
- No Android-device or Windows-hardware review has been performed.

## Next work — continue from this checkpoint

1. Build a dedicated hero animation-review capture for Idle, Walk, Run and Jump; inspect deformation, foot contact and clip transitions before player integration.
2. Continue district material and lighting review, including the source-vs-import terrain material discrepancy. Keep any overrides isolated and labelled.
3. Review facade repetition, skyline composition, building scale and street-level sightlines. Do not disguise weak art with extra primitive detail.
4. Only after both candidates meet their visual gates, create an isolated vertical-slice integration scene to assess the real hero in the district. Keep the main gameplay scene unchanged until that review passes.
5. Preserve source quality. Use platform-specific import settings, LODs and streaming rather than silently lowering the art target for mobile.

All work remains inside `new-game/` on `production/godot-clean-rebuild`. Preserve the legacy release branch and all Unreal/older prototype branches unchanged.
