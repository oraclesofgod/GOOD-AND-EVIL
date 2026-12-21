# First Release Delivery — GOD Mode Execution Register

**Target:** GOOD & EVIL first complete installable game release  
**Active source:** `new-game/` on `audit/clean-production-source-register`  
**Production branch:** protected from this staging work  
**Operating mode:** GOD Mode (Forge + Apex + integration and evidence)

## Release outcome

A single coherent first release must launch into a complete first-time flow, allow the player to create/save a profile, enter a playable first district, move with supported controls, interact with a distinct NPC and a world objective, complete the first mission, save progress, reopen and resume, and check for both application and content updates from inside the game.

The first release is a compact, complete vertical slice. It is not a claim that the entire future open world, multiplayer, every NPC profession, all locations, or all later missions are finished.

## Integrated systems and present evidence

| System | Present implementation | Actual release status |
|---|---|---|
| Branded startup/menu | Startup router, main menu, new/continue, creator entry, settings, update entry | Code present; runtime and navigation QA pending |
| Character creator | Separate male/female/neutral schema choices, face/body sliders, palette and silhouette preview; save/load | UI/schema study only; final 3D preview and production meshes absent |
| Creator navigation | Main Menu return control added in this execution | Code change; CI/runtime verification pending |
| Player | Camera-relative locomotion, sprint, jump, interaction ray, checkpoint restoration | Capsule development visual; not final character |
| Mobile controls | Touch movement, camera look/pinch zoom, sprint, jump, pause and interact action mapping | Wired in player scene; device interaction QA pending |
| World district | Street/junction blockout and marker objective | Blockout only; production art/lighting/audio absent |
| NPCs | NPC architecture/assembly experiments | No approved, populated, distinct production NPC cast |
| Mission | Find and inspect district marker; objective state saved | One objective only; not a complete narrative mission |
| World map | Regional map overlay and selectable POIs | Navigation concept only; not a live world atlas or route system |
| Pause menu | Resume, map, main menu, exit | Code present; runtime QA pending |
| Save system | Versioned local profile/progress save and checkpoint | End-to-end close/reopen and recovery QA pending |
| App updater | Coordinator, native Android bridge source, manifest contract test | Build, endpoint/signature configuration and device install validation pending |
| Content updater | Data-only pack foundation | Signed pack release and install QA pending |
| Windows/Android delivery | Export and native bridge workflow foundations | No verified final release artifacts/installations |

## Update architecture

Application updates and game-content updates are separate services.

- `AppUpdates` owns executable APK releases. Its Android bridge is `GoodAndEvilAndroidUpdater`. The bridge exposes installed package/version/signer inspection, downloaded APK inspection, install permission checks, settings hand-off and FileProvider-based installer hand-off.
- `ContentUpdates` owns signed GAE data packs. It must never accept scripts, native code, APKs, scenes or executable project resources.
- Android package installation remains user-confirmed by the OS. A launched installer is not reported as a completed installation. The next app launch must compare the installed version code to the target release.
- Production update checks remain fail-closed until a publisher public key, signed manifest endpoint, stable package identity and signing certificate are provisioned and verified. No private signing key belongs in the repository or client.

## Current execution evidence

- Clean Godot project root and legacy dependency boundary are established.
- Local save, player input, character creator, first marker objective and data-only content updater exist, but do not yet satisfy the full release outcome.
- Main menu exposes continue/new journey, character creator, settings, update check and exit.
- The world HUD exposes app update, world map and character editing.
- Pause overlay was added with Resume Journey, World Map, Main Menu and Exit Game actions.
- Touch-control source is instanced in the player scene and maps movement, camera look, zoom, sprint, jump, pause and interact to the shared input-intent service.
- Character creator now has a direct return-to-menu action; this latest edit awaits CI/runtime verification.
- The world map is configured to remain interactive while the game tree is paused; this latest edit awaits CI/runtime verification.
- Android native updater source and a manifest contract test are present.
- Three workflows were queued for commit `b4f916d95913f9542626beb6315acd175dcb0adb`: clean project validation, Godot clean rebuild validation, and legacy hero compatibility audit. Their state at the last check was **queued**, not passed.
- The Android native AAR and APK have not been verified by a completed workflow or installed on a physical device.

## Hard blockers before calling the first app complete

1. Approve and integrate a production-quality protagonist and NPC asset family. Current candidates were rejected; no capsule/primitive character may be passed off as final.
2. Build and approve the complete first district art, not the current blockout.
3. Implement actual NPC scene/profile/population/dialogue behaviour, not only registries or assembly tests.
4. Integrate a real map and navigation system using one world-location data source.
5. Complete branded menu/settings/pause/audio/accessibility runtime QA.
6. Complete first mission and save/resume QA with actual player/NPC/world assets.
7. Finish and test the native Android updater bridge and exported APK, including merged manifest/provider path and same-signer update path on a real device.
8. Provision a production update endpoint and publisher key securely; do not invent or commit secrets.
9. Produce a Windows build and verify its update/distribution path.
10. Complete Android/Windows launch, save, update, interrupted-download, hash mismatch, wrong signer, offline and recovery checks.

## Completion rule

No item is complete because a script exists or a CI import passes. Completion requires integrated runtime behaviour and evidence appropriate to that system. A successful APK export is not a device install test; an installer prompt is not proof of successful installation; an imported model is not approved character art; a blockout is not a finished district.

**The app is complete only when the first-release outcome above works end-to-end and the remaining limitations are explicit.**
