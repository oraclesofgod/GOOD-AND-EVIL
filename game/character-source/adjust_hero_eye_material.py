#!/usr/bin/env python3
"""Reduce synthetic eye glare while preserving the authored dark-brown iris texture."""
from __future__ import annotations
import json
import struct
import sys
from pathlib import Path

def patch(path: Path) -> None:
    data = path.read_bytes()
    if data[:4] != b"glTF":
        raise SystemExit(f"Invalid GLB header: {path}")
    version, declared = struct.unpack_from("<II", data, 4)
    if version != 2 or declared != len(data):
        raise SystemExit(f"Invalid GLB v2 length/version: {path}")
    chunks = []
    offset = 12
    document = None
    json_index = -1
    while offset < len(data):
        length, kind = struct.unpack_from("<I4s", data, offset)
        payload = data[offset + 8:offset + 8 + length]
        if len(payload) != length:
            raise SystemExit(f"Truncated GLB chunk: {path}")
        if kind == b"JSON":
            document = json.loads(payload.decode("utf-8").rstrip(" \\t\\r\\n\\0"))
            json_index = len(chunks)
        chunks.append((kind, payload))
        offset += 8 + length
    if document is None:
        raise SystemExit(f"Missing GLB JSON chunk: {path}")
    eyes = [m for m in document.get("materials", []) if m.get("name", "").lower() == "eyes"]
    if len(eyes) != 1:
        raise SystemExit(f"Expected exactly one Eyes material in {path}; found {len(eyes)}")
    pbr = eyes[0].setdefault("pbrMetallicRoughness", {})
    old = float(pbr.get("roughnessFactor", 1.0))
    pbr["roughnessFactor"] = 0.28
    shoes = [m for m in document.get("materials", []) if m.get("name", "").lower() == "shoes"]
    boot_shafts = [m for m in document.get("materials", []) if m.get("name", "").lower() == "boot shafts"]
    if len(shoes) != 1 or len(boot_shafts) != 1:
        raise SystemExit(f"Expected Shoes and Boot shafts materials in {path}")
    shoes_pbr = shoes[0].setdefault("pbrMetallicRoughness", {})
    shoes_pbr["baseColorFactor"] = [0.18, 0.20, 0.23, 1.0]
    shoes_pbr["roughnessFactor"] = 0.78
    boots_pbr = boot_shafts[0].setdefault("pbrMetallicRoughness", {})
    boots_pbr["baseColorFactor"] = [0.18, 0.20, 0.22, 1.0]
    boots_pbr["roughnessFactor"] = 0.78
    encoded = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    encoded += b" " * ((4 - len(encoded) % 4) % 4)
    chunks[json_index] = (b"JSON", encoded)
    output = bytearray(struct.pack("<4sII", b"glTF", 2, 12 + sum(8 + len(payload) for _, payload in chunks)))
    for kind, payload in chunks:
        output.extend(struct.pack("<I4s", len(payload), kind))
        output.extend(payload)
    path.write_bytes(output)
    print(f"PASS {path.name}: eye roughness {old:.3f} -> 0.280; shoes and boot shafts darkened to matte charcoal")

def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("Usage: adjust_hero_eye_material.py <desktop.glb> <mobile.glb>")
    for value in sys.argv[1:]:
        patch(Path(value))

if __name__ == "__main__":
    main()
