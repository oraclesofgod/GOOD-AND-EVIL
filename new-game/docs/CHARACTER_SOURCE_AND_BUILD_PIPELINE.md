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

## Screenshot evidence gate

Every visual milestone must include a fresh capture from the actual Godot project. The visible tag must show:
- GOOD & EVIL;
- Godot version;
- exact commit SHA;
- actual render (not concept art);
- diagnostic or approved status;
- renderer/device when known.

A Blender viewport, website preview, stock render or old prototype screenshot is not evidence of the current Godot build.
