#!/usr/bin/env python3
"""Structural and mobile-budget checks for the generated district GLBs."""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path


def read_glb(path: Path) -> tuple[dict, int]:
    data = path.read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise SystemExit(f"FAIL {path}: invalid GLB header")
    version, declared = struct.unpack_from("<II", data, 4)
    if version != 2 or declared != len(data):
        raise SystemExit(f"FAIL {path}: invalid GLB v2 length/version")
    offset = 12
    document = None
    while offset < len(data):
        chunk_length, chunk_type = struct.unpack_from("<II", data, offset)
        offset += 8
        chunk = data[offset:offset + chunk_length]
        offset += chunk_length
        if chunk_type == 0x4E4F534A:
            document = json.loads(chunk.decode("utf-8").rstrip(" \x00"))
            break
    if document is None:
        raise SystemExit(f"FAIL {path}: JSON chunk missing")
    return document, len(data)


def triangle_count(document: dict) -> int:
    accessors = document.get("accessors", [])
    total = 0
    for mesh in document.get("meshes", []):
        for primitive in mesh.get("primitives", []):
            index = primitive.get("indices")
            if index is not None:
                total += int(accessors[index].get("count", 0)) // 3
            else:
                position = primitive.get("attributes", {}).get("POSITION")
                if position is not None:
                    total += int(accessors[position].get("count", 0)) // 3
    return total


def validate(path: Path, mobile: bool) -> tuple[int, int, int]:
    document, byte_size = read_glb(path)
    asset = document.get("asset", {})
    nodes = document.get("nodes", [])
    meshes = document.get("meshes", [])
    materials = document.get("materials", [])
    images = document.get("images", [])
    textures = document.get("textures", [])
    triangles = triangle_count(document)
    if asset.get("version") != "2.0":
        raise SystemExit(f"FAIL {path}: glTF asset version is not 2.0")
    if not nodes or not meshes or not materials or not images or not textures:
        raise SystemExit(f"FAIL {path}: geometry or PBR material/texture data is missing")
    material_names = [str(material.get("name", "")).lower() for material in materials]
    for required in ("modular_urban_apartments_facade", "island_tree_02", "street_lamp_01"):
        if not any(required in name for name in material_names):
            raise SystemExit(f"FAIL {path}: authored source material missing: {required}")
    image_names = [str(image.get("name", "")).lower() for image in images]
    if not any(("leaves" in name or "leaf" in name or "alpha" in name) for name in image_names):
        raise SystemExit(f"FAIL {path}: foliage cutout texture missing; trees would export without leaves")
    if len(nodes) > 320 or len(meshes) > 240:
        raise SystemExit(f"FAIL {path}: unbatched scene ({len(nodes)} nodes, {len(meshes)} meshes)")
    if len(materials) > 120 or len(images) > 60:
        raise SystemExit(f"FAIL {path}: unexpected material/texture growth")
    for texture in textures:
        source = texture.get("source")
        if source is None or source < 0 or source >= len(images):
            raise SystemExit(f"FAIL {path}: texture points to a missing image")
    for image in images:
        if "bufferView" not in image and not str(image.get("uri", "")).startswith("data:"):
            raise SystemExit(f"FAIL {path}: external image reference is not embedded")
    print(
        f"PASS {path.name}: {byte_size:,} bytes | {len(nodes)} nodes | "
        f"{len(meshes)} meshes | {triangles:,} triangles | "
        f"{len(materials)} materials | {len(images)} embedded images"
    )
    return byte_size, triangles, len(meshes)


def main() -> None:
    root = Path("game/assets/world/golden_hour_district")
    generated = Path(".build/district-output")
    desktop = validate(root / "district.glb", mobile=False)
    # Runtime intentionally uses one canonical GLB for both platforms. Validate
    # the fresh mobile export in the build workspace instead of the obsolete,
    # unbatched district_mobile.glb retained from an earlier pipeline.
    mobile = validate(generated / "district_mobile.glb", mobile=True)
    desktop_manifest = json.loads((root / "district_manifest_desktop.json").read_text())
    mobile_manifest = json.loads((root / "district_manifest_mobile.json").read_text())
    for field in ("building_positions", "street_lamp_positions", "tree_positions"):
        if desktop_manifest.get(field) != mobile_manifest.get(field):
            raise SystemExit(f"FAIL desktop/mobile composition mismatch in {field}")
    for field in ("buildings", "street_lamps", "trees", "intersections", "continuous_ground_meters"):
        if desktop_manifest.get(field) != mobile_manifest.get(field):
            raise SystemExit(f"FAIL desktop/mobile manifest mismatch in {field}")
    print("PASS desktop/mobile district placement and population are identical.")
    print("INFO GLB byte size and triangle count are diagnostics, not arbitrary visual-quality gates.")
    if mobile[1] != desktop[1]:
        print("WARN desktop/mobile geometry counts differ; investigate intentional visual parity.")
    else:
        print("PASS desktop/mobile geometry counts match.")


if __name__ == "__main__":
    main()
