# GOOD & EVIL — Unified Production Integration Register

Status: integration work branch created from the preserved visual-foundation reset.
Base: `production/visual-foundation-reset`.
Working branch: `integration/unified-production-foundation`.

## 1. Non-destructive integration rule

The frozen visual-foundation branch remains unchanged. All integration happens on this branch. No source branch or asset is deleted during discovery. A duplicate is removed from the final runtime only after its replacement is integrated, references are migrated, tests pass, and the original remains recoverable in Git history.

## 2. Visual acceptance contract

### Character creator — face view
- The selected face is the dominant, large preview and is framed clearly enough to inspect facial shape and details.
- A compact rail/grid of smaller face variations sits beside the main preview.
- Relevant controls occupy a separate, restrained panel; controls must not cover or visually compete with the face.
- Selecting a thumbnail updates the dominant preview immediately and consistently.
- The selected variation has an unmistakable state; scrolling/browsing does not unexpectedly reset the selection.
- The preview supports useful front, three-quarter and side inspection where the character asset permits it.
- The UI must remain usable in landscape mobile and desktop layouts without shrinking the face into a tiny tile.

### Character creator — body view
- The full character/body is the dominant preview, with enough space to inspect silhouette, proportions, posture and outfit.
- Smaller body/shape or outfit variations sit in a separate browsing rail.
- Controls are grouped by purpose and do not obscure the preview.
- Face and body selections remain coordinated on the same character; switching categories must not silently replace the character or reset unrelated choices.
- Male and female character foundations remain distinct; no simple duplicated mesh/skeleton presented as a finished second character.

### Shared visual rules
- References define composition, hierarchy, clarity and interaction—not merely colour or mood.
- Actual running Godot scenes must be captured and reviewed. A mock-up, design note or static reference image alone is not acceptance.
- Every approved visual capture must be tagged with branch, commit, scene, device/layout and review status.
- No placeholder-quality final assets or controls.

## 3. Branch inventory and integration disposition

| Source branch | Discovered contribution | Disposition |
|---|---|---|
| `production/visual-foundation-reset` | Existing Godot visual foundation, hero/world scenes, controls, interaction, save, mission, vehicle and world runtime | Destination baseline; preserve |
| `production/godot-clean-rebuild` | New character creator/assembler/catalog, third-person camera, player/input/session/save, road network, content-pack updater, tests and build tools under `new-game/` | Selectively port into `game/`; do not copy the second project root wholesale |
| `production/godot-production-migration` | Engine migration decision, scene/hero visual adjustments, production validation and rendered-scene capture | Review and port verified changes |
| `production/hero-camera-framing` | Hero scene and camera/render review changes | Compare against destination; adopt only if better and tested |
| `production/hero-character-pipeline` | Character art brief | Keep as source specification; reconcile with actual character pipeline |
| `upgrade/mobile-first-control-foundation` | Updated mobile control and hero visual implementation | Compare file-by-file; select one authoritative control implementation |
| `feature/permanent-in-app-updater` | Native Android updater plugin, app/resource update managers, manifests, landing/update UI, NPC runtime, asset and world improvements, validation workflows | Review as a coherent candidate; separate native app update from downloadable content packs |
| `work/milestone-01-gameplay-delivery` | Broader district/NPC/resource-pack delivery and release workflows | Use as evidence/source for tested milestone work; reconcile overlaps with updater branch |
| `fix/persistent-android-signing` | Android build/signing fixes | Inspect signing configuration and history before adoption; never replace a user's installed app with a mismatched signing identity |

## 4. Runtime ownership map

One authoritative implementation must own each responsibility:

- App boot and game session: one boot path and one session state owner.
- Player and character: one player controller; appearance/assembly separated from locomotion.
- Camera: one third-person camera owner with explicit framing presets for gameplay and creator inspection.
- Input: one action map shared by touch, keyboard and gamepad; device-specific presentation can differ.
- Mobile controls: one touch-control scene/controller, not competing joystick implementations.
- World and district: one runtime owner for streaming, interaction registration and world state.
- Roads/buildings: authored district assets and road network data, not competing procedural and baked copies in the active scene.
- Missions/interactions: one mission director and one interaction-target contract.
- Vehicles: one vehicle controller interface with per-vehicle control profiles.
- Save/progression: one versioned local-save service and migration path.
- Updates: distinct services for native Android application updates and in-game resource/content packs.
- NPCs: one NPC runtime and behaviour contract.
- Build/release: one canonical Android export preset and one release workflow with persistent signing.

## 5. Required integration gates

1. **Source audit:** compare exact branch heads, file paths, scene references, project settings, assets, licences and workflow triggers.
2. **Character creator:** import assets; validate male/female source separation; validate rig/skeleton compatibility; implement face/body preview hierarchy; run creator tests and render review.
3. **Runtime integration:** resolve class names, autoloads, input actions, scene paths, resource UIDs, signal contracts and save schema.
4. **World integration:** validate road/district assets, collision, navigation, interaction and streaming; run district acceptance tests.
5. **Controls:** test touch, keyboard and gamepad without duplicate input events; validate camera touch region and gameplay buttons.
6. **Update safety:** verify persistent signing identity; verify app-update approval flow separately from resource-pack download/install/rollback.
7. **Build validation:** run headless/import tests, project smoke tests, visual captures and Android export; test on target Android hardware before calling it accepted.
8. **Cleanup:** only after all gates pass, remove obsolete runtime files and unused assets from the integration branch; retain source branches and Git history.

## 6. Known not-yet-proven areas

The presence of a script, specification or workflow does not prove a finished feature. The following require runtime evidence before acceptance: full creator visual quality, independent male/female character quality, complete NPC life simulation, world time/weather/events, broad location streaming, economy/inventory/relationships, multiplayer unlock/progression, vehicle variety, secure account services, and final in-app application-update experience.

## 7. Current execution boundary

This register records the verified branch-level inventory and the integration contract. It does not claim that the systems have already been merged, that duplicate files have already been removed, or that an Android build has passed. Integration is performed incrementally on this branch, with tests and visual evidence attached to each accepted milestone.
