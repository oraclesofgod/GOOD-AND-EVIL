# Development Governance and Release Gates

Status: Proposed operating contract for GOOD AND EVIL.
Applies to: all new production runtime work and all future platform releases.
Source branch: planning/master-foundation-documents.

## 1. One source of truth

- GitHub is the canonical source of truth for source code, decisions, build definitions, and release records.
- Every production change is made on a named feature branch from the approved production baseline.
- No direct commits to the production branch or release branch.
- Every change is reviewed as a pull request with a bounded scope, linked acceptance criteria, and automated evidence.
- The team must explicitly designate one canonical production branch before runtime migration begins. Until then, no branch is silently treated as the production truth.
- The legacy Godot project remains preserved and read-only for reference until the replacement passes its migration and release gates.

## 2. No user-facing update loop during development

- Developers and CI may build and test frequently; the user is not asked to install every development build.
- Development builds are internal artifacts, clearly marked non-release, and never presented as finished updates.
- User preview builds are produced only at agreed milestone gates after automated checks and internal acceptance are green.
- A failed gate blocks promotion. It does not trigger an improvised patch directly on the last known good build.
- Each preview is a single, named, immutable milestone artifact with a commit SHA, build number, platform, configuration, and checksum.
- The user is asked to install only a milestone preview when visual or device-specific judgement is genuinely required.

## 3. Required change contract

Every feature or system change must include:
1. Purpose and user-visible behaviour.
2. Owning module and explicit dependencies.
3. Public interfaces, events, data contracts, and versioning impact.
4. Failure states, recovery behaviour, and logging.
5. Save-data and network compatibility impact.
6. Performance and memory budget impact for Android and Windows.
7. Automated tests and objective acceptance criteria.
8. Migration and rollback plan where persistent data or installed clients are affected.

No hidden cross-module dependencies, duplicate sources of truth, or unversioned save/network formats are permitted.

## 4. Automated quality pipeline

Before a pull request can be accepted:
- Static validation, formatting, linting, and project/configuration checks pass.
- Unit and contract tests pass for affected modules.
- Integration tests pass across module boundaries.
- Content/import checks validate required assets, references, licences, and platform variants.
- Save/load compatibility tests cover current and previous supported save schema versions.
- Android and Windows build/package checks pass for the approved target configurations.
- Security, privacy, entitlement, and purchase flows are tested with non-production test services.
- Performance budgets are checked against agreed representative hardware.

Tests must be deterministic where practical, retain logs and reports, and fail closed when required evidence is missing. Flaky tests must be fixed or quarantined with an owner and expiry; they must not be silently ignored.

## 5. Build and release promotion

Use a one-way promotion path:

feature branch -> pull request -> automated validation -> integration branch -> milestone candidate -> acceptance -> signed release.

- Build once per commit/configuration and promote the same immutable artifact; do not rebuild a different binary and call it the same candidate.
- Release artifacts are traceable to source commit, toolchain version, dependencies, content manifest, signing identity, and build configuration.
- Signing keys and production credentials are never committed to the repository.
- Release channels are distinct: internal CI, milestone preview, and public release.
- A release is not published until both platform packages pass their respective checks and the release manifest is complete.
- Rollback means reverting code/configuration to a known-good release or disabling a controlled feature; it must not destroy or silently downgrade user data.

## 6. Data and compatibility discipline

- Save data, downloadable content manifests, account records, and network messages have explicit schemas and versions.
- Schema changes require forward migration tests, backup/recovery strategy, and compatibility rules.
- Offline progress is authoritative on-device until synchronised; sync conflicts are detected and resolved without silently overwriting progress.
- Content packs are versioned, integrity-checked, dependency-declared, and independently installable/removable where safe.
- Online services must be optional for offline story access except where a feature genuinely requires server authority.

## 7. Platform acceptance

Android and Windows are first-release targets. Each has a declared minimum specification, quality tiers, input model, install/update path, and test matrix.

- Android checks include ABI, minimum/target SDK, package identity, signing continuity, storage, offline launch, lifecycle, thermal/performance behaviour, and supported device profiles.
- Windows checks include architecture, graphics feature level, controller/keyboard input, installer/package integrity, save paths, and clean launch.
- A platform is not declared supported solely because a package was generated. It must pass launch, core-loop, persistence, and recovery acceptance on representative target hardware.

## 8. Milestone acceptance and user involvement

The user reviews creative direction and completed milestone outcomes—not routine compiler output or every commit.

A milestone is ready for user preview only when:
- Its scope is complete.
- All mandatory automated gates pass.
- Known limitations are documented honestly.
- The exact preview artifact is available and traceable.
- The team can explain what changed and what was verified.

If any of these conditions is false, the milestone remains in development and is not presented as ready.

## 9. No false completion

A code change, successful workflow, generated package, emulator launch, or screenshot is evidence only for the specific thing it verifies. None alone proves the whole game is complete or compatible.

Report separately:
- implemented;
- automated checks passed;
- built/package generated;
- emulator/device tested;
- user acceptance completed.

Never collapse these into a single claim of "done".
