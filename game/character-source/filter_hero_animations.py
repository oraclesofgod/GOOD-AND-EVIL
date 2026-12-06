#!/usr/bin/env python3
"""Keep only locomotion, social and everyday-life clips in the game character GLB."""
from __future__ import annotations
import json
import struct
import sys
from pathlib import Path

ALLOWED = {
    "Idle", "Crouch idle", "Walk", "Run", "Walk backwards",
    "Strafe left", "Strafe right", "Jump", "Fall", "Wave", "Cheer",
    "Turn left 45°", "Turn left 90°", "Turn right 45°", "Turn right 90°",
    "Full turn 360°", "Drive car", "Sit (passenger)", "Ride bicycle",
    "Ride motorcycle", "Ride horse (trot)", "Paddle canoe", "Paddle kayak",
    "Row boat", "Drive boat (helm)",
}

def filter_glb(path: Path) -> None:
    raw = path.read_bytes()
    if raw[:4] != b"glTF":
        raise SystemExit(f"Not a GLB file: {path}")
    version, declared_length = struct.unpack_from("<II", raw, 4)
    if version != 2 or declared_length != len(raw):
        raise SystemExit(f"Invalid GLB v2 header: {path}")

    chunks = []
    offset = 12
    original = None
    while offset < len(raw):
        length, kind = struct.unpack_from("<I4s", raw, offset)
        data = raw[offset + 8: offset + 8 + length]
        if len(data) != length:
            raise SystemExit(f"Truncated GLB chunk in {path}")
        if kind == b"JSON":
            original = json.loads(data.decode("utf-8").rstrip(" \t\r\n\0"))
            animations = original.get("animations", [])
            original["animations"] = [
                item for item in animations if item.get("name") in ALLOWED
            ]
            kept = {item.get("name") for item in original["animations"]}
            required = {"Idle", "Walk", "Run", "Wave"}
            if not required.issubset(kept):
                raise SystemExit(f"{path}: required game clips missing: {sorted(required - kept)}")
            data = json.dumps(original, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
            data += b" " * ((4 - len(data) % 4) % 4)
        chunks.append((kind, data))
        offset += 8 + length

    if original is None:
        raise SystemExit(f"GLB JSON chunk missing: {path}")

    output = bytearray(b"glTF" + struct.pack("<II", 2, 0))
    for kind, data in chunks:
        output += struct.pack("<I4s", len(data), kind)
        output += data
    struct.pack_into("<I", output, 8, len(output))
    path.write_bytes(output)
    print(f"{path}: retained {len(original.get('animations', []))} approved game animations")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("Usage: filter_hero_animations.py <model.glb> [model.glb ...]")
    for filename in sys.argv[1:]:
        filter_glb(Path(filename))
