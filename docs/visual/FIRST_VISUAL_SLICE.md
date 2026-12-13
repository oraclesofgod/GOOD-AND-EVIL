# GOOD AND EVIL — First Visual Slice

**Status:** Production brief; not an implemented or captured Unreal scene.
**Target:** One representative third-person outdoor street scene for Android and Windows.
**Branch:** `production/unreal-clean-start`

## Purpose

Prove the visual direction and technical budget in one small, reviewable scene before expanding into a city or open world. This slice is not a disposable greybox presented as a finished feature. Any temporary blockout must be labelled and replaced before visual acceptance.

## Scene composition

- One adult-proportioned protagonist, full body visible at normal gameplay distance.
- Camera behind and slightly above the character, close enough to read clothing silhouette and movement without obstructing navigation.
- A short, walkable street segment with a clear ground plane, pavement, road edge, building frontage, street furniture and restrained vegetation.
- Consistent scale: doors, windows, kerbs, vehicles and street furniture must read as one believable world.
- Layered depth: foreground framing, readable mid-ground route and a restrained background skyline.
- Natural daylight first; lighting must preserve readable faces and materials on mobile screens.
- No floating buildings, disconnected props, oversized empty ground plane, or tiny protagonist.

## Character acceptance

- Coherent human anatomy and believable proportions.
- Distinct, authored face with readable eyes, nose, mouth and hair silhouette; no capsule, mannequin or primitive head as an accepted milestone.
- Clothing has believable fit, folds, material response and a consistent design language.
- Neutral standing pose, idle breathing/weight shift, walk start, walk loop and stop.
- Feet contact the ground; no visible sliding during the tested walk cycle.
- Face and body remain legible in the target third-person camera.

## Environment acceptance

- Ground, road and pavement form one continuous, level navigable space.
- Building modules align and meet the ground; no floating geometry or visible gaps at normal camera distance.
- Materials distinguish asphalt, concrete, glass, painted metal, wood and vegetation.
- Street props have purpose and consistent scale; avoid random prop clutter.
- Lighting, shadows and reflections are authored for the scene and tested on the target mobile performance tier.
- The scene communicates a lived-in place without relying on excessive asset density.

## Camera and controls

- Landscape-first presentation on Android.
- Touch movement and camera-look zones must not cover the character or important scene information.
- Windows keyboard/mouse mapping must provide equivalent movement and camera control.
- Camera collision prevents clipping through walls and large props.
- Camera sensitivity and UI scale are adjustable; touch targets remain comfortably usable.
- Keep the protagonist framed consistently while moving and turning.

## Performance tiers

Create explicit Android quality tiers only after measuring on representative devices:
- **Mobile baseline:** controlled material complexity, texture sizes, shadow cost, foliage density and draw calls.
- **Mobile enhanced:** higher-quality shadows/materials where device capability allows.
- **Windows:** scalable quality settings without changing gameplay behaviour.

Do not publish numerical performance claims until measured on actual target hardware. Record frame-time distribution, memory, load time and thermal behaviour during a repeatable walk-through.

## Screenshot evidence protocol

Every visual review package must identify the evidence type:
1. **Concept art:** generated or painted exploration; not evidence of implementation.
2. **Editor capture:** screenshot from Unreal Editor; evidence of scene setup, not runtime behaviour.
3. **Running build capture:** screenshot from an actual packaged/running build; evidence of the shown runtime state.
4. **Device capture:** screenshot/photo from a named physical device; evidence of that device only.

For each milestone, capture the same views where possible:
- Front three-quarter character view.
- Rear gameplay camera view at normal play distance.
- Street-level wide view showing ground/building alignment and depth.
- Walk/turn interaction view with controls visible.
- A second lighting condition only after the daylight baseline passes.

Each image must include commit/build identifier, engine version, platform, capture type and known limitations. Never label concept art as gameplay or editor output.

## Review gates

**Gate A — Character:** approved human proportions, face readability, clothing, standing pose and basic locomotion.

**Gate B — Street:** level continuous ground, believable building scale, coherent materials, lighting and readable depth.

**Gate C — Gameplay framing:** stable third-person camera, visible protagonist, touch and desktop controls, camera collision.

**Gate D — Device proof:** packaged Android and Windows builds, with measured performance and labelled captures from real targets.

A gate fails if its required evidence is absent. Do not compensate for a failed gate with extra screenshots or unrelated polish.

## Current blockers

- No Unreal project or Unreal Editor environment has yet been verified in this workspace.
- No licensed Unreal-capable build worker has been established.
- No packaged Unreal Android or Windows build exists.
- Therefore, no genuine Unreal editor, runtime or device screenshots can yet be produced.

The next implementation step remains verification of a lawful, affordable Unreal build route. No paid provider, account, repository connection or signing secret may be activated without the required adult review and explicit approval.
