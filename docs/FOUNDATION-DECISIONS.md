# Foundation Decisions

This document records decisions that constrain early development. Update it when evidence changes a decision.

## 1. Source of truth

**Decision:** GitHub is the source of truth. The repository's `main` branch is the canonical work field.

**Consequences:** All project changes are committed here. Lovable is not an editing or commit surface. Vercel is not part of the initial workflow.

## 2. Independent game boundary

**Decision:** GOOD AND EVIL is built as an independent game. It must not depend on Elohim's Bible being online to run.

**Consequences:**
- Early development uses local/mock player identity and mock reward transactions.
- Game progression and game-owned data remain separate.
- Future shared member identity and Depths support are integrations, not a reason to couple the game to Bible production services now.
- No existing Bible database or production service is to be modified as part of this phase.

## 3. Engine selection is open

**Status:** Not decided.

Godot and a browser-based Three.js approach are candidates for a measured feasibility comparison. The decision criteria are:
- Android build and real-device performance.
- Achievable third-person 3D presentation.
- World interaction and character-controller quality.
- Asset and memory footprint.
- Development iteration speed on constrained hardware.
- Save/persistence design and a credible future multiplayer architecture.
- Long-term maintainability and licensing.

Do not commit to a large implementation before the spike produces evidence.

## 4. First milestone

**Decision:** Build one polished vertical slice: **The First Living District**.

The first slice should prove the player controller, camera, environment quality, interaction loop, a small number of NPC behaviours, a narrative encounter, local save/load, and target-device performance. It should not pretend to deliver a complete open world or multiplayer.

## 5. Quality gate

A feature is not complete because it exists. It must be coherent, usable, tested, performant within the target constraints, and consistent with the game's creative direction. If the available resources cannot support a feature at the required quality, reduce scope or defer it—do not ship a weak placeholder as finished work.
