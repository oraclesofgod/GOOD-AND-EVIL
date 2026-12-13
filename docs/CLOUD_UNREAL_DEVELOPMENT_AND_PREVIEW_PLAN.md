# Cloud Unreal Development and Preview Plan

**Reviewed:** 2026-12-13  
**Target branch:** `production/unreal-clean-start`  
**Decision:** Preserve GitHub as source of truth. Do not activate a paid cloud workstation or connect external accounts until the required adult review and approval are complete.

## 1. What the previous Godot workflow actually used

The earlier GOOD AND EVIL workflow was cloud automation, not a hosted interactive Godot Editor:

1. GitHub held the source code.
2. GitHub Actions ran Godot 4.4.1 headless import/smoke validation.
3. GitHub Actions also built a separate Three.js browser preview.
4. GitHub Pages published that browser preview, which could be opened on the phone.
5. The browser preview included a third-person camera and touch controls. The Godot native game remained a separate workstream.

This distinction matters: GitHub Actions provided repeatable cloud jobs, while GitHub Pages provided the browser preview. It did not give us a remote graphical Godot Editor.

## 2. Closest Unreal equivalent: a three-part workflow

### A. GitHub Actions — automated checks

Keep GitHub as the source of truth and use Actions for:
- portable C++ tests and repository structure checks (already in place);
- later UnrealBuildTool/AutomationTool jobs when a lawful, correctly licensed UE 5.9 installation and compatible runner are available;
- storing logs, checksums and build metadata with each run.

A standard hosted CI runner is an automation worker, not an interactive Unreal Editor desktop. It must not be described as a complete editor workstation. Unreal builds also require the correct engine installation, platform toolchains, storage and licensing setup.

### B. Remote GPU workstation — actual Unreal Editor

For full visual development, the technical shape is a cloud Windows workstation with:
- a supported UE 5.9 installation and project dependencies;
- GPU-accelerated desktop rendering;
- remote desktop access from the user's device;
- Windows and Android toolchains as appropriate;
- secure repository access and protected build secrets;
- persistent project storage and reproducible snapshots.

AWS publishes a reference architecture for a GPU-accelerated Unreal production workstation accessed remotely, with build acceleration and version control as separate services. This proves the architecture is technically possible; it does not mean an instance is already provisioned or affordable for this project.

No workstation has been created. Do not launch paid compute, create a billing account, connect GitHub, upload project source or enter payment details as part of this plan. Any service contract or spending requires an eligible adult to review the provider's age requirements, terms, privacy, total costs and cancellation conditions first.

### C. Browser preview — possible additional preview path

Unreal Engine 5.9 release notes describe an experimental WebAssembly/WebGPU target with mouse/keyboard, controller and touch support. The release notes currently limit this experimental feature to code-based projects.

This may eventually let us publish a lightweight browser preview through a static host such as GitHub Pages, similar to the old preview workflow. It is not a replacement for Android APK packaging, and we must first prove that our exact project, plugins, rendering path and assets are compatible. Do not promise that the current project can already produce this build.

## 3. What each layer does — and does not do

| Layer | Purpose | Does not provide by itself |
|---|---|---|
| GitHub repository | Source of truth and reviewable changes | Unreal Editor or GPU |
| GitHub Actions | Automated tests/build jobs | Interactive editor desktop |
| Cloud GPU workstation | Interactive Unreal Editor and local packaging tools | Automatic phone testing unless a device/test route is separately arranged |
| Browser preview | Quick review on a phone/browser if UE Web export is compatible | Native Android APK or proof of device performance |
| Physical device test | Real touch/controller/performance verification | A substitute for repeatable build logs |

## 4. Recommended order

1. Keep the existing Unreal branch and legacy Godot branch isolated and safe.
2. Continue GitHub-hosted portable tests; do not add more unverified runtime features while the engine route is blocked.
3. Verify whether a lawful, age-eligible, affordable UE 5.9 remote GPU workstation can be made available. Obtain a written quote and exact technical specification before any commitment.
4. In parallel, verify the UE 5.9 experimental web target against a minimal code-only proof project. Treat this as optional browser preview, not the production platform.
5. Once a workstation is approved and available, open the actual project in UE 5.9, compile, fix real errors, create the first compact playable slice and produce labelled Editor/build evidence.
6. Use the workstation/automation pipeline to package Windows and Android, then test on real devices with logs and checksums.

## 5. Acceptance gates

The cloud route is not considered proven until all applicable evidence exists:
- UE 5.9 Editor opens the project on the remote workstation.
- UnrealBuildTool compiles the project successfully.
- The first playable slice runs in the editor.
- Windows package builds and launches.
- Android package builds, installs and launches on a supported physical device.
- Logs, commit SHA, engine version, package hashes and repeatability notes are retained.
- Any browser preview is labelled experimental and is not confused with a native build.

## 6. Current status

- Previous Godot cloud workflow: GitHub Actions + headless Godot checks + Three.js browser build + GitHub Pages preview.
- Current Unreal workflow: GitHub repository + portable CMake tests + structure validation; no verified UE 5.9 Editor workstation or native package yet.
- UE 5.9 UBACloud: experimental remote C++ compile acceleration, not a complete editor workstation.
- UE 5.9 Web target: experimental and currently documented for code-based projects only; compatibility with this game is unproven.
- AWS reference architecture: proves a cloud GPU workstation pattern exists; no project infrastructure has been deployed and no cost is approved.

## Sources

- Epic, Unreal Engine 5.9 Release Notes: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes
- Epic, Horde / Unreal Build Accelerator remote compilation: https://dev.epicgames.com/documentation/unreal-engine/horde-unreal-build-accelerator-and-remote-compilation-tutorial-for-unreal-engine
- AWS, Guidance for a Game Production Environment on AWS: https://docs.aws.amazon.com/solutions/game-production-environment-on-aws/
- GitHub, Self-hosted runner requirements: https://docs.github.com/en/actions/reference/runners/self-hosted-runners

This document is an architecture and decision plan, not evidence that a cloud workstation, editor session, Unreal build or device test has been completed.
