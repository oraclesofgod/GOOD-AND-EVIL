#!/usr/bin/env python3
"""Apply GOOD AND EVIL's original hoodie/cross garment to the pinned Ara generator."""
from pathlib import Path

path = Path("src/core/garments/catalog.ts")
source = path.read_text(encoding="utf-8")
if "id: 'hoodie'" in source:
    print("GOOD AND EVIL hoodie patch already present")
    raise SystemExit(0)

needle = "export const GARMENTS: GarmentDef[] = [\n"
if needle not in source:
    raise SystemExit("Pinned Ara garment catalog changed; refusing a blind patch")

hoodie = r"""
  {
    id: 'hoodie', label: 'GOOD AND EVIL Hoodie', slot: 'top',
    patterns: ['solid', 'techwear'], color: '#111317', color2: '#090b0e',
    build: (g, st) => {
      const b = g.body;
      const jacket = shellPart(g, {
        covers: (v) => (isTrunk(v) && v.t > 0.02) ||
          (v.region === REGION.neck && v.t < 0.20) ||
          v.region === REGION.upperarm ||
          (v.region === REGION.lowerarm && v.t < 0.97),
        offset: (v) => cm(2.0) + (isTrunk(v) ? cm(0.9) * clamp(0.5 - v.t, 0, 0.5) : cm(0.5)),
        tile: 0.32, relax: 4,
      }, cloth(g, 'Black hoodie', st));

      // Keep the neck and jaw unobstructed. A compact draped hood sits behind
      // the nape; wrapping the procedural head/neck shell creates a bulky
      // raised collar that hides the face in third-person framing.

      const backFacing: Vec3 = [0, 0, -1];
      const up: Vec3 = [0, 1, 0];

      // Build the hood as a fitted shell over the rear hemisphere of the head
      // and upper rear neck. The previous tiny nape block was invisible in
      // review renders and made the garment read as a plain crew-neck sweater.
      // theta=0 faces forward, so this leaves the face opening unobstructed.
      const hoodShell = shellPart(g, {
        covers: (v) =>
          (v.region === REGION.head && v.t > 0.05 && Math.cos(v.theta) < 0.25) ||
          (v.region === REGION.neck && v.t > 0.78 && Math.cos(v.theta) < 0.25),
        offset: () => cm(4.2),
        tile: 0.32,
        relax: 5,
      }, cloth(g, 'Hood shell', st));

      // A fitted, white fabric applique follows the back of the torso.
      const back = points(b, (v) =>
        isTrunk(v) && v.tt > 0.46 && v.tt < 0.73 && Math.abs(v.theta) > 2.55);
      const backZ = back.length
        ? Math.min(...back.map((p) => p[2])) - cm(2.2)
        : b.L.torsoZ - cm(9.0);
      const crossY = torsoY(b, 0.58);
      const stem = roundedBox(
        frameOf([0, crossY, backZ], backFacing, up),
        [cm(0.95), cm(4.9), cm(0.18)], 2,
      );
      const arms = roundedBox(
        frameOf([0, crossY + cm(1.1), backZ], backFacing, up),
        [cm(3.1), cm(0.9), cm(0.18)], 2,
      );
      const emblem = merge([stem, arms]);

      // A recognisable premium hoodie needs a front pouch and drawcords,
      // not only a dark torso shell. Build these as low-profile cloth details
      // fitted to the morphed body so they remain aligned across body presets.
      // A fitted, low-profile kangaroo-pocket panel follows the torso
      // surface. A solid rounded box protruded from the abdomen in review.
      const pouchPanel = shellPart(g, {
        covers: (v) =>
          isTrunk(v) && v.tt > 0.30 && v.tt < 0.52 && Math.abs(v.theta) < 0.78,
        offset: () => cm(2.8),
        tile: 0.32,
        relax: 4,
      }, mat('Hoodie pouch', null, { color: '#191d22', roughness: 0.9 }), false);
      const frontCordPoints = points(b, (v) =>
        isTrunk(v) && v.tt > 0.70 && v.tt < 0.88 && Math.abs(v.theta) < 0.62);
      const frontZ = frontCordPoints.length
        ? Math.max(...frontCordPoints.map((p) => p[2])) + cm(3.0)
        : b.L.torsoZ + cm(1.5);
      const cords = merge([-1, 1].map((side) => roundedBox(
        frameOf([side * cm(1.8), torsoY(b, 0.78), frontZ + cm(0.25)], [0, 0, 1], up),
        [cm(0.16), cm(3.4), cm(0.14)], 0,
      )));

      return [
        ...jacket,
        ...hoodShell,
        ...pouchPanel,
        ...(cords ? [{
          mesh: cords,
          material: mat('Hoodie drawcords', null, { color: '#aeb6bf', roughness: 0.82 }),
          smooth: false,
        }] : []),
        ...(emblem ? [{
          mesh: emblem,
          material: mat('White cross applique', null, { color: '#ffffff', roughness: 0.88 }),
          smooth: true,
        }] : []),
      ];
    },
  },
"""
path.write_text(source.replace(needle, needle + hoodie, 1), encoding="utf-8")
print("Applied GOOD AND EVIL hoodie and back-cross garment.")
