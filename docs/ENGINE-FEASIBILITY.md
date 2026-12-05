# Engine Feasibility Lab

The lab deliberately keeps the engine decision open.

## Automated checks

Every relevant push to `main` runs two independent jobs in GitHub Actions:

- **Godot 4.4.1:** download the pinned Linux editor, import the minimal project headlessly, then execute a smoke test.
- **Three.js:** install the pinned direct dependencies, build the mobile-browser prototype with Vite, and upload the static output as a seven-day workflow artifact.

## Manual evaluation still required

Cloud CI cannot establish native phone performance. The browser prototype must be reviewed on physical Android and iPhone devices. A native Godot Android build and install test is a separate gate. iOS export/signing must be assessed with access to the required Apple toolchain.

## Decision rule

Do not select the production engine based on a successful compile alone. Compare native export viability, visual quality, touch controls, memory, frame pacing, thermal behaviour, battery use, package size, asset workflow, and future PC support.
