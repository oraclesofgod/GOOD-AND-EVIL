# GOOD AND EVIL — Cross-Project Comparison Addendum
Date: 2026-12-21
Staging branch: audit/clean-production-source-register
Baseline: production/godot-clean-rebuild @ ffd8c3f07db75fa5625e88c7ac74f220cfa62c51
Status: audit evidence only; no wholesale source branch merges authorised.

## Comparison method
Each candidate was compared against the clean foundation baseline using Git commit comparison. The branches are divergent; changed-file lists indicate candidate scope, not proof that every changed file is safe to transplant. Binary assets need separate import, licence, size, and visual review. Workflows and project configuration must not be copied as incidental side effects.

## Candidate comparison

| Candidate | Exact source commit | Ahead / behind | Main candidate value | Decision |
|---|---|---:|---|---|
| Gameplay milestone | 4ef39d4bd6907639edcca463adbe3f292649e8e2 | 402 / 328 | Hero controller/visual, world runtime, NPC controller, camera/mobile input, save, tests, landing page, district assets and build tools | Highest-value broad source; cherry-pick reviewed components only |
| Mobile controls | da2e4a95503e3171f49b2820c076ba3f191b39b9 | 7 / 328 | Targeted mobile controls and hero visual changes; also carries district binary/tool changes | Narrow comparison candidate; do not merge branch |
| Character assembly | 30ec08c9989e1075b4232976a13ee722981136d9 | 26 / 327 | Character appearance, asset catalog, assembler, asset definitions, regression tests and integration register | Preserve and port as a coherent character subsystem after asset review |
| Production runtime recovery | a8039cd683e8c6b8876d444f8e071b45f40c7151 | 181 / 335 | Character runtime, world clock, location/NPC registries, event bus, NPC life/social/work/reaction systems, vehicle controller, landing page, updater and recovery district plan | High-priority subsystem source; inspect contracts/dependencies before migration |
| District density | b045c6c5c0bd430f59f0c9f7b1aa83fbc1bd33a1 | 4 / 328 | District GLB and build-tool changes | Review binary and build outputs independently; not a standalone merge |
| District milestone | 53bd7c29bd181c05805df8feb6b7c6c2e638fee5 | 402 / 328 | Rich district manifests, desktop/mobile district assets, environment and visual capture/acceptance tooling | Candidate for world-art migration after provenance, licensing, import and mobile-performance checks |
| Permanent updater | e5d15dea39eb5cc71174666dd5bb01971e124afc | 567 / 328 | Multiple updater managers, native Android plugin variants, signed manifest, landing/update interface, audit tools | Do not copy wholesale; competing updater contracts must be reconciled |
| Mandatory updater | fcd933ebfbc390860b8d5b91dd3ec66bd8a54df1 | 54 / 328 | Mandatory update checker, Kotlin installer plugin, update manifest and Android build changes | Native installer candidate; verify API contract and package/signing identity |
| FileProvider validation | ecbf6414a813a7af739761df0262800f6d66d7fd | 79 / 328 | Installer plugin with explicit FileProvider class, manifest/provider paths and revised update checker | Strongest native installer candidate for focused review; not accepted until end-to-end Android test |

## Confirmed architectural findings

1. The broad gameplay milestone includes meaningful work beyond the currently clean vertical slice: a more advanced hero visual/controller, NPC controller, expanded world runtime, landing page, and a district build pipeline. This must be inventoried file-by-file before migration.
2. The recovery runtime candidate includes intended world foundations: world clock, location registry, NPC registry, world event bus, NPC life/social/work/reaction/population systems, vehicle controller, and character runtime. These are separate subsystems with dependencies and must be migrated in dependency order.
3. The character-assembly branch is a coherent subsystem candidate (catalog, definitions, appearance, assembler and tests). Preserve it as a unit, but asset provenance and rig compatibility remain acceptance gates.
4. The updater is fragmented across at least three native/plugin implementations and several GDScript managers. The permanent-updater branch contains overlapping app/resource update managers; the mandatory-updater branch adds a different Kotlin plugin; the FileProvider branch changes the native class and provider contract. No updater implementation is accepted merely because it compiles.
5. District work includes binary GLB changes and generated manifests. Git diff statistics cannot validate visual quality, file integrity, mobile suitability, or licensing. Each selected asset requires explicit validation.
6. The compared branches are substantially divergent (roughly 327–335 commits behind the clean baseline in most cases). Whole-branch merges risk reintroducing obsolete project settings, workflow changes, removed prototypes, and conflicting source trees.

## Migration decisions

- Keep the clean new-game project as the integration destination for the audit stage.
- Preserve the milestone branch as the broad source-of-truth candidate for gameplay evolution; select individual files and assets by dependency graph, not branch recency alone.
- Port world simulation and NPC systems from the recovery runtime only after recording every preload, autoload, scene, signal, and resource dependency.
- Port the character subsystem as one reviewed package; do not replace the player scene with a capsule or unrelated rig.
- Treat district assets as a separate content migration, not as proof of final visual acceptance.
- Consolidate updater into one GDScript coordinator + one Android installer plugin contract + one signed manifest schema. The FileProvider candidate is the preferred native starting point for review, not yet a production selection.
- Keep all frozen and non-frozen history intact in source references. No source branch is to be deleted or rewritten during migration.

## Still required before integration

- Full path inventory of each selected candidate, including scenes, resources, autoloads, project settings, build workflows and binary assets.
- Dependency graph for hero/character, world/NPC, district, landing page and updater subsystems.
- Asset licence/provenance and Android/mobile import checks.
- Runtime acceptance tests for concurrent input, character rig/animation, NPC simulation, world clock, save migration, district rendering and update installation.
- New destination repository creation and a verified initial import. The current GitHub connector can write to existing repositories but does not expose repository creation; this staging branch is not the new production repository.