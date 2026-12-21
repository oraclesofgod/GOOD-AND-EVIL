# GOOD AND EVIL — Foundation Acceptance Matrix

This matrix is the release gate for the first complete production foundation. A check is not passed by the existence of a script or a green static check alone.

| Area | Required behavior | Automated evidence required | Device / visual evidence required | Status |
|---|---|---|---|---|
| Clean boot | App launches to branded entry and reaches playable scene without missing resources | Import + scene smoke test | Android cold launch | Not run |
| Identity | Stable package ID, version code/name and signing certificate | APK metadata + signature verification | Upgrade/install confirmation | Not run |
| Camera | Smooth orbit, pitch limits, stable framing, no protagonist/road-only framing | Camera bounds and target tests | Landscape Android capture | Not run |
| Camera-relative movement | Input direction follows camera orientation at 0/90/180/270 degrees | Basis unit tests | Manual directional test | Not run |
| Touch ownership | Joystick, look pad and action buttons retain independent pointer ownership | Multi-pointer event tests | Multi-touch Android test | Not run |
| Concurrent controls | Move + look + run + jump + interact can overlap without one input cancelling another | Input-state matrix tests | Simultaneous touch test | Not run |
| Running | Hold-to-run works with analog movement and releases cleanly | Input transition tests | Android + gamepad | Not run |
| Running jump | Run momentum carries into a forward leap with takeoff, airborne and landing states | Trajectory/state tests | Character animation capture | Not run |
| Walk cycle | Feet remain grounded; no skating/floating from incorrect animation root motion | Animation state tests | Slow-motion visual inspection | Not run |
| Camera framing | Full body remains framed during walk/run/jump across camera pitch/distance | Camera framing tests | Device screenshots/video | Not run |
| Wave | Contextual wave is available when appropriate and does not interrupt locomotion improperly | Action-state tests | Animation review | Not run |
| Sit | Detect valid seat anchors, align, sit, stand; reject blocked/invalid seats | Seat interaction tests | Multiple furniture types | Not run |
| Vehicle | Enter, drive, brake, exit; player and vehicle input contexts do not conflict | Vehicle state tests | Android controls and gamepad | Not run |
| Flight | Separate flight context with appropriate axes, camera and collision handling | Flight model tests | Flight scene test | Not run |
| Character identity | Male and female use distinct authored rig families; no model substitution | Asset catalog + imported rig tests | Approved male/female renders | Blocked: neither dual-foundation candidate approved |\n| Character creator | First-run and in-game editor; real-time 3D preview; face/body morphs; stature; hair/outfit/accessories; save/load into player runtime | Creator scene/UI tests, profile migration and runtime spawn tests | Front/profile/three-quarter/full-body + close-up + Android capture | Partially wired: schema v3, first-run route, save service and HUD edit; 2D preview only, no 3D foundations |
| Character animation | Correct retargeting, idle/walk/run/jump/social transitions on both foundations | Animation resource and transition tests | Rendered animation review for male/female | Blocked: existing single hero candidate unimported in clean project; dual candidates unapproved |
| Save | Versioned, atomic save/load and migration behavior, preserving progress and character profile together | Fresh save, interrupted save, v2-to-v3 profile migration and round-trip tests | Restart persistence test | Implementation added; full contract CI pending |
| World simulation | Hybrid world time, controlled offline simulation and deterministic event progression | Clock/event tests | Long-session profiling | Not run |
| NPCs | Schedule, movement, reaction and social systems respect simulation budgets | Unit/integration tests | Population performance capture | Not run |
| District | Recognisable street-level environment, curved roads, junctions, varied buildings and stable rendering | Asset import + scene validation | Desktop/mobile visual comparison | Blocked: visual acceptance |
| Interactions | Interactable discovery, prompts and action results remain consistent | Interaction target tests | In-world test | Not run |
| Updater manifest | One schema, signed/trusted source, correct package/version/hash/size/certificate | Schema and signature tests | Published endpoint check | Blocked: contract mismatch |
| Updater download | Download progress, retry, partial cleanup and size/hash verification | Download simulation tests | Network interruption test | Not run |
| Android installer | Native plugin names/methods match Godot bridge and FileProvider paths | Android bridge build + API contract test | Actual install on device | Blocked: integration mismatch |
| Mandatory update | Critical update gate blocks entry until current; failure offers retry/quit and never false success | Policy-state tests | Outdated build test | Not run |
| Content packs | Signed manifest, path safety, integrity, atomic activation and rollback | Security/installer tests | Download/activate/restart test | Not run |
| Branding | Custom app icon and splash, no default Godot identity in user-facing surfaces | Resource/config checks | Launcher and startup screenshots | Not run |
| Performance | Stable frame pacing and memory budget on target Android device | Profiling build reports | Extended device session | Not run |
| Release artifact | Reproducible signed APK with verified manifest and published checksums | CI artifact audit | Install and launch | Not run |

## Mandatory concurrency test cases

The input router must be tested against at least these overlapping states:

1. Move + camera orbit.
2. Move + run hold.
3. Move + camera orbit + run hold.
4. Move + jump press while running.
5. Move + jump + camera orbit.
6. Move + interaction press.
7. Camera pinch zoom while movement continues.
8. Release one pointer while other pointers remain active.
9. Rapidly switch from walking to running and back.
10. Enter/exit vehicle while touch controls are active.

## Definition of "ready"

The foundation is ready for release only when:
- All critical automated tests pass.
- Godot import produces no script parse errors, missing resources or unresolved dependencies.
- Android export succeeds with the intended package identity and signing lineage.
- The app installs and launches on a real target device.
- The user-facing controls and visuals pass the stated device acceptance checks.
- The updater can detect, download, verify, hand off to Android, and confirm the installed version.
- No known release-blocking issue remains open.

A CI success is necessary, not sufficient. No document, branch, or build should label the application "error-free" without this evidence.
