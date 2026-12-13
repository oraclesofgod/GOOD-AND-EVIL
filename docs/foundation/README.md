# GOOD AND EVIL — Foundation Document Set

**Status:** Planning baseline, version 1.0  
**Branch:** `planning/master-foundation-documents`  
**Source baseline:** `production/visual-foundation-reset`  
**Last updated:** 2026-12-13

This document set establishes the approved creative direction, proposed system architecture, production rules, and engine decision gates for GOOD AND EVIL.

## Documents

1. [Master Game Design Document](MASTER_GAME_DESIGN_DOCUMENT.md) — the player experience, world, narrative, systems, modes, content and monetisation.
2. [Master Technical Architecture](MASTER_TECHNICAL_ARCHITECTURE.md) — engine strategy, modular systems, simulation, save/sync, downloadable content, multiplayer, cinematics and platform delivery.
3. [Production & Quality Standard](PRODUCTION_QUALITY_STANDARD.md) — production workflow, performance targets, compatibility matrix, quality gates, testing and release rules.
4. [Engine Decision Record](ENGINE_DECISION_RECORD.md) — why Unreal Engine 5 is the selected target, what access is required, and the proof required before migration.

## Authority and status

- GitHub is the source of truth.
- This branch is documentation-only. It does not replace or merge into the active game source.
- The existing Godot project and historical builds remain preserved until a verified migration plan and recovery point exist.
- Unreal Engine 5 is the selected production target in principle. Final migration is gated by the technical proof in the Engine Decision Record.
- A feature marked **Planned** is not implemented. A feature marked **Verified** must have passing evidence attached.
- The documents are living specifications. Amendments are versioned and recorded; implementation may reveal justified changes.

## Decision labels

- **Confirmed:** explicitly agreed product direction.
- **Recommended:** professional design recommendation, awaiting approval where it affects product policy.
- **Open:** needs a decision or technical proof.
- **Constraint:** a non-negotiable requirement or external limitation.

## Non-negotiable standard

Excellence is the standard. We do not expand a system merely because we can make it exist. We expand it when we can make it good. No placeholder-quality final features, careless interfaces, unnecessary compromises, or claims that unfinished work is complete.
