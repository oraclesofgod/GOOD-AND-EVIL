#!/usr/bin/env python3
"""Render the real Golden Hour District GLB for production visual review.

This is a review renderer only: it imports the committed district asset without
rebuilding, replacing, or procedurally decorating any production geometry.
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) < 2:
    raise SystemExit(
        "Usage: blender --background --python render_district_review.py -- <input.glb> <output_dir>"
    )

source = Path(args[0]).resolve()
out = Path(args[1]).resolve()
out.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(source))

meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
if not meshes:
    raise SystemExit("Imported Golden Hour District contains no mesh objects")

corners = [
    obj.matrix_world @ Vector(corner)
    for obj in meshes
    for corner in obj.bound_box
]
minimum = Vector((
    min(point.x for point in corners),
    min(point.y for point in corners),
    min(point.z for point in corners),
))
maximum = Vector((
    max(point.x for point in corners),
    max(point.y for point in corners),
    max(point.z for point in corners),
))
center = (minimum + maximum) * 0.5
span = maximum - minimum
extent = max(span.x, span.y, span.z, 1.0)
ground_z = minimum.z

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.eevee.taa_render_samples = 64
scene.render.resolution_x = 1600
scene.render.resolution_y = 900
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.image_settings.compression = 15
scene.render.film_transparent = False
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"

world = bpy.data.worlds.new("Golden Hour District Review")
scene.world = world
world.use_nodes = True
background = world.node_tree.nodes.get("Background")
background.inputs["Color"].default_value = (0.22, 0.28, 0.36, 1.0)
background.inputs["Strength"].default_value = 0.45

sun_data = bpy.data.lights.new("Late afternoon sun", "SUN")
sun_data.energy = 2.0
sun_data.angle = math.radians(18)
sun = bpy.data.objects.new("Late afternoon sun", sun_data)
scene.collection.objects.link(sun)
sun.rotation_euler = (math.radians(28), math.radians(-22), math.radians(-32))

camera_data = bpy.data.cameras.new("DistrictReviewCamera")
camera = bpy.data.objects.new("DistrictReviewCamera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera

def aim_camera(location: Vector, target: Vector) -> None:
    camera.location = location
    camera.rotation_euler = (target - location).to_track_quat("-Z", "Y").to_euler()

def render_view(name: str, location: Vector, target: Vector, lens: float = 48) -> None:
    camera_data.type = "PERSP"
    camera_data.lens = lens
    aim_camera(location, target)
    scene.render.filepath = str(out / f"{name}.png")
    bpy.ops.render.render(write_still=True)

# An elevated overview shows the complete authored layout without altering it.
camera_data.type = "ORTHO"
camera_data.ortho_scale = max(span.x, span.y) * 1.18
overview_location = Vector((center.x + extent * 0.62, center.y - extent * 0.78,
                            ground_z + extent * 0.88))
aim_camera(overview_location, Vector((center.x, center.y, ground_z + span.z * 0.35)))
scene.render.filepath = str(out / "01_aerial_overview.png")
bpy.ops.render.render(write_still=True)

# Street-level views expose scale, street continuity, facades, and horizon.
street_height = max(1.65, span.z * 0.08)
radius = max(span.x, span.y) * 0.46
target_height = max(2.0, span.z * 0.16)
street_views = {
    "02_street_south": (Vector((center.x, minimum.y - radius * 0.16, ground_z + street_height)),
                        Vector((center.x, center.y, ground_z + target_height))),
    "03_street_east": (Vector((maximum.x + radius * 0.16, center.y, ground_z + street_height)),
                       Vector((center.x, center.y, ground_z + target_height))),
    "04_street_north": (Vector((center.x, maximum.y + radius * 0.16, ground_z + street_height)),
                        Vector((center.x, center.y, ground_z + target_height))),
    "05_street_west": (Vector((minimum.x - radius * 0.16, center.y, ground_z + street_height)),
                       Vector((center.x, center.y, ground_z + target_height))),
    "06_street_diagonal": (Vector((center.x + radius * 0.72, minimum.y - radius * 0.72,
                                   ground_z + street_height)),
                           Vector((center.x, center.y, ground_z + target_height))),
}
for name, (location, target) in street_views.items():
    render_view(name, location, target, 42)

manifest = {
    "source": source.name,
    "mesh_object_count": len(meshes),
    "bounds_m": [round(span.x, 3), round(span.y, 3), round(span.z, 3)],
    "world_center": [round(center.x, 3), round(center.y, 3), round(center.z, 3)],
    "renders": [
        "01_aerial_overview.png",
        "02_street_south.png",
        "03_street_east.png",
        "04_street_north.png",
        "05_street_west.png",
        "06_street_diagonal.png",
    ],
    "note": "Visual review renders of the committed GLB; no production geometry was generated or modified.",
}
(out / "district_review_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
print("Golden Hour District visual review complete:", json.dumps(manifest))
