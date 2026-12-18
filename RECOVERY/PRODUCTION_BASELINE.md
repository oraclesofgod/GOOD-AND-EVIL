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


## Asset inventory findings — 2026-12-18

The frozen production tree was enumerated directly from its Git tree at commit `c7c5c8e4749c6a9e8c94819a9fbd8d3edb008494`. The clean-rebuild tree was enumerated at `ffd8c3f07db75fa5625e88c7ac74f220cfa62c51`.

| Asset | Frozen production | Clean rebuild | Finding |
|---|---:|---:|---|
| Hero desktop GLB | 9,685,552 bytes | 9,685,552 bytes | Same Git blob SHA; binary identical |
| Hero mobile GLB | 6,080,572 bytes | 6,080,572 bytes | Same Git blob SHA; binary identical |
| District desktop GLB | 55,567,656 bytes | 16,975,416 bytes | Different binaries; do not replace without visual/content comparison |
| District mobile GLB | 31,941,900 bytes | 12,405,584 bytes | Different binaries; do not replace without visual/content comparison |

The frozen branch's `game/assets/asset_manifest.json` explicitly records:
- Hero: `pending_visual_and_license_review`.
- Golden Hour District: `blocked_replacement_required`.
- Both have empty acceptance-evidence arrays.
- Visual review and licence evidence are mandatory; greybox worlds and procedural blockout generators are not approved as final art.

The rebuild's `new-game/docs/RECOVERED_VISUAL_ASSET_AUDIT.md` describes the recovered hero and district files as isolated candidates, not approved production assets. It records technical GLB structure (including hero rig/animation clips and a substantial district mesh/material inventory), while explicitly requiring visual, animation, Android, runtime-cost and provenance review.

The rebuild's `new-game/docs/DISTRICT_BLOCKOUT.md` confirms that the four building masses were diagnostic geometry, and that the later architectural study uses primitive mesh construction and simple materials. That study is also explicitly NOT_APPROVED; its validation was pending in the document.

### Consequence

- Preserve the exact hero binaries; there is no evidence that swapping them would improve the current preview.
- Do not use the smaller rebuild district as a presumed improvement. Its file size alone says nothing about visual quality, and the source audit does not approve it.
- The former district is also not release-approved: its own manifest says replacement is required.
- The next valid district decision must come from side-by-side actual renders of both GLBs, using the same camera positions and lighting, followed by an in-engine and Android review. No district binary has been promoted or overwritten by this audit.

### Next evidence gate

Produce tagged renders of the frozen and rebuild desktop district GLBs from matching views (overview, main street, junction, church/landmark and reverse street view), then inspect mobile variants separately. Only after that comparison should we select a district source or begin a targeted rebuild of its weak areas.
