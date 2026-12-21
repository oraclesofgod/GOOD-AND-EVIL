# GOOD AND EVIL

An original, contemporary 3D open-world life simulation and adventure game. Its deeper creative roots are Christian and God-centred, but GOOD AND EVIL is not presented as a religious-game genre.

**GitHub is the source of truth.** Development is independent of Elohim's Bible. Any shared identity or Depths integration is a later, deliberate phase.

## Non-negotiable quality standard

**Excellence is the standard.** We do not expand a system merely because we can make it exist. We expand it when we can make it good.

- No placeholder-quality final features.
- No capsule or mannequin presented as the protagonist.
- No greybox or primitive-generated buildings presented as the finished district.
- No unrelated asset packs assembled into a visually incoherent city.
- No unlicensed assets.
- No endless incremental upgrades to a foundation that fails the approved target.
- No claiming unfinished work is complete.

## Creative direction

GOOD AND EVIL is a living, connected world rather than a disconnected mission list. Players should be able to explore, build a life, form relationships and community, work, discover stories, and make choices with meaningful consequences.

Christian and God-centred roots inform the deeper themes of truth, grace, consequence, redemption and human choice. The game remains a broad fictional life-and-adventure experience rather than a religious-game label. Fictional stories must never be presented as actual biblical events; Scripture remains authoritative where biblical material is used.

## Visual target

The supplied gameplay reference is the visual benchmark: a convincing third-person human protagonist in a detailed, contemporary tropical/coastal city district with coherent architecture, landscaped properties, roads, vehicles, pedestrians, rich materials, natural lighting, and a polished mobile HUD.

This is a target for quality and composition, not permission to copy another game's proprietary characters, UI, models, or assets.

The first district must feel like a real, inhabited place. Its scope can be compact, but its assets, composition, lighting, and character presentation must be deliberate and convincing.

## Development principles

- Android-first play and testing against the Google Pixel 6a target.
- Keep source assets and production tools manageable for the available development hardware.
- Establish a polished, playable vertical slice before expanding the world.
- Keep game progression and game data independent.
- Use mock identity and reward transactions during early development.
- Any future shared Elohim's Bible identity or Depths integration must be server-validated and secure.
- Do not connect Vercel or production Bible services during this initial phase.

## First quality milestone: The First Living District

A compact but convincing neighbourhood featuring:
- An approved, fully modelled and rigged protagonist with suitable materials and locomotion animation.
- A coherent environment made from inspected, licensed, production-quality assets.
- A polished third-person camera and responsive mobile controls.
- Vehicles, pedestrians, and purposeful interactions.
- An introductory narrative encounter and meaningful, safe choices.
- Saved local progression.
- Performance testing on the target Android device.

The milestone is not complete until it is genuinely playable, stable, and visually reviewed. A large empty map, fake multiplayer, or unfinished systems do not count.

## Engine and runtime

Godot is the current native-engine candidate in the clean `game/` project. It is not yet irrevocably locked. The production reset branch must verify its asset import, character pipeline, visual quality, Android packaging, and device performance before the engine decision is final.

## Branch policy

- `main`: preserved; not the active rebuild work area.
- `production/rebuild-foundation`: preserved as the earlier clean-rebuild attempt; frozen for reference.
- `production/visual-foundation-reset`: frozen production reference; do not modify.
- `recovery/production-baseline`: active isolated recovery and validation branch.
- `prototypes/threejs/` and `prototypes/godot/`: frozen references only; not production runtime sources.

Do not merge the reset branch into `main` until the visual, gameplay, licence, and Android acceptance gates are met.

## Repository

- GitHub source of truth: `oraclesofgod/GOOD-AND-EVIL`
- Default branch: `main`
- Vercel: not connected to this game project at this stage. The in-game title screen is separate from any future public marketing website.
- Lovable: not used for editing or committing.
