# GOOD AND EVIL — Godot production foundation

This project is the native-engine production candidate, separate from the Three.js browser feasibility prototype.

## Open

Open this folder in Godot 4.4.1 or later and run the main scene.

## Current implementation

- Native CharacterBody3D player controller with grounded movement, acceleration, run and jump. A licensed rigged character now replaces the temporary capsule; its imported Idle, Walk and Run animation tracks are driven by player movement.
- Third-person follow camera with mouse/touch look and zoom.
- Landscape district with road, pavements, lane markings, building massing and trees. The CI build imports ten licensed Poly Haven CC0 street-lamp models and assembles modular apartment facade sections. District 01 now adds street-facing residential detail: deep-set framed glazing, entrance doors and canopies, projecting balconies with metal balustrades, gated property boundaries, driveways, planting beds and porch details. The district entrance also has a marked pedestrian crossing with stop lines, curb ramps, tactile paving, pedestrian signals, safety bollards and roadside storm drains. These are a procedural art-direction pass, not a claim of photorealistic authored architecture.
- Static collision for the ground and building masses.
- Four ambient pedestrians use the rigged character and walk animation, patrolling defined sidewalk routes. Each is a proximity interaction target; the player receives a contextual TALK prompt only when facing the pedestrian with a clear line of sight, and can interact with E on desktop or the mobile TALK control.
- Keyboard and initial touch action controls, including the contextual interaction action.
- Automated native screenshot capture runs in CI alongside scene and animation smoke tests.
- District exploration HUD; no fictional mission/contact objective is displayed.

## Honest scope

This is the first native playable foundation, not the approved final visual target or a release-ready game. The district currently uses generated blockout geometry. Most district structures remain generated blockout geometry; street trees now use layered foliage clusters, branches and solid trunk/canopy collision, and six coastal palms use segmented trunks with radial fronds and hundreds of tapered leaflets; six collision-backed curbside cars have assembled bodies, cabins, glass, lights and four wheels each, with benches and litter bins along both sidewalks; the residential buildings now use assembled modular facade sections on their street-facing sides, with ten imported street lamps and four animated pedestrians. Vehicles and driving, authored dialogue/mission content, more varied NPC behavior, robust virtual joystick, save systems, expanded physics, performance profiling and physical Android/iOS validation remain future acceptance gates. Do not describe this foundation as complete.
