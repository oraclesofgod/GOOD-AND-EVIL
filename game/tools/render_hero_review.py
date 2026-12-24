#!/usr/bin/env python3
"""Render orthographic visual-review angles and selected game animation poses."""
from __future__ import annotations
import bpy
import json
import math
import os
import sys
from pathlib import Path
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) < 2:
    raise SystemExit("Usage: blender --background --python render_hero_review.py -- <input.glb> <output_dir>")
source = Path(args[0]).resolve()
out = Path(args[1]).resolve()
out.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
imported_before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(source))
imported_objects = [o for o in bpy.data.objects if o not in imported_before]

mesh_objects = [o for o in imported_objects if o.type == "MESH"]
armatures = [o for o in imported_objects if o.type == "ARMATURE"]
if not mesh_objects:
    raise SystemExit("The imported protagonist contains no mesh objects")

corners = [o.matrix_world @ Vector(corner) for o in mesh_objects for corner in o.bound_box]
minimum = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
maximum = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
center = (minimum + maximum) * 0.5
height = max(1.0, maximum.z - minimum.z)
width = max(1.0, maximum.x - minimum.x)
depth = max(1.0, maximum.y - minimum.y)
target = Vector((center.x, center.y, minimum.z + height * 0.52))

scene = bpy.context.scene
review_root = bpy.data.objects.new("HeroReviewRoot", None)
scene.collection.objects.link(review_root)
for obj in imported_objects:
    if obj.parent is None:
        world_matrix = obj.matrix_world.copy()
        obj.parent = review_root
        obj.matrix_world = world_matrix
review_root.location = Vector((-center.x, -center.y, -minimum.z))
target = Vector((0.0, 0.0, height * 0.52))
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 16
# Ubuntu runner Blender builds may omit OpenImageDenoiser; keep CPU review renders portable.
scene.cycles.use_denoising = False
scene.render.resolution_x = 1024
scene.render.resolution_y = 1024
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.film_transparent = False
scene.render.image_settings.compression = 15
scene.view_settings.view_transform = "Standard"
scene.view_settings.look = "Medium High Contrast"

world = bpy.data.worlds.new("Hero Review Studio")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.12, 0.14, 0.17, 1.0)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.65

def area_light(name, location, energy, size):
    data = bpy.data.lights.new(name, "AREA")
    data.energy = energy
    data.shape = "DISK"
    data.size = size
    obj = bpy.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    obj.location = Vector(location)
    obj.rotation_euler = (target - obj.location).to_track_quat("-Z", "Y").to_euler()
    return obj

area_light("Key softbox", (4.5, -5.0, height * 0.9), 1450, 4.0)
area_light("Fill softbox", (-4.0, -3.0, height * 0.65), 850, 5.0)
area_light("Rim softbox", (0.5, 4.0, height * 0.85), 1750, 3.0)

cam_data = bpy.data.cameras.new("ReviewCamera")
cam = bpy.data.objects.new("ReviewCamera", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = max(height * 1.18, width * 2.0, depth * 2.0)

distance = max(height, width, depth) * 2.8
views = {
    "front": (0.0, -distance, 0.0),
    "back": (0.0, distance, 0.0),
    "left": (-distance, 0.0, 0.0),
    "right": (distance, 0.0, 0.0),
    "front_three_quarter": (distance * 0.72, -distance * 0.72, 0.0),
    "back_three_quarter": (-distance * 0.72, distance * 0.72, 0.0),
}

def render_view(label, offset):
    cam.location = target + Vector(offset) + Vector((0.0, 0.0, height * 0.06))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = str(out / f"{label}.png")
    bpy.ops.render.render(write_still=True)

for label, offset in views.items():
    render_view(label, offset)

animation_records = []
imported_action_names = [action.name for action in bpy.data.actions]
if armatures:
    armature = armatures[0]
    for action_name in ("Idle", "Walk", "Run", "Wave"):
        action = next((
            a for a in bpy.data.actions
            if a.name == action_name
            or a.name.startswith(action_name + ".")
            or a.name.startswith(action_name + "_")
            or a.name.endswith("|" + action_name)
            or a.name.endswith("|" + action_name + ".001")
        ), None)
        if action is None:
            continue
        armature.animation_data_create()
        armature.animation_data.action = action
        first, last = map(int, action.frame_range)
        frame = max(first, min(last, (first + last) // 2))
        scene.frame_set(frame)
        render_view(f"pose_{action_name.lower().replace(' ', '_')}", views["front_three_quarter"])
        animation_records.append({"name": action_name, "source_action": action.name, "frame": frame, "range": [first, last]})

required_poses = {"Idle", "Walk", "Run", "Wave"}
rendered_poses = {record["name"] for record in animation_records}
missing_poses = sorted(required_poses - rendered_poses)
if missing_poses:
    raise SystemExit(
        "Required animation poses were not rendered: "
        + ", ".join(missing_poses)
        + "; imported actions: "
        + ", ".join(imported_action_names)
    )

(out / "review_manifest.json").write_text(json.dumps({
    "source": str(source),
    "source_commit": os.environ.get("REVIEW_COMMIT", "UNPINNED"),
    "render_engine": scene.render.engine,
    "mesh_count": len(mesh_objects),
    "armature_count": len(armatures),
    "bounds_m": [round(width, 3), round(depth, 3), round(height, 3)],
    "rendered_views": list(views),
    "animation_poses": animation_records,
    "imported_action_names": imported_action_names,
}, indent=2), encoding="utf-8")
print("Hero visual review renders complete:", out)
