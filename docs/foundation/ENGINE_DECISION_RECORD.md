# GOOD AND EVIL — Engine Decision Record

**Decision ID:** ADR-001  
**Version:** 1.0  
**Status:** Unreal Engine 5 selected as target; migration conditional on technical proof  
**Date:** 2026-12-13

---

## 1. Decision

GOOD AND EVIL will target **Unreal Engine 5** as its intended production engine.

This is the chosen direction, not an unconditional claim that every required tool, asset, licence, build worker or test device is already accessible. Before migrating the production game, the team must prove the full Android-and-PC build workflow using resources actually available.

## 2. Why Unreal

Unreal is selected because its integrated toolset is a strong fit for the game's ambitions:
- High-quality real-time 3D rendering and cinematic presentation.
- Character, animation, rigging and facial-performance workflows.
- Sequencer for authored cinematics and event explanations.
- Large-world and asset-streaming capabilities.
- Data-oriented simulation options such as MassEntity.
- A broad ecosystem of official documentation, learning resources and third-party tools.

These capabilities are not a guarantee of performance on every Android device. They must be configured, profiled and selectively used.

## 3. The user's operating requirement

The user is not expected to manually operate Unreal Editor, configure Android toolchains, package builds or debug platform compatibility on their personal PC.

The intended workflow is remote/automated wherever practical:
- Source changes through controlled repository workflows.
- Remote Unreal build workers or a managed build environment.
- Automated PC and Android packaging.
- Automated smoke tests and artifact publication.
- Physical-device validation arranged through accessible test hardware or a managed device-testing service.
- User previews meaningful, verified builds rather than intermediate technical states.

If a required step cannot be automated or accessed, the blocker must be explained specifically. Do not disguise a manual requirement as completed automation.

## 4. Access inventory to verify

| Dependency | Required evidence | Status at decision |
|---|---|---|
| Unreal Engine 5 source/editor toolchain | Exact version and usable build environment | Not yet verified |
| Unreal licence / EULA acceptance | Account and permitted usage confirmed | Not yet verified |
| Remote CPU/GPU build capacity | Successful representative build | Not yet verified |
| Android SDK, NDK and JDK | Pinned compatible versions and successful package | Not yet verified |
| Windows build toolchain | Successful packaged Windows build | Not yet verified |
| Android signing | Secure credential custody and signed test package | Not yet verified |
| Physical Android device testing | Results from representative devices | Not yet verified |
| PC hardware testing | Results from representative configurations | Not yet verified |
| Fab/Marketplace assets | Individual asset licence and redistribution rights | Per-asset review required |
| MetaHuman or equivalent pipeline | Authoring access, runtime constraints and Android performance | Not yet verified |
| Large asset storage | Versioned storage, bandwidth and cost plan | Not yet verified |

A documentation website or GitHub integration is not proof of access to the Unreal Editor, proprietary assets, a GPU workstation or physical test devices.

## 5. Android and PC proof project

Before migrating production source, create a small proof project with:
1. One representative human character with a production-intent rig.
2. A compact environment with representative materials and lighting.
3. Third-person camera and movement.
4. Touch input and mobile UI.
5. Keyboard/mouse and controller input.
6. One simple NPC behaviour loop.
7. A local save/load operation.
8. One short Sequencer cinematic.
9. A Windows package.
10. An Android package.

The same source project must build for both platforms. Capture logs, package sizes, frame-time data, memory use, load times and known limitations.

### Pass criteria
- Both packages build from the same pinned project revision.
- The Android package installs and launches on a real supported device.
- The Windows package launches on a representative PC.
- Core movement, camera and UI work with each platform's input.
- Save/load works on both.
- No critical crash or data-loss issue occurs during the test.
- Performance is measured against a declared device tier.
- Build and packaging steps are repeatable without requiring the user to manually operate a PC editor.

If this proof fails, diagnose the specific cause and evaluate a revised Unreal configuration or alternative delivery architecture before migration. Do not silently revert to another engine or claim success.

## 6. Asset strategy

Use a mix of:
- Original assets created for GOOD AND EVIL.
- Officially licensed engine ecosystem assets.
- Commissioned assets where needed.
- Carefully reviewed procedural tools for appropriate content.

Each asset must have provenance, licence and redistribution rights recorded. Free download does not mean unrestricted commercial use. Avoid building a visually incoherent world from unrelated asset packs.

## 7. Character strategy

MetaHuman is a candidate for high-fidelity character authoring, not a blanket requirement for every NPC or every device. Use tiered character pipelines:
- Hero and close-up characters receive the highest detail budget.
- Nearby NPCs use optimised rigs/materials and animation budgets.
- Distant crowds use lower-cost representations or aggregate simulation.

The pipeline must be evaluated on Android. A high-end PC authoring tool may be used remotely if available, but runtime assets must be profiled and optimised for mobile. If MetaHuman authoring or licensing is unavailable, choose a legally usable alternative that meets the approved visual target.

## 8. Build and infrastructure policy

The preferred solution is a managed remote build environment with pinned engine and platform dependencies. GitHub Actions may orchestrate jobs, but GitHub Actions alone does not guarantee that an Unreal-capable worker or licence is available. The build runner must be provisioned and tested.

Before enabling paid cloud resources, estimate build frequency, storage, egress, GPU/CPU requirements and ongoing cost. Do not incur recurring charges without approval.

Signing keys and credentials must be stored as protected secrets, never committed to the repository or exposed in build logs.

## 9. Current repository state and migration safety

The repository's default `main` branch remains a compatibility endpoint for older Android installations. The `production/unreal-clean-start` branch is the isolated Unreal production workspace. Historical Godot branches and releases are retained for compatibility, recovery and reference; they are not active production dependencies.

Therefore:
- Foundation documents are being adopted into `production/unreal-clean-start` as the approved planning baseline.
- Do not import legacy Godot runtime code, project settings, plugins, workflows or updater components into the Unreal workspace.
- Do not delete historical branches, releases or compatibility infrastructure without a separate migration and sunset decision.
- The Unreal product receives independently defined package identity, signing, saves, manifests and update channels.
- Preserve old Android package identity, signing lineage and recoverable release artifacts for existing installations until a safe migration path is proven.

## 10. Consequences

### Positive
- Clear technical target for research and planning.
- Strong integrated cinematic and 3D production toolset.
- Architecture can be designed around shared Android/PC source and tiered rendering.
- Modular simulation and content systems can be established before expanding scope.

### Costs and risks
- Engine and asset storage footprint can be substantial.
- High-fidelity character authoring can require powerful remote hardware.
- Android optimisation and packaging require specialised toolchain setup.
- Some marketplace assets or services may have separate licence/cost constraints.
- Remote build capacity and physical device coverage must be secured.

## 11. Review trigger

Revisit this decision only if the proof project demonstrates that the required Android/PC workflow is not viable with accessible, sustainable resources, or if material licensing/performance constraints emerge. Any change must be evidence-based and recorded as a new decision; it must not be made merely for convenience.
