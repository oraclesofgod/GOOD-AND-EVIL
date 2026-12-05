# Development Status

Last updated: 2026-12-05

## Repository and workflow

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Canonical branch: `main`
- Source of truth: GitHub.
- Vercel: intentionally not connected.
- Lovable: not used for editing or commits.
- Development is independent of Elohim's Bible production systems.

## Current phase

**Cloud feasibility lab — browser preview deployed; physical-device acceptance remains open.**

Engine selection is still deliberately open. Godot 4.4.1 and a Three.js browser prototype are being compared. No production engine decision should be made from compile success alone.

## Current Three.js prototype

The First Living District prototype currently includes:

- A responsive Three.js scene with a third-person follow camera.
- A rigged and animated player character with idle, walk, and run animations.
- Eight procedurally assembled contemporary house placements; the architecture is not yet a photorealistic licensed asset set.
- Twenty-two procedural tropical palm placements; vegetation fidelity remains below the approved target.
- A small street layout with sidewalks, curbs, road markings, two vehicle placements, and imported Poly Haven street-lamp and apartment-facade GLBs.
- Touch movement pad, drag-to-look camera, pinch-to-zoom, and run control.
- Desktop keyboard movement, mouse camera control, and mouse-wheel zoom.
- Ground-aligned imported character and loaded-house/tree collision boundaries with wall-sliding movement.
- Landscape-first mobile presentation with a portrait rotation prompt.
- Live FPS sampling.

The collision registry currently contains 30 blockers (8 houses and 22 palms). The Poly Haven pipeline currently imports two model assets (street lamp and modular apartment facade), three PBR texture sets (asphalt, concrete, plaster), and one HDR environment. These improve material response and add a small amount of licensed geometry; they do not make the district photorealistic. The browser test waits for the character and all required city assets before accepting startup.

## Latest verification state

- Current `main` head: `c8ea6d44d41f2706cbd922fdabf2a147c80f3396`.
- Workflow #72 is running: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/47549348324.
- Godot 4 headless validation has passed in that run.
- Poly Haven asset acquisition and the Three.js production build have passed in that run.
- The Three.js browser runtime/mobile-orientation job is still running; its result and screenshot have not yet been accepted.
- Do not treat this commit as a finished visual milestone or release candidate.

## What this proves — and does not prove

The current cloud run has not completed. Its completed steps prove that Godot headless validation, Poly Haven asset acquisition, and the Three.js production build passed. Browser runtime, collision, orientation, and screenshot checks remain unverified until the workflow completes.

It does **not** prove:
- Visual quality or comfortable controls on a physical phone.
- Sustained frame pacing, heat, memory use, or battery behaviour on Android or iPhone.
- Native Android installation or iOS export/signing.
- Collision, a complete interaction loop, NPC simulation, save/load, or multiplayer.
- That the Three.js prototype is the final production engine.

The current district remains a feasibility prototype, not the finished First Living District.

## Visual development pass — district art direction 02

The Three.js scene has received a second environment-composition pass:

- Replaced the featureless single-colour ground slab with a vertex-painted, gently varied terrain mesh.
- Added a procedural daylight sky gradient and atmospheric horizon fog without a heavy HDR download.
- Added instanced lawn texture, raised kerbs, road markings and pedestrian crossing details.
- Added lightweight procedural asphalt, pavement and kerb surface maps without external texture downloads.
- Narrowed pedestrian pavements and aligned the house driveways so lawn detail no longer spills across the road/pavement corridors.
- Added house-front paths, driveways, planting beds, low hedges and garden fencing.
- Extended the outer tree line to soften the abrupt edge of the playable block.
- Reduced the renderer's pixel-ratio ceiling slightly to protect mobile GPU budget.

This is a composition and readability improvement, **not a photorealism milestone**. The current Kenney neighbourhood assets are deliberately lightweight and visibly stylised. The houses, vegetation, road surfaces, and character materials still need a coherent higher-fidelity art direction and real-device review. Do not describe this scene as realistic or premium-complete.

## Next acceptance gates

1. Complete and inspect workflow #72, including its visual-verification screenshot; repair runtime failures before adding features.
2. Replace the procedural house and palm geometry with a coherent, higher-fidelity licensed asset family. The two current imported models and three PBR sets are only an initial asset pipeline proof.
3. Expand the street block as a cohesive composition: architecture, road surfaces, vegetation, street furniture, vehicles, and people must share one visual quality level.
4. Add asset provenance, scale/origin checks, mobile texture budgets, LODs, and collision proxies to the asset-ingestion gate.
5. Verify character grounding, collision coverage, camera, touch controls, and orientation in browser automation and on a physical phone.
6. Measure frame pacing, memory, and thermal behaviour on representative Android and iPhone hardware before selecting the production engine.
7. Keep the engine decision open until the same gameplay/visual acceptance criteria are tested on both candidates.are; separately assess the iOS toolchain.
8. Select the production engine only after evidence supports the decision.
9. Then build the First Living District vertical slice: polished movement and camera, coherent neighbourhood art direction, purposeful interactions, a small number of believable NPCs, an introductory narrative encounter, local save/load, and target-device performance.

## Completion standard

A milestone is complete only when the implementation exists in the repository, passes its stated automated checks, has been evaluated against the relevant real-device acceptance criteria, and its limitations are clearly recorded. A prototype is not a finished game feature.


## Gameplay foundation milestone — character grounding, collision and camera zoom

- Added smooth pinch-to-zoom for touch devices and mouse-wheel zoom for desktop, with bounded camera distance and eased transitions.
- Registered collision footprints for the loaded eight house models and twenty-two tree models.
- Player movement now resolves horizontal axes independently to stop entry into house footprints and tree trunks while allowing the player to slide along obstacles.
- Imported character bounds are measured and offset so the model's lowest point aligns with the ground plane.
- Browser acceptance test now checks zoom response, collision registry counts, and a direct attempted walk into a house.
- This is the first collision pass, not a complete physics system: terrain height sampling, fences, street furniture, dynamic objects, NPC collision, and full capsule/mesh collision remain future gameplay requirements.


## Realistic tropical district rebuild — 2026-12-05

The previous stylised Kenney neighbourhood has been removed from the active Three.js scene. The scene now uses a unified authored tropical-city direction: contemporary two-storey homes with layered plaster/stone facades, recessed glazing, balconies, metal screens and gated gardens; a continuous multi-lane avenue with pavements, kerbs and markings; individually shaped palm fronds; planted verges and flowers; street lighting; distant high-rise silhouettes; and curbside vehicles. Procedural asphalt, concrete and stone maps provide surface variation.

The player character, third-person camera, touch/keyboard controls, camera zoom and initial house/tree collision registry remain in place. Collision diagnostics retain eight house footprints and twenty-two palm-trunk footprints for the existing browser acceptance checks.

**Important limitation:** this is a procedural geometry rebuild and a coherent visual-direction foundation, not a claim of photorealistic asset quality. The buildings, palms, vehicles and distant skyline are authored meshes, not scanned production assets. It must be judged from the new browser screenshot and on the target phone. The next quality gate is a fresh visual review, followed by replacing any procedural hero assets that still fail the approved reference standard with licensed, consistent PBR assets. No low-poly Kenney environment assets remain in the active district scene.


## Character asset upgrade — 2026-12-05

- The Three.js player and ambient street NPCs now use the rigged, textured Casual Man GLB by vinish.dev (13,816 triangles, 869 KB source listing; Idle, Walk and Run clips).
- The asset pipeline downloads the GLB during CI and includes its CC BY 4.0 credit file in the published build: "Casual Man" by vinish.dev, https://vinish.dev/free-3d-models/.
- The asset is shared by the player and four animated ambient pedestrians. It is a game-ready stylized human asset, not a photorealistic scanned character; visual acceptance still requires a later character-quality pass and real-device testing.
