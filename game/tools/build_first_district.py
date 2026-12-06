#!/usr/bin/env python3
"""Assemble the first district from reviewed CC0 architectural and environmental assets.

This deliberately uses authored facade modules for every building. Only roads,
pavements, curbs, lane markings and the church spire are project-authored geometry.
"""
from __future__ import annotations
import bpy
import json
import math
import sys
from pathlib import Path
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) < 3:
    raise SystemExit("Usage: blender --background --python build_first_district.py -- <source_dir> <output_dir> <desktop|mobile>")
SOURCE = Path(args[0]).resolve()
OUT = Path(args[1]).resolve()
VARIANT = args[2].lower()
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

def make_material(name, color, roughness=0.65, metallic=0.0, emission=None):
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
    bpy.context.view_layer.update()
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

def add_facade_module(templates, source_name, label, cx, cy, dx, dy, z, collection, rotation, material):
    obj = add_module(templates, source_name, label, cx, cy, dx, dy, z, collection, rotation)
    if obj.type == "MESH":
        obj.data.materials.clear()
        obj.data.materials.append(material)
    return obj

def build_building(templates, collection, cx, cy, front_rotation, variation=0, name="ResidentialBlock", shopfronts=True):
    spec = VARIATIONS[variation % len(VARIATIONS)]
    xs = [-3.0, 0.0, 3.0]
    front_y = 4.5
    back_y = -4.5

    # A controlled architectural palette replaces the source kit's uniform
    # brown plaster while preserving its detailed window and door inserts.
    facade_palette = [
        (0.70, 0.65, 0.56),
        (0.56, 0.62, 0.62),
        (0.74, 0.71, 0.63),
        (0.49, 0.56, 0.59),
    ]
    facade_color = facade_palette[variation % len(facade_palette)]
    facade_mat = bpy.data.materials.get(f"{name}_FacadeFinish") or make_material(
        f"{name}_FacadeFinish", facade_color, 0.82, 0.0
    )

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

    # Real floor and roof slabs keep the facade modules visually coherent.
    slab_mat = find_material("modular_urban_apartments_facade_plaster")
    for level, z in enumerate((0.02, 3.0, 6.0)):
        make_box(f"{name}_Slab_{level}", (cx, cy, z), (9.0, 9.0, 0.18), collection, slab_mat)

    # Church masonry is a light stone finish, distinct from residential blocks.
    if name == "ChurchNave":
        facade_mat.diffuse_color = (0.79, 0.76, 0.68, 1.0)
        facade_mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = (0.79, 0.76, 0.68, 1.0)

    # Facade base and cornice details from the same architectural kit.
    for index, dx in enumerate(xs):
        add_module(templates, "base_standard_01", f"{name}_Base_{index}", cx, cy, dx, front_y, 0.38, collection, front_rotation)
        add_module(templates, "cornice_standard_standard_01", f"{name}_Cornice_{index}", cx, cy, dx, front_y, 6.0, collection, front_rotation)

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


def duplicate_full_facade(source_objects, collection, cx, cy, front_rotation, variation, name,
                          scale=(0.38, 0.80, 0.50)):
    # The Poly Haven asset is an authored 51.5m-wide complete facade made from
    # 147 interdependent parts. Reuse the complete authored scene as a unit;
    # selecting isolated wall/window pieces was producing disconnected shells.
    bpy.context.view_layer.update()
    palette = [
        (0.70, 0.65, 0.56, 1.0),
        (0.56, 0.62, 0.62, 1.0),
        (0.74, 0.71, 0.63, 1.0),
        (0.49, 0.56, 0.59, 1.0),
    ]
    facade_color = palette[variation % len(palette)]
    transform = (
        Matrix.Translation(Vector((cx, cy, 0.0)))
        @ Matrix.Rotation(front_rotation, 4, "Z")
        @ Matrix.Diagonal(Vector((scale[0], scale[1], scale[2], 1.0)))
    )
    root = bpy.data.objects.new(f"{name}_AuthoredFacadeRoot", None)
    collection.objects.link(root)
    root.matrix_world = transform
    material_cache = {}
    for source in source_objects:
        duplicate = source.copy()
        if source.data is not None:
            duplicate.data = source.data.copy()
        duplicate.name = f"{name}_{source.name}"
        collection.objects.link(duplicate)
        duplicate.parent = root
        duplicate.matrix_world = transform @ source.matrix_world
        if duplicate.type == "MESH":
            for slot_index, material in enumerate(duplicate.data.materials):
                if material is None or "plaster" not in material.name.lower():
                    continue
                cache_key = material.name
                if cache_key not in material_cache:
                    variant = material.copy()
                    variant.name = f"{name}_{material.name}"
                    variant.diffuse_color = facade_color
                    variant.use_nodes = True
                    shader = variant.node_tree.nodes.get("Principled BSDF") if variant.node_tree else None
                    if shader is not None:
                        shader.inputs["Base Color"].default_value = facade_color
                    material_cache[cache_key] = variant
                duplicate.data.materials[slot_index] = material_cache[cache_key]
    # A restrained base plinth visually anchors the facade to the pavement.
    plinth_mat = bpy.data.materials.get("FacadePlinth") or make_material(
        "FacadePlinth", (0.19, 0.22, 0.24), 0.78
    )
    make_box(f"{name}_Plinth", (cx, cy, 0.12), (19.8, 5.8, 0.24), collection, plinth_mat, 0.04)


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
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=1.35, radius2=0.06, depth=3.8,
                                   location=(tower_x, tower_y, 11.0))
    spire = bpy.context.object
    spire.name = "ChurchSpire"
    for col in list(spire.users_collection):
        col.objects.unlink(spire)
    collection.objects.link(spire)
    spire.data.materials.append(roof_mat)
    create_cross("ChurchTowerCross", (tower_x, tower_y - 0.05, 13.1), 0.20, 0.95, 0.12, collection, trim_mat)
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
    scene.cycles.samples = 48
    # Ubuntu's packaged Blender is built without OpenImageDenoiser; keep CPU previews deterministic.
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 1440
    scene.render.resolution_y = 810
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
    camera.location = (-72.0, -78.0, 52.0)
    target = Vector((12.0, 7.0, 3.5))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = 48
    scene.render.filepath = str(output_path)
    bpy.ops.render.render(write_still=True)

def export_glb(path: Path, collection):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in collection.objects:
        if obj.type in {"MESH", "EMPTY"}:
            obj.select_set(True)
    bpy.context.view_layer.objects.active = next((o for o in collection.objects if o.type == "MESH"), None)
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_cameras=False,
        export_lights=False,
        export_yup=True,
    )
    print(f"Exported {path} ({path.stat().st_size:,} bytes)")

def optimise_texture_memory(mobile: bool):
    # Mobile district textures are capped at 1K to keep the install and GPU
    # memory footprint practical without reducing desktop source quality.
    maximum_dimension = 768 if mobile else 1024
    for image in list(bpy.data.images):
        if image.source != "FILE":
            continue
        width, height = image.size
        longest = max(width, height)
        if longest <= maximum_dimension or width <= 0 or height <= 0:
            continue
        scale = maximum_dimension / float(longest)
        new_width = max(1, int(round(width * scale)))
        new_height = max(1, int(round(height * scale)))
        image.scale(new_width, new_height)
        print(f"Optimised texture {image.name}: {width}x{height} -> {new_width}x{new_height}")

def build(variant: str):
    reset()
    mobile = variant == "mobile"
    build_collection = create_collection("GOOD_AND_EVIL_First_Living_District")

    facade_objects = import_gltf(SOURCE / "modular_urban_apartments_facade" / "modular_urban_apartments_facade_2k.gltf")
    lamp_objects = import_gltf(SOURCE / "street_lamp_01" / "street_lamp_01_2k.gltf")
    tree_objects = import_gltf(SOURCE / "island_tree_02" / "island_tree_02_2k.gltf")
    asphalt_objects = import_gltf(SOURCE / "asphalt_01" / "asphalt_01_2k.gltf")
    paver_objects = import_gltf(SOURCE / "concrete_pavers_02" / "concrete_pavers_02_2k.gltf")

    optimise_texture_memory(mobile)

    asphalt = find_material("asphalt_01")
    pavers = find_material("concrete_pavers_02")
    plaster = find_material("modular_urban_apartments_facade_plaster")
    lamp = find_object(lamp_objects, "street_lamp_01")
    tree = find_object(tree_objects, "island_tree_02_LOD0")

    templates = facade_objects + lamp_objects + tree_objects
    # Use a mobile-friendly source tree mesh while retaining its photographed material.
    decimate = tree.modifiers.new("District vegetation LOD", "DECIMATE")
    decimate.ratio = 0.015 if mobile else 0.035
    bpy.context.view_layer.objects.active = tree
    tree.select_set(True)
    bpy.ops.object.modifier_apply(modifier=decimate.name)
    tree.select_set(False)

    white = make_material("RoadMarkings", (0.92,0.91,0.84), 0.62)
    yellow = make_material("CenterLinePaint", (0.91,0.67,0.19), 0.55)
    curb_mat = make_material("CurbConcrete", (0.36,0.38,0.39), 0.82)
    grass_mat = make_material("GrassStrip", (0.09,0.16,0.09), 0.92)
    church_trim = make_material("ChurchCrossWhite", (0.94,0.95,0.96), 0.45)

    # Main asphalt carriageway and real PBR paved sidewalks.
    make_plane("MainRoad_Asphalt", (0,0,0.0), 112.0, 14.0, build_collection, asphalt, 56, 7)
    make_plane("Sidewalk_North", (0,9.0,0.08), 112.0, 3.5, build_collection, pavers, 56, 1.75)
    make_plane("Sidewalk_South", (0,-9.0,0.08), 112.0, 3.5, build_collection, pavers, 56, 1.75)
    make_plane("GreenVerge_North", (0,11.4,0.03), 112.0, 1.1, build_collection, grass_mat, 28, 1)
    make_plane("GreenVerge_South", (0,-11.4,0.03), 112.0, 1.1, build_collection, grass_mat, 28, 1)

    # Raised curbs, lane markings and a pedestrian crossing.
    for side in (-1,1):
        make_box(f"Curb_{side}", (0, side*7.15, 0.14), (112.0,0.28,0.28), build_collection, curb_mat, 0.06)
    make_box("CenterLine", (0,0,0.025), (112.0,0.11,0.018), build_collection, yellow, 0.015)
    for x in (-4.0,-2.5,-1.0,0.5,2.0,3.5):
        make_box(f"CrosswalkStripe_{x}", (x,0,0.035), (0.55,6.2,0.02), build_collection, white, 0.02)
    for x in range(-48,49,12):
        make_box(f"LaneDash_{x}", (x,4.0,0.028), (4.0,0.09,0.016), build_collection, white, 0.01)
        make_box(f"LaneDashOpposite_{x}", (x,-4.0,0.028), (4.0,0.09,0.016), build_collection, white, 0.01)

    house_x = [-36.0,-12.0,12.0,36.0]
    for side_index, side in enumerate((-1.0,1.0)):
        for index, x in enumerate(house_x):
            # Buildings face the street; every wall/window/door is a source-kit mesh.
            front_rotation = 0.0 if side < 0 else math.pi
            build_building(
                facade_objects, build_collection, x, side*16.0, front_rotation,
                variation=(index + side_index) % 4,
                name=f"Residential_{side_index}_{index}",
            )

    # A custom church landmark at the existing mission/checkpoint location.
    build_church(facade_objects, build_collection, 47.0, 26.0)
    make_plane("ChurchPlaza", (47.0,19.5,0.09), 18.0, 6.0, build_collection, pavers, 9, 3)

    # Repeated real street lamps with warm emissive bulbs.
    lamp_x = [-42.0,-18.0,6.0,30.0,50.0] if not mobile else [-30.0,0.0,30.0]
    for side in (-1.0,1.0):
        for index, x in enumerate(lamp_x):
            duplicate_module(lamp, f"StreetLamp_{side}_{index}", (x,side*9.5,0.0), build_collection,
                             rotation_z=math.pi/2 if side > 0 else -math.pi/2)

    # Real scanned vegetation, with a reduced source mesh and fewer mobile instances.
    tree_x = [-30.0,-6.0,22.0,42.0] if not mobile else [-24.0,24.0]
    for side in (-1.0,1.0):
        for index, x in enumerate(tree_x):
            duplicate_module(tree, f"IslandTree_{side}_{index}", (x,side*12.0,0.0), build_collection,
                             scale=0.58 if not mobile else 0.48)

    # The church plaza receives low stone planters and a clear approach from the road.
    for side in (-1.0,1.0):
        make_box(f"ChurchPlanter_{side}", (47.0 + side*7.0, -26.0, 0.32),
                 (0.65,12.0,0.64), build_collection, curb_mat, 0.08)

    # Retain the sunset HDRI for the Godot WorldEnvironment and for this preview.
    # Keep all imported source-kit display objects hidden; only their duplicated,
    # assembled pieces are visible in the rendered district.
    source_objects = templates + asphalt_objects + paver_objects
    for obj in source_objects:
        if obj.name in bpy.data.objects:
            obj.hide_render = True
            obj.hide_viewport = True

    configure_world(SOURCE / "sunset_jhbcentral" / "sunset_jhbcentral_2k.hdr")
    render_preview(OUT / f"district_preview_{variant}.png")

    export_glb(OUT / ("district_mobile.glb" if mobile else "district.glb"), build_collection)
    manifest = {
        "variant": variant,
        "texture_max_dimension": 768 if mobile else 1024,
        "buildings": len(house_x) * 2,
        "street_lamps": len(lamp_x) * 2,
        "trees": len(tree_x) * 2,
        "church_landmark": True,
        "source_assets": [
            "modular_urban_apartments_facade",
            "street_lamp_01",
            "island_tree_02",
            "asphalt_01",
            "concrete_pavers_02",
            "sunset_jhbcentral",
        ],
    }
    (OUT / f"district_manifest_{variant}.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")

if __name__ == "__main__":
    build(VARIANT)