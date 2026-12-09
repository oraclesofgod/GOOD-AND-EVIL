#!/usr/bin/env python3
"""Recolour the pinned generator's brownlight iris annuli to natural dark brown."""
from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw


def recolour(path: Path) -> int:
    original = Image.open(path).convert("RGBA")
    hsv = original.convert("HSV")
    pixels = hsv.load()
    width, height = hsv.size

    # The pinned Ara eyes_brownlight atlas has two iris centres at these
    # normalised 1024px reference coordinates. Restrict processing to the
    # iris annuli so the sclera and pupil remain untouched.
    sx, sy = width / 1024.0, height / 1024.0
    mask = Image.new("L", hsv.size, 0)
    draw = ImageDraw.Draw(mask)
    changed_mask = mask.load()
    changed = 0
    for ref_x, ref_y in ((722, 305), (299, 720)):
        cx, cy = ref_x * sx, ref_y * sy
        rx, ry = 115 * sx, 115 * sy
        inner_x, inner_y = 42 * sx, 42 * sy
        draw.ellipse((cx-rx, cy-ry, cx+rx, cy+ry), fill=255)
        draw.ellipse((cx-inner_x, cy-inner_y, cx+inner_x, cy+inner_y), fill=0)

    for y in range(height):
        for x in range(width):
            if changed_mask[x, y] == 0:
                continue
            hue, saturation, value = pixels[x, y]
            pixels[x, y] = (
                20,
                min(170, max(115, int(saturation * 0.55))),
                min(125, max(35, int(value * 0.62))),
            )
            changed += 1

    if changed < 1000:
        raise SystemExit(f"Iris annulus mask matched too few pixels in {path} ({changed}); refusing to export.")
    recoloured = hsv.convert("RGB")
    recoloured.putalpha(original.getchannel("A"))
    recoloured.save(path)
    return changed


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("Usage: recolor_hero_eyes.py <generator-public-assets-directory>")
    root = Path(sys.argv[1])
    matches = sorted(root.rglob("eyes_brownlight.png"))
    if not matches:
        raise SystemExit(f"No eyes_brownlight.png under {root}")
    total = 0
    for path in matches:
        changed = recolour(path)
        total += changed
        print(f"Recoloured {changed:,} iris-annulus pixels: {path}")
    print(f"Natural dark-brown iris processing complete: {len(matches)} texture variants, {total:,} pixels.")


if __name__ == "__main__":
    main()
