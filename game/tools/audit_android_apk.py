#!/usr/bin/env python3
"""Audit Android exports for desktop-only scene and panorama payloads."""
from __future__ import annotations

import sys
import zipfile
from pathlib import Path


def main() -> None:
    apk = Path(sys.argv[1])
    with zipfile.ZipFile(apk) as package:
        names = package.namelist()

    mobile_scene = any(
        name.startswith("assets/.godot/imported/district_mobile.glb-")
        and name.endswith(".scn")
        for name in names
    )
    desktop_scenes = [
        name for name in names
        if name.startswith("assets/.godot/imported/district.glb-")
        and name.endswith(".scn")
    ]
    desktop_hero_scenes = [
        name for name in names
        if name.startswith("assets/.godot/imported/good_and_evil_hero.glb-")
        and name.endswith(".scn")
    ]
    unused_exr = [
        name for name in names
        if name.startswith("assets/.godot/imported/sunset_jhbcentral_2k.exr-")
    ]

    if not mobile_scene:
        raise SystemExit("FAIL: Android APK is missing the imported mobile district scene.")
    if desktop_scenes:
        raise SystemExit(
            "FAIL: desktop district scene leaked into Android APK: "
            + ", ".join(desktop_scenes[:8])
        )
    if desktop_hero_scenes:
        raise SystemExit(
            "FAIL: desktop hero scene leaked into Android APK: "
            + ", ".join(desktop_hero_scenes[:8])
        )
    if unused_exr:
        raise SystemExit("FAIL: unused EXR panorama import leaked into Android APK.")

    # Do not reject district_*.ctex by filename. Godot derives imported texture
    # names from GLB material/image names, and the mobile GLB can legitimately
    # contain textures with the same source names as desktop assets. The GLB
    # scene import is the authoritative dependency boundary for this audit.
    mobile_textures = [
        name for name in names
        if name.startswith("assets/.godot/imported/district_mobile_")
        and name.endswith(".ctex")
    ]
    print(
        "PASS Android asset audit: mobile district scene present; "
        "no desktop district scene, desktop hero scene, or unused EXR panorama."
    )
    print(
        "INFO: district texture payloads are retained when referenced by the "
        "mobile GLB; filename prefixes alone are not treated as proof of desktop-only use."
    )
    print(f"INFO: {len(mobile_textures)} separately named mobile texture imports found.")


if __name__ == "__main__":
    main()
