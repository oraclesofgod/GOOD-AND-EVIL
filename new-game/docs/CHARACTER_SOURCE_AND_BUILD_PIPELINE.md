# 3D Character Source and Build Pipeline

Status: source route selected for controlled evaluation; no generated character has been approved or added to the game yet.

## Selected authoring route

Evaluate **MPFB 2 (MakeHuman for Blender)** as the free character-authoring tool for the first rigged human asset.

Official sources:
- MPFB project: https://github.com/makehumancommunity/mpfb2
- Blender extension listing: https://extensions.blender.org/add-ons/mpfb/
- Getting started: https://static.makehumancommunity.org/mpfb/docs/getting_started.html
- Export guidance: https://www.makehumancommunity.org/mpfb/docs/exporting/index.html
- Asset licence: https://github.com/makehumancommunity/mpfb2/blob/master/LICENSE.md
- Core system asset pack: https://static.makehumancommunity.org/asset_packs/makehuman_system_assets.html

This is an authoring tool, not a runtime dependency. The game will receive exported, validated character assets; it will not ship Blender or the MPFB add-on.

## Licence boundary

- MPFB source code is GPL-3.0-or-later. Do not copy the add-on source into the game or bundle it as a game runtime component.
- MPFB's bundled graphical data (base mesh, morph targets, textures, clothes, rigs, poses and expressions) is declared CC0 1.0 by the project.
- The MakeHuman system asset pack lists its included assets as CC0. Any community pack or separately sourced asset must be checked individually before use.
- Record the exact source version, source URL, asset-pack version, licence evidence and export settings in the project's provenance ledger.
- Keep the exported model's provenance alongside the asset. Do not assume an arbitrary third-party model is covered by the core CC0 declaration.

## Build constraints

- Generate assets in isolated CI/build infrastructure, not on the user's low-storage computer.
- Pin Blender and MPFB versions. Cache the source packages and asset pack by checksum.
- The published system asset pack is large; do not make it a prerequisite for opening or running the game.
- Use a game-engine-friendly material setup and a game-oriented rig. Prefer glTF/GLB for Godot import; verify material maps, armature hierarchy, weights, facial shape keys and animation clips after import.
- Do not ship the MPFB add-on, Blender, editor cache, unused source pack or unneeded authoring files in the Android package.

## Two-foundation evaluation plan

The current first candidate is a male-only pipeline probe. Its one skeleton describes that one exported male candidate; it is not the target character-system architecture.

The next asset evaluation must produce two separately identified candidates:
- a male candidate generated from a male body foundation and a compatible male outfit/face/hair selection;
- a female candidate generated from a female body foundation and a separately verified compatible outfit/face/hair selection.

Do not simply change the gender macro on the existing script and assume the result is a production female character. First inspect MPFB's supported gender controls and the official pack's actual female-compatible assets. Select and record a suitable skin/material and clothing set for the female candidate. If the pinned CC0 pack does not contain suitable assets, report the gap and evaluate an independently licensed alternative; do not silently reuse an incompatible male garment.

Export each candidate to its own GLB and provenance report. Validate each model's skeleton, weights, morph targets, materials and clothing independently in Godot. A shared rig is a hypothesis to test, not a requirement. Compare bone hierarchy, bind pose, scale and animation deformation before deciding whether both foundations can use one skeleton profile.

Neither candidate becomes a final hero asset merely because import succeeds. Both require full-body and close-up visual review, deformation tests, clothing checks and actual Godot captures.

## First evaluation asset

Build a neutral, fully clothed adult character candidate with:
- a complete human mesh and clean UVs;
- a consistent game rig and tested skin weights;
- textured PBR skin and clothing materials;
- eyes, brows, lashes and hair as separate inspectable parts where the source supports them;
- facial morph targets only where they survive the GLB export/import path;
- a small validation animation set: idle, walk and run.

The first evaluation is a pipeline/quality test, not the final protagonist and not permission to lower the art target. The candidate must pass the Godot import, close camera inspection, silhouette/material review, and deformation tests before it can be promoted.

## Modularity decision still required by implementation

MPFB can provide a rigged human with morph targets and separately attached assets. The current game catalog/assembler expects BODY, HEAD, HAIR and OUTFIT scene assets. Before registering a generated character, reconcile that contract with the actual exported hierarchy:
- either author compatible separate body/head scenes on the shared skeleton;
- or represent face/head choices as validated morph-profile data on the body asset and keep only independently swappable hair/outfit scenes in the assembler.

Do not pretend a face preset is a separate mesh if it is only a morph profile. Do not register metadata for assets that do not exist.


## Version-pinned MPFB implementation notes

The controlled evaluation is pinned to **MPFB 2.0.18** (official release tag) and Blender 4.2 or later. The official extension manifest declares the MPFB extension ID as `mpfb`, version `2.0.18`, with a minimum Blender version of `4.2.0`.

The official MakeHuman system-assets pack download is:

- https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip
- Published pack size: approximately 267 MB.
- The pack page identifies its included core assets as CC0.

For MPFB 2.0.18, the verified service entry points are:

- `HumanService.create_human(...)` for the base human;
- `HumanService.add_builtin_rig(basemesh, rig_name, ...)` for the built-in rig;
- `HumanService.add_mhclo_asset(path, basemesh, ...)` for separately equipped mesh assets;
- `HumanService.set_character_skin(path, basemesh, skin_type=...)` for skin material setup;
- `AssetService.update_all_asset_lists()` and `AssetService.get_asset_list(...)` for asset discovery.

**Important API correction:** the pinned MPFB 2.0.18 `AssetService` source does not expose an `install_asset_pack_zip` method. Do not build automation around that method name. The CI evaluation should extract the official pack into MPFB's configured user-data root, preserving its category folders (for example `clothes/`, `hair/`, `skins/`, and `eyes/`), then refresh the asset lists and verify that the required source files are discoverable before generating anything. Pack metadata is not a substitute for checking the actual files.

The first automation should be a non-publishing evaluation job: it must produce a candidate artifact and provenance report, never silently commit or promote a generated model. If any expected asset, material, rig, or export capability is missing, the job must fail with a clear diagnostic rather than substituting a different asset unnoticed.

## Screenshot evidence gate

Every visual milestone must include a fresh capture from the actual Godot project. The visible tag must show:
- GOOD & EVIL;
- Godot version;
- exact commit SHA;
- actual render (not concept art);
- diagnostic or approved status;
- renderer/device when known.

A Blender viewport, website preview, stock render or old prototype screenshot is not evidence of the current Godot build.
