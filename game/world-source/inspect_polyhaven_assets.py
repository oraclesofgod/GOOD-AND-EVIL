#!/usr/bin/env python3
"""Inspect downloaded glTF packages and emit a concise asset inventory."""
from __future__ import annotations
import json
from pathlib import Path
import sys

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".build/world-source")
rows = []
for path in root.rglob("*.gltf"):
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        rows.append({"file": str(path), "error": str(exc)})
        continue
    rows.append({
        "file": str(path),
        "asset": data.get("asset", {}),
        "scene_count": len(data.get("scenes", [])),
        "node_count": len(data.get("nodes", [])),
        "mesh_count": len(data.get("meshes", [])),
        "material_count": len(data.get("materials", [])),
        "texture_count": len(data.get("textures", [])),
        "images": [x.get("uri") for x in data.get("images", [])],
        "nodes": [x.get("name") for x in data.get("nodes", []) if x.get("name")],
        "materials": [x.get("name") for x in data.get("materials", []) if x.get("name")],
    })
for path in root.rglob("*.glb"):
    rows.append({"file": str(path), "format": "GLB", "bytes": path.stat().st_size})
(root / "inspection.json").write_text(json.dumps(rows, indent=2), encoding="utf-8")
print(json.dumps(rows, indent=2))
