# GOOD AND EVIL — Godot production foundation

This project is the native-engine production candidate, separate from the Three.js browser feasibility prototype.

## Open

Open this folder in Godot 4.4.1 or later and run the main scene.

## Current implementation

- Native CharacterBody3D player controller with grounded movement, acceleration, run and jump. A licensed rigged character asset is now acquired and imported in CI for integration; the visible controller mesh remains a temporary stand-in until its rig and animation tracks are verified.
- Third-person follow camera with mouse/touch look and zoom.
- Landscape district with road, pavements, lane markings, building massing, window recesses and trees. The CI build imports ten licensed Poly Haven CC0 street-lamp models and assembles real modular apartment window-and-wall facade sections from the CC0 facade kit.
- Static collision for the ground and building masses.
- Keyboard and initial touch action controls.
- District exploration HUD; no fictional mission/contact objective is displayed.

## Honest scope

This is the first native playable foundation, not the approved final visual target or a release-ready game. The district currently uses generated blockout geometry. Most district structures and vegetation remain generated blockout geometry; the residential buildings now have assembled real modular facade sections on their street-facing sides. A first real CC0 street-lamp model is integrated through the automated asset pipeline; the apartment facade model is acquired and staged but not yet placed. Character rig integration and animation playback, NPC animation, vehicles, robust virtual joystick, mission interactions, save systems, expanded physics, performance profiling and physical Android/iOS validation remain future acceptance gates. Do not describe this foundation as complete.
