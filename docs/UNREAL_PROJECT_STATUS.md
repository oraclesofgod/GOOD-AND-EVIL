# Unreal Project Status

**Project descriptor:** Unreal Engine 5.9  
**Branch:** production/unreal-clean-start  
**Status:** Native character, first Enhanced Input integration and interaction interface committed; not yet opened or compiled by Unreal Editor.

## Included in source

- GoodAndEvil.uproject with the 5.9 engine association.
- Runtime and editor target definitions, C++ game module and Enhanced Input dependency.
- Enhanced Input selected as the default player input and input component classes in Config/DefaultInput.ini.\n- Android controller input enabled in DefaultEngine.ini; physical Bluetooth/USB-host compatibility remains untested.
- Native third-person character with transient runtime Input Actions and an on-foot Mapping Context.
- Keyboard/mouse and gamepad movement, camera, jump and interaction bindings routed through shared character handlers.
- Touch movement/camera routed through those shared handlers; short right-side tap requests contextual interaction.
- UGoodAndEvilWorldInteractable eligibility/interaction interface, forward visibility-trace request, and Blueprintable range-checked interactable actor base.
- Portable save, gesture and semantic input-intent libraries with independent CMake tests.

## Not yet included or verified

- No playable map, character mesh/animation, environment or UI assets. The native character code is not yet proven to compile or run.
- No actual world actor currently implements the interaction interface.
- No Unreal Editor compile or launch verification; all new Unreal C++ remains uncompiled by UnrealBuildTool.
- No packaged Android or Windows build.
- No Android SDK/NDK/JDK or Windows toolchain verification.
- No physical touch, keyboard/mouse or controller test evidence.
- No screenshots from Unreal Editor or a running build.

## Input integration boundary

The first C++ bridge creates transient Enhanced Input actions and a mapping context at runtime because binary Unreal assets cannot be authored or validated through the GitHub text-file workflow. This avoids fake .uasset files, but it is not the final authorable/remappable asset workflow. The interaction interface is ready for a Blueprint or C++ actor to implement; no such actor exists in the current project.

## Next gate

Open this project with the pinned Unreal 5.9 toolchain on an approved Unreal-capable worker, generate project files, compile the editor target, resolve any UHT/C++ errors, then verify keyboard/mouse, touch and physical gamepad input in a proof map. Record exact engine/toolchain versions and logs. Only then begin the first playable visual slice.
