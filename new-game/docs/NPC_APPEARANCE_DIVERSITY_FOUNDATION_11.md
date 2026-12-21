# NPC appearance diversity foundation — 2026-12-21

## Scope of this implementation
A deterministic NPC appearance-profile generator has been added to the clean project. It creates stable per-person design data from a unique identity ID, role and age band. Recreating the same identity produces the same profile, which is necessary for recognisable residents and save/offline simulation consistency.

This is a data foundation, not a claim that the game already contains finished 3D assets for every profile. A compatible modular character renderer, approved male/female rigs, age morphs, hair, clothing and accessory assets still need to be connected and visually accepted.

## Profile dimensions
- Age bands: child, teen, young adult, adult, middle-aged and elder.
- Role wardrobe families: office worker, trader, driver, security, student, mechanic, street thug, resident and cleaner.
- Individual variation: body frame, skin tone palette, hairstyle, build, height scale, accessory seed, face-variation seed, hair-colour seed, outfit-colour seed and facial-detail seed.
- Age presentation: distinct visual and posture presets; elder profiles use a grey/white hair palette preset and age-specific hair choices.
- Stable identity: seeded from the NPC identity string and an explicit variation salt, not from frame time or global random state.
- Nearby-crowd de-duplication: `create_distinct()` evaluates deterministic candidates against the already-assigned visible crowd and selects the candidate with the strongest channel separation. It does not promise mathematical uniqueness when the available profile space is exhausted.

## Important visual-design rule
Role is not a substitute for identity. Two office workers must not automatically share the same face, body, hair and outfit. Role selects a coherent wardrobe family; deterministic per-person variation supplies individual appearance. Age must be visible in the eventual face/skin/hairstyle assets and supported by animation/posture, not represented only by a label.

## Current limits
- The profile generator does not create meshes, facial morphs, hair geometry, clothing or textures.
- Crowd de-duplication operates on profile data only; it cannot prove that final rendered characters look distinct until approved assets and material variation are connected.
- It does not yet assign voice, accent, facial expression, gait animation or social behaviour.
- Asset coverage for each wardrobe/age/body-frame combination is not yet available.
- No NPC scene/population runtime has been migrated into the clean project yet.

## Acceptance gates before NPC population approval
1. Same identity yields byte-for-byte equivalent profile values across launches.
2. Different identities in the same role produce visibly different approved appearances across face, hair, build, outfit and accessories.
3. Age bands are visually distinguishable in close-up and gameplay-distance captures.
4. Role outfits read correctly without reducing every role to a uniform stereotype.
5. All supported body frames have compatible clothing and animation rigs.
6. NPC profile save/load preserves identity and appearance.
7. Population tests reject missing asset variants rather than silently showing identical fallback characters.
8. Crowd capture demonstrates no obvious repeated character within the same nearby view.

## Integration status
Added to the isolated staging branch only. No NPC actor, mesh or population system is claimed complete, and the production branch remains untouched.


## Modular assembly bridge — added on 2026-12-21

A new `NPCAppearanceAssemblyPlan` preflight now resolves a profile and explicit slot-to-asset map against the character asset catalog before asking `CharacterAssembler` to instantiate anything. It requires a stable identity, explicit rig family and skeleton profile, and distinct registered body, head, hair and outfit assets. It rejects missing slots, duplicate asset IDs, wrong asset types, unsupported body foundations, rig/skeleton mismatches and invalid or missing scene resources. Failed preflight returns no partial asset selection.

Regression coverage now includes incomplete modular scenes, a missing hair slot, wrong rig family, male-only assets selected for a female foundation and missing stable identity. The clean Godot workflow runs this suite. These are negative/fail-closed contract tests; they do not prove a finished assembled character can render or deform correctly. Actual approved modular scenes and compatible skeleton assets remain a prerequisite for a visual assembly test.
