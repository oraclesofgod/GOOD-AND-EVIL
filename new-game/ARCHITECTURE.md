# GOOD & EVIL — Production Architecture

Status: architecture baseline; implementation is not yet complete.

## 1. Isolation boundary

`new-game/` is the only production project root. Godot must be opened from this directory and CI must run against this directory only. No scene, script, asset, import path, autoload, plugin, build output, or resource UID from the recovered `game/` prototype may be referenced.

The recovered prototype and Unreal experiments remain historical reference material outside the runtime dependency graph. They are not subprojects, plugins, submodules, or asset sources for this generation. Do not delete them as part of this work; preservation prevents accidental loss, while explicit project-root and CI boundaries keep them inactive.

If a separate repository is created later, it must be populated from this clean project root only—not by copying the repository wholesale.

## 2. Top-level system map

- **Android application shell** — package identity, signing, permissions, lifecycle, update prompts, install handoff, app links, crash reporting hooks.
- **Godot game runtime** — rendering, world streaming, character, camera, input, interactions, missions, UI, audio and local save access.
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
    ui/
  scripts/
    core/
    world/
    character/
    camera/
    input/
    interaction/
    missions/
    save/
    audio/
    ui/
  assets/
    characters/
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

- **Core/bootstrap:** startup, configuration, service registration and safe failure states.
- **World:** district/region loading, world origin and spatial streaming boundaries.
- **Character:** original character rig, animation state, locomotion and interaction states.
- **Camera:** third-person follow, look input, collision avoidance and accessibility settings.
- **Input:** touch, keyboard/mouse and gamepad mapped to shared actions.
- **Interaction:** context detection and interaction dispatch; no mission-specific logic in the player controller.
- **Missions/narrative:** data-driven mission state and narrative progression.
- **Save:** versioned local save schema, atomic writes, validation and migration tests.
- **UI:** scalable HUD, menus, accessibility and device-specific layout.
- **Audio:** buses, spatial audio and dynamic mix.
- **Content:** manifests and optional packs; core boot must work without optional packs.

## 4. App update vs game-content update

These are separate release systems:

1. **Application update:** changes executable code, engine version, native plugins, permissions or package metadata. Android requires a compatible package signature and monotonically increasing version code. A direct-APK update can be detected and prepared in-app, but Android presents an install/confirmation flow; the app cannot silently replace itself. If distributed through Google Play, use the store's supported update flow.
2. **Content update:** changes approved game data such as district packs, textures, audio or narrative bundles without changing the APK. The runtime checks a versioned manifest, verifies hashes/signatures, checks free storage, downloads safely, stages the pack, and activates it only after validation. Keep a known-good pack for rollback.

Never confuse a content pack with an application update. A failed content update must not make the app unlaunchable.

## 5. Update manifest contract (initial design)

Required fields: `schema_version`, `channel`, `app_version`, `version_code`, `minimum_supported_version_code`, `release_notes`, `published_at`, `artifact_url`, `artifact_sha256`, `content_manifest_version`, and `mandatory`.

The manifest endpoint must be HTTPS. Release metadata must be authenticated; downloaded artifacts must be integrity-checked before use. Never put signing secrets in the repository or client.

## 6. Rendering strategy

Do not assume one renderer is best for every device. Benchmark Godot's Compatibility and Mobile renderers on representative Android hardware, and Forward+ on supported desktop hardware. The first renderer choice is provisional until the same original character/environment scene is compared on target devices.

Art quality is not only post-processing. Prioritize authored geometry, believable proportions, high-quality PBR material maps, good UVs, animation, lighting design, grounded contact, composition, and level-of-detail discipline. Add custom shaders and post effects selectively. A custom shader can approximate some effects but cannot make every missing renderer feature equivalent at the same cost or compatibility.

## 7. Quality and release gates

- No legacy resource references.
- No placeholder final assets.
- Asset provenance and licenses recorded.
- Actual engine captures tagged with project, engine version, commit, device/renderer and diagnostic/approved state.
- Character, environment, animation, controls and camera reviewed together.
- Frame time, memory, load time, storage footprint and thermal behavior measured on representative hardware.
- Update path tested for interrupted download, invalid hash, insufficient storage, incompatible signature/version, rollback and offline startup.
- Release artifact signed through a protected process; signing material never committed.

## 8. Current implementation status

This commit establishes the project root and architecture only. It does not yet implement a playable scene, Android shell, updater, content delivery backend, character, environment, or performance profile.
