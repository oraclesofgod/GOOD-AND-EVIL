# GOOD AND EVIL — Source Migration Ledger

No source files or binary assets have been migrated by this ledger yet. Each row must be completed before copying an implementation into the new production repository.

| Migration ID | System | Source repository | Source branch / commit | Source paths | Destination | License / provenance | Decision | Validation |
|---|---|---|---|---|---|---|---|---|
| MIG-001 | Clean project architecture | `oraclesofgod/GOOD-AND-EVIL` | `production/godot-clean-rebuild` / `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51` | `new-game/**` | New repository root | First-party project source | Selected as architectural starting point | Import, boot, all clean-project tests |
| MIG-002 | Corrected hero movement | Same | `work/milestone-01-gameplay-delivery` / `4ef39d4bd6907639edcca463adbe3f292649e8e2` | `game/scripts/hero_controller.gd` | New player locomotion module | First-party project source | Port selected logic; do not copy whole controller | Camera basis, movement, jump and animation tests |
| MIG-003 | Responsive mobile controls | Same | `upgrade/mobile-first-control-foundation` / `da2e4a95503e3171f49b2820c076ba3f191b39b9` | `game/scripts/mobile_controls.gd`, joystick and camera-pad dependencies | New input presentation layer | First-party project source | Reference implementation; redesign around unified input router | Multi-touch concurrency matrix |
| MIG-004 | Mobile camera gestures | Same | `work/milestone-01-gameplay-delivery` / `4ef39d4bd6907639edcca463adbe3f292649e8e2` | `game/scripts/mobile_camera_pad.gd` | New touch gesture adapter | First-party project source | Port pointer/pinch behavior after review | Look, pinch and movement concurrency |
| MIG-005 | Character appearance and assembly | Same | `integration/unified-production-foundation` / `30ec08c9989e1075b4232976a13ee722981136d9` | `game/scripts/character/**`, related tests and save changes | New character domain | First-party project source | Candidate; dependency review required | Male/female rig and persistence tests |
| MIG-006 | Character profile runtime | Same | `recovery/production-baseline` / `a8039cd683e8c6b8876d444f8e071b45f40c7151` | `game/scripts/character_runtime.gd` and asset references | New character profile service | First-party project source; referenced model licenses separate | Use data model only after asset paths resolved | Profile, save/load and missing-asset behavior |
| MIG-007 | District geometry | Same | `upgrade/district-envelope-density` / `b045c6c5c0bd430f59f0c9f7b1aa83fbc1bd33a1`; `milestone/01-city-environment` / `53bd7c29bd181c05805df8feb6b7c6c2e638fee5` | District builder, manifests, GLBs and source assets | New world asset pipeline | Must inspect every source asset license and attribution | Candidate only; no binary selected yet | Reproducible render, geometry, performance and visual sign-off |
| MIG-008 | World and NPC simulation | Same | `recovery/production-baseline` / `a8039cd683e8c6b8876d444f8e071b45f40c7151` | `game/scripts/foundation/**`, `game/scripts/npc/**`, `game/scripts/world_runtime.gd` | New world simulation services | First-party project source | Select service-by-service after dependency graph | Determinism, save, offline and performance tests |
| MIG-009 | APK updater | Same | `feature/permanent-in-app-updater` / `e5d15dea39eb5cc71174666dd5bb01971e124afc`; `feature/mandatory-in-app-updater` / `fcd933ebfbc390860b8d5b91dd3ec66bd8a54df1`; `fix/android-fileprovider-mobile-validation` / `ecbf6414a813a7af739761df0262800f6d66d7fd` | Updater scripts, plugin, Gradle and manifest files | New updater module | First-party project source; signing key must remain private | Reimplement against one contract; no wholesale copy | Manifest, bridge, hash, certificate, install and return checks |
| MIG-010 | Signed content packs | Same | `production/godot-clean-rebuild` / `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51` | `new-game/scripts/updates/**`, `new-game/tools/**`, tests | New content update module | First-party project source; key material not committed | Candidate foundation | Signature, path traversal, hash, rollback and atomic activation |

## Copying rules

- Record the exact blob SHA for every copied text file and Git LFS pointer.
- For each binary, record source URL/repository, original author, license text, attribution obligations, hash, dimensions/format and engine import settings.
- Never copy signing keystores, passwords, access tokens, local export credentials, `.godot/` caches or generated APKs into source.
- If a file has unresolved dependencies, either migrate the dependency and its tests or rewrite the interface; do not leave dangling references.
- Keep this ledger updated in the same commit as each migration batch.
