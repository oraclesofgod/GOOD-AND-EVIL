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

## What this proves — and does not prove

The first workflow run will verify that the Godot project imports and its smoke test exits successfully, and that the Three.js prototype builds for browsers. A successful browser build does **not** prove native mobile packaging or real-device performance. A successful Godot headless test does **not** prove export templates, iOS signing, Android installation, graphics quality, or sustained frame pacing.

## Next acceptance gates

1. Verify the first cloud workflow run and fix any reproducible build/test failures.
2. Inspect the browser build on a real phone for touch usability, camera comfort, visual quality, and frame pacing.
3. Establish a native Android export/install test for Godot and document the iOS signing/toolchain requirements.
4. Compare memory use, frame pacing, heat, battery behaviour, package size, and iteration speed on representative Android and iPhone hardware before selecting an engine.
5. Only then begin the First Living District production vertical slice.

## Completion standard

A milestone is complete only when its implementation exists in the repository, has been tested against its stated acceptance criteria, and its limitations are clearly recorded. A prototype is not a finished game feature.
