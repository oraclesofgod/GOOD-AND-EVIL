# First Living District — production asset intake

The environment target is a believable, contemporary residential/civic street with real architectural detail, proper roads and pavements, lighting, vegetation, vehicles and a distant skyline. This is not a greybox or primitive-building exercise.

## Initial CC0 source shortlist

- **Modular Urban Apartments Facade** — primary architecture source for contemporary mid-rise blocks. 118,215 source triangles; CC0. The kit is modular and must be assembled into real buildings, not dropped into the level as a scattered parts display.
- **Street Lamp 01** — detailed 3.9 m outdoor lamp; about 31k source triangles; CC0.
- **Island Tree 02** — scanned coastal tree with source LODs; about 2 million source triangles. The high-detail source is not used directly on mobile; extract and validate a lower LOD.
- **Joburg Central Sunset** — warm dusk HDRI for lighting tests only. It is not world geometry and must not be shown as the entire game backdrop.
- **Asphalt 01** — PBR road surface.
- **Concrete Pavers 02** — PBR sidewalk surface.

Every source is licensed CC0 by Poly Haven. Exact source metadata and file hashes are retained by the intake script. Poly Haven's public API is used under its published terms.

## Intake and assembly gates

1. Download selected 2K source variants where available, retaining source metadata and checksums.
2. Inspect imported object and material names, dimensions, mesh counts and component layout.
3. Assemble facade modules into coherent buildings with real openings, floors, rooflines and ground-level storefronts.
4. Compose the street with road lanes, curbs, sidewalks, crossings, drains, street furniture, vegetation and a landmark.
5. Apply PBR materials and warm evening lighting; keep the HDRI as lighting rather than a fake 2D city.
6. Generate collision, navigation and mobile LODs.
7. Run Godot import checks and Android performance tests.
8. Visually inspect the running scene before changing any asset status to approved.

The source assets above are now assembled into desktop and mobile district GLBs with matching manifests. The mobile PCK has passed structural mount/content validation. This is not visual or device acceptance: inspect the running native scene before changing the district's status to approved. The retired primitive blockout generator is no longer part of the active branch.
