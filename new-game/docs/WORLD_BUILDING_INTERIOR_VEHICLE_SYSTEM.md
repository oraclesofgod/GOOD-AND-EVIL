# World, Building, Interior and Vehicle Production System

Status: production architecture specification. This document defines the reusable system to implement; it does not claim that the runtime generators, finished assets, interiors, or vehicle viewer are already built.

## Visual target register

### City-street reference: user-uploaded 52.6-second video
Observed elements:
- Curved cobblestone street and junction with a clearly modelled curb and pavement edge.
- Corner café integrated into the building frontage, with awning, sign, windows, outdoor seating and planters.
- Multi-storey façades with balconies, varied windows, stone/brick surface treatment and readable roofline silhouettes.
- Street lamps, hanging baskets, signage, bins/props and small details that make the space inhabited.
- Night and warm daylight/golden-hour presentations of the same street.
- Scooter shown both in-world and in isolated close-up views; the close-up makes its silhouette, body panels, mirrors, seat, wheels, lights and materials inspectable.
This is a visual benchmark, not an instruction to copy the source scene or its assets.

### Character references
The Reddit skin-shader video and the separate before/after comment image remain separate references. They inform the character look-development workbench, not the city architecture system.

## Core production principle

Build a small number of high-quality, reusable authored kits and compose them through data. Do not hand-build every building, room, street or district from scratch. Reuse must not produce obvious repetition: composition, materials, props, lighting, wear, signage, room layout and local architecture must be driven by authored variation and location identity.

## World hierarchy

```text
World
  Region
    Location / Biome
      District
        Street or Landscape Segment
          Parcel / Lot
            Building
              Floor
                Room
                  Furniture / Fixture / Prop
```

Each level has a stable ID, a template/archetype, a data profile, optional authored overrides, and references to asset packs. A region can contain several distinct districts; a district is not synonymous with a whole city. Non-city locations use the same hierarchy where useful, with landscape segments and sites replacing streets and parcels.

## Location identity system

Create location profiles for distinct authored identities, not just palette swaps:
- Nigerian coastal/urban, market, residential, industrial and peri-urban settings.
- International urban districts with their own architectural and street vocabularies.
- Coastal towns, rural villages, greenbelts, forests, highways, islands and fictional settlements.
- Fictional locations and realities with their own rules, materials, landmarks, atmosphere and navigation grammar.

A profile controls architecture families, road/path language, climate/weather, vegetation, surface materials, signage language, ambient audio, lighting profiles, population mix, traffic mix and landmark vocabulary. Do not apply one generic European city kit to every region.

## Reusable street and district system

Street segments are assembled from compatible modules: straight, curved, junction, T-junction, crossroads, roundabout, alley, pedestrian lane, bridge, slope and transition. Each module declares connection sockets, width class, sidewalk/curb rules, collision, navigation data and compatible prop zones.

District templates specify a street graph, parcel frontage rules, building-height distribution, density, landmarks, public spaces, traffic/pedestrian profiles and lighting/audio. Use authored landmark placement and controlled procedural variation. Randomness must be seeded and reproducible; key vistas and mission spaces are hand-authored.

## Building kit and exterior composition

Buildings are assembled from structural modules: foundations, ground-floor shopfronts/entrances, wall bays, corners, upper-floor bays, windows, doors, balconies, columns, rooflines, stairs, gates and service areas. Modular assembly must respect structural alignment, scale, collision, light/shadow continuity and interior floor plans.

Building archetypes include home, apartment block, shop, café, office, workshop, warehouse, civic building, hotel and fictional/special-purpose structures. Each archetype has authored variants and permitted module combinations. A variation system changes façade modules, materials, signs, balcony/roof details, wear, props and lighting without breaking the building's identity or structural logic.

## Enterable building and interior system

Every enterable building has an interior definition linked to its exterior building ID. The exterior entrance, door state, ownership/access state, interior scene, floor/room graph and save state must agree.

Access states: locked, discoverable, unlocked, open, occupied, restricted and mission-controlled. Unlocking a house changes its access state and persists it; it does not require creating a new copy of the house.

Interior loading should be streamed/instanced on entry and released or cached on exit according to memory budget. Door transitions preserve player position, facing, floor and return point. Interiors have collision, navigation, lighting, audio zones, interaction points and saveable object state.

### Room template library

Start with seven reusable room functions, each with multiple authored style/layout variants:
1. Living room / lounge.
2. Bedroom.
3. Kitchen.
4. Bathroom.
5. Dining room.
6. Study / home office.
7. Utility / storage room.

A room definition separates:
- Room shell: dimensions, wall/door/window sockets, floor, ceiling, lighting and navigation.
- Functional zones: seating, sleep, cooking, hygiene, dining, work, storage.
- Anchor points: sofa, chair, table, bed, wardrobe, sink, cooker, desk, shelves, lamps and decorative props.
- Style profile: materials, colour palette, furnishing family, culture/location identity, condition and budget tier.
- Variant overrides: replace an anchor's item, move a zone, change a furnishing set, add/remove props, alter materials and lighting.

A couch-to-table replacement is a data-level furnishing-slot substitution, not a bespoke room rebuild. Furniture must fit the room bounds, preserve walk paths and functional clearances, and use compatible sockets/interaction metadata. Use authored layout variants for meaningful differences; do not rely on arbitrary random placement.

### Example configuration concept

```text
House: coastal_home_02
  exterior_style: coastal_nigerian
  access_state: locked
  floor_plan: compact_two_bedroom
  rooms:
    living_room:
      template: living_room
      layout_variant: open_family
      style_profile: coastal_warm
      anchors:
        primary_seating: three_seat_sofa
        centre_surface: low_coffee_table
        media: television_console
    kitchen:
      template: kitchen
      layout_variant: galley
      style_profile: practical_modern
    bedroom_01:
      template: bedroom
      layout_variant: double_bed
      style_profile: coastal_warm
```

This is a data contract example, not implemented runtime syntax.

## Vehicle system and inspection

Vehicles are separate production assets with their own asset ID, class, dimensions, pivot/origin, wheel/contact data, material slots, interaction points, animation/physics requirements, licence/provenance and performance profile.

Provide:
- A dedicated isolated vehicle inspection scene with turntable/orbit camera, neutral studio lighting, close-up views and tagged captures.
- In-world integration tests for scale, collision, suspension/wheel contact, boarding, dismounting, lights, sound, handling and camera.
- Shared vehicle classes and component interfaces, while preserving distinct geometry, proportions and handling per vehicle.
- Scooter/motorcycle, car, bicycle and later larger vehicle classes as separate authored assets.

A beautiful isolated render does not prove a vehicle is drivable; both inspection and in-world validation are required.

## Asset and data directory contract

Under `new-game/art/`:
- `world/source/` — immutable source assets with provenance/licence records.
- `world/kits/architecture/` — modular structural pieces and façade kits.
- `world/kits/streets/` — roads, curbs, pavements, junctions and street furniture.
- `world/kits/landscape/` — terrain, vegetation, rocks, water and paths.
- `world/buildings/` — assembled building candidates and approved archetypes.
- `world/interiors/rooms/` — room shells, layout variants and furnishing anchors.
- `world/interiors/furniture/` — furniture and fixtures.
- `world/locations/` — location profiles, district graphs and authored landmarks.
- `vehicles/source/`, `vehicles/candidates/`, `vehicles/approved/`.
- `lookdev/scenes/` — street, building, room and vehicle inspection stages.
- `lookdev/captures/` and `lookdev/reports/` — tagged evidence and acceptance reports.

## Quality gates

A reusable template is not production-ready merely because it can instantiate. Validate:
- Visual quality at close, gameplay and district-wide camera distances.
- Scale, proportions, UVs, materials, light response and LOD transitions.
- Collision, navigation, door/room transitions and interaction.
- No blocked walkways, floating props, broken sockets or impossible furniture clearances.
- Distinct identity across multiple seeded variations; avoid obvious copy-paste repetition.
- Stable IDs and save/load persistence for unlocked buildings and changed room objects.
- Android and PC frame-time, memory and streaming behaviour under realistic population/prop density.
- Accessibility and gameplay readability in day/night and weather variants.

A blockout, placeholder asset, template specification, successful import or attractive screenshot is not a finished production location.

## Implementation sequence

1. Create the world/vehicle/interior look-development scenes and reference register.
2. Establish scale, grid, socket, pivot, material and asset metadata standards.
3. Build a compact but complete street test block: curved road, junction, corner building, pavement, shopfront, lamps, planters and seating.
4. Build one exterior building archetype with one fully enterable interior and the seven room templates.
5. Implement data-driven room layouts and furnishing-slot substitution; verify save/load and navigation.
6. Build the isolated scooter inspection stage, then validate the scooter in the street.
7. Expand the kit into distinct location profiles and district compositions, including Nigerian, international and fictional locations.
8. Measure PC and Android performance before increasing density or visual complexity.

## Acceptance rule

The architecture enables reuse; the art direction ensures each place feels unique. A single polished demo street is not a city. A room template is not seven finished rooms. A locked door that changes state is not a fully playable interior. Each milestone must be demonstrated in-engine and reviewed at the appropriate scale.
