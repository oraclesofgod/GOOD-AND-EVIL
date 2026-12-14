# GOOD & EVIL — Production Architecture

Status: architecture baseline; implementation is not yet complete.

## 1. Isolation boundary

`new-game/` is the only production project root. Godot must be opened from this directory and CI must run against this directory only. No scene, script, asset, import path, autoload, plugin, build output, or resource UID from the recovered `game/` prototype may be referenced.

The recovered prototype and Unreal experiments remain historical reference material outside the runtime dependency graph. They are not subprojects, plugins, submodules, or asset sources for this generation. Do not delete them as part of this work; preservation prevents accidental loss, while explicit project-root and CI boundaries keep them inactive.

If a separate repository is created later, it must be populated from this clean project root only—not by copying the repository wholesale.

## 2. Top-level system map

- **Android application shell** — package identity, signing, permissions, lifecycle, update prompts, install handoff, app links, crash reporting hooks.
- **Godot game runtime** — rendering, world streaming, character creation, character runtime, camera, input, interactions, missions, UI, audio and local save access.
- **Content delivery** — versioned optional world/content packs, integrity checks, storage checks, resumable downloads and offline availability.
- **Update service** — signed/versioned release manifest, minimum supported app version, release channel, download metadata and rollback/maintenance state.
- **Build and release pipeline** — pinned engine/toolchain, reproducible exports, artifact verification, signing, staged rollout and release notes.

The game runtime must not own signing keys or silently replace its own Android package.

## 3. Runtime modules

```
new-game/
  project.godot
  scenes/
    boot/
    world/
    character/
    character_creation/
    ui/
  scripts/
    core/
    world/
    character/
    character_creation/
    camera/
    input/
    interaction/
    missions/
    save/
    audio/
    ui/
  assets/
    characters/
      bodies/
      heads/
      hair/
      clothing/
      materials/
      rigs/
      animations/
    environments/
    materials/
    animations/
    audio/
    ui/
  content/
    manifests/
  tests/
  docs/
```

Module responsibilities:

- **Core/bootstrap:** startup, configuration, service registration and safe failure states.\n- **Platform runtime:** shared platform identification, engine/app version reporting and writable content/cache roots. Android/iOS native behavior remains behind future platform adapters.
- **World:** district/region loading, world origin and spatial streaming boundaries.
- **Character creation:** data-driven appearance options, compatibility rules, preview scene, presets, validation and a versioned appearance profile. It owns no movement or mission logic.
- **Character runtime:** original modular character assembly, rig, animation state, locomotion and interaction states. Appearance data is applied to the runtime character without changing gameplay balance.
- **Camera:** third-person follow, look input, collision avoidance and accessibility settings.
- **Input:** touch, keyboard/mouse and gamepad mapped to shared actions.
- **Interaction:** context detection and interaction dispatch; no mission-specific logic in the player controller.
- **Missions/narrative:** data-driven mission state and narrative progression.
- **Save:** versioned local save schema, atomic writes, validation and migration tests. Character appearance is saved as player data, not baked into a screenshot or a one-off scene.
- **UI:** scalable HUD, menus, character creator, accessibility and device-specific layout.
- **Audio:** buses, spatial audio and dynamic mix.
- **Content:** manifests and optional packs; core boot must work without optional packs.

## 4. Character creation and customisation

The player character is a designed, modular character system—not a generic placeholder and not an unrestricted procedural-human promise.

The initial creation scope is:
- selectable character presentation/body base where supported by the story;
- adjustable stature/body proportions within rig-safe ranges;
- selectable face/head presets and supported facial feature controls;
- skin tone range;
- hair styles and colours;
- clothing and outfit selection;
- a preview scene with front, three-quarter and gameplay-camera checks;
- save/load of a versioned appearance profile.

Technical rules:
- Use a consistent original base mesh/rig family with compatible modular parts.
- Define explicit compatibility metadata for heads, hair, body shapes, clothing and animation.
- Use blend shapes/morph targets only where the selected model and export pipeline support them reliably.
- Validate clipping, deformation, skinning, facial silhouette and animation across the supported combinations; do not expose combinations that visibly break.
- The character creator must not reduce the quality of the default character. A strong authored preset ships as the first-run option.
- Gameplay stats and story outcomes must not be paywalled through body or face choices.

Facial animation/synchronisation is a later production layer. Core story expressions and readable dialogue performance remain part of the base experience. If a premium facial-performance/customisation pack is introduced, it must be an optional, clearly described purchase—not a requirement to understand the story. No loot-box/randomised paid cosmetics.

## 5. App update vs game-content update

These are separate release systems:

1. **Application update:** changes executable code, engine version, native plugins, permissions or package metadata. Android requires a compatible package signature and monotonically increasing version code. A direct-APK update can be detected and prepared in-app, but Android presents an install/confirmation flow; the app cannot silently replace itself. If distributed through Google Play, use the store's supported update flow.
2. **Content update:** changes approved game data such as district packs, textures, audio or narrative bundles without changing the APK. The runtime checks a versioned manifest, verifies hashes/signatures, checks free storage, downloads safely, stages the pack, and activates it only after validation. Keep a known-good pack for rollback.

Never confuse a content pack with an application update. A failed content update must not make the app unlaunchable.

## 6. Renderer profiles and visual quality

The project uses platform-specific renderer profiles:
- Desktop: Forward+ as the high-quality profile.
- Android: Mobile renderer as the intended high-quality mobile profile.
- Compatibility: not the default and not a visual target; consider only as a separately tested fallback for hardware that cannot run Mobile.

This does not mean every Android device will run the Mobile renderer at the desired quality. Confirm Vulkan/device support, driver stability, GPU frame time, memory, heat and sustained frame rate on actual target hardware. Do not force Forward+ on Android simply to claim one renderer everywhere; the renderer must serve the visual target without making the game unstable or unplayable.

Art quality is not only post-processing. Prioritize authored geometry, believable proportions, high-quality PBR material maps, good UVs, animation, lighting design, grounded contact, composition, and level-of-detail discipline. Custom effects may supplement the renderer, but cannot guarantee feature parity with another engine or renderer.

## 7. Update manifest contract (initial design)

Required fields: `schema_version`, `channel`, `app_version`, `version_code`, `minimum_supported_version_code`, `release_notes`, `published_at`, `artifact_url`, `artifact_sha256`, `content_manifest_version`, and `mandatory`.

The manifest endpoint must be HTTPS. Release metadata must be authenticated; downloaded artifacts must be integrity-checked before use. Never put signing secrets in the repository or client.

## 8. Quality and release gates

- No legacy resource references.
- No placeholder final assets.
- Asset provenance and licenses recorded.
- Actual engine captures tagged with project, engine version, commit, device/renderer and diagnostic/approved state.
- Character, environment, animation, controls and camera reviewed together.
- Frame time, memory, load time, storage footprint and thermal behavior measured on representative hardware.
- Update path tested for interrupted download, invalid hash, insufficient storage, incompatible signature/version, rollback and offline startup.
- Release artifact signed through a protected process; signing material never committed.

## 9. Current implementation status

This commit establishes project configuration and architecture only. It does not yet implement a playable scene, Android shell, updater, content delivery backend, character creator, character model, environment, or performance profile.
