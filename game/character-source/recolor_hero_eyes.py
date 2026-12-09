#!/usr/bin/env python3
"""Recolour the generator's amber 'brownlight' iris texture to natural dark brown."""
from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("Usage: recolor_hero_eyes.py <generator-public-assets-directory>")
    root = Path(sys.argv[1])
    matches = list(root.rglob("eyes_brownlight.png"))
    if len(matches) != 1:
        raise SystemExit(f"Expected one eyes_brownlight.png under {root}, found {len(matches)}")

    path = matches[0]
    original = Image.open(path).convert("RGBA")
    hsv = original.convert("HSV")
    pixels = hsv.load()
    changed = 0

    # Preserve the iris's radial detail while shifting its bright amber hue
    # toward dark brown. Low-saturation sclera and dark pupils are untouched.
    for y in range(hsv.height):
        for x in range(hsv.width):
            hue, saturation, value = pixels[x, y]
            if 8 <= hue <= 40 and saturation >= 70 and value >= 22:
                pixels[x, y] = (
                    10,
                    min(230, int(saturation * 1.05)),
                    max(10, int(value * 0.62)),
                )
                changed += 1

    if changed < 50000:
        raise SystemExit(f"Eye recolour mask matched too few pixels ({changed}); refusing to export.")
    recoloured = hsv.convert("RGB")
    recoloured.putalpha(original.getchannel("A"))
    recoloured.save(path)
    print(f"Recoloured {changed:,} iris pixels to natural dark brown: {path}")


if __name__ == "__main__":
    main()
