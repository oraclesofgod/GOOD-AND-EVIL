# Development Status

Last verified: 2026-12-05

## Repository access

- Repository: `oraclesofgod/GOOD-AND-EVIL`
- Canonical branch: `main`
- GitHub connection: repository is visible and write operations are available.
- Vercel: intentionally not connected.
- Lovable: not used for editing or commits.

## Current phase

**Cloud feasibility lab.** Engine selection remains open. A pinned Godot 4.4.1 headless validation project and a Three.js touch-enabled browser spike are now in the repository. A GitHub Actions workflow runs both checks and retains the browser build as a short-lived artifact.

## Feasibility work now in place

- `prototypes/godot`: minimal Godot project and headless smoke test.
- `prototypes/threejs`: responsive 3D neighbourhood scene, third-person follow camera, keyboard movement, touch movement pad, drag-to-look camera, and an on-screen FPS sample.
- `.github/workflows/engine-feasibility.yml`: cloud validation for both candidates on pushes to `main` and manual workflow dispatch.
- Browser output is stored as a seven-day GitHub Actions artifact. No external hosting or Vercel deployment is configured.

## First cloud verification — passed

- Workflow: `Engine Feasibility Lab`, run #10.
- Commit tested: `fb4903fa34f955accb85a04e66c5d9f800be05d1`.
- Godot 4.4.1: editor import completed successfully; headless smoke test printed `PASS`.
- Three.js: Vite production build completed successfully; preview artifact uploaded (125,491 bytes, seven-day retention).
- Run: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/47525389776
- Artifact: https://github.com/oraclesofgod/GOOD-AND-EVIL/actions/runs/47525389776/artifacts/15934619045

## What this proves — and does not prove

The cloud workflow confirms that both candidate projects can be imported/checked or built in automation. A successful browser build does **not** prove native mobile packaging or real-device performance. A successful Godot headless test does **not** prove export templates, iOS signing, Android installation, graphics quality, or sustained frame pacing. The Three.js scene is still a greybox/controller spike, not representative final art or a finished game.

## Next acceptance gates

1. Verify the first cloud workflow run and fix any reproducible build/test failures.
2. Inspect the browser build on a real phone for touch usability, camera comfort, visual quality, and frame pacing.
3. Establish a native Android export/install test for Godot and document the iOS signing/toolchain requirements.
4. Compare memory use, frame pacing, heat, battery behaviour, package size, and iteration speed on representative Android and iPhone hardware before selecting an engine.
5. Only then begin the First Living District production vertical slice.

## Completion standard

A milestone is complete only when its implementation exists in the repository, has been tested against its stated acceptance criteria, and its limitations are clearly recorded. A prototype is not a finished game feature.
