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

### A. GitHub Actions — first no-new-infrastructure experiment

This is the closest low-cost analogue to the earlier Godot workflow and should be tested before buying a workstation.

GitHub currently documents standard hosted Windows runners for public repositories as free and unlimited, with 4 CPUs, 16 GB RAM and 14 GB SSD. These are short-lived automation VMs, not interactive editor desktops, and the published specification does not promise a GPU. They are useful for portable tests and may be enough for a carefully bounded command-line experiment, but the 14 GB disk and lack of a guaranteed GPU are serious constraints for Unreal.

Keep GitHub Actions for:
- portable C++ tests and repository structure checks (already in place);
- a one-off feasibility job that checks runner disk/memory, obtains a lawful UE 5.9 installation through an approved route, verifies the exact WebAssembly toolchain, and attempts a minimal code-only Wasm package;
- storing logs, checksums and build metadata if the experiment succeeds.

Important prerequisites and stop conditions:
- The standard runner does not come with Unreal Engine 5.9 preinstalled. We must not assume the engine can fit in the available disk or be downloaded without an authenticated, permitted Epic distribution route.
- Epic's WebAssembly packaging guide requires Windows, UE 5.9, Visual Studio's C++ workload, Git and Emscripten SDK 6.0.10 exactly. The project must be C++.
- A standard runner is not an interactive Unreal Editor and does not provide a guaranteed GPU or physical-device testing.
- Do not put Epic credentials, signing keys or personal tokens in workflow files or logs. Do not automate account creation or accept terms on the user's behalf.
- First experiment should be limited to measuring runner capacity and validating toolchain availability. Stop before any paid runner, external account connection, license uncertainty or credential handling.

A standard hosted CI runner is an automation worker, not a complete editor workstation. This free/public-repository route may let us test a small WebAssembly build, but it is not yet proven and cannot be represented as a full Unreal development environment.

### A1. Measured GitHub Windows runner result (2026-12-13)

The feasibility workflow was expanded and executed successfully on the public-repository windows-2025 runner. Run 49152457342 completed successfully. This was an environment inspection only, not an Unreal build.

Observed on that ephemeral runner:
- 4 logical CPUs and 15.99 GB visible RAM.
- C: volume 149.89 GB total, with 29.74 GB free after the runner image was provisioned (a separate run reported 26.85 GB free).
- Visual Studio 2026 Enterprise with the C++ workload present.
- MSVC toolsets 14.44.35207 and 14.52.37025 available; Windows SDK 10.0.26100.0 present.
- .NET 10 SDK present.
- Graphics adapter reported only as Microsoft Hyper-V Video; no dedicated GPU was exposed.
- Android SDK at C:\Android\android-sdk, Android platform packages including 34–38 preview levels, NDK 27.3.13750724, 29.0.14206865 and 30.0.16248370, Java 17 and Gradle present. adb.exe exists inside the SDK platform-tools directory but is not on PATH.
- Emscripten is not installed.

Interpretation:
- The runner has a promising Windows C++ toolchain and a substantial Android SDK footprint for automation.
- It is not a visual Unreal workstation: no dedicated GPU was exposed, no interactive desktop/editor session is provided, and Unreal Engine is not installed.
- The measured free disk is not enough evidence that the full UE 5.9 engine plus project dependencies can be installed safely. Do not attempt an engine download/install on this runner without a separately proven size and lawful distribution route.
- The exact Emscripten 6.0.10 requirement is not currently met.
- Android SDK presence alone does not prove that the versions are compatible with UE 5.9 or that an APK can be packaged or installed. No device is attached and no Android package has been built.
- Keep this runner for repository tests, orchestration and bounded automation. Do not claim browser preview, Unreal compilation, native packaging or device validation from this result.

The expanded probe is at .github/workflows/unreal-host-feasibility-probe.yml. Its successful result is a host inspection, not a project build.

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

UE 5.9 includes an experimental WebAssembly/WebGPU target with mouse/keyboard, controller and touch support. Epic's current packaging guide requires a UE 5.9 Windows host, a C++ project, Visual Studio with the C++ workload, Git and Emscripten SDK 6.0.10 exactly; Chrome or Edge on Windows is used for testing. Epic describes the target as experimental, and release notes limit it to code-based projects at this stage.

This makes a browser preview a credible later proof target for our source-code-first scaffold, but it is not something GitHub Pages can compile by itself. We still need a compatible Windows Unreal 5.9 build host and must test the actual project, enabled plugins, and assets. It is not a replacement for Android APK packaging or physical-device testing. Do not promise that the current project already exports successfully.

## 2.1 Interim web preview is a temporary review surface

The browser preview is an interim development aid for the period before the real in-game application UI and the in-app update system are implemented and integrated.

Its purpose is narrowly to let the user open a browser link and inspect a representative, current view of development while the native application is not yet ready for regular preview. It must:
- remain clearly labelled **temporary development preview**;
- be generated from the Unreal project or a deliberately bounded, clearly identified preview representation, without silently becoming a separate replacement game;
- preserve the approved visual direction and interaction intent; any feature not represented in the preview must be marked as not yet implemented rather than simulated as complete;
- be disposable/rebuildable and never become the source of truth for game logic, saves, entitlements, player identity or release state;
- never be described as the Android/Windows application or as proof of native performance, compatibility or packaging.

The real application UI remains a separate native Unreal deliverable. The in-app update experience is also a separate native-app deliverable, implemented against the signed release/update architecture in `docs/IN_APP_UPDATE_ARCHITECTURE.md`. The temporary browser preview does not ship, install, update or replace the app, and its deployment must not be mistaken for the game's update pipeline.

When the native app UI and its update flow are ready, the browser preview may remain as an optional development/demo surface or be retired. It is not a gate that permits lowering the native game's quality target.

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
3. First ask for written confirmation that a free pilot can accept this exact UE 5.9 project. SpeedrunCI's public pricing currently shows a $0 plan for planning/docs/repository features, while Speedrun Builds are on paid plans; Starter is listed at $99/month. Its free pilot is an evaluation offer, not a promise of free ongoing builds. Its public FAQ lists UE 5.3–5.8 and UE 6, and asks users of other versions to contact them, so UE 5.9 must be explicitly confirmed. No account, repository connection or commitment should be made before an eligible adult reviews the terms and all costs.
4. If a pilot is unavailable or cannot support UE 5.9, compare a time-limited adult-approved remote GPU workstation quote against other lawful options. Do not start paid compute.
5. In parallel, prepare a minimal code-only UE 5.9 WebAssembly proof plan. Treat browser export as optional and experimental, not the production platform; it still needs a compatible Windows Unreal host and the exact Emscripten toolchain.
6. Once an approved workstation is actually available, open the project in UE 5.9, compile, fix real errors, create the first compact playable slice and produce labelled Editor/build evidence.
7. Use the workstation/automation pipeline to package Windows and Android, then test on real devices with logs and checksums.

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
- Current Unreal workflow: GitHub repository + portable CMake tests + structure validation; no verified UE 5.9 Editor workstation or native package yet. The first no-new-infrastructure experiment should be a bounded GitHub-hosted Windows runner feasibility check; GitHub lists public-repository standard Windows runners at 4 CPUs, 16 GB RAM and 14 GB SSD, but Unreal is not preinstalled and no GPU is promised.
- UE 5.9 UBACloud: experimental remote C++ compile acceleration, not a complete editor workstation.
- UE 5.9 Web target: experimental; Epic documents a Windows UE 5.9 host, C++ project, Visual Studio C++ workload and Emscripten 6.0.10. Project/plugin compatibility remains unproven.
- AWS reference architecture: proves a cloud GPU workstation pattern exists; no project infrastructure has been deployed and no cost is approved.

## Sources

- Epic, Unreal Engine 5.9 Release Notes: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes
- Epic, Packaging your project for WebAssembly: https://dev.epicgames.com/documentation/unreal-engine/packaging-your-project-for-webassembly
- SpeedrunCI, current pricing: https://speedrun.team/en/pricing
- SpeedrunCI, engine-version FAQ and pilot: https://speedrun.ci/
- Epic, Horde / Unreal Build Accelerator remote compilation: https://dev.epicgames.com/documentation/unreal-engine/horde-unreal-build-accelerator-and-remote-compilation-tutorial-for-unreal-engine
- AWS, Guidance for a Game Production Environment on AWS: https://docs.aws.amazon.com/solutions/game-production-environment-on-aws/
- GitHub, Self-hosted runner requirements: https://docs.github.com/en/actions/reference/runners/self-hosted-runners

This document is an architecture and decision plan, not evidence that a cloud workstation, editor session, Unreal build or device test has been completed.
