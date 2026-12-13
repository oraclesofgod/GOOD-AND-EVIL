# Legacy Isolation and Clean Production Transition

Status: Approved direction; implementation is deliberately non-destructive until preservation checks are complete.

## Decision

The previous Godot implementation is no longer the active production foundation for new GOOD AND EVIL development. The new production direction is a clean Unreal Engine 5 project, isolated from the legacy runtime.

The legacy implementation must not be a dependency, runtime module, build prerequisite, updater dependency, or architectural constraint for the Unreal game.

## What "tear down" means

- Stop feature development and routine releases on the legacy runtime.
- Do not merge Godot runtime code, project settings, plugins, updater modules, or build scripts into the Unreal runtime.
- Do not let legacy branch names or old release workflows determine the new production branch, versioning, package identity, or update architecture.
- Keep a read-only archival copy of source, assets, history, release records, licence evidence, and signing metadata where available.
- Create a clean Unreal production workspace with its own project configuration, module boundaries, build pipeline, content manifests, and release channels.
- New runtime work must not depend on the old Godot project being present.

## Preservation boundary

Isolation is not deletion. Existing users may still have the old Android package installed. Removing old releases, changing package identity, deleting signing records, or disabling an updater without a migration plan could strand those installations or prevent legitimate upgrades.

Before any legacy release or updater is disabled:
1. Inventory all published releases and downloadable artifacts.
2. Record package ID, version codes, signing certificate fingerprints, supported ABIs, minimum Android version, and update endpoints.
3. Record the updater's current behaviour and any active manifest endpoints.
4. Decide whether existing installations will receive a final retirement notice, continue to receive critical maintenance, or be explicitly sunset.
5. Preserve the last known-good artifact and source snapshot.

No old runtime code is to be copied into the new Unreal runtime by default. Reuse is permitted only after an explicit review of licence, technical suitability, security, and architectural fit.

## New production workspace

The Unreal project must have:
- A clean project root and independent source history.
- A designated protected production branch and short-lived feature branches.
- No dependency on Godot SDKs, plugins, project files, updater services, or old asset loaders.
- New package identity and signing plan appropriate to the new release line.
- Independent save schema, content manifest, release manifest, and update service.
- Android and Windows build pipelines with explicit target profiles.

## Completion criteria

Legacy isolation is complete when:
- The new Unreal project can be checked out and built without the legacy project.
- Its CI pipeline does not read or execute legacy runtime code.
- Its package identity, signing, save-data and update contracts are independently defined.
- Legacy artifacts and evidence are safely archived.
- The old updater is not part of the new game's startup path.

This document does not authorize deleting the repository, releases, branches, signing material, or existing users' installed-app support.
