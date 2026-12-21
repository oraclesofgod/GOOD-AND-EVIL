# First Release Delivery — GOD Mode Execution Register

**Target:** GOOD & EVIL first complete installable game release  
**Active source:** `new-game/` on `audit/clean-production-source-register`  
**Production branch:** protected from this staging work  
**Operating mode:** GOD Mode (Forge + Apex + integration and evidence)

## Release outcome

A single coherent first release must launch into a complete first-time flow, allow the player to create/save a profile, enter a playable first district, move with supported controls, interact with a distinct NPC and a world objective, complete the first mission, save progress, reopen and resume, and check for both application and content updates from inside the game.

The first release is a compact, complete vertical slice. It is not a claim that the entire future open world, multiplayer, every NPC profession, all locations, or all later missions are finished.

## Systems that must be integrated

1. **App shell and navigation:** branded startup, first-run character creation, main menu, continue/new game, pause, settings, accessibility and update entry.
2. **Player:** authored approved protagonist, animation, camera, locomotion, interaction and save restoration.
3. **World:** one cohesive authored district, road/junction network, collision/navigation, lighting, audio ambience and map/navigation UI.
4. **NPCs:** authored distinct identities, age/occupation/appearance/behaviour, dialogue/interaction and population lifecycle.
5. **Gameplay:** first mission, objectives, interaction feedback, completion, progression and persistent state.
6. **Controls:** touch, keyboard/mouse and gamepad routed through shared actions.
7. **Persistence:** versioned atomic save, profile, checkpoint, mission state, settings and migration/recovery tests.
8. **Updates:** signed app release manifest, APK download/integrity/identity/signer checks, Android installer hand-off, post-relaunch version confirmation, plus separate signed data-only content-pack updates.
9. **Build/release:** repeatable Godot imports, test suite, Android native bridge build, Android APK export, Windows export, artifact identity checks, signing and install verification.

## Update architecture

Application updates and game-content updates are separate services.

- `AppUpdates` owns executable APK releases. Its Android bridge is `GoodAndEvilAndroidUpdater`. The bridge exposes installed package/version/signer inspection, downloaded APK inspection, install permission checks, settings hand-off and FileProvider-based installer hand-off.
- `ContentUpdates` owns signed GAE data packs. It must never accept scripts, native code, APKs, scenes or executable project resources.
- Android package installation remains user-confirmed by the OS. A launched installer is not reported as a completed installation. The next app launch must compare the installed version code to the target release.
- Production update checks remain fail-closed until a publisher public key, signed manifest endpoint, stable package identity and signing certificate are provisioned and verified. No private signing key belongs in the repository or client.

## Current execution evidence

- Clean Godot project root and legacy dependency boundary are established.
- Existing local save, player input, character creator, first mission and data-only content updater are present but not yet sufficient to pass the full release outcome.
- A separate app-update coordinator has been added and registered as `AppUpdates`.
- The in-game HUD now exposes update check, download and install actions based on updater state.
- Android native updater source has been added with one canonical plugin name and method contract; it inspects package ID, version code and SHA-256 signer identity, and uses a dedicated FileProvider rooted at the app update cache.
- Android development CI now builds the native bridge AAR before exporting the APK.
- A manifest contract test has been added to clean-project CI.
- The Godot clean-project workflow was observed running after these changes. Its final result is not yet recorded in this register.
- The Android native AAR and APK have not yet been verified by a completed workflow or installed on a physical device.

## Hard blockers before calling the first app complete

- Approve and integrate a production-quality protagonist and NPC asset family. Current candidates were rejected; no capsule/primitive character may be passed off as final.
- Build and approve the complete first district art, not the current blockout.
- Implement actual NPC scene/profile/population/dialogue behaviour, not only registries or assembly tests.
- Integrate a real map and navigation system using one world-location data source.
- Complete the branded menu/settings/pause/audio/accessibility experience.
- Complete first mission and save/resume QA with actual player/NPC/world assets.
- Finish and test the native Android updater bridge and exported APK, including the merged manifest/provider path and same-signer update path on a real device.
- Provision a production update endpoint and publisher key securely; do not invent or commit secrets.
- Produce a Windows build and verify its update/distribution path.
- Complete Android/Windows launch, save, update, interrupted-download, hash mismatch, wrong signer, offline and recovery checks.

## Completion rule

No item is complete because a script exists or a CI import passes. Completion requires integrated runtime behaviour and evidence appropriate to that system. A successful APK export is not a device install test; an installer prompt is not proof of successful installation; an imported model is not approved character art; a blockout is not a finished district.

**The app is complete only when the first-release outcome above works end-to-end and the remaining limitations are explicit.**
