#!/usr/bin/env python3
"""Convert the Poly Haven Radiance HDR panorama to a Godot-readable OpenEXR."""
from __future__ import annotations

import sys
from pathlib import Path
import bpy

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 2:
    raise SystemExit("Usage: blender --background --python convert_hdr_to_exr.py -- <input.hdr> <output.exr>")

source = Path(args[0]).resolve()
target = Path(args[1]).resolve()
if not source.is_file():
    raise SystemExit(f"Missing HDR source: {source}")
target.parent.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
image = bpy.data.images.load(str(source), check_existing=False)
scene = bpy.context.scene
scene.render.image_settings.file_format = "OPEN_EXR"
scene.render.image_settings.color_mode = "RGB"
scene.render.image_settings.color_depth = "16"
scene.render.image_settings.exr_codec = "ZIP"
image.save_render(str(target), scene=scene)

if not target.is_file() or target.stat().st_size < 1024:
    raise SystemExit("OpenEXR conversion failed or produced an empty file")
print(f"PASS HDR conversion: {source.name} -> {target.name} ({target.stat().st_size:,} bytes)")
