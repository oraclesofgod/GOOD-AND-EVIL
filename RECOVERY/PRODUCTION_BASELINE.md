# GOOD & EVIL — Recovered Production Baseline

Date: 2026-12-18
Status: RECOVERY BRANCH CREATED — AUDIT IN PROGRESS
Branch: `recovery/production-baseline`
Starting point: `production/visual-foundation-reset`

## Purpose

This branch is a protected working copy for recovering the intended GOOD & EVIL production direction. It is not a replacement release and is not approved for APK export. The frozen production branch remains untouched.

The clean rebuild is a source of selectively reusable engineering work, not the product definition and not an automatic replacement for the former edition.

## Confirmed repository findings

1. The Android Preview was built from the integration branch's `game/` project. It did not build the separate `new-game/` project. Therefore work in `new-game/` was not evidence of improvements delivered in that APK.
2. The `new-game/docs/DISTRICT_BLOCKOUT.md` record explicitly calls its four simple rectangular building masses diagnostic geometry, not final environment art. It says the buildings are not designed, modelled, textured or approved as final.
3. The mobile controls script on the integration branch remains the same basic CanvasLayer control system as the former production branch. The integration changes mainly enlarge/reposition the joystick and RUN/JUMP/USE/BRAKE/WAVE buttons. This is not the agreed control redesign.
4. The rebuild's district assembly script is materially different from the former branch's script (659 lines versus 529 at the inspected refs). Line count is not a quality measure; the resulting GLBs and in-engine captures must be compared before choosing either output.
5. The recovered-asset audit says the former branch's hero and Golden Hour District GLBs were copied into an isolated review package. It explicitly marks them as candidates, not production-approved assets. The audit reports substantial authored district content, but requires visual, runtime, mobile and provenance review.
6. The current playable `game/project.godot` configuration uses GL Compatibility. Do not claim Forward+ or premium visual parity has been achieved.
7. The CI APK build passed packaging checks for the separate Preview identity, but that proves build/export integrity, not visual quality, gameplay completeness or successful device validation.

## Recovery rules

- Do not modify `production/visual-foundation-reset`.
- Do not merge PR #21.
- Do not overwrite approved or candidate GLBs in place.
- Do not promote diagnostic blockout geometry into production.
- Keep the former app's footage as the user-facing visual comparison baseline.
- Compare desktop and mobile assets separately.
- No APK is a milestone unless its visible changes are demonstrated against the former app and the requested acceptance checks pass.

## Required audit before production changes

### A. Former edition inventory
Record the actual scene graph, scripts, input/control layout, hero assets, district assets, environment settings, missions, interactions, and working systems from the frozen baseline.

### B. Rebuild inventory
Record the same categories from the clean rebuild and integration branch. Classify each difference as:
- proven improvement,
- useful but unintegrated engineering work,
- diagnostic/placeholder,
- regression,
- unverified.

### C. Visual acceptance
Capture the same camera positions and comparable lighting in both versions:
- street-level forward view,
- street-level reverse view,
- junction/corner view,
- district overview,
- protagonist framing and scale,
- mobile control layout.

### D. World architecture acceptance
The production plan must explicitly support both recognisable real-world locations and fictional realities as connected parts of the same narrative world. The first district is only one location, not the entire game concept. Story progression, NPCs, world time, events, character development, vehicles and future multiplayer must be planned as connected systems rather than disconnected demos.

## Immediate production sequence

1. Finish the source and asset inventory.
2. Select the best verified former/rebuild assets without overwriting originals.
3. Restore the former edition's strongest visual baseline in this isolated recovery branch.
4. Replace incomplete district masses with complete, coherent authored buildings and finished street frontage.
5. design and implement a genuinely improved mobile control experience; do not merely scale the old buttons.
6. Validate on desktop and Android, then publish tagged comparison captures.
7. Only after acceptance, prepare a new preview APK.

## Current acceptance status

- Former visual baseline: user identifies former app as stronger; exact asset-level comparison still required.
- District improvement: NOT ACCEPTED.
- Mobile controls redesign: NOT STARTED.
- Real-world + fictional world architecture: NOT YET DEMONSTRATED IN PLAYABLE BUILD.
- Android device validation: NOT VERIFIED.
- Release readiness: NOT READY.

This document records the recovery direction and verified findings. It does not claim unfinished work is complete.
