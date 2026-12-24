# GOOD AND EVIL — Source Comparison & Decision Register

**Date:** 2026-12-22  
**Review branch:** `audit/clean-production-source-register`  
**Current reviewed revision:** `b1ee959c8050b06cbba11b8a64079caec5900480`  
**Production branch:** `production/godot-clean-rebuild` — no merge authorised.

## Purpose and decision rule

This register separates reusable legacy material from the clean Godot application. It prevents a successful import, old prototype feature, or convenient asset from being treated as production-approved. Decisions can change only when new evidence is recorded.

## 1. Project/source comparison

| Area | Earlier/legacy source | Clean Godot source | Decision |
|---|---|---|---|
| Project structure | Earlier gameplay project on `work/milestone-01-gameplay-delivery`; historical project branches and assets remain preserved. | Native application under `new-game/`, with the current updater, save/input, content registry/catalog, district assembly and modular-character foundations. | **Use clean Godot source as the active implementation base.** Do not wholesale merge the legacy project or revive frozen prototype branches. |
| Player movement and camera | Earlier project contains a more complete authored third-person controller/camera direction and is useful as a behavioural reference. | Current player/input and camera foundations are being retained and tested in the clean project; touch/hardware input regression now passes. | **Selective reuse only.** Compare behaviours and requirements, not whole-scene copies. Preserve the clean project’s input routing and regression tests. |
| Mobile controls | Earlier project provides historical touch-control reference. | Current clean HUD now presents mobile-specific move/look/pinch/action guidance and restores it after interaction prompts; focus-loss touch-state reset is covered by regression tests. | **Keep clean implementation.** Physical-device usability still needs acceptance. |
| Save and progression | Legacy save/progression concepts are reference material. | Current clean project persists the objective state and player checkpoint on pause, return-to-menu and exit; regression suite passes. | **Keep clean implementation**, with end-to-end device and version-migration checks still outstanding. |
| Character | Earlier source has desktop and mobile hero GLBs. Both now import in the clean project. | Clean project has modular assembly and appearance foundations, but no approved production 3D protagonist or complete body/head/hair/outfit asset set. | **Keep the legacy GLBs as evaluation candidates only.** Do not wire them into the production player yet. |
| District/world | Earlier assets and procedural work are historical references; the reset document explicitly rejects the old procedural blockout as final art. | Clean project has road/layout, architecture candidate, catalog, guarded loader, content activation and runtime assembly foundations. Latest diagnostic still represents a blockout/candidate. | **Keep clean runtime architecture; reject blockout as final art.** Only reviewed, licensed, visually accepted environment assets may enter the live district. |
| Android delivery | Historical builds and signing state are not proof of current production install/update readiness. | Native updater bridge and development export workflow are in the clean project; development APK #189 passed. Production signing and real-device update acceptance are open. | **Build from the clean source.** Never treat a development-signed APK as the permanent production package. |

## 2. Legacy hero compatibility evidence

Audit workflow: `Legacy Hero GLB Compatibility Audit #171`, run ID `51033830072`, staging revision `23dbd2770dd61541900c12be6e8f9e2cf99277cb`.

The workflow checked out the exact earlier source branch `work/milestone-01-gameplay-delivery`, copied the source files byte-for-byte, imported each variant in Godot 4.4.1, and uploaded both binaries and import reports.

| Evidence | Desktop | Mobile |
|---|---:|---:|
| Source file | `good_and_evil_hero.glb` | `good_and_evil_hero_mobile.glb` |
| File size | 10,683,520 bytes | 6,932,832 bytes |
| SHA-256 | `9fefd17394db1be28900009d29600d6f9e2f536a65170535615cad8bc1fa5648` | `7c6e05bc11bcdea13fa738ade16504afd3e4ea27a4d81be45e63f186bbe83b6c` |
| Godot import | Loaded; no warnings | Loaded; no warnings |
| Mesh instances | 1 | 1 |
| Skeleton | 1 Skeleton3D; 69 bones/joints | 1 Skeleton3D; 69 bones/joints |
| Animation clips | 25 | 25 |
| Required idle/walk/run/jump/wave checks | All true | All true |

The 25 reported clips include locomotion, turning, crouch, fall, cheer, wave, and vehicle/watercraft-related poses. Independent GLB container inspection also found one glTF mesh with 15 material primitives, 12 embedded images/textures, one 69-joint skin, and **zero morph targets** in each variant. Desktop geometry has about 64,630 vertex records; mobile has about 11,201. The desktop/mobile files therefore appear to be the same authored character family at different geometry budgets, not separate male/female bodies. This establishes import and basic animation-name availability only.

### Limits of the evidence

- The import report does not establish that the character looks realistic or matches the approved protagonist brief.
- It does not demonstrate skin/material quality, facial quality, deformation under animation, foot contact, or gameplay-distance readability.
- It does not establish distinct male and female body meshes, sex-specific proportions, body morph targets, muscle/body progression, or reliable clothing fit.
- The report does not list blend shapes/morph targets or prove that the skeleton is compatible with the clean project’s modular body/head/hair/outfit assembly contracts.
- The legacy asset manifest points to a dedicated hero licence record. That record identifies the pinned Ara 3D Gen source commit and states that its MakeHuman-derived graphical assets are CC0 1.0; the pinned generator source code is MIT, and the project-authored hoodie/cross additions are maintained in this repository. The pinned upstream asset notice explicitly permits commercial and non-commercial use without attribution. This is documented provenance, not a substitute for retaining the licence notice and checking any additional material introduced by later modifications.

## 3. Decisions

| ID | Decision | Status | Reason / evidence required to change |
|---|---|---|---|
| SRC-01 | Clean Godot project is the active implementation base. | **Accepted** | It contains the current native app and validated foundations. Legacy source remains preserved for comparison and selective extraction. |
| SRC-02 | Do not wholesale merge the legacy gameplay project. | **Accepted** | It risks reintroducing old scene/input/save assumptions and conflicts with the clean-source reset. Port individual behaviour only after code review and regression coverage. |
| HERO-01 | Keep desktop and mobile legacy hero GLBs in evaluation status; do not integrate as production player assets yet. | **Held — not approved** | Import and base-asset provenance are documented. Visual, rig-deformation, modular compatibility and gender/body variation gates remain unproven. |
| HERO-02 | Require genuinely distinct male and female body foundations, not a duplicated mesh with a label change. | **Required** | Each body must be reviewed in neutral pose and animation, with correct proportions, deformation, clothing fit and supported appearance controls. |
| HERO-03 | Require an authored modular character set before approving the runtime assembly path. | **Required** | Verify body, head/face, hair and outfit compatibility, skeleton mapping, materials, animation retargeting and mobile texture budgets using actual assets. |
| WORLD-01 | Retain clean district runtime architecture, but do not approve the current diagnostic blockout as final environment art. | **Accepted** | CI proves geometry/startup and runtime contracts, not finished visual quality. |
| RELEASE-01 | Keep development APKs separate from production signing and release. | **Accepted** | Build #189 is development-signed; production identity, publishing and device update acceptance remain separate gates. |

## 4. Required evidence before hero integration

1. Preserve the existing provenance chain and CC0 1.0 asset notice with any distribution; confirm no later-added third-party material changes the rights position.
2. Produce full-body, portrait, face and rig review captures in the clean Godot renderer.
3. Inspect skin, eyes, hair, clothing, materials, topology and deformation through idle, walk, run, turn, jump and wave.
4. Verify whether the source contains useful morph targets and whether the body can support the intended appearance system.
5. Compare the legacy rig against the current modular assembly contract and test real body/head/hair/outfit assets.
6. Review distinct male and female bodies and their animation/clothing fit; do not infer this from one 69-bone skeleton.
7. Check mobile texture sizes, mesh complexity, LODs, memory and frame-time cost.
8. Record a final accept/reject decision before any production scene references the assets.

## 5. Current validation checkpoint

- Clean rebuild #596 (run ID `51033738571`): **passed**, all 23 substantive steps.
- Clean rebuild #597 (run ID `51033829975`): **passed**, all 23 substantive steps on revision `23dbd2770dd61541900c12be6e8f9e2cf99277cb`.
- Legacy hero compatibility audit #171 (run ID `51033830072`): **passed**, both source variants imported and reports/binaries uploaded.
- Android development build #205 (run ID `51033830104`): **in progress** at last check; no APK success claim until export and artifact upload complete.
- District diagnostic from #597 is not final art.
- No production merge or release has occurred.

## 6. Next execution order

1. Finish Android development build #205 and record its exact artifact/signature/hash result.
2. Run/obtain actual hero visual captures and inspect both variants before deciding whether either can be retained.
3. Verify source rights and the modular rig/body requirements; reject any candidate that cannot satisfy them.
4. Audit district asset provenance and compare complete legacy/current asset inventories before selecting a production art pack.
5. Only after these decisions, integrate approved assets into the clean project and run the full clean rebuild plus Android export.

### Additional binary inspection — 2026-12-22

The downloaded audit binaries were inspected directly, beyond the Godot import report. Both GLBs contain 15 material primitives, 12 embedded image textures, one 69-joint skin, and no morph targets. The desktop version has roughly 64.6k vertex records and the mobile version roughly 11.2k. This is useful evidence for a mobile/desktop geometry budget, but **does not establish** two body types, face/body customization, or rig deformation quality. The candidate remains held from production integration pending licence and visual review.

### Provenance record checked — 2026-12-22

The earlier source branch contains `game/assets/asset_manifest.json` and `game/assets/hero/LICENSE.md`. The licence record pins Ara 3D Gen commit `3d78dcad462feeeb64db7fe667a7c34105a10a45`, identifies the MakeHuman core graphical assets as CC0 1.0 Universal, identifies the generator source code as MIT, and records the project-authored hoodie/cross patch. The pinned upstream `scripts/ASSETS_LICENSE.txt` confirms the MakeHuman-derived base mesh, morph targets, skeleton, skins, eyes, eyebrows, eyelashes, hair, clothes and proxy meshes were released under CC0 1.0 and may be used commercially without attribution. Provenance is therefore documented for this candidate family; visual and technical acceptance are still outstanding.


## Dual-character evaluation #97 — visual review, 2026-12-22

Artifact: `good-and-evil-mpfb-dual-character-accessory-candidates`, ID `17537176614`, 67,055,469 bytes, SHA-256 `a5b1d41ebced07637de019b47a5e05027523f5496701776eea1e2f08d993ded2`, expires 2027-01-05. Workflow #97 (run ID `51035259480`) completed successfully. Four GLBs were generated and imported into Godot 4.4.1: male/female × clothing-only/all-accessories.

### What is demonstrated

- Male and female candidates were generated with different MPFB gender macro values (male 1.0, female 0.0) and separate foundation-specific skin/clothing presets.
- Both foundations have 2 morph targets recorded in the exported GLBs. The targets are macro/body-shape controls; this does **not** establish a facial-expression or face-customisation system.
- Each clothing-only GLB contains one skinned character mesh plus clothing; each all-accessories GLB contains six meshes and one skin. Each has 2 morph targets and zero animation clips.
- The full-body renders show a visibly different male/female silhouette, so the generator is not simply relabelling one identical mesh. The current shirt/jeans outfit is too generic and conceals much of the body-design quality that needs to be evaluated.

### Visual rejection findings

- The all-accessories renders show severe hair/accessory placement or mesh deformation artefacts. The male afro appears detached/overlapping behind the head; the female hairline/accessory also shows visible mesh artefacts.
- The face renders show pale/blank-looking eyes without convincing iris/pupil appearance, plus visible skin/clothing neckline intersections and jagged edges.
- The models are shown in a static diagnostic pose only. There are no locomotion/action clips in these candidate exports, so deformation during idle, walk, run, turn and jump has not been demonstrated.
- Current camera framing is useful for inspection but not a final in-game presentation. The candidate renders are diagnostic, not finished art.

### Updated decision

| ID | Decision | Status | Reason |
|---|---|---|---|
| HERO-04 | Retain MPFB as the current dual-body generation/evaluation pipeline. | **Accepted for continued evaluation only** | It successfully generates distinct male/female foundations and exports them into Godot. |
| HERO-05 | Do not approve current all-accessories variants. | **Rejected for current candidate revision** | Hair/accessory placement and face/neckline artefacts are visibly unacceptable. |
| HERO-06 | Keep clothing-only male/female variants as body/skin/fit evaluation references, not production assets. | **Held — not approved** | Distinct body foundations are visible, but eye materials, clothing fit, proportions, texture quality, animation deformation and mobile budgets still need review. |
| HERO-07 | Require a real animation/deformation pass before any hero approval. | **Required** | Candidate exports currently contain zero animation clips. Test retargeting to the chosen gameplay animation set and inspect body/clothing/face deformation. |

### Next technical batch

1. Inspect MPFB attachment placement/export for hair, eyes, eyebrows and eyelashes; identify whether the artefacts originate in asset fitting, export transforms, or the Godot import/render path.
2. Correct and rerun accessory variants; compare face close-ups and full-body views.
3. Validate eye materials/iris textures and neckline/body-clothing intersections.
4. Add a deterministic rig/deformation evaluation using the actual clean-project skeleton/animation set; do not infer rig suitability from successful import alone.
5. Generate additional outfit variants only after the base body/accessory pipeline is clean.
6. Keep all generated GLBs and renders in evaluation artifacts until the decision register changes to approved.


## Accessory isolation evaluation #98 — 2026-12-22

Workflow #98 (run ID `51036933882`) completed successfully and generated/import-tested all 12 GLB candidates: six attachment profiles for each of the male and female foundations. Profiles are clothing-only, hair-only, eyes-only, eyebrows-only, eyelashes-only and all-accessories. Artifact `good-and-evil-mpfb-dual-character-accessory-candidates`, ID `17538251029`, 114,872,019 bytes, SHA-256 `786d6e7d27bfd14cb4aad11c72f4d2fa5bcd61f0b20af1a259a7b1d4a4f2b715`, expires 2027-01-05.

**Important validation gap found during artifact inspection:** although all 12 GLBs were generated and import-tested, the workflow's diagnostic-render loop still covered only clothing-only and all-accessories. The artifact therefore contains 16 renders, not the 48 renders needed to visually isolate each of the six profiles for both foundations. No conclusion about the isolated hair, eye, eyebrow or eyelash profiles can be made from this artifact. The automated import pass is valid; the intended visual-isolation objective is not yet complete.

**Corrective action:** the workflow render loop was expanded in commit `d50d37dc05cae7d0f048d2c77f2b2ea944df1ece` to render all six profiles for both foundations, with full, portrait, face and rig views (48 diagnostic images expected). The rerun must complete and its output must be visually inspected before assigning accessory-specific causes or changing asset transforms.

The clean rebuild #608 (run ID `51037094831`) passed all 23 validation stages, including content integrity/runtime registry, deterministic content-pack building, configured main-scene startup, district junction/pedestrian geometry and district architecture candidate geometry. Its actual Godot district diagnostic is still a low-detail blockout: four simple building masses, road junctions and pedestrian crossings. It demonstrates geometric layout and intersection tests, **not** the intended finished street-level city quality. Detailed architecture, streetscape dressing, varied houses, lighting, signs, traffic and environmental art remain open.


## Accessory isolation evaluation #99 — visual review, 2026-12-22

Workflow #99 (run ID `51038674041`) completed successfully. It generated/import-tested all 12 male/female candidates and rendered the full intended 48-image set: six attachment profiles per foundation, each with full-body, portrait, face and rig views. Artifact `good-and-evil-mpfb-dual-character-accessory-candidates`, ID `17538103424`, 119,433,511 bytes, SHA-256 `0b5e55471368b8e39a23d1252bbf0511fedfa087c3d50d21ad500e8ce3421a7d`, expires 2027-01-05.

### Visual findings from the complete isolated set

- The isolated hair-only views confirm that the selected `afro01` asset is visibly poorly positioned/formed in the Godot diagnostic: the male version has a large detached-looking mass behind/above the head; the female version has a high, irregular hair mass rather than a clean fitted hairstyle. The same issue remains in all-accessories views. Do not apply an arbitrary runtime offset; inspect MPFB source asset fitting, attachment transforms, rig binding and export/import coordinate handling to identify the root cause.
- Eyes-only and all-accessories face views show pale/blank-looking eyes without convincing iris/pupil appearance. Inspect the selected low-poly eye asset, material/texture assignments and Godot GLB import path.
- The female all-accessories view shows jagged neckline/clothing intersections. Compare clothing-only against all-accessories and inspect mesh/skin fit before changing the body or outfit.
- Eyebrow and eyelash isolation renders are now available for review, but their presence in the artifact is not itself a pass. All current generated candidates remain marked `NOT_APPROVED` in provenance.
- No locomotion clips are present in the generated GLBs. A separate actual rig/deformation evaluation using the gameplay animation set remains mandatory.

### Decision update

| ID | Decision | Status | Reason |
|---|---|---|---|
| HERO-08 | Treat the #99 isolated hair and eye diagnostics as confirmed defects in the current candidate revision. | **Rejected — current assets** | Hair placement/shape and eye appearance are visibly unacceptable in isolated and combined views. |
| HERO-09 | Do not patch hair with an arbitrary fixed transform or approve current clothing fit. | **Required** | Identify and correct the source fitting/rig/export cause; validate both body foundations and compare clothing-only vs combined views. |
| HERO-10 | Preserve the six-profile/48-image diagnostic workflow as a required acceptance gate. | **Accepted** | It closes the previous #98 render-coverage gap and provides evidence for accessory-specific diagnosis. |

Next technical correction must inspect the pinned MPFB hair asset metadata and attachment/rig pipeline, eye material/texture assignment, and female neckline fit. Rerun all 48 views after any source-level correction. Do not integrate generated candidates into production scenes until visual and animation/deformation gates pass.


## MPFB source-path investigation — 2026-12-22

The complete #99 isolated renders confirm that the current afro01 hair candidate is visibly detached/poorly fitted and that the low-poly eye candidate renders without convincing iris/pupil detail. The artifact's provenance identifies the exact pinned system assets: `hair/afro01/afro01.mhclo` and `eyes/low-poly/low-poly.mhclo`.

Before changing transforms or material settings, the generator sequence was compared with the pinned MPFB 2.0.18 API and its official sample scripts:

- `HumanService.add_mhclo_asset()` imports the MHCLO mesh, runs `ClothesService.fit_clothes_to_human()`, applies MHCLO scaling, and attaches/weights the asset to the existing rig when one is present.
- The pinned MPFB sample `script_samples/10_complete_character_export_fbx.py` sets the skin, creates the game-engine rig, then attaches eyes, eyebrows, eyelashes, hair and clothes with `material_type="GAMEENGINE"`. This matches the current generator's rig-before-accessory order and material mode; therefore neither should be changed speculatively.
- The official system-assets catalogue lists afro01 as a CC0 hair asset and low-poly as a CC0 eye asset. Catalogue inclusion/licence does not establish that either asset is correctly fitted to this generated body or visually acceptable in Godot.

**Decision:** retain the existing source order and material mode for now. Do not apply a guessed runtime offset or declare the MPFB service defective. Next diagnostic must compare the accessory's Blender-space fitted mesh/bounds and Blender render immediately after `add_mhclo_asset()` against the exported GLB and Godot render. This will isolate whether the defect exists before export or is introduced by export/import. Inspect the actual MHCLO reference coordinates, scale directives, material file and texture references before changing selected assets. Current candidates remain NOT_APPROVED.

References: MPFB 2.0.18 source sample `script_samples/10_complete_character_export_fbx.py` (https://github.com/makehumancommunity/mpfb2/tree/v2.0.18/script_samples); system asset catalogue (https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html).


## 7. Latest clean foundation and NPC dialogue review — 2026-12-22

### Verified code/runtime additions

- The clean project now has a reusable NPCDialogueActor contract for authored CharacterBody3D NPC scenes, a bounded branch-definition validator, a one-session DialogueDirector, versioned dialogue lifecycle events, and a functional HUD response panel with pause/resume.
- The NPC dialogue test passed on the exact revision b1ee959c8050b06cbba11b8a64079caec5900480. This verifies the dialogue logic and UI flow without introducing a placeholder NPC model.
- The player is explicitly added to the player group. Interaction event actor classification uses that identity rather than treating every CharacterBody3D as the player.
- Clean rebuild #48086 (run ID 51175048086) passed all configured checks on the exact revision, including mission/save persistence, movement/camera/control, NPC dialogue, content security/runtime, startup and district diagnostics.

### Android build evidence and release boundary

- Android development build #48089 (run ID 51175048089) passed all 25 stages and uploaded artifact GOOD-AND-EVIL-Android-Development-295 (ID 17597092775; APK 79,534,218 bytes; package com.elohims.goodandevil.dev; version 295).
- ZIP integrity and APK Signature Scheme v2 passed with one signer. Certificate DN is CN=GOOD AND EVIL Development, O=Elohim, C=NG; certificate SHA-256 31a90ff5e2d8a0df962e758316e480d153e6cbbb1826a6df759af9079840a1d7.
- The correct GOOD & EVIL emblem is present in the exported launcher icon. The prior missing-project-icon error is resolved.
- Build metadata says signing mode temporary. No stable development signing identity is configured. This artifact is not a repeatable updater candidate and is not a production APK. Require the dedicated development keystore secrets before real-device update acceptance.

### Asset/source decisions reaffirmed

- Current clean project has no approved production hero/district asset set; only the brand icon is tracked under new-game/assets.
- Legacy hero desktop/mobile GLBs remain evaluation candidates: each imports with 69 bones and 25 animation clips; both have 15 material primitives, 12 embedded textures and no morph targets. These facts do not establish gender-specific bodies, morph-based body customization, facial quality or animation deformation.
- District diagnostic artifact 17597106877 remains a low-detail blockout, not final street-level environment art.
- No legacy hero/district asset is approved for production integration by this review. Continue with the clean runtime foundation and keep candidate art quarantined until visual, rig, provenance and device-performance gates pass.

### Updated next order

1. Create a dedicated persistent development keystore and add GAE_DEV_KEYSTORE_BASE64, GAE_DEV_KEYSTORE_PASSWORD and GAE_DEV_KEYSTORE_ALIAS to GitHub Actions secrets; do not reuse or expose the production keystore.
2. Verify fresh install and in-place update/cancel/retry/rollback on physical Android with that stable development identity.
3. Attach NPCDialogueActor to reviewed, authored NPC scenes only after model/rig approval.
4. Review hero and district candidates visually in the actual Godot renderer; record accept/reject decisions before integration.
5. Complete final Android and PC gameplay acceptance. Production signing/release remains a separate approval gate.
