# District Blockout — Integration Test

Status: diagnostic geometry only; NOT final environment art and NOT visually approved.

## Purpose

The current compact blockout validates player scale, collision, camera clearance and the first mission route. Its existing straight corridor is a temporary test fixture, not the intended street plan for GOOD & EVIL.

## Required street-network character

The district must read as a believable connected neighbourhood, not a single straight road or a repetitive rectangular grid. The next layout pass must include:

- a principal street with at least one gentle curve or sweeping bend;
- a real four-way junction with continuous, readable road surfaces;
- a T-junction feeding a narrower side street;
- at least one secondary street that changes direction and connects back into the network;
- a small roundabout only where it improves the street logic, not as decoration;
- varied street widths and corner radii appropriate to the street hierarchy;
- sidewalks, curb returns and pedestrian crossing opportunities that follow each junction and curve;
- building plots that respond to the street edges, leaving clear sightlines and usable corner lots.

The network must be continuous and traversable. Road segments cannot simply overlap as unrelated flat rectangles, leave visible gaps, or create collision lips. Junction surfaces need clean geometry and matching collision. Curved segments need smooth enough transitions that the player and future vehicles do not encounter abrupt steering or collision changes.

## Layout principles

1. Establish a connected street graph first: primary route, secondary connections, junction nodes and dead-end decisions.
2. Design the road centre-lines and widths before placing buildings.
3. Keep pedestrian paths continuous through junctions and around corners.
4. Use road hierarchy: primary streets are broader; local streets are narrower and calmer.
5. Avoid a perfect grid. Use controlled variation in block sizes, bends, setbacks and building footprints.
6. Keep navigation readable through sightlines, landmarks and distinct street character.
7. Reserve space for later traffic, parking, street furniture, drainage and environmental storytelling without cluttering the playable route.

## Current blockout footprint

The first test footprint is 54 m square. It currently contains an 11 m straight central road, 3.2 m sidewalks and four 10 m × 10 m × 13 m building masses. These dimensions are only the existing test fixture; they are not a final district-wide road specification.

## Validation

Before expanding the district, verify:
- continuous road and sidewalk geometry at every junction and bend;
- no gaps, overlaps that create raised edges, or collision seams;
- player movement and camera clearance through each turn;
- readable sightlines at junction approaches;
- a connected pedestrian route;
- future vehicle turning clearance without treating vehicle gameplay as implemented;
- navigation data matches the final walkable surfaces.

The scene uses primitive meshes and simple materials. It must be replaced by authored architectural assets, road/sidewalk materials, street furniture, lighting design, signs, vegetation and environmental storytelling before any visual approval. Do not describe this scene as a finished city or realistic environment.
