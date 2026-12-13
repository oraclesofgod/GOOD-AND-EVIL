# GOOD AND EVIL — Unreal Build Environment Proof Plan

**Status:** Required gate; no Unreal-capable worker has yet been verified.
**Targets:** Android and Windows PC from one pinned Unreal project.

## 1. Purpose

Prove that the production workflow can build, package, and validate GOOD AND EVIL without requiring the user to operate Unreal Editor or a local build workstation.

This document is a gate, not evidence that the required environment already exists.

## 2. Required capabilities

A usable worker must provide:

- A pinned Unreal Engine 5 version and permitted EULA/licence use.
- Windows build capability for the PC target.
- Android SDK, NDK, JDK and Unreal-compatible toolchain versions.
- Adequate CPU, RAM, storage and (for editor/asset work) GPU capability.
- Persistent or cacheable engine installation and project dependencies.
- Secure access to the repository and protected build secrets.
- Secure Android signing-key custody; no signing material in source control or logs.
- Artifact storage with immutable build identifiers, checksums and retention policy.
- Logs, cancellation, retry and reproducible build configuration.
- A way to install and smoke-test Android and Windows packages.

A generic CI runner is not accepted merely because it can execute shell commands. The exact Unreal toolchain and platform prerequisites must be present and licensed.

## 3. Candidate routes to evaluate

Evaluate in this order, based on actual availability and total cost:

1. A managed Unreal build service or dedicated Unreal-capable cloud worker.
2. A self-hosted GitHub Actions runner on a properly provisioned machine, if the user approves the infrastructure and cost.
3. A suitable existing workstation only if remote operation and repeatable builds can be established without placing routine technical work on the user.

Do not activate paid infrastructure, reserve costly GPU instances or create recurring charges without explicit approval. Do not assume Vercel hosting is an Unreal packaging/build environment.

## 4. Proof project

The first project is intentionally small and disposable. It must contain:

- A third-person character and camera.
- A compact environment with representative lighting/materials.
- Touch controls and mobile UI.
- Keyboard/mouse input for Windows.
- One bounded NPC behaviour.
- Local save/load.
- One short in-engine cinematic.
- Minimal diagnostic/performance instrumentation.

No open-world content production, large asset import or full migration begins before this proof passes.

## 5. Required evidence

For the same commit and pinned engine/toolchain:

- Successful Windows package and launch smoke test.
- Successful Android package, install and launch on a supported real device.
- Input/camera and save/load checks on both platforms.
- Build logs, engine/toolchain versions and artifact checksums.
- Package size, startup/load time, memory and frame-time measurements.
- A record of runner type, storage, cache strategy and estimated cost.
- A documented method to reproduce the build.

Emulator results must be labelled separately from physical-device results. A successful compile alone is not a platform acceptance result.

## 6. Stop conditions

Stop and report the exact blocker if any of these is missing:

- Legal engine/toolchain access.
- Android or Windows packaging prerequisites.
- A usable worker with sufficient resources.
- Secure signing arrangement.
- Affordable, approved artifact storage and build capacity.
- A reliable path to platform smoke tests.

Do not substitute a mock build, static source check or documentation-only CI job and call it an Unreal build.

### UE 5.9 official platform requirements and measured-runner comparison

Epic's UE 5.9 release notes specify the following relevant requirements:

| Target | UE 5.9 requirement | Current runner evidence | Assessment |
|---|---|---|---|
| Windows C++ | Visual Studio 2026 recommended; MSVC 14.50 recommended / 14.38 minimum; Windows SDK 10.0.26100.0 default; .NET 10 for VS 2026 | VS 2026 C++ workload, MSVC 14.52.37025 and 14.44.35207, SDK 10.0.26100.0, .NET 10 | Promising match; still needs actual UBT compile |
| Android SDK | SDK 36 recommended, SDK 34 minimum; Build-tools 36.0.0 | SDK 36 and Build-tools 36.0.0 are both installed | Present |
| Android NDK | NDK r27c | Runner has NDK 27.3.13750724, 29.0.14206865 and 30.0.16248370 | Present: 27.3.13750724 is the r27c package revision |
| Android Java | OpenJDK 21.0.3 | OpenJDK 17.0.21.1 detected | Mismatch; must provision/verify the UE 5.9 JDK before Android packaging |
| Android CMake | CMake 3.22.1 | SDK contains 3.30.5, 3.31.5 and 4.1.2; global CMake is 4.5.0 | Required 3.22.1 is absent |
| Web/Wasm | Emscripten SDK 6.0.10; WASM_EMSDK_ROOT; Python 3 for packaged launcher; engine built with Wasm platform support | Emscripten absent; Python present | Not ready for browser export |

Source: Epic Games, Unreal Engine 5.9 Release Notes, Platform SDK Upgrades. The Web target is explicitly experimental and has browser minimums iOS 27 and Chromium 133; it is not a guaranteed universal preview target. UE 5.9 release notes also describe web support as limited/experimental and state that projects must use the Wasm-enabled engine build.


The expanded probe run 49152733451 also verified:
- Android SDK platform android-36 and build-tools 36.0.0 are installed.
- Android NDK revisions present are 27.3.13750724, 29.0.14206865 and 30.0.16248370; 27.3.13750724 is the r27c package revision specified by UE 5.9.
- OpenJDK 17.0.21.1 is active, rather than UE 5.9's specified OpenJDK 21.0.3.
- Android SDK CMake packages are 3.30.5, 3.31.5 and 4.1.2; global CMake is 4.5.0. Required 3.22.1 was not found.
- Python 3.12 is present; Emscripten is absent.
- The probe ran with 29.75 GB free disk, 15.99 GB visible RAM and only a Microsoft Hyper-V virtual display adapter.

Decision:
- The Windows toolchain is the strongest part of the measured runner and is close to the official UE 5.9 baseline.
- Do not treat the currently installed Android SDK/NDK as compatible just because Android folders exist. The detected Java 17 does not match the UE 5.9 OpenJDK 21.0.3 baseline.
- SDK 36, Build-tools 36.0.0 and NDK r27c are already present. The active Java and CMake versions do not match the UE 5.9 baseline. Once a lawful UE 5.9 engine installation exists, prefer its Turnkey Android SDK setup to provision engine-matched SDK/NDK/JDK components; then inspect the actual selected paths and validate CMake 3.22.1. Epic documents Turnkey as installing the SDK, NDK and JDK versions required by that engine release. Do not accept any SDK licence or install terms without the required adult review.
- Before any browser preview attempt, provision Emscripten 6.0.10 and use an engine built with Wasm support. This is a separate proof gate from the native Android/Windows app.
- None of these toolchain checks proves the Unreal project compiles. The first actual build must use UBT/UAT and preserve complete logs.

## 7. Current status

### Latest measured runner inspection (2026-12-13)

GitHub Actions workflow run 49152733451 completed successfully, but it only inspected the ephemeral host; it did not compile Unreal or package either platform.

- Windows Server 2025, 4 logical CPUs, 15.99 GB visible RAM.
- C: volume 149.89 GB total with 29.74 GB free in the latest run.
- Visual Studio 2026 C++ workload present; MSVC 14.52.37025 and 14.44.35207 available; Windows SDK 10.0.26100.0; .NET 10 SDK present.
- Graphics: Microsoft Hyper-V Video only; no dedicated GPU exposed.
- Android SDK 36 and Build-tools 36.0.0 present; NDK r27c revision 27.3.13750724 is present alongside r29 and r30; Java 17 and Gradle present. adb.exe exists inside SDK platform-tools but is not on PATH.
- Emscripten not installed.
- No UE 5.9 engine, Unreal Editor session, project compile, package, or physical-device test was performed.

Decision: this public GitHub runner is suitable for portable CI and potentially bounded command-line automation after an engine route is proven. It is not accepted as the interactive GPU workstation or as evidence of Android packaging readiness. The available free disk is not assumed sufficient for a complete UE 5.9 installation and project dependencies. SDK 36, Build-tools 36.0.0 and NDK r27c are present; UE 5.9's OpenJDK 21.0.3 and CMake 3.22.1 still need to be provisioned/verified. Emscripten 6.0.10 remains a separate requirement for the optional experimental web preview.


- Clean Unreal production branch exists.
- Foundation and update architecture documents are present.
- Unreal project descriptor and C++ scaffold exist, but there are no imported visual assets/content map, no Unreal Editor session and no Unreal-compiled runtime.
- No Unreal Editor/build worker has been verified.
- No Android or Windows Unreal package has been built.
- No platform test has been run from this workspace.

The next engineering action is to secure and verify a real build worker. Until then, runtime implementation is gated.
