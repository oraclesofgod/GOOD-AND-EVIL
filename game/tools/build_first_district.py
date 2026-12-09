#!/usr/bin/env python3
"""Assemble the first district from reviewed CC0 architectural and environmental assets.

This deliberately uses authored facade modules for every building. Only roads,
pavements, curbs, lane markings and the church spire are project-authored geometry.
"""
from __future__ import annotations
import bpy
import json
import math
import random
import sys
from pathlib import Path
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) < 3:
    raise SystemExit("Usage: blender --background --python build_first_district.py -- <source_dir> <output_dir> <desktop|mobile>")
SOURCE = Path(args[0]).resolve()
OUT = Path(args[1]).resolve()
VARIANT = args[2].lower()
DISTRICT_PIPELINE_VERSION = "m1.4"
MOBILE = VARIANT == "mobile"
if VARIANT not in {"desktop", "mobile"}:
    raise SystemExit("Variant must be desktop or mobile")
OUT.mkdir(parents=True, exist_ok=True)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def import_gltf(path: Path):
    if not path.is_file():
        raise FileNotFoundError(path)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    return [o for o in bpy.data.objects if o not in before]

def find_object(objects, name: str):
    for obj in objects:
        if obj.name == name or obj.name.startswith(name + "."):
            return obj
    raise RuntimeError(f"Required source object not found: {name}")

def find_material(name: str):
    for material in bpy.data.materials:
        if material.name == name or material.name.startswith(name + "."):
            return material
    raise RuntimeError(f"Required source material not found: {name}")

def find_material_fragment(fragment: str):
    token = fragment.lower()
    for material in bpy.data.materials:
        name = material.name.lower()
        if name == token or name.startswith(token + "."):
            return material
    for material in bpy.data.materials:
        name = material.name.lower()
        if token in name and not name.startswith("districttint_"):
            return material
    raise RuntimeError("Required source material fragment not found: " + fragment)

def fallback_module_material(template_name: str, mesh_name: str):
    key = (template_name + " " + mesh_name).lower()
    if "island_tree_02" in key or "tree" in key:
        if "leaf" in key or "leaves" in key:
            return find_material_fragment("island_tree_02_leaves")
        return find_material_fragment("island_tree_02_branches")
    if "street_lamp_01" in key or "streetlamp" in key:
        return find_material_fragment("street_lamp_01")
    if any(token in key for token in ("window", "door", "opening", "objects")):
        return find_material_fragment("modular_urban_apartments_facade_objects")
    if any(token in key for token in ("trim", "base", "parapet")):
        return find_material_fragment("modular_urban_apartments_facade_trim_01")
    return find_material_fragment("modular_urban_apartments_facade_plaster")

def make_material(name, color, roughness=0.65, metallic=0.0, emission=None):
    existing = bpy.data.materials.get(name)
    if existing is not None:
        return existing
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if emission:
        if "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
            bsdf.inputs["Emission Strength"].default_value = 1.5
    return mat

def create_collection(name):
    collection = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(collection)
    return collection

def link_mesh_object(name, verts, faces, collection, material=None, uv_coords=None):
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    collection.objects.link(obj)
    if material:
        mesh.materials.append(material)
    if uv_coords:
        layer = mesh.uv_layers.new(name="UVMap")
        for loop in mesh.loops:
            layer.data[loop.index].uv = uv_coords[loop.vertex_index]
    return obj

def make_box(name, center, dimensions, collection, material, bevel=0.0):
    x, y, z = [v * 0.5 for v in dimensions]
    verts = [
        (-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),
        (-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z),
    ]
    faces = [
        (0,1,2,3),(4,7,6,5),(0,4,5,1),
        (1,5,6,2),(2,6,7,3),(3,7,4,0),
    ]
    obj = link_mesh_object(name, verts, faces, collection, material)
    obj.location = Vector(center)
    if bevel > 0:
        mod = obj.modifiers.new("Soft authored edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.modifier_apply(modifier=mod.name)
        obj.select_set(False)
    return obj

def make_plane(name, center, length, width, collection, material, tile_u, tile_v):
    x = length * 0.5
    y = width * 0.5
    verts = [(-x,-y,0),(x,-y,0),(x,y,0),(-x,y,0)]
    uv = [(0,0),(tile_u,0),(tile_u,tile_v),(0,tile_v)]
    obj = link_mesh_object(name, verts, [(0,1,2,3)], collection, material, uv)
    obj.location = Vector(center)
    return obj

def create_cross(name, center, width, height, thickness, collection, material, rotation=0.0):
    c = math.cos(rotation)
    s = math.sin(rotation)
    def place(dx, dz):
        return (center[0] + dx*c, center[1] + dx*s, center[2] + dz)
    make_box(name + "_vertical", place(0,0), (width, thickness, height), collection, material, 0.035)
    make_box(name + "_horizontal", place(0,height*0.12), (height*0.62, thickness, width), collection, material, 0.035)

def duplicate_module(template, name, position, collection, rotation_z=0.0, scale=1.0):
    # Duplicate the complete authored module hierarchy. Several Poly Haven
    # facade modules are Empty roots with multiple child meshes; copying only
    # the root mesh silently drops doors, glazing, trim and wall sections.
    source_scene_root = template
    while source_scene_root.parent is not None:
        source_scene_root = source_scene_root.parent
    # Source objects are arranged in a showcase layout inside the downloaded
    # kit. Their scene-space placement is not part of the reusable module.
    # Keep only each object's local geometry and child-relative transforms.
    instance_transform = (
        Matrix.Translation(Vector(position))
        @ Matrix.Rotation(rotation_z, 4, "Z")
        @ Matrix.Diagonal(Vector((scale, scale, scale, 1.0)))
    )
    instance_root = bpy.data.objects.new(f"{name}_InstanceRoot", None)
    collection.objects.link(instance_root)
    instance_root.empty_display_type = "PLAIN_AXES"
    instance_root.matrix_world = instance_transform

    hierarchy = [template] + list(template.children_recursive)
    source_inverse = template.matrix_world.inverted_safe()
    root_copy = None
    for index, source in enumerate(hierarchy):
        duplicate = source.copy()
        if source.data is not None:
            # Linked mesh data keeps repeated architectural modules compact in GLB.
                        # Give each assembled instance its own mesh datablock. Shared mesh data lets
            # object-linked facade tints overwrite sibling instances when slots are
            # promoted to DATA during spatial batching.
            duplicate.data = source.data.copy()
        duplicate.name = name if index == 0 else f"{name}_{source.name}"
        collection.objects.link(duplicate)
        duplicate.parent = instance_root
        if index == 0:
            duplicate.matrix_basis = Matrix.Identity(4)
            root_copy = duplicate
        else:
            relative_to_module = source_inverse @ source.matrix_world
            duplicate.matrix_world = instance_root.matrix_world @ relative_to_module
        if duplicate.type == "MESH":
            fallback = fallback_module_material(template.name, source.name)
            if len(duplicate.data.materials) == 0:
                duplicate.data.materials.append(fallback)
            else:
                for slot_index in range(len(duplicate.data.materials)):
                    if duplicate.data.materials[slot_index] is None:
                        duplicate.data.materials[slot_index] = fallback
            for slot in duplicate.material_slots:
                if slot.material is not None:
                    slot.link = "DATA"

    return root_copy

def local_to_world(cx, cy, dx, dy, z, rotation):
    c, s = math.cos(rotation), math.sin(rotation)
    return (cx + dx*c - dy*s, cy + dx*s + dy*c, z)

def add_module(templates, source_name, label, cx, cy, dx, dy, z, collection, rotation=0.0):
    return duplicate_module(
        find_object(templates, source_name), label,
        local_to_world(cx, cy, dx, dy, z, rotation),
        collection, rotation_z=rotation,
    )

VARIATIONS = [
    {
        "ground": [
            ("wall_door_centered_large_01", "door_centered_large_01"),
            ("wall_door_centered_small_01", "door_centered_small_01"),
            ("wall_standard_standard_01", None),
        ],
        "upper": [
            ("wall_window_centered_large_01", "window_centered_large_01"),
            ("wall_window_centered_double_01", "window_centered_double_01"),
            ("wall_window_centered_small_01", "window_centered_small_01"),
        ],
    },
    {
        "ground": [
            ("wall_door_centered_small_02", "door_centered_small_02"),
            ("wall_door_offset_small_01", "door_offset_small_01"),
            ("wall_door_centered_large_01", "door_centered_large_01"),
        ],
        "upper": [
            ("wall_window_centered_small_01", "window_centered_small_01"),
            ("wall_window_centered_large_01", "window_centered_large_01"),
            ("wall_window_offset_small_01", "window_offset_small_01"),
        ],
    },
    {
        "ground": [
            ("wall_door_offset_small_02", "door_offset_small_02"),
            ("wall_door_centered_large_01", "door_centered_large_01"),
            ("wall_door_centered_small_01", "door_centered_small_01"),
        ],
        "upper": [
            ("wall_window_centered_double_02", "window_centered_double_02"),
            ("wall_window_centered_large_02", "window_centered_large_02"),
            ("wall_window_offset_small_03", "window_offset_small_03"),
        ],
    },
]

TINTED_MATERIAL_CACHE = {}

def _tinted_source_material(source, tint):
    key = (source.name, tuple(round(float(v), 3) for v in tint))
    if key in TINTED_MATERIAL_CACHE:
        return TINTED_MATERIAL_CACHE[key]
    mat = source.copy()
    mat.name = "DistrictTint_" + source.name + "_" + str(len(TINTED_MATERIAL_CACHE))
    if mat.use_nodes and mat.node_tree is not None:
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        base = bsdf.inputs.get("Base Color") if bsdf else None
        if base is not None:
            # Keep the source image texture directly connected. The glTF exporter
            # represents the tint as baseColorFactor; an inserted MixRGB node is
            # not a reliably exportable glTF material graph.
            base.default_value = (*tint, 1.0)
    TINTED_MATERIAL_CACHE[key] = mat
    return mat


def add_facade_module(templates, source_name, label, cx, cy, dx, dy, z, collection, rotation, material):
    obj = add_module(templates, source_name, label, cx, cy, dx, dy, z, collection, rotation)
    tint = tuple(float(v) for v in material.diffuse_color[:3])
    # Tint only masonry/plaster layers; keep glazing and metal trim intact.
    for candidate in collection.objects:
        if candidate.name != label and not candidate.name.startswith(label + "_"):
            continue
        if candidate.type != "MESH":
            continue
        for slot in candidate.material_slots:
            source = slot.material
            if source is None:
                continue
            if "plaster" in source.name.lower() or "objects" in source.name.lower():
                slot.link = "OBJECT"
                slot.material = _tinted_source_material(source, tint)
        # Null imported slots are replaced with the textured plaster source,
        # never with the flat colour-only fallback material.
        if not any(slot.material is not None for slot in candidate.material_slots):
            fallback = _tinted_source_material(find_material("modular_urban_apartments_facade_plaster"), tint)
            if len(candidate.data.materials) == 0:
                candidate.data.materials.append(fallback)
            else:
                for slot_index in range(len(candidate.data.materials)):
                    candidate.data.materials[slot_index] = fallback
    return obj

def build_building(templates, collection, cx, cy, front_rotation, variation=0, name="ResidentialBlock", shopfronts=True):
    spec = VARIATIONS[variation % len(VARIATIONS)]
    xs = [-3.0, 0.0, 3.0]
    front_y = 4.5
    back_y = -4.5

    # A controlled architectural palette replaces the source kit's uniform
    # brown plaster while preserving its detailed window and door inserts.
    # Keep masonry in a grounded mid-value range. The previous near-white
    # palette clipped under the runtime directional sun and erased plaster detail.
    facade_palette = [
        (0.68, 0.60, 0.50),
        (0.54, 0.62, 0.66),
        (0.56, 0.65, 0.54),
        (0.70, 0.61, 0.51),
    ]
    facade_color = facade_palette[variation % len(facade_palette)]
    facade_mat = bpy.data.materials.get(f"{name}_FacadeFinish") or make_material(
        f"{name}_FacadeFinish", facade_color, 0.82, 0.0
    )

    # The Poly Haven modules already contain complete wall geometry. Keep their
    # authored PBR plaster/glazing materials; flat replacement materials erase
    # the source texture detail and make side walls read like crude blank blocks.

    # Ground floor and upper residential floor use real window/door facade modules.
    for index, dx in enumerate(xs):
        wall, insert = spec["ground"][index]
        add_facade_module(templates, wall, f"{name}_GroundWall_{index}", cx, cy, dx, front_y, 1.5, collection, front_rotation, facade_mat)
        if insert:
            add_module(templates, insert, f"{name}_GroundOpening_{index}", cx, cy, dx, front_y, 1.5, collection, front_rotation)
        wall, insert = spec["upper"][index]
        add_facade_module(templates, wall, f"{name}_UpperWall_{index}", cx, cy, dx, front_y, 4.5, collection, front_rotation, facade_mat)
        if insert:
            add_module(templates, insert, f"{name}_UpperWindow_{index}", cx, cy, dx, front_y, 4.5, collection, front_rotation)

    # Enclosed sides and rear: actual wall modules, rotated into a coherent shell.
    for floor_z in (1.5, 4.5):
        for index, dx in enumerate(xs):
            add_facade_module(templates, "wall_standard_standard_01", f"{name}_Rear_{floor_z}_{index}",
                       cx, cy, dx, back_y, floor_z, collection, front_rotation + math.pi, facade_mat)
        for index, dy in enumerate((-3.0, 0.0, 3.0)):
            add_facade_module(templates, "wall_standard_standard_01", f"{name}_SideA_{floor_z}_{index}",
                       cx, cy, -4.5, dy, floor_z, collection, front_rotation + math.pi/2, facade_mat)
            add_facade_module(templates, "wall_standard_standard_01", f"{name}_SideB_{floor_z}_{index}",
                       cx, cy, 4.5, dy, floor_z, collection, front_rotation - math.pi/2, facade_mat)

    # The authored side and rear wall modules already close the building shell.
    # Do not overlay a second set of solid boxes: that creates duplicate faces,
    # z-fighting and visually oversized blank walls.
    shell_mat = find_material("modular_urban_apartments_facade_plaster")

    # A continuous roof cap gives every block a finished silhouette from
    # elevated cameras and prevents the facade modules reading as loose walls.
    roof_mat = make_material(f"UrbanRoof_{variation % 4}", (0.16 + 0.015 * (variation % 4), 0.19, 0.21), 0.78, 0.02)
    roof_center = local_to_world(cx, cy, 0.0, 0.0, 6.16, front_rotation)
    roof = make_box(f"{name}_RoofCap", roof_center,
                    (9.35, 9.35, 0.32), collection, roof_mat, 0.06)
    roof.rotation_euler.z = front_rotation

    # Floor datum and upper-floor slab remain inside the closed shell.
    for level, z in enumerate((0.02, 3.0)):
        make_box(f"{name}_Slab_{level}", (cx, cy, z),
                 (8.9, 8.9, 0.14), collection, shell_mat)

    # Church masonry is a light stone finish, distinct from residential blocks.
    if name == "ChurchNave":
        facade_mat.diffuse_color = (0.79, 0.76, 0.68, 1.0)
        facade_mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = (0.79, 0.76, 0.68, 1.0)

    # Ground-floor plinth detail; the roof cap is finished with a clean,
    # continuous parapet rather than repeating the source kit's saw-tooth cornice.
    for index, dx in enumerate(xs):
        add_module(templates, "base_standard_01", f"{name}_Base_{index}", cx, cy, dx, front_y, 0.38, collection, front_rotation)
    parapet_mat = make_material("UrbanParapet", (0.30, 0.33, 0.35), 0.76, 0.04)
    for side in (-1.0, 1.0):
        center = local_to_world(cx, cy, 0.0, side * 4.56, 6.47, front_rotation)
        parapet = make_box(f"{name}_Parapet_FrontBack_{side}", center,
                           (9.15, 0.18, 0.30), collection, parapet_mat, 0.025)
        parapet.rotation_euler.z = front_rotation
        center = local_to_world(cx, cy, side * 4.56, 0.0, 6.47, front_rotation)
        parapet = make_box(f"{name}_Parapet_Sides_{side}", center,
                           (0.18, 9.15, 0.30), collection, parapet_mat, 0.025)
        parapet.rotation_euler.z = front_rotation

    if shopfronts:
        # Ground-floor shopfronts give the street a lived-in rhythm instead of
        # presenting every building as an identical residential shell.
        awning_colors = [
            (0.62, 0.16, 0.10),
            (0.12, 0.29, 0.34),
            (0.72, 0.49, 0.19),
        ]
        for index, dx in enumerate(xs):
            color = awning_colors[(index + variation) % len(awning_colors)]
            material_name = f"ShopAwning_{(index + variation) % len(awning_colors)}"
            awning_mat = bpy.data.materials.get(material_name) or make_material(material_name, color, 0.72)
            awning_center = local_to_world(cx, cy, dx, 5.05, 2.45, front_rotation)
            awning = make_box(f"{name}_ShopCanopy_{index}", awning_center,
                              (2.72, 0.92, 0.16), collection, awning_mat, 0.045)
            awning.rotation_euler.z = front_rotation
            fascia_center = local_to_world(cx, cy, dx, 4.62, 2.83, front_rotation)
            fascia_mat = bpy.data.materials.get("ShopSignboard") or make_material(
                "ShopSignboard", (0.055, 0.075, 0.085), 0.58, 0.12
            )
            fascia = make_box(f"{name}_ShopSign_{index}", fascia_center,
                              (2.48, 0.12, 0.34), collection, fascia_mat, 0.025)
            fascia.rotation_euler.z = front_rotation


def build_church(facade_objects, collection, cx, cy):
    # Assemble the nave from normalized, complete wall/window/door modules.
    # The source kit is a parts library, not one preassembled building; placing
    # the whole kit scene repeats its showroom layout and creates floating walls.
    build_building(
        facade_objects, collection, cx, cy, math.pi, variation=2,
        name="ChurchNave", shopfronts=False,
    )
    roof_mat = make_material("ChurchSlateRoof", (0.10,0.13,0.17), 0.42, 0.05)
    trim_mat = make_material("ChurchCrossWhite", (0.92,0.94,0.96), 0.48, 0.0)
    tower_x = cx - 4.5
    tower_y = cy - 2.4
    # Seat the spire directly on the nave roof. The 3.8 m cone's base
    # aligns with the 6.63 m roof datum; the cross overlaps the cone tip so
    # neither component appears to float in the gameplay camera.
    spire_height = 3.8
    roof_top = 6.63
    spire_center_z = roof_top + spire_height * 0.5
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=1.35, radius2=0.06, depth=spire_height,
                                   location=(tower_x, tower_y, spire_center_z))
    spire = bpy.context.object
    spire.name = "ChurchSpire"
    for col in list(spire.users_collection):
        col.objects.unlink(spire)
    collection.objects.link(spire)
    spire.data.materials.append(roof_mat)
    create_cross("ChurchTowerCross", (tower_x, tower_y - 0.05, roof_top + spire_height - 0.12),
                 0.20, 0.95, 0.12, collection, trim_mat)
    create_cross("ChurchFacadeCross", (cx, cy - 3.1, 6.3), 0.24, 1.25, 0.12, collection, trim_mat)

def configure_world(hdri_path: Path):
    world = bpy.data.worlds.new("Golden Hour District World")
    world.use_nodes = True
    nodes = world.node_tree.nodes
    links = world.node_tree.links
    bg = nodes.get("Background")
    env = nodes.new("ShaderNodeTexEnvironment")
    env.image = bpy.data.images.load(str(hdri_path), check_existing=True)
    links.new(env.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.55
    bpy.context.scene.world = world

def render_preview(output_path: Path):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 8
    # Ubuntu's packaged Blender is built without OpenImageDenoiser; keep CPU previews deterministic.
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 1024
    scene.render.resolution_y = 576
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "Medium High Contrast"

    light_data = bpy.data.lights.new("Warm evening sun", "SUN")
    light_data.energy = 2.0
    light_data.color = (1.0, 0.77, 0.58)
    light = bpy.data.objects.new("Warm evening sun", light_data)
    scene.collection.objects.link(light)
    light.rotation_euler = (math.radians(28), math.radians(-18), math.radians(-28))

    camera_data = bpy.data.cameras.new("DistrictPreviewCamera")
    camera = bpy.data.objects.new("DistrictPreviewCamera", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera.location = (-188.0, -205.0, 118.0)
    target = Vector((0.0, 0.0, 4.0))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = 36
    scene.render.filepath = str(output_path)
    bpy.ops.render.render(write_still=True)

    # A second, human-scale view checks that the new street furniture and
    # complete building shells still read correctly from the player camera.
    # Human-scale camera is placed on the actual east-west carriageway and
    # looks along the street, not from behind a building into its rear wall.
    camera.location = (-34.0, 0.0, 2.1)
    target = Vector((34.0, 0.0, 2.1))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = 48
    scene.render.filepath = str(output_path.with_name(output_path.stem + "_street.png"))
    bpy.ops.render.render(write_still=True)

def batch_static_geometry(collection):
    """Preserve every authored mesh; no lossy merge or geometry reduction."""
    mesh_objects = [obj for obj in list(collection.objects) if obj.type == 'MESH']
    for obj in mesh_objects:
        obj.hide_viewport = False
        obj.hide_render = False
        obj.hide_set(False)
        obj.select_set(False)
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = world
        for slot_index, slot in enumerate(obj.material_slots):
            if slot.material is None:
                continue
            while len(obj.data.materials) <= slot_index:
                obj.data.materials.append(None)
            obj.data.materials[slot_index] = slot.material
            slot.link = 'DATA'
    for obj in list(collection.objects):
        if obj.type == 'EMPTY':
            bpy.data.objects.remove(obj, do_unlink=True)
    bpy.context.view_layer.update()
    retained = len([obj for obj in collection.objects if obj.type == 'MESH'])
    print(f'PASS lossless geometry preparation: {retained} mesh objects retained; no joining or asset reduction.')


def export_glb(path: Path, collection):
    # Reassert visibility at the final export boundary against imported glTF flags.
    export_meshes = [obj for obj in collection.objects if obj.type == "MESH"]
    for obj in export_meshes:
        obj.hide_viewport = False
        obj.hide_render = False
        obj.hide_set(False)
        obj.select_set(False)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in export_meshes:
        obj.select_set(True)
    if len(export_meshes) < 40:
        raise RuntimeError(f"District export contains only {len(export_meshes)} meshes; expected buildings, lamps, trees, roads and street furniture.")
    bpy.context.view_layer.objects.active = next((o for o in collection.objects if o.type == "MESH"), None)
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        # AUTO preserves alpha-bearing foliage cutouts as PNG.
        export_image_format="AUTO",
        export_image_quality=85,
        export_cameras=False,
        export_lights=False,
        export_yup=True,
    )
    print(f"Exported {path} ({path.stat().st_size:,} bytes)")

def optimise_texture_memory(mobile: bool):
    """Preserve source texture resolution and authored image data.

    Mobile performance must be solved with measured runtime texture compression,
    mipmaps, LODs, streaming and device profiling—not by destructively resizing
    the source textures during district generation.
    """
    total_bytes = 0
    image_count = 0
    for image in bpy.data.images:
        if image.source != "FILE":
            continue
        image_count += 1
        try:
            total_bytes += Path(bpy.path.abspath(image.filepath)).stat().st_size
        except (OSError, ValueError):
            pass
        print(
            f"Preserving authored texture {image.name}: "
            f"{image.size[0]}x{image.size[1]} ({image.file_format})"
        )
    print(
        f"INFO texture policy: preserved {image_count} source images "
        f"({total_bytes:,} source bytes); no destructive resize or re-encode."
    )

def build(variant: str):
    reset()
    mobile = variant == "mobile"
    build_collection = create_collection("GOOD_AND_EVIL_First_Living_District")

    facade_objects = import_gltf(SOURCE / "modular_urban_apartments_facade" / "modular_urban_apartments_facade_2k.gltf")
    grass_objects = import_gltf(SOURCE / "grass_ground" / "grass_ground_2k.gltf")
    lamp_objects = import_gltf(SOURCE / "street_lamp_01" / "street_lamp_01_2k.gltf")
    tree_objects = import_gltf(SOURCE / "island_tree_02" / "island_tree_02_2k.gltf")
    # Source-kit transforms are static after import; evaluate them once rather than
    # forcing a full dependency-graph update for every duplicated facade module.
    bpy.context.view_layer.update()
    asphalt_objects = import_gltf(SOURCE / "asphalt_01" / "asphalt_01_2k.gltf")
    paver_objects = import_gltf(SOURCE / "concrete_pavers_02" / "concrete_pavers_02_2k.gltf")

    optimise_texture_memory(mobile)

    asphalt = find_material("asphalt_01")
    pavers = find_material("concrete_pavers_02")
    grass_ground = find_material("grass_ground")
    plaster = find_material("modular_urban_apartments_facade_plaster")
    lamp = find_object(lamp_objects, "street_lamp_01")
    tree = find_object(tree_objects, "island_tree_02_LOD0")

    templates = facade_objects + lamp_objects + tree_objects
    # Preserve the complete authored tree mesh in both variants; no decimation.

    white = make_material("RoadMarkings", (0.92,0.91,0.84), 0.62)
    yellow = make_material("CenterLinePaint", (0.91,0.67,0.19), 0.55)
    curb_mat = make_material("CurbConcrete", (0.36,0.38,0.39), 0.82)
    grass_mat = make_material("GrassStrip", (0.09,0.16,0.09), 0.92)
    church_trim = make_material("ChurchCrossWhite", (0.94,0.95,0.96), 0.45)

    # A continuous ground field replaces the narrow, isolated street platform.
    # Roads, sidewalks and buildings sit on the same ground datum.
    make_plane("DistrictTerrainBase", (0,0,-0.03), 600.0, 600.0,
               build_collection, grass_ground, 160, 160)

    horizontal_roads = [-48.0, 0.0, 48.0]
    vertical_roads = [-56.0, 56.0]
    road_length = 176.0
    curb_segments = []
    walkable_surfaces = []

    # Three connected east-west streets with PBR sidewalks and raised kerbs.
    for road_index, road_y in enumerate(horizontal_roads):
        make_plane(f"Road_Asphalt_EW_{road_index}", (0,road_y,0.0),
                   road_length, 14.0, build_collection, asphalt, 88, 7)
        for side in (-1.0,1.0):
            sidewalk_center = (0.0,road_y+side*9.0,0.08)
            make_plane(f"Sidewalk_EW_{road_index}_{side}",
                       sidewalk_center, road_length, 3.5,
                       build_collection, pavers, 88, 1.75)
            walkable_surfaces.append({"x":sidewalk_center[0],"y":sidewalk_center[1],
                                      "top_z":0.08,"dimensions":[road_length,3.5,0.10]})
            make_plane(f"GreenVerge_EW_{road_index}_{side}",
                       (0,road_y+side*11.4,0.03), road_length, 1.1,
                       build_collection, grass_mat, 88, 1)
            for curb_index, (start_x, end_x) in enumerate([(-88.0,-63.0),(-49.0,49.0),(63.0,88.0)]):
                curb_length = end_x - start_x
                curb_center = ((start_x + end_x) * 0.5, road_y + side * 7.15, 0.08)
                make_box(f"Curb_EW_{road_index}_{side}_{curb_index}",
                         curb_center, (curb_length,0.24,0.16),
                         build_collection, curb_mat, 0.035)
                curb_segments.append({"x":curb_center[0],"y":curb_center[1],
                                      "dimensions":[curb_length,0.24,0.16]})
        make_box(f"CenterLine_EW_{road_index}", (0,road_y,0.025),
                 (road_length,0.11,0.018), build_collection, yellow, 0.015)
        for x in range(-84,85,12):
            make_box(f"LaneDash_EW_{road_index}_{x}",
                     (x,road_y+4.0,0.028),(4.0,0.09,0.016),
                     build_collection, white, 0.01)
            make_box(f"LaneDash_EW_Opp_{road_index}_{x}",
                     (x,road_y-4.0,0.028),(4.0,0.09,0.016),
                     build_collection, white, 0.01)

    # Two north-south streets are split at junction edges so their asphalt
    # surfaces meet the east-west carriageways without coplanar overlap.
    vertical_segments = [(-69.5,29.0),(-24.0,34.0),(24.0,34.0),(69.5,29.0)]
    for road_index, road_x in enumerate(vertical_roads):
        for segment_index, (segment_y, segment_length) in enumerate(vertical_segments):
            make_plane(f"Road_Asphalt_NS_{road_index}_{segment_index}",
                       (road_x,segment_y,0.0), 14.0, segment_length,
                       build_collection, asphalt, 7, segment_length/2.0)
            for side in (-1.0,1.0):
                sidewalk_center = (road_x+side*9.0,segment_y,0.09)
                make_plane(f"Sidewalk_NS_{road_index}_{segment_index}_{side}",
                           sidewalk_center, 3.5, segment_length,
                           build_collection, pavers, 1.75, segment_length/2.0)
                walkable_surfaces.append({"x":sidewalk_center[0],"y":sidewalk_center[1],
                                          "top_z":0.09,"dimensions":[3.5,segment_length,0.10]})
                make_plane(f"GreenVerge_NS_{road_index}_{segment_index}_{side}",
                           (road_x+side*11.4,segment_y,0.03), 1.1, segment_length,
                           build_collection, grass_mat, 1, segment_length/2.0)
                curb_center = (road_x+side*7.15,segment_y,0.08)
                make_box(f"Curb_NS_{road_index}_{segment_index}_{side}",
                         curb_center, (0.24,segment_length,0.16),
                         build_collection, curb_mat, 0.035)
                curb_segments.append({"x":curb_center[0],"y":curb_center[1],
                                      "dimensions":[0.24,segment_length,0.16]})
            make_box(f"CenterLine_NS_{road_index}_{segment_index}",
                     (road_x,segment_y,0.025),(0.11,segment_length,0.018),
                     build_collection, yellow, 0.015)
            dash_start = int(segment_y-segment_length/2.0+3.0)
            dash_end = int(segment_y+segment_length/2.0-3.0)
            for y in range(dash_start,dash_end+1,12):
                make_box(f"LaneDash_NS_{road_index}_{segment_index}_{y}",
                         (road_x+4.0,y,0.028),(0.09,4.0,0.016),
                         build_collection, white, 0.01)
                make_box(f"LaneDash_NS_Opp_{road_index}_{segment_index}_{y}",
                         (road_x-4.0,y,0.028),(0.09,4.0,0.016),
                         build_collection, white, 0.01)

    # Four correctly positioned zebra crossings at every junction. Each
    # crossing sits on an approach edge, not through the centre of the junction.
    # Bars span the pedestrian path (6.2 m); repeated stripes cover the full
    # 14 m carriageway width with a small margin at each kerb.
    for road_x in vertical_roads:
        for road_y in horizontal_roads:
            for side in (-1.0, 1.0):
                # Cross the east-west carriageway on the west/east approaches.
                crosswalk_x = road_x + side * 10.1
                for stripe in range(-8, 9):
                    make_box(f"Crosswalk_EW_{road_x}_{road_y}_{side}_{stripe}",
                             (crosswalk_x, road_y + stripe * 0.8, 0.038),
                             (6.2, 0.52, 0.02), build_collection, white, 0.018)

                # Cross the north-south carriageway on the south/north approaches.
                crosswalk_y = road_y + side * 10.1
                for stripe in range(-8, 9):
                    make_box(f"Crosswalk_NS_{road_x}_{road_y}_{side}_{stripe}",
                             (road_x + stripe * 0.8, crosswalk_y, 0.038),
                             (0.52, 6.2, 0.02), build_collection, white, 0.018)

    # The first district now has a connected block pattern instead of one
    # isolated road with repeated façades on a platform.
    building_specs = []
    building_collision_segments = []
    prop_colliders = []

    def add_building_collision_segment(cx, cy, rotation, local_x, local_y, width, depth, height, center_height):
        wx, wy, _ = local_to_world(cx, cy, local_x, local_y, 0.0, rotation)
        building_collision_segments.append({
            "x": round(float(wx), 3), "y": round(float(wy), 3),
            "rotation": round(float(rotation), 5),
            "dimensions": [round(float(width), 3), round(float(depth), 3), round(float(height), 3)],
            "center_height": round(float(center_height), 3),
        })

    def place_residence(cx, cy, rotation, variation, name):
        build_building(facade_objects, build_collection, cx, cy, rotation,
                       variation=variation, name=name, shopfronts=True)
        building_specs.append({"x": cx, "y": cy, "rotation": rotation, "variation": variation})
        # Segmented shell collision preserves door openings instead of sealing
        # the entire facade with one oversized solid box.
        wall_t = 0.22
        wall_h = 6.8
        add_building_collision_segment(cx, cy, rotation, 0.0, -4.5, 9.0, wall_t, wall_h, wall_h * 0.5)
        for local_x in (-4.5, 4.5):
            add_building_collision_segment(cx, cy, rotation, local_x, 0.0, wall_t, 9.0, wall_h, wall_h * 0.5)
        for index, local_x in enumerate((-3.0, 0.0, 3.0)):
            has_door = VARIATIONS[variation % len(VARIATIONS)]["ground"][index][1] is not None
            if not has_door:
                add_building_collision_segment(cx, cy, rotation, local_x, 4.5, 3.0, wall_t, wall_h, wall_h * 0.5)
                continue
            # Door inserts include centred and offset variants. The source kit
            # does not expose a stable per-instance door offset in the manifest,
            # so keep the entire 3 m facade bay clear rather than guessing and
            # placing invisible collision across an offset entrance.
            gap = 3.0
            side_width = (3.0 - gap) * 0.5
            if side_width > 0.01:
                for side in (-1.0, 1.0):
                    add_building_collision_segment(cx, cy, rotation, local_x + side * (gap * 0.5 + side_width * 0.5), 4.5, side_width, wall_t, wall_h, wall_h * 0.5)
            lintel_h = wall_h - 2.25
            add_building_collision_segment(cx, cy, rotation, local_x, 4.5, gap, wall_t, lintel_h, 2.25 + lintel_h * 0.5)

    # Desktop and mobile retain identical authored city composition.
    row_x = [-36.0,-24.0,-12.0,0.0,12.0,24.0,36.0]
    inner_positive_x = [-36.0,-24.0,-12.0,0.0,12.0,24.0]

    # Paved frontage walks connect the sidewalk/verge to the building entrances.
    for side in (-1.0,1.0):
        front_walks = [
            (f"FrontWalk_Central_{side}", (0.0,side*12.75,0.09), road_length, 1.6),
            (f"FrontWalk_Inner_{side}", (0.0,side*35.3,0.09), road_length, 1.6),
            (f"FrontWalk_Outer_{side}", (0.0,side*60.7,0.09), road_length, 1.6),
            (f"FrontWalk_CrossStreet_{side}", (side*69.725,0.0,0.09), 3.55, road_length),
        ]
        for walk_name, walk_center, walk_length, walk_width in front_walks:
            make_plane(walk_name, walk_center, walk_length, walk_width,
                       build_collection, pavers, walk_length/2.0, walk_width/2.0)
            walkable_surfaces.append({"x":walk_center[0],"y":walk_center[1],
                                      "top_z":0.09,"dimensions":[walk_length,walk_width,0.10]})

    # Original central street frontage.
    for side_index, (y, rotation) in enumerate([(-18.0,0.0),(18.0,math.pi)]):
        for index, x in enumerate(row_x):
            place_residence(x,y,rotation,(index+side_index)%4,
                            f"CentralStreet_{side_index}_{index}")

    # Inner and outer frontages around the two parallel streets.
    for index, x in enumerate(inner_positive_x):
        place_residence(x,30.0,0.0,(index+1)%4,f"NorthInner_{index}")
    for index, x in enumerate(row_x):
        place_residence(x,-30.0,math.pi,(index+2)%4,f"SouthInner_{index}")
        place_residence(x,66.0,math.pi,(index+3)%4,f"NorthOuter_{index}")
        place_residence(x,-66.0,0.0,index%4,f"SouthOuter_{index}")

    # Complete corner buildings turn the two cross streets into real blocks.
    for side_index, (x, rotation) in enumerate([(-76.0,-math.pi/2),(76.0,math.pi/2)]):
        for index, y in enumerate([-72.0,-24.0,24.0,72.0]):
            place_residence(x,y,rotation,(index+side_index+1)%4,
                            f"CrossStreet_{side_index}_{index}")

    # The church remains a recognisable destination inside the northern block.
    build_church(facade_objects, build_collection, 47.0, 26.0)
    # Church nave uses the same two-floor modular shell, rotated to face south.
    # Keep its three authored ground-floor door inserts physically accessible.
    church_rotation = math.pi
    wall_t = 0.22
    wall_h = 6.8
    add_building_collision_segment(47.0, 26.0, church_rotation, 0.0, -4.5, 9.0, wall_t, wall_h, wall_h * 0.5)
    for local_x in (-4.5, 4.5):
        add_building_collision_segment(47.0, 26.0, church_rotation, local_x, 0.0, wall_t, 9.0, wall_h, wall_h * 0.5)
    for local_x in (-3.0, 0.0, 3.0):
        # Preserve a full facade-bay opening for each authored church door.
        # This prevents small source-kit door offsets from being blocked.
        gap = 3.0
        lintel_h = wall_h - 2.25
        add_building_collision_segment(47.0, 26.0, church_rotation, local_x, 4.5, gap, wall_t, lintel_h, 2.25 + lintel_h * 0.5)
    building_specs.append({"x": 47.0, "y": 26.0, "rotation": 0.0, "variation": -1})
    make_plane("ChurchPlaza", (47.0,19.5,0.09), 18.0, 6.0,
               build_collection, pavers, 9, 3)
    walkable_surfaces.append({"x":47.0,"y":19.5,"top_z":0.09,"dimensions":[18.0,6.0,0.10]})

    # Repeated street lamps follow the actual grid, not just one frontage.
    lamp_positions = []
    for y in horizontal_roads:
        for x in (-78.0,-24.0,24.0,78.0):
            lamp_positions.extend([(x,y-9.5,-math.pi/2),(x,y+9.5,math.pi/2)])
    for x in vertical_roads:
        for y in (-72.0,0.0,72.0):
            lamp_positions.extend([(x-9.5,y,0.0),(x+9.5,y,math.pi)])
    for index, (x,y,rotation) in enumerate(lamp_positions):
        duplicate_module(lamp, f"StreetLamp_{index}", (x,y,0.0),
                         build_collection, rotation_z=rotation)

    # Trees and pocket greenery break up the repeated hard surfaces.
    tree_positions = []
    for y in (-60.0,-12.0,12.0,60.0):
        for x in (-70.0,-20.0,20.0,70.0):
            tree_positions.append((x,y))
    for index, (x,y) in enumerate(tree_positions):
        scale = 0.98 * (0.92 + (index % 4) * 0.055)
        rotation = math.radians((index * 53) % 360)
        duplicate_module(tree, f"StreetTree_{index}", (x,y,0.0),
                         build_collection, rotation_z=rotation, scale=scale)

    bench_wood = make_material("StreetBenchWood", (0.34,0.20,0.11), 0.78)
    bench_metal = make_material("StreetBenchMetal", (0.10,0.13,0.15), 0.58, 0.48)
    bin_metal = make_material("StreetBinMetal", (0.16,0.19,0.21), 0.62, 0.38)

    def add_bench(index, x, y, rotation):
        seat_center = local_to_world(x,y,0.0,0.0,0.48,rotation)
        seat = make_box(f"StreetBench_{index}_Seat", seat_center,
                        (1.65,0.48,0.12), build_collection, bench_wood, 0.035)
        seat.rotation_euler.z = rotation
        back_center = local_to_world(x,y,0.0,-0.19,0.91,rotation)
        back = make_box(f"StreetBench_{index}_Back", back_center,
                        (1.65,0.10,0.72), build_collection, bench_wood, 0.035)
        back.rotation_euler.z = rotation
        for leg_index, dx in enumerate((-0.64,0.64)):
            leg_center = local_to_world(x,y,dx,0.0,0.24,rotation)
            leg = make_box(f"StreetBench_{index}_Leg_{leg_index}", leg_center,
                           (0.12,0.42,0.48), build_collection, bench_metal, 0.025)
            leg.rotation_euler.z = rotation
        if abs(math.sin(rotation)) > 0.5:
            dimensions = [0.65,1.8,1.3]
        else:
            dimensions = [1.8,0.65,1.3]
        prop_colliders.append({"x":x,"y":y,"dimensions":dimensions})

    def add_trash_bin(index, x, y):
        make_box(f"StreetBin_{index}_Body", (x,y,0.45),
                 (0.44,0.44,0.90), build_collection, bin_metal, 0.045)
        make_box(f"StreetBin_{index}_Lid", (x,y,0.93),
                 (0.50,0.50,0.08), build_collection, bench_metal, 0.025)
        prop_colliders.append({"x":x,"y":y,"dimensions":[0.52,0.52,1.0]})

    prop_index = 0
    for road_y in horizontal_roads:
        for side in (-1.0,1.0):
            for x in (-42.0,42.0):
                add_bench(prop_index, x, road_y + side*9.0, math.pi if side > 0 else 0.0)
                prop_index += 1
            add_trash_bin(prop_index, -12.0, road_y + side*9.0)
            prop_index += 1
            add_trash_bin(prop_index, 12.0, road_y + side*9.0)
            prop_index += 1
    for road_x in vertical_roads:
        for side in (-1.0,1.0):
            for y in (-36.0,36.0):
                add_bench(prop_index, road_x + side*9.0, y,
                          -math.pi/2 if side < 0 else math.pi/2)
                prop_index += 1
            add_trash_bin(prop_index, road_x + side*9.0, -12.0)
            prop_index += 1
            add_trash_bin(prop_index, road_x + side*9.0, 12.0)
            prop_index += 1

    # A restrained skyline gives the district a believable city beyond its
    # playable blocks; its distant geometry is intentionally low-detail.
    skyline_concrete = make_material("DistantTowerConcrete",(0.20,0.24,0.29),0.78,0.08)
    skyline_glass = make_material("DistantTowerGlass",(0.035,0.075,0.11),0.22,0.28)
    skyline_specs = []
    skyline_rng = random.Random(20261207)
    # A restrained two-ring skyline supplies believable city depth without
    # excessive background geometry or mobile draw-call cost.
    for ring_count, radius_range, height_range in [
        (8, (132.0, 158.0), (16.0, 30.0)),
        (12, (168.0, 232.0), (28.0, 68.0)),
    ]:
        for index in range(ring_count):
            angle = (2.0 * math.pi * index / ring_count) + skyline_rng.uniform(-0.055, 0.055)
            radius = skyline_rng.uniform(*radius_range)
            x = round(math.cos(angle) * radius, 2)
            y = round(math.sin(angle) * radius, 2)
            height = round(skyline_rng.uniform(*height_range), 2)
            width = round(skyline_rng.uniform(12.0, 22.0), 2)
            depth = round(skyline_rng.uniform(12.0, 22.0), 2)
            skyline_specs.append((x, y, height, width, depth))

    skyline_concrete = [
        make_material("DistantTowerConcrete_0", (0.20,0.24,0.29), 0.78, 0.08),
        make_material("DistantTowerConcrete_1", (0.31,0.31,0.30), 0.82, 0.03),
        make_material("DistantTowerConcrete_2", (0.38,0.34,0.29), 0.8, 0.02),
    ]
    skyline_glass = make_material("DistantTowerGlass", (0.035,0.075,0.11), 0.22, 0.28)
    for tower_index,(x,y,height,width,depth) in enumerate(skyline_specs):
        concrete = skyline_concrete[tower_index % len(skyline_concrete)]
        make_box(f"SkylineTower_{tower_index}",(x,y,height/2.0),
                 (width,depth,height),build_collection,concrete,0.08)
        panel_height = max(8.0, height - 5.0)
        panel_center_z = 2.5 + panel_height * 0.5
        for side in (-1.0,1.0):
            make_box(f"SkylineGlassFront_{tower_index}_{side}",
                     (x,y+side*(depth/2.0+0.035),panel_center_z),
                     (width*0.78,0.07,panel_height),build_collection,skyline_glass,0.0)
            make_box(f"SkylineGlassSide_{tower_index}_{side}",
                     (x+side*(width/2.0+0.035),y,panel_center_z),
                     (0.07,depth*0.78,panel_height),build_collection,skyline_glass,0.0)
        make_box(f"SkylineRoofCap_{tower_index}",(x,y,height+0.18),
                 (width+0.35,depth+0.35,0.36),build_collection,curb_mat,0.035)

    # Church approach planters and a clear plaza edge.
    for side in (-1.0,1.0):
        make_box(f"ChurchPlanter_{side}", (47.0 + side*7.0, 26.0, 0.32),
                 (0.65,12.0,0.64), build_collection, curb_mat, 0.08)
        prop_colliders.append({"x":47.0 + side*7.0,"y":26.0,"dimensions":[0.65,12.0,0.64]})

    # Retain the sunset HDRI for the Godot WorldEnvironment and for this preview.
    # Keep all imported source-kit display objects hidden; only their duplicated,
    # assembled pieces are visible in the rendered district.
    source_objects = templates + asphalt_objects + paver_objects + grass_objects
    for obj in source_objects:
        if obj.name in bpy.data.objects:
            obj.hide_render = True
            obj.hide_viewport = True

    batch_static_geometry(build_collection)
    configure_world(SOURCE / "sunset_jhbcentral" / "sunset_jhbcentral_2k.hdr")
    render_preview(OUT / f"district_preview_{variant}.png")

    # Fail before export if authored PBR materials were lost during assembly.
    used_materials = {slot.material.name.lower() for obj in build_collection.objects
                      if obj.type == "MESH" for slot in obj.material_slots if slot.material is not None}
    for required in ("modular_urban_apartments_facade", "island_tree_02", "street_lamp_01"):
        if not any(required in name for name in used_materials):
            raise RuntimeError("Authored source material was lost before GLB export: " + required)
    print("PASS authored PBR material inventory: " + str(len(used_materials)) + " materials")

    export_glb(OUT / ("district_mobile.glb" if mobile else "district.glb"), build_collection)
    manifest = {
        "variant": variant,
        "pipeline_version": DISTRICT_PIPELINE_VERSION,
        "texture_policy": "preserve_source_resolution_and_format",
        "buildings": len(building_specs),
        "building_positions": [
            {"x": round(float(position["x"]), 3), "y": round(float(position["y"]), 3)}
            for position in building_specs
        ],
        "building_collision_segments": building_collision_segments,
        "building_footprint_meters": [9.6, 9.6],
        "building_collision_height_meters": 6.8,
        "curb_segments": curb_segments,
        "walkable_surfaces": walkable_surfaces,
        "prop_colliders": prop_colliders,
        "street_lamp_positions": [
            {"x": round(float(x),3), "y": round(float(y),3)}
            for x,y,_rotation in lamp_positions
        ],
        "tree_positions": [
            {"x": round(float(x),3), "y": round(float(y),3)}
            for x,y in tree_positions
        ],
        "horizontal_roads": 3,
        "vertical_roads": 2,
        "intersections": 6,
        "continuous_ground_meters": 600,
        "street_lamps": len(lamp_positions),
        "trees": len(tree_positions),
        "church_landmark": True,
        "source_assets": [
            "modular_urban_apartments_facade",
            "street_lamp_01",
            "island_tree_02",
            "asphalt_01",
            "concrete_pavers_02",
            "grass_ground",
            "sunset_jhbcentral",
        ],
    }
    (OUT / f"district_manifest_{variant}.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")

if __name__ == "__main__":
    build(VARIANT)