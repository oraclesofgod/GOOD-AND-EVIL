# Unreal Project Status

**Project descriptor:** Unreal Engine 5.9
**Branch:** `production/unreal-clean-start`
**Status:** C++ scaffold plus first Enhanced Input and world-interaction source integration committed; not yet opened or compiled by Unreal Editor.

## Included

- `GoodAndEvil.uproject` with the 5.9 engine association.
- Runtime and editor target definitions.
- C++ game module and build rules.
- Enhanced Input plugin enabled.
- Basic project metadata.

## Not yet included or verified

- No playable map, character mesh/animation, environment or UI assets. The native character code is not yet proven to compile or run.
- No packaged Android or Windows build.
- No Unreal Editor compile or launch verification; all new Unreal C++ remains uncompiled by UnrealBuildTool.
- No Android SDK/NDK/JDK or Windows toolchain verification.
- No screenshots from Unreal Editor or a running build.

## Next gate

Open this project with the pinned Unreal 5.9 toolchain on an approved Unreal-capable worker, generate project files, compile the editor target, and record the exact engine/toolchain versions and logs. Only then begin the first playable visual slice.
