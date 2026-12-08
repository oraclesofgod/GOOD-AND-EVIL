# Foundation Decisions

This document records decisions that constrain early development. Update it when evidence changes a decision.

## 1. Source of truth

**Decision:** GitHub is the source of truth. The active implementation branch is `milestone/01-city-environment`; `main` is preserved and is not the current working branch.

**Consequences:** All project changes are committed to the active game branch. Lovable and Vercel are not part of the current native-game workflow.

## 2. Independent game boundary

**Decision:** GOOD AND EVIL is built as an independent game. It must not depend on Elohim's Bible being online to run.

**Consequences:**
- Early development uses local/mock player identity and mock reward transactions.
- Game progression and game-owned data remain separate.
- Future shared member identity and Depths support are integrations, not a reason to couple the game to Bible production services now.
- No existing Bible database or production service is to be modified as part of this phase.

## 3. Mobile-first, cross-platform quality

**Decision:** Mobile is the primary platform, with Android and iPhone treated as first-class targets. PC is also a supported platform, not the "real game" while mobile receives a reduced version.

**Consequences:**
- Design controls, camera, interface, loading, memory use, thermal behaviour, battery use, and world streaming around mobile from the beginning.
- Use device capability tiers so visual quality and performance adapt responsibly across phones; do not assume every phone can run the same settings.
- The quality target is a convincing, immersive 3D experience—not merely a game that launches on a phone.
- Browser previews are not part of the production runtime and do not replace native-device performance tests.
- Engine selection must account for Android and iOS export paths, real-device profiling, and long-term PC support.
- Test the First Living District on representative Android and iPhone hardware before declaring the mobile experience ready.

## 4. Engine decision

**Status:** Godot 4.4.1 is the current native game runtime.

The browser-based Three.js prototype has been retired and removed from the active branch. The game is built and packaged from `game/` as a native Godot project. Android is the immediate delivery target; desktop and iOS require their own platform acceptance before release. The decision criteria are:
- Native Android and iOS build feasibility and real-device performance.
- Achievable third-person 3D presentation.
- World interaction and character-controller quality.
- Asset and memory footprint, frame pacing, heat, and battery behaviour.
- Development iteration speed using cloud resources rather than the user's constrained PC.
- Save/persistence design and a credible future multiplayer architecture.
- Long-term maintainability and licensing.

Do not commit to a large implementation before the spike produces evidence. A browser-only result is not sufficient evidence for a native mobile game decision.

## 5. First milestone

**Decision:** Build one polished vertical slice: **The First Living District**.

The first slice should prove the player controller, camera, environment quality, interaction loop, a small number of NPC behaviours, a narrative encounter, local save/load, and target-device performance. It should not pretend to deliver a complete open world or multiplayer.

## 6. Quality gate

A feature is not complete because it exists. It must be coherent, usable, tested, performant within the target constraints, and consistent with the game's creative direction. If the available resources cannot support a feature at the required quality, reduce scope or defer it—do not ship a weak placeholder as finished work.
