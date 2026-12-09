#!/usr/bin/env python3
"""Recolour the generator's amber brownlight iris textures to natural dark brown."""
from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image


def recolour(path: Path) -> int:
    original = Image.open(path).convert("RGBA")
    hsv = original.convert("HSV")
    pixels = hsv.load()
    changed = 0
    for y in range(hsv.height):
        for x in range(hsv.width):
            hue, saturation, value = pixels[x, y]
            if 8 <= hue <= 40 and saturation >= 70 and value >= 22:
                pixels[x, y] = (20, min(160, max(100, int(saturation * 0.55))), min(85, max(35, int(value * 0.35))))
                changed += 1
    if changed < 100:
        raise SystemExit(f"Eye recolour mask matched too few pixels in {path} ({changed}); refusing to export.")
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
        print(f"Recoloured {changed:,} iris pixels: {path}")
    print(f"Natural dark-brown iris processing complete: {len(matches)} texture variants, {total:,} pixels.")


if __name__ == "__main__":
    main()
