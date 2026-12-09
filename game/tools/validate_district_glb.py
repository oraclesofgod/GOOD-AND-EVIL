#!/usr/bin/env python3
"""Structural integrity checks for complete authored district GLBs; no size caps."""
from __future__ import annotations
import json
import struct
from pathlib import Path

def read_glb(path: Path):
    data = path.read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise SystemExit(f"FAIL {path}: invalid GLB header")
    version, declared = struct.unpack_from("<II", data, 4)
    if version != 2 or declared != len(data):
        raise SystemExit(f"FAIL {path}: invalid GLB v2 length/version")
    offset = 12
    while offset < len(data):
        chunk_length, chunk_type = struct.unpack_from("<II", data, offset)
        offset += 8
        chunk = data[offset:offset + chunk_length]
        offset += chunk_length
        if chunk_type == 0x4E4F534A:
            return json.loads(chunk.decode("utf-8").rstrip(" \\x00")), len(data)
    raise SystemExit(f"FAIL {path}: JSON chunk missing")

def validate(path: Path):
    doc, size = read_glb(path)
    if doc.get("asset", {}).get("version") != "2.0":
        raise SystemExit(f"FAIL {path}: glTF version is not 2.0")
    nodes, meshes = doc.get("nodes", []), doc.get("meshes", [])
    materials, images, textures = doc.get("materials", []), doc.get("images", []), doc.get("textures", [])
    if len(meshes) > 2000:
        raise SystemExit(f"FAIL {path}: {len(meshes)} unique meshes; exceeds the 2,000-mesh mobile runtime safety budget")
    if path.name == "district_mobile.glb" and size >= 150_000_000:
        raise SystemExit(f"FAIL {path}: mobile district is {size:,} bytes; exceeds Android 150 MB district budget")
    if not nodes or not meshes or not materials or not images or not textures:
        raise SystemExit(f"FAIL {path}: geometry or PBR texture data missing")
    mesh_nodes = [n for n in nodes if isinstance(n.get("mesh"), int)]
    names = [str(n.get("name", "")).lower() for n in mesh_nodes]
    material_names = [str(m.get("name", "")).lower() for m in materials]
    for required in ("modular_urban_apartments_facade", "island_tree_02", "street_lamp_01"):
        if not any(required in name for name in material_names):
            raise SystemExit(f"FAIL {path}: authored source material missing: {required}")
    tokens = ("centralstreet_", "northinner_", "southinner_", "northouter_", "southouter_", "crossstreet_", "churchnave")
    buildings = [n for n in names if any(token in n for token in tokens)]
    lamps = [n for n in names if "streetlamp_" in n]
    trees = [n for n in names if "streettree_" in n]
    if len(buildings) < 50:
        raise SystemExit(f"FAIL {path}: only {len(buildings)} building meshes exported; expected at least 50")
    if len(lamps) < 36:
        raise SystemExit(f"FAIL {path}: only {len(lamps)} lamp meshes exported; expected at least 36")
    if len(trees) < 16:
        raise SystemExit(f"FAIL {path}: only {len(trees)} tree meshes exported; expected at least 16")
    image_names = [str(i.get("name", "")).lower() for i in images]
    if not any(("leaves" in n or "leaf" in n or "alpha" in n) for n in image_names):
        raise SystemExit(f"FAIL {path}: foliage cutout texture missing")
    for texture in textures:
        source = texture.get("source")
        if source is None or source < 0 or source >= len(images):
            raise SystemExit(f"FAIL {path}: texture points to missing image")
    for image in images:
        if "bufferView" not in image and not str(image.get("uri", "")).startswith("data:"):
            raise SystemExit(f"FAIL {path}: external image reference is not embedded")
    print(f"PASS {path.name}: {size:,} bytes | {len(nodes)} nodes | {len(meshes)} meshes | {len(materials)} materials | {len(images)} images")
    print(f"PASS geometry: {len(buildings)} building parts, {len(lamps)} lamp meshes, {len(trees)} tree meshes")

def main():
    root = Path("game/assets/world/golden_hour_district")
    generated = Path(".build/district-output")
    validate(root / "district.glb")
    validate(generated / "district_mobile.glb")
    desktop = json.loads((root / "district_manifest_desktop.json").read_text())
    mobile = json.loads((root / "district_manifest_mobile.json").read_text())
    for field in ("building_positions", "street_lamp_positions", "tree_positions", "buildings", "street_lamps", "trees", "intersections", "continuous_ground_meters"):
        if desktop.get(field) != mobile.get(field):
            raise SystemExit(f"FAIL desktop/mobile mismatch: {field}")
    print("PASS desktop/mobile composition matches; no arbitrary asset-size or geometry-reduction limits.")

if __name__ == "__main__":
    main()
