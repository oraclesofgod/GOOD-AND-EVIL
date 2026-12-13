# GOOD AND EVIL — Production & Quality Standard

**Version:** 1.0  
**Status:** Mandatory production baseline

---

## 1. Standard

Excellence is the standard. A feature is not complete because it compiles, appears in a scene or works once on the developer's machine. It is complete when it is integrated, reliable, tested on its target platform and meets its approved quality criteria.

No placeholder-quality final features. No careless interfaces. No unnecessary compromises. No pretending unfinished work is complete.

## 2. Work ownership and user workflow

The production workflow is designed so the user does not need to operate a game editor or manually build the game on a personal PC.

The development partner/automation workflow is responsible for:
- Technical research and architecture.
- Repository inspection and source changes.
- Asset provenance and licence tracking.
- Build pipeline configuration.
- Android and PC packaging.
- Automated validation and regression tests.
- Device-matrix planning and test-result analysis.
- Build/version/release notes and checksums.
- Reporting blockers precisely and proposing the least burdensome resolution.

The user is responsible for creative direction, approval of major product decisions and meaningful preview/acceptance of completed milestones. Do not ask the user to perform technical tasks that can be automated or handled through available tools.

**Honesty rule:** this workflow does not imply unrestricted access to Unreal Editor, commercial assets, remote GPUs, signing credentials or physical devices. Verify each dependency before claiming it is available. If a required resource is inaccessible, name the exact dependency and offer a practical alternative.

## 3. Source and change management

- GitHub is the source of truth.
- Preserve the current project, history, signing identity and recoverable release artifacts.
- Planning documents live separately from production source changes.
- Use focused branches for changes; do not silently rewrite the active baseline.
- Review diffs before merge.
- Do not commit generated binaries or large assets unless repository policy explicitly permits them.
- Large source assets require approved storage (e.g. Git LFS or managed asset storage), provenance and licence metadata.
- Every release candidate maps to an immutable commit and build record.
- No production service connection or paid infrastructure activation without explicit approval.

## 4. Asset and intellectual-property acceptance

Every shipped asset must have:
- Identifiable source and creator/provider.
- Licence type and evidence of rights to use in the game.
- Required attribution and restrictions recorded.
- Platform/redistribution rights checked.
- Modifications documented where required.

No asset is accepted because it is easy to download. No direct copying of another game's proprietary assets, maps, UI, characters, music or distinctive presentation. AI-generated assets require rights/provenance review and visual consistency review.

## 5. Visual quality

### 5.1 Characters
- Correct scale and proportions.
- Fully rigged production model with approved materials.
- Believable locomotion and interaction animation.
- No visible rigging defects or severe clipping in core movement.
- Facial expression and lip-sync quality appropriate to the feature being shipped.
- Level-of-detail transitions must not visibly break the character.

### 5.2 Environments
- Coherent architectural language and material response.
- Grounding, collision and scale correctness.
- No floating props, disconnected roads, broken terrain or obvious asset seams.
- Lighting and atmosphere support readability and mood.
- Environment density and detail are intentional.
- Streaming boundaries do not create visible or gameplay-breaking failures.

### 5.3 UI and controls
- Designed for touch and PC input.
- Clear hierarchy, legibility and safe-area support.
- Responsive feedback and no dead/inert controls.
- No clipped labels, malformed line breaks or placeholder strings.
- Control direction and camera response must be validated on device.
- Accessibility settings must be retained and applied consistently.

## 6. Gameplay quality

- Core loop is playable from start to finish for the milestone.
- Interactions have clear affordances and reliable feedback.
- NPCs respond consistently to relevant world conditions.
- Mission state survives save/load.
- Story decisions persist and produce the intended consequences.
- No progression blockers or softlocks.
- Tutorial and onboarding communicate required controls.
- Offline mode handles connectivity loss without losing local progress.

## 7. Platform compatibility

### 7.1 Android
Compatibility is not determined by Android version alone. Validate:
- OS/API level and ABI.
- GPU and graphics API support.
- RAM and available storage.
- CPU performance and thermal behaviour.
- Screen resolution, aspect ratio and touch input.
- App lifecycle, interruptions and background/foreground transitions.
- Install, update, rollback and save migration.
- Network changes and offline behaviour.

Initial target device includes the user's Google Pixel 6a as a reference device, but it is not the only compatibility target. Expand the matrix to representative low, mid and high capability Android devices before broad release.

### 7.2 PC
Validate:
- Supported Windows version and architecture.
- CPU, RAM, GPU, VRAM and graphics driver.
- Graphics API and feature level.
- Storage and shader compilation behaviour.
- Resolution and aspect ratio.
- Keyboard/mouse and controller.
- Installer, update, uninstall and save preservation.

Publish minimum and recommended requirements only after measured test results support them.

### 7.3 Shared parity
Android and PC share the same game identity, core progression and content rules. Differences in fidelity, crowd count, draw distance, effects and input are allowed when documented and fair. No platform should be described as fully supported until its acceptance suite passes.

## 8. Performance and stability

Set explicit budgets for:
- Frame time and frame pacing.
- Memory and VRAM.
- CPU/GPU utilisation.
- Loading and streaming.
- Battery and thermal behaviour on mobile.
- Storage and patch size.
- Network bandwidth and reconnect behaviour.

Budgets are established from the vertical-slice benchmark and then frozen per milestone. Track median and worst-case behaviour, not only peak performance. Test extended sessions and thermal throttling on mobile. Avoid arbitrary universal FPS promises before target hardware is measured.

## 9. Automated build and test pipeline

The desired pipeline:
1. Validate source formatting and project configuration.
2. Validate asset references and licence manifest.
3. Run static checks and automated tests.
4. Build PC package.
5. Build Android package.
6. Run package/install smoke tests on available emulators.
7. Publish artifacts with commit, version, checksums and build logs.
8. Run physical-device acceptance on the target matrix.
9. Record results and known limitations.
10. Promote only a verified candidate.

A green CI job does not prove physical-device compatibility. Emulator results and real-device results must be labelled separately.

## 10. Test layers

- Unit tests for deterministic systems and data validation.
- Integration tests for save/load, event flow, content manifests and platform services.
- Functional tests for movement, interaction, missions and UI.
- Performance tests for representative scenes and population loads.
- Compatibility tests across device matrix.
- Offline/online transition tests.
- Save migration and corruption recovery tests.
- Download interruption, checksum and rollback tests.
- Security and privacy tests for account, sync, commerce and likeness.
- Accessibility and usability review.
- Narrative and theological review for story content.

## 11. Save and cloud-sync acceptance

- Offline progress persists after force-close/relaunch.
- Interrupted writes recover to a valid snapshot.
- Cloud sync reports last successful sync time.
- Device B receives only confirmed cloud-synchronised progress.
- Offline changes remain local until connectivity returns.
- Conflicts preserve recoverable data and never silently destroy important story state.
- Entitlements are restored from server/platform records, not trusted from local save data.

## 12. Downloadable-content acceptance

- Pack metadata displays version, size, storage, dependencies and entitlement.
- Interrupted downloads resume safely.
- Integrity is verified before activation.
- Failed installation leaves the previous working version intact.
- Saves remain compatible or migration is explicit and recoverable.
- Installed offline content remains accessible offline when designed to do so.
- Removing optional content does not delete unrelated save progress.

## 13. Cinematic acceptance

- Cinematics are skippable or replayable according to narrative design.
- Input, camera and animation transitions are stable.
- Audio/subtitles remain synchronised.
- Performance presets support target hardware.
- Event reconstructions use validated event records.
- Unknown details are not presented as factual observation.
- Pre-rendered assets have platform-appropriate resolution and size.

## 14. Privacy, safety and commerce

- Facial likeness is optional and never required for gameplay or authentication.
- Privacy information is clear before image processing.
- Retention and deletion behaviour is tested.
- Age-appropriate consent and safeguards are in place.
- Purchases are clearly priced and described.
- Server/platform receipt validation is required.
- Restore purchases and refund flows are tested.
- No manipulative purchase prompts or pay-to-win competitive advantages.
- Social features require moderation, blocking and reporting before launch.

## 15. Milestones and exit gates

### Gate 0 — Foundation
- Product documents reviewed.
- Engine access and licence dependencies verified.
- Build infrastructure proven.
- Source and asset recovery plan recorded.

### Gate 1 — Technical proof
- Representative Unreal project builds for Android and PC.
- One character, one small environment, input and camera operate on both.
- Performance and packaging evidence captured.
- Workflow does not depend on user manually running the editor.

### Gate 2 — First Living District vertical slice
- Approved protagonist and coherent district.
- Responsive controls on Android and PC.
- A small but meaningful playable story segment.
- Working interactions and NPC routines.
- Local save/load.
- Visual and performance acceptance.

### Gate 3 — Core world systems
- Time, event, reality and multi-fidelity NPC simulation integrated.
- Offline catch-up bounded and tested.
- Event history and consequence explanations verified.

### Gate 4 — Connected services and content
- Cloud saves and cross-device sync.
- Content manager and downloadable packs.
- Entitlement and purchase flows.
- Privacy and security review.

### Gate 5 — Multiplayer and expansion
- Server-authoritative multiplayer.
- Progression gating and fairness.
- Moderation, abuse prevention and load testing.
- Additional regions and realities.

### Gate 6 — Release candidate
- Platform compatibility suite passed.
- No release-blocking defects.
- Licences, privacy, security and store requirements reviewed.
- Release notes, known issues, checksums, recovery and support procedures ready.

## 16. Definition of done

A deliverable is complete only when:
- The requested behaviour exists in the actual project.
- It is integrated rather than isolated.
- Tests pass and logs/evidence are retained.
- Android and PC impact is understood.
- Save/data compatibility is checked.
- Assets and dependencies are licensed and documented.
- No unresolved release-blocking issue remains.
- User-facing claims match verified capability.

Every status report must distinguish **implemented**, **built**, **automatically tested**, **emulator-tested**, **physical-device-tested** and **approved**. These are different states.
