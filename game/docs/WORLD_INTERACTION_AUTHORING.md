# World interaction authoring contract

## Doors
- Attach `world_door.gd` to a Node3D at the doorway.
- Add a child named `Hinge` at the real hinge axis.
- Parent the authored door leaf and its collision shape under `Hinge`.
- Ensure the closed leaf blocks the doorway and its swing clears the frame.
- Set `locked` per door. Unlocking should be driven by the key, mission, ownership or story system; do not bypass the state in the UI.
- For enterable buildings, assign an authored `interior_scene` and an `interior_anchor_path` that aligns the interior doorway with the exterior threshold. The interior is streamed the first time the unlocked door opens.
- The interior scene must include collision, lighting, navigation/interaction anchors and a return route through the same doorway.

## Vehicles
- Attach `vehicle_controller.gd` to a VehicleBody3D.
- Author four VehicleWheel3D nodes with correct suspension, traction and steering settings.
- Add an EntryDoorHinge marker at the actual car-door hinge, a Seat marker, ExitPoint marker and VehicleCamera.
- Provide a real collision body and a detailed vehicle visual scene; do not use a primitive placeholder as a final vehicle.
- Keyboard controls use the existing movement actions. Mobile steering uses the movement joystick and mobile braking appears only while driving.

## Character grounding and reactions
- The hero visual aligns the lowest authored mesh point to the controller floor plane.
- CharacterBody3D floor snapping and collision margins reduce floor penetration on uneven ground.
- Reaction actions are exposed only when the imported rig actually contains the corresponding animation clip. Full slope-aware foot IK must be calibrated against the final rig and terrain before it is considered complete.

## Navigation map landmark registration

The in-game district map discovers destination markers through the `map_landmark` node group. Register a world-space `Node3D` (or `Area3D`) in that group and position it at the visible destination's authored transform. The map reads `global_position` every frame; do not duplicate a landmark's coordinates in the map UI. If no landmark node is present, the map hides that destination marker. Keep mission triggers, checkpoint spawn transforms, and visible landmark geometry aligned to the same authored location.
