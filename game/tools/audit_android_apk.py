#!/usr/bin/env python3
"""Fail the Android export if duplicate desktop district resources leak into the APK."""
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
    desktop_textures = [
        name for name in names
        if name.startswith("assets/.godot/imported/district_")
        and not name.startswith("assets/.godot/imported/district_mobile_")
        and name.endswith(".ctex")
    ]
    unused_exr = [
        name for name in names
        if name.startswith("assets/.godot/imported/sunset_jhbcentral_2k.exr-")
    ]

    if not mobile_scene:
        raise SystemExit("FAIL: Android APK is missing the imported mobile district scene.")
    if desktop_scenes or desktop_textures:
        leaked = desktop_scenes + desktop_textures
        raise SystemExit(
            "FAIL: duplicate desktop district imports leaked into Android APK: "
            + ", ".join(leaked[:8])
        )
    if unused_exr:
        raise SystemExit("FAIL: unused EXR panorama import leaked into Android APK.")

    mobile_textures = [
        name for name in names
        if name.startswith("assets/.godot/imported/district_mobile_")
        and name.endswith(".ctex")
    ]
    print(
        "PASS Android asset audit: "
        f"one mobile district scene, {len(mobile_textures)} mobile textures, "
        "no duplicate desktop district or unused EXR imports."
    )


if __name__ == "__main__":
    main()
