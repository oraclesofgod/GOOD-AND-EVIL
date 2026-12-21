# Golden Hour — Street Segment Candidate 01

**Status: isolated visual-development candidate; not approved for production.**

This candidate is authored separately from the frozen district and does not replace any existing GLB. The Blender source creates one complete street-scale review slice around a four-way junction:

- Continuous asphalt avenue and cross street, kerbs, sidewalks, stop lines and crosswalk markings.
- Distinct residential, mixed-use and civic frontage masses with facade openings, glazing, doors, roof/parapet silhouettes and shopfront awnings.
- Pedestrian-scale street trees, tree pits, lamps, benches, bins, bollards and curb ramps.
- A pedestrian eye-height review camera and golden-hour lighting.

## Important limits

This is a geometry and composition study, not a finished authored city asset. Building forms and materials are procedural Blender geometry, not licensed photogrammetry or final bespoke art. The script exports a GLB and a preview render when run in Blender. No Godot integration, collision acceptance, Android performance test, or user visual approval is claimed.

## Run

```bash
blender --background --python build_street_segment_candidate.py -- \
  --output /tmp/golden-hour-street-segment-candidate.glb \
  --preview /tmp/golden-hour-street-segment-candidate.png
```

The mobile flag is reserved for future density/LOD variants; it currently does not imply mobile optimisation.
