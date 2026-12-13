# Foundation Operating Rules

## Project boundary
This branch is the clean Unreal production workspace. It contains no Godot runtime source, old updater implementation, legacy project settings, or old build workflow. Legacy source and published artifacts remain in historical branches/releases solely for preservation and support decisions.

## Development workflow
1. Every change starts from a named feature branch based on this approved production workspace.
2. Each pull request declares purpose, module ownership, dependencies, interfaces, failure handling, save/network compatibility, performance budgets, tests, and acceptance criteria.
3. Automated validation runs on pull requests. A failed gate blocks promotion.
4. Integration builds are internal artifacts; the user is not asked to install each commit.
5. Only completed, verified milestone candidates are offered for user preview.
6. A release artifact is immutable and traceable to source commit, engine/toolchain version, dependency manifest, content manifest, platform, and checksum.

## Required quality gates
- Static checks, module contract tests, integration tests, asset and licence validation.
- Save/load migration and recovery tests.
- Android and Windows package validation.
- Security, privacy, entitlement, and update integrity checks.
- Performance and memory checks against declared target hardware.
- Actual platform install, launch, save, resume, update and recovery checks before release.

## User preview policy
The user should review completed milestones, not routine development updates. A preview is offered only after its scope is complete, automated gates pass, its exact artifact is traceable, and known limitations are disclosed.

## No false completion
Report separately what is implemented, what automated tests passed, what was packaged, what was tested on emulator/device, and what the user accepted. A successful compile or workflow is not proof of a complete game.
