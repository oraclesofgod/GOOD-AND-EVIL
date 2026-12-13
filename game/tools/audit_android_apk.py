#!/usr/bin/env python3
"""Audit Android exports and report packaged payload duplication."""
from __future__ import annotations

import hashlib
import sys
import zipfile
from collections import defaultdict
from pathlib import Path


def main() -> None:
    apk = Path(sys.argv[1])
    with zipfile.ZipFile(apk) as package:
        infos = [item for item in package.infolist() if not item.is_dir()]
        names = [item.filename for item in infos]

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
            raise SystemExit("FAIL: desktop district scene leaked into Android APK: " + ", ".join(desktop_scenes[:8]))
        if desktop_hero_scenes:
            raise SystemExit("FAIL: desktop hero scene leaked into Android APK: " + ", ".join(desktop_hero_scenes[:8]))
        if unused_exr:
            raise SystemExit("FAIL: unused EXR panorama import leaked into Android APK.")

        mobile_textures = [
            name for name in names
            if name.startswith("assets/.godot/imported/district_mobile_")
            and name.endswith(".ctex")
        ]

        print(
            "PASS Android asset audit: mobile district scene present; "
            "no desktop district scene, desktop hero scene, or unused EXR panorama."
        )
        print(f"INFO: {len(mobile_textures)} separately named mobile texture imports found.")

        # Report actual ABI payload and exact duplicate bytes. Equal filenames or
        # sizes are not treated as proof: only matching SHA-256 content qualifies.
        abi_totals: dict[str, int] = defaultdict(int)
        duplicates: dict[str, list[tuple[str, int]]] = defaultdict(list)
        for info in infos:
            name = info.filename
            if name.startswith("lib/"):
                parts = name.split("/", 2)
                if len(parts) == 3:
                    abi_totals[parts[1]] += info.file_size
            digest = hashlib.sha256()
            with package.open(info, "r") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(chunk)
            duplicates[digest.hexdigest()].append((name, info.file_size))

        print("ABI uncompressed payload:")
        for abi, total in sorted(abi_totals.items()):
            print(f"  {abi}: {total:,} bytes ({total / 1048576:.1f} MiB)")

        duplicate_groups = [group for group in duplicates.values() if len(group) > 1]
        duplicate_bytes = sum(size * (len(group) - 1) for group in duplicate_groups for _, size in group[:1])
        print(f"Exact duplicate groups: {len(duplicate_groups)}")
        print(f"Exact duplicate excess payload: {duplicate_bytes:,} bytes ({duplicate_bytes / 1048576:.1f} MiB)")
        for group in sorted(duplicate_groups, key=lambda group: group[0][1], reverse=True):
            print(f"  {group[0][1]:,} bytes shared by:")
            for name, _ in group:
                print(f"    {name}")

        print("Largest packaged entries (uncompressed):")
        for info in sorted(infos, key=lambda item: item.file_size, reverse=True)[:30]:
            print(f"  {info.file_size:>12,} bytes  {info.filename}")


if __name__ == "__main__":
    main()
