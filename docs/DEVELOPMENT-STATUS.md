# Development Status

Last updated: 2026-12-06

## Repository and workflow

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Canonical branch: `main`; GitHub is the source of truth.
- Vercel is intentionally not connected. Lovable is not used for editing or commits.
- GitHub Pages preview: https://oraclesofgod.github.io/GOOD-AND-EVIL/

## Current disposition

**The cloud feasibility prototype is operational and its latest automated checks pass. The game is not complete, and the visual acceptance target has not been met.**

Do not describe this as a finished game, a finished district, a photorealistic result, or a mobile-device-approved release. The approved visual target remains a cohesive, realistic open-world district with convincing architecture, people, vehicles, vegetation, materials, and atmosphere.

## Verified latest revision

- Branch: `main`
- Commit: `d08d14fd13084a2336c0a98f841a3a0072f43550`
- Workflow #102: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/47553876694
- Workflow result: **success**
- Godot 4 headless import and smoke test: passed.
- Three.js production build and browser runtime/mobile orientation tests: passed.
- Poly Haven asset acquisition: passed.
- GitHub Pages deployment: passed.
- Visual-verification screenshot artifact: `good-and-evil-visual-verification` (run #102).

The screenshot was inspected after the workflow completed. It confirms a functioning landscape browser scene, third-person player, touch HUD, avenue, sidewalks, street furniture, buildings, and distant skyline. It also confirms the visual gap: the player and NPCs remain stylized game-ready models; buildings and vehicles remain visibly simplified; tree forms and the overall street composition are not yet at the approved realism level. Automated tests establish runtime behaviour, not visual quality.

## Current prototype capabilities

- Third-person follow camera and player character.
- Keyboard and touch movement, drag-to-look, pinch-to-zoom, desktop mouse-wheel zoom, and run control.
- Landscape-first mobile presentation with portrait rotation guidance.
- Ground alignment and initial house/tree movement blockers with wall sliding.
- Procedural contemporary district layout, street furniture, road details, vehicles, vegetation, and distant skyline.
- Rigged Casual Man player/NPC asset with animation support and four ambient pedestrian instances.
- Poly Haven pipeline currently imports two model assets (street lamp and modular apartment facade), three PBR texture sets, and one HDR environment.
- Runtime diagnostics and Playwright browser checks for startup, camera zoom, spawn orientation, collision attempt, mobile orientation, and expected scene entities.

## Outstanding work — release blockers

1. Replace the procedural hero architecture with a coherent family of detailed, licensed building assets; establish believable variation and street frontage.
2. Replace simplified vehicles with properly proportioned, detailed vehicle assets.
3. Upgrade vegetation and street dressing to a consistent high-quality asset family; retain mobile budgets and useful LODs.
4. Improve character fidelity, animation quality, pedestrian variety, and believable movement/interaction.
5. Rework materials, lighting, shadows, reflections, atmosphere, and composition as one art-directed scene.
6. Expand collision coverage beyond the initial house/tree blockers: terrain, fences, street furniture, vehicles, NPCs, and relevant dynamic objects.
7. Test on actual Android and iPhone hardware for touch feel, frame pacing, memory, heat, battery, and loading.
8. Compare the Godot project and Three.js prototype against the same visual/gameplay criteria before selecting a production engine.
9. Build and verify a complete vertical slice: polished movement, camera, a coherent district, purposeful interactions, a narrative encounter, local save/load, and target-device performance.

## Acceptance rule

A feature is complete only when it exists in the repository, automated checks pass, visual quality has been inspected, and applicable real-device criteria are met. Passing CI is not proof of visual completion or physical-device performance. Do not send this prototype as the finished preview; keep the next review gated on a material visual transformation, not another small procedural-detail pass.
