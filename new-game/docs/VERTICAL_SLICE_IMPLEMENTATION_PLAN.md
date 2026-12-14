# GOOD & EVIL — Integrated Vertical Slice Implementation Plan

Status: implementation contract approved for the clean Godot generation. This document is not evidence that the slice is already playable.

## Objective

Deliver one connected, locally rendered third-person gameplay slice on Windows and Android. The slice must prove that the player, camera, input, world collision, interaction, narrative objective, UI and local save work together in one running project. It must use newly authored and separately approved character and environment assets. A successful technical blockout is not final art approval.

## Project boundary

- Godot project root: `new-game/` only.
- Desktop renderer: Forward+.
- Android renderer: Mobile.
- No references to resources, scenes, scripts, UIDs or imported assets under the historical `game/` tree.
- Unreal branch and legacy Android release endpoint remain untouched.
- No paid services or assets without explicit approval.

## Runtime scene contract

The intended runtime composition is:

```
GameRoot
├── Session (autoload/service)
├── WorldRoot
│   ├── DistrictRoot
│   ├── NavigationRoot
│   ├── InteractableRegistry
│   └── SpawnPoints
├── Player
│   ├── CharacterBody3D
│   ├── CharacterVisualRoot
│   ├── CameraRig
│   │   ├── YawPivot
│   │   ├── PitchPivot
│   │   ├── SpringArm3D
│   │   └── Camera3D
│   ├── InteractionSensor
│   └── PlayerAudio
├── MissionDirector
├── SaveService
└── HUD
    ├── ObjectiveDisplay
    ├── InteractionPrompt
    ├── TouchControls
    └── PauseMenu
```

The scene tree is a target contract, not a claim that every node currently exists.

## Module ownership and interfaces

### Session and lifecycle
Owns boot state, active profile, current district, pause state and scene transitions. It must not own movement or mission-specific branching.

### Player controller
Owns locomotion physics and state transitions only: grounded, rising, falling, walking/running and interaction lock. It consumes named actions through a shared input map. It must not directly implement mission logic or UI.

### Input
Maps touch, keyboard/mouse and gamepad to the same semantic actions: move, look, jump, sprint, interact, pause. Device-specific controls are adapters; gameplay reads actions, never raw screen coordinates.

### Camera
Owns third-person follow, look sensitivity, pitch limits, collision avoidance and camera obstruction recovery. Camera yaw must influence movement direction consistently. Touch look and mouse/gamepad look share the same camera contract.

### Interaction
Uses a bounded forward sensor and a common interactable contract. The sensor discovers a target; the target exposes prompt text and an interaction method. Mission-specific consequences are dispatched to the mission layer, not embedded in the player controller.

### World
Owns district composition, ground collision, navigation regions, spawn points, streaming boundaries and interactable registration. A district must be coherent and navigable before its footprint expands.

### District street network

The district is designed as a connected neighbourhood street network, not a single straight road or a uniform grid. Its layout contract includes a primary street with a gentle curve, a four-way junction, a T-junction, narrower connecting side streets and at least one secondary bend. A compact roundabout may be used only where the road graph benefits from it. Road widths, curb returns, sidewalks, pedestrian crossings, building plots and future vehicle turning clearances must be designed together. Junctions and curves require continuous rendered surfaces and matching collision with no gaps or raised seams. Street centre-lines and junction topology are established before building placement. This is a design requirement; it does not claim these road features are already implemented.

### Narrative and mission state
Owns objective state, dialogue progression, completion conditions and rewards. It receives interaction events and emits objective changes. It does not manipulate player transforms directly.

### Save
Owns a versioned profile schema and atomic local persistence. It stores player appearance, current checkpoint, mission state and settings as data. It validates and migrates versions; it never stores scene screenshots or transient node references.

### HUD
Subscribes to session, mission and interaction state. It must not become the source of truth for gameplay.

## Vertical-slice content scope

One compact district block, one playable protagonist, one short objective chain, a small number of interactable world objects and a reliable return-to-game/pause/save loop. The first blockout may use clearly labelled development geometry solely to validate scale, collision and camera. It cannot pass the visual gate or be presented as final gameplay art.

## Required implementation order

1. Add the runtime folder boundaries, semantic input map and session lifecycle.
2. Implement player locomotion, third-person camera and shared input actions.
3. Implement world root, collision, spawn/checkpoint contract and interaction sensor.
4. Connect one interactable to a mission objective and HUD prompt.
5. Add versioned local save/load for checkpoint and objective state.
6. Add mobile touch controls as an adapter over the same semantic actions.
7. Integrate only approved character and district assets after their independent quality gates pass.
8. Run the same gameplay acceptance suite on desktop and representative Android hardware.

## Acceptance gates

### Integration
- Fresh import and main-scene boot pass in pinned Godot 4.4.1.
- Player can move, turn, jump, stop and recover from collision without falling through the world.
- Camera follows, rotates and avoids clipping; movement direction remains coherent after camera rotation.
- Keyboard/mouse, gamepad and touch all drive the same semantic actions.
- Interaction prompt appears only for a valid target; interaction fires once per press and cannot trigger through walls.
- Mission objective updates from an interaction event, not a UI button.
- Pause/resume and save/reload preserve the expected session state.
- Missing or invalid save data falls back safely.

### Visual quality
- Character mesh, face, hair, clothing, skin materials, rig and animation reviewed in actual gameplay framing.
- No detached geometry, head/hair duplication, obvious mesh intersections, broken skinning or T-pose in gameplay.
- Environment has grounded buildings and props, believable street scale, coherent material response, deliberate lighting and readable navigation.
- Development blockout is never marked approved.

### Device
- Android Mobile renderer tested on real devices; Windows Forward+ tested on a real desktop GPU.
- Record frame time, memory, loading, sustained thermals, battery impact and control usability.
- No performance claims based solely on Mesa software rendering or headless CI.

## Evidence and status rules

Every capture must state project, engine version, full commit SHA, actual renderer/device, capture mode and diagnostic/approved state. CI success proves only the checks it actually ran. A module is not complete because its folder, interface or specification exists.
