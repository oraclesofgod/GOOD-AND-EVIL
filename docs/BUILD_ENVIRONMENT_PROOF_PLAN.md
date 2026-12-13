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

## 7. Current status

- Clean Unreal production branch exists.
- Foundation and update architecture documents are present.
- No Unreal project file or runtime has been created.
- No Unreal Editor/build worker has been verified.
- No Android or Windows Unreal package has been built.
- No platform test has been run from this workspace.

The next engineering action is to secure and verify a real build worker. Until then, runtime implementation is gated.
