# Dependency and updater wiring findings — 2026-12-21

## Scope and source
Inspected the complete recursive Git tree and exact files at `recovery/production-baseline` commit `a8039cd683e8c6b8876d444f8e071b45f40c7151`. This addendum corrects the earlier unresolved-path note in `NPC_RUNTIME_DEPENDENCY_AUDIT_02.md`: the exact registry and event-bus paths are now located.

## NPC/world service wiring — resolved paths
The exact files are:
- `game/scripts/foundation/npc_registry.gd`
- `game/scripts/foundation/world_event_bus.gd`
- `game/scripts/foundation/world_clock.gd`
- `game/scripts/foundation/location_registry.gd`
- `game/scripts/npc/npc_agent.gd`
- `game/scripts/npc/npc_dialogue_service.gd`
- `game/scripts/npc/npc_household_director.gd`
- `game/scripts/npc/npc_life_director.gd`
- `game/scripts/npc/npc_population_director.gd`
- `game/scripts/npc/npc_reaction_director.gd`
- `game/scripts/npc/npc_social_director.gd`
- `game/scripts/npc/npc_work_director.gd`

The `game/project.godot` at this recovery commit declares all of these autoloads, including `GoodAndEvilWorldEventBus`, `WorldClock`, `LocationRegistry`, `NPCRegistry`, the life/dialogue/social/household/work/reaction/population directors, and the character runtime. Therefore, the service registration problem is not that this candidate lacks autoload declarations. The clean project baseline and this recovery candidate differ: integration must transplant the complete service/autoload contract, not assume the clean project's autoload list already matches it.

The NPC directory contains scripts only. The recursive repository tree at this commit contains no authored NPC scene, NPC profile resource/data, navigation-region scene, or destination-marker scene matching the NPC runtime's scene/profile requirements. The world scenes present are `game/scenes/game_root.tscn`, `hero.tscn`, `landing_page.tscn`, `mobile_controls.tscn`, and `world.tscn`. Thus, the NPC runtime scripts are not a complete, playable population package at this revision. The missing authored scenes, visual rigs, profiles, navigation mesh, and destination records must be created or recovered from another branch before NPC population can be called integrated.

The registry uses weak references and emits registration lifecycle events through the world event bus. This is a useful decoupled foundation, but lifecycle ordering, duplicate IDs, scene unloads, and population teardown still require integration tests.

## Updater wiring — additional verified findings
At this recovery commit, the project enables `res://addons/good_and_evil_updater/plugin.cfg`. Its editor plugin packages the AAR from:
`res://addons/good_and_evil_updater/bin/goodandevilupdater-release.aar`

However, the recursive repository tree contains no `bin/` directory and no AAR at that path. The Java source module is present under `android/fileprovider`, but source presence does not mean the binary plugin is built or packaged. A clean Android export using this project cannot be considered updater-complete until the AAR build and export packaging are made reproducible in CI and the expected file is present.

The Java plugin's declared Godot plugin name is `GoodAndEvilUpdater`, matching the metadata key in the module manifest. It exposes only:
- `canInstallPackages`
- `openInstallPermissionSettings`
- `installApk`

This is a narrower API than the old GDScript updater manager contract that expected version/package/signing-certificate inspection methods. Those checks must live in a clearly defined verified-download / APK-inspection layer, or be added to the native bridge with tests. They must not be assumed to exist.

The Java implementation calls FileProvider with authority `<applicationId>.fileprovider`. Its own module manifest explicitly says it reuses Godot's default FileProvider. The custom `good_and_evil_update_paths.xml` is present but is not referenced by this module manifest, so it must not be mistaken for active provider configuration. Confirm the exported Godot Android template's provider paths include the exact app-private download directory used by the downloader. Test the merged manifest and URI grant on a real Android device.

The native install method only launches Android's package installer. A true return value means the installer intent was launched, not that installation succeeded. Android user approval remains required. The game should detect the newly installed version on next launch and report completion only after that check.

## Integration decision
Do not copy this recovery project's updater or NPC subsystem as isolated files. For NPCs, first recover/create the missing authored runtime content and test the complete dependency graph. For the updater, first make the native AAR build deterministic, unify the GDScript/native method contract, verify APK identity and integrity before handing it to Android, and test the merged manifest/provider on devices. Keep the source branches untouched and preserve their commit references.
