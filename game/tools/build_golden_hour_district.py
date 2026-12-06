import bpy
import math
import os
import sys
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
def arg_value(flag, default):
    return argv[argv.index(flag) + 1] if flag in argv and argv.index(flag) + 1 < len(argv) else default

OUTPUT = arg_value("--output", "/tmp/district.glb")
PREVIEW = arg_value("--preview", "/tmp/district-preview.png")
MOBILE = "--mobile" in argv

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
try:
    scene.render.engine = "BLENDER_EEVEE_NEXT"
except Exception:
    scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x = 1280
scene.render.resolution_y = 720
scene.render.resolution_percentage = 55
scene.render.image_settings.file_format = "PNG"
scene.render.film_transparent = False
scene.view_settings.view_transform = "AgX"

def material(name, color, roughness=0.7, metallic=0.0, noise_scale=None, bump_strength=0.12):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if noise_scale:
        noise = nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = noise_scale
        noise.inputs["Detail"].default_value = 4.0
        noise.inputs["Roughness"].default_value = 0.72
        bump = nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = bump_strength
        bump.inputs["Distance"].default_value = 0.08
        links.new(noise.outputs["Fac"], bump.inputs["Height"])
        links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat

asphalt = material("Road | fine wet asphalt", (0.075, 0.088, 0.105), 0.32, 0.04, 145, 0.19)
concrete = material("Sidewalk | warm concrete", (0.39, 0.37, 0.33), 0.82, 0.0, 72, 0.1)
kerb = material("Kerb | pale stone", (0.59, 0.56, 0.49), 0.78, 0.0, 48, 0.08)
plaster = material("House | warm ivory plaster", (0.73, 0.64, 0.51), 0.86, 0.0, 38, 0.08)
plaster_light = material("House | sunlit cream", (0.84, 0.76, 0.63), 0.84, 0.0, 42, 0.07)
plaster_sand = material("House | muted sand", (0.58, 0.43, 0.32), 0.85, 0.0, 38, 0.08)
terracotta = material("Roof | terracotta tile", (0.35, 0.12, 0.075), 0.82, 0.0, 55, 0.1)
roof_dark = material("Roof | charcoal slate", (0.105, 0.13, 0.15), 0.78, 0.0, 66, 0.08)
glass = material("Windows | smoked blue glass", (0.045, 0.105, 0.15), 0.19, 0.48)
frame = material("Windows | dark bronze frames", (0.075, 0.082, 0.084), 0.36, 0.68)
door_mat = material("Doors | stained timber", (0.19, 0.095, 0.045), 0.55, 0.0, 90, 0.08)
metal = material("Street furniture | graphite metal", (0.055, 0.067, 0.074), 0.36, 0.72)
white = material("Road markings | warm white", (0.88, 0.85, 0.76), 0.55)
gold = material("House details | aged brass", (0.55, 0.34, 0.12), 0.32, 0.7)
foliage = material("Vegetation | deep green", (0.075, 0.19, 0.105), 0.88, 0.0, 24, 0.13)
foliage_light = material("Vegetation | sunlit green", (0.19, 0.31, 0.12), 0.9, 0.0, 19, 0.1)
trunk_mat = material("Palm | textured trunk", (0.25, 0.15, 0.085), 0.92, 0.0, 28, 0.18)
car_paint = material("Vehicles | deep midnight blue", (0.025, 0.065, 0.105), 0.24, 0.68)
car_paint_warm = material("Vehicles | champagne bronze", (0.42, 0.24, 0.105), 0.25, 0.72)
rubber = material("Vehicles | tyre rubber", (0.018, 0.021, 0.024), 0.9)
headlamp = material("Vehicles | warm headlamp glass", (0.94, 0.78, 0.48), 0.2, 0.12)
puddle_mat = material("Road | shallow reflective water", (0.12, 0.16, 0.19), 0.08, 0.25)
skyline_mat = material("Distance | blue-grey city", (0.19, 0.24, 0.29), 0.9)
church_mat = material("Landmark | ivory stone", (0.79, 0.73, 0.61), 0.82, 0.0, 30, 0.06)

def cube(name, location, dimensions, mat, bevel=0.0, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if mat:
        obj.data.materials.append(mat)
    if bevel > 0:
        mod = obj.modifiers.new("Soft architectural edges", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        mod.profile = 0.5

    return obj

def sphere(name, location, scale, mat, segments=16, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    return obj

def cylinder(name, a, b, radius, mat, vertices=12, radius_top=None):
    a, b = Vector(a), Vector(b)
    direction = b - a
    midpoint = (a + b) * 0.5
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius if radius_top is None else radius_top,
                                    depth=direction.length, location=midpoint)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = direction.to_track_quat("Z", "Y")
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    return obj

def mesh_object(name, vertices, faces, mat):
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj

def local_point(cx, cy, angle, x, y, z):
    c, s = math.cos(angle), math.sin(angle)
    return (cx + x*c - y*s, cy + x*s + y*c, z)

def local_cube(name, cx, cy, angle, x, y, z, sx, sy, sz, mat, bevel=0.0):
    return cube(name, local_point(cx, cy, angle, x, y, z), (sx, sy, sz), mat, bevel, (0, 0, angle))

def local_beam(name, cx, cy, angle, p1, p2, radius, mat):
    return cylinder(name, local_point(cx, cy, angle, *p1), local_point(cx, cy, angle, *p2), radius, mat)

def window_front(cx, cy, angle, x, z, width=1.65, height=1.55):
    local_cube("Window reveal", cx, cy, angle, x, -4.27, z, width+0.28, 0.22, height+0.28, frame, 0.045)
    local_cube("Smoked glass", cx, cy, angle, x, -4.405, z, width, 0.035, height, glass, 0.015)
    local_cube("Window mullion vertical", cx, cy, angle, x, -4.43, z, 0.045, 0.045, height, frame, 0.01)
    local_cube("Window mullion horizontal", cx, cy, angle, x, -4.43, z, width, 0.045, 0.045, frame, 0.01)
    local_cube("Window sill", cx, cy, angle, x, -4.48, z-height/2-0.12, width+0.34, 0.32, 0.12, kerb, 0.025)
    local_cube("Window lintel", cx, cy, angle, x, -4.43, z+height/2+0.13, width+0.34, 0.28, 0.13, plaster_light, 0.025)

def add_house(cx, side, index):
    cy = side * 18.0
    angle = 0.0 if side > 0 else math.pi
    wall_mat = [plaster, plaster_light, plaster_sand][index % 3]
    roof_mat = terracotta if index % 2 == 0 else roof_dark
    local_cube("Residence | main rendered facade", cx, cy, angle, 0, 0, 2.75, 10.2, 8.4, 5.5, wall_mat, 0.11)
    local_cube("Residence | lower stone plinth", cx, cy, angle, 0, -0.03, 0.48, 10.35, 8.55, 0.72, kerb, 0.055)
    local_cube("Residence | upper cornice", cx, cy, angle, 0, -0.02, 5.22, 10.45, 8.65, 0.24, plaster_light, 0.04)
    local_cube("Residence | front entry surround", cx, cy, angle, 0, -4.30, 1.38, 1.75, 0.26, 2.76, plaster_light, 0.055)
    local_cube("Residence | timber entry door", cx, cy, angle, 0, -4.47, 1.34, 1.34, 0.11, 2.36, door_mat, 0.035)
    local_cube("Residence | door inset panel", cx, cy, angle, 0, -4.54, 1.56, 0.84, 0.035, 1.15, door_mat, 0.02)
    local_cube("Residence | brass door handle", cx, cy, angle, 0.48, -4.59, 1.28, 0.06, 0.045, 0.19, gold, 0.02)
    local_cube("Residence | porch step", cx, cy, angle, 0, -4.82, 0.16, 2.2, 0.95, 0.25, kerb, 0.06)
    local_cube("Residence | porch canopy", cx, cy, angle, 0, -4.55, 2.95, 2.5, 1.2, 0.18, roof_mat, 0.045)
    local_cube("Residence | porch canopy support left", cx, cy, angle, -1.05, -4.72, 1.85, 0.12, 0.12, 2.0, frame, 0.025)
    local_cube("Residence | porch canopy support right", cx, cy, angle, 1.05, -4.72, 1.85, 0.12, 0.12, 2.0, frame, 0.025)

    window_front(cx, cy, angle, -2.65, 2.75)
    window_front(cx, cy, angle, 2.65, 2.75)
    if not MOBILE:
        window_front(cx, cy, angle, -2.65, 4.45, 1.42, 1.0)
        window_front(cx, cy, angle, 2.65, 4.45, 1.42, 1.0)

    # A pitched roof with a raised ridge, deep eaves and visible tile seams.
    roof_vertices = [
        local_point(cx, cy, angle, -5.55, -4.75, 5.5),
        local_point(cx, cy, angle, 5.55, -4.75, 5.5),
        local_point(cx, cy, angle, 5.55, 4.75, 5.5),
        local_point(cx, cy, angle, -5.55, 4.75, 5.5),
        local_point(cx, cy, angle, -5.55, 0.0, 7.25),
        local_point(cx, cy, angle, 5.55, 0.0, 7.25)
    ]
    mesh_object("Residence | pitched roof planes", roof_vertices, [(0,1,5,4),(4,5,2,3)], roof_mat)
    local_beam("Residence | ridge cap", cx, cy, angle, (-5.65,0,7.28), (5.65,0,7.28), 0.13, roof_mat)
    for seam in range(1, 7):
        xx = -4.7 + seam*1.55
        local_beam("Residence | roof standing seam", cx, cy, angle, (xx,-4.3,5.68), (xx,0,7.1), 0.028, frame)
        local_beam("Residence | roof standing seam", cx, cy, angle, (xx,0,7.1), (xx,4.3,5.68), 0.028, frame)

    # Balcony, railing and decorative facade bands.
    local_cube("Residence | balcony slab", cx, cy, angle, 0, -4.95, 3.65, 5.2, 1.05, 0.18, kerb, 0.04)
    local_cube("Residence | balcony top rail", cx, cy, angle, 0, -5.35, 4.42, 5.0, 0.075, 0.09, metal, 0.025)
    for x in range(11):
        xx = -2.42 + x*0.484
        local_cube("Residence | balcony baluster", cx, cy, angle, xx, -5.35, 4.03, 0.055, 0.06, 0.72, metal, 0.018)
    local_cube("Residence | facade string course", cx, cy, angle, 0, -4.30, 3.82, 10.3, 0.16, 0.13, plaster_light, 0.025)

    # Compound wall and metal gate facing the street.
    local_cube("Compound | low boundary wall", cx, cy, angle, 0, -6.15, 0.58, 12.0, 0.48, 1.12, plaster_sand, 0.07)
    for x in (-6.0, -3.0, 3.0, 6.0):
        local_cube("Compound | masonry pier", cx, cy, angle, x, -6.15, 1.12, 0.34, 0.5, 2.15, plaster_light, 0.045)
        local_cube("Compound | pier cap", cx, cy, angle, x, -6.15, 2.22, 0.52, 0.62, 0.15, kerb, 0.035)
    for x in [(-2.8 + i*0.28) for i in range(21)]:
        local_cube("Compound | gate vertical bar", cx, cy, angle, x, -6.15, 1.43, 0.055, 0.075, 1.65, metal, 0.018)
    local_cube("Compound | gate upper rail", cx, cy, angle, 0, -6.15, 2.20, 5.8, 0.08, 0.09, metal, 0.025)
    local_cube("Compound | gate lower rail", cx, cy, angle, 0, -6.15, 0.73, 5.8, 0.08, 0.09, metal, 0.02)

    # Potted greenery and discreet exterior lighting.
    for x in (-4.6, 4.6):
        local_cube("Residence | planter", cx, cy, angle, x, -5.15, 0.55, 0.85, 0.75, 0.75, plaster_sand, 0.08)
        sphere("Residence | clipped shrub", local_point(cx,cy,angle,x,-5.15,1.12), (0.42,0.36,0.45), foliage, 12, 8)
        local_cube("Residence | wall lantern", cx, cy, angle, x*0.56, -4.52, 2.45, 0.24, 0.15, 0.38, gold, 0.04)

def add_palm(x, y, height=8.5, seed=0):
    lean = 0.65 if seed % 2 else -0.45
    points = [
        (x, y, 0.0),
        (x + lean*0.16, y, height*0.34),
        (x + lean*0.42, y + 0.05, height*0.68),
        (x + lean*0.55, y + 0.08, height)
    ]
    for i in range(3):
        cylinder("Palm | segmented trunk", points[i], points[i+1], 0.34-i*0.055, trunk_mat, 10, 0.29-i*0.05)
    crown = Vector(points[-1])
    frond_count = 5 if MOBILE else 7
    for i in range(frond_count):
        angle = (math.tau*i/frond_count) + seed*0.31
        length = 3.4 if MOBILE else 4.0
        direction = Vector((math.cos(angle), math.sin(angle), 0.0))
        tip = crown + direction*length + Vector((0,0,-1.15))
        mid = crown + direction*(length*0.55) + Vector((0,0,0.25))
        cylinder("Palm | frond spine", crown, mid, 0.055, foliage_light, 7, 0.035)
        cylinder("Palm | frond spine", mid, tip, 0.035, foliage, 7, 0.008)
        # Combine leaflets into one mesh per frond to keep the scene light.
        leaf_vertices = []
        leaf_faces = []
        side_vec = Vector((-direction.y, direction.x, 0))
        leaf_count = 4 if MOBILE else 6
        for leaf_index in range(leaf_count):
            t = 0.24 + leaf_index*0.105
            base = crown.lerp(tip, t)
            drop = 0.42 + 0.38*t
            for sign in (-1,1):
                end = base + side_vec*(sign*(0.34+0.20*t)) + Vector((0,0,-drop))
                mid_leaf = base.lerp(end, 0.48) + Vector((0,0,0.045))
                start_index = len(leaf_vertices)
                leaf_vertices.extend([tuple(base), tuple(mid_leaf), tuple(end)])
                leaf_faces.append((start_index, start_index+1, start_index+2))
        mesh_object("Palm | combined leaflets", leaf_vertices, leaf_faces, foliage_light)

def add_tree(x, y, scale=1.0):
    cylinder("Street tree | trunk", (x,y,0), (x,y,3.1*scale), 0.22*scale, trunk_mat, 10, 0.13*scale)
    for dx,dy,dz,r in [(-0.7,0.1,3.0,1.0),(0.45,0.2,3.4,1.05),(0,-0.55,3.5,0.9),(0.1,0.45,4.0,0.85)]:
        sphere("Street tree | canopy cluster", (x+dx*scale,y+dy*scale,dz*scale), (r*scale,r*0.82*scale,r*0.72*scale), foliage if dz<3.5 else foliage_light, 14, 9)

def add_car(x, y, color_mat=car_paint, angle=0.0):
    # Vehicle is a static street prop with a sculpted cabin, glazed surfaces and fitted wheels.
    rot = (0,0,angle)
    cube("Vehicle | lower body", (x,y,0.72), (2.0,4.45,0.72), color_mat, 0.22, rot)
    cube("Vehicle | bonnet", (x,y-1.45,1.03), (1.88,1.35,0.28), color_mat, 0.14, rot)
    cube("Vehicle | cabin roof", (x,y+0.12,1.53), (1.68,2.05,0.74), color_mat, 0.2, rot)
    cube("Vehicle | windscreen", (x,y-0.92,1.53), (1.55,0.055,0.58), glass, 0.045, rot)
    cube("Vehicle | rear glass", (x,y+1.15,1.53), (1.5,0.055,0.52), glass, 0.04, rot)
    for side in (-1,1):
        cube("Vehicle | side glazing", (x+side*0.86,y+0.12,1.53), (0.045,1.62,0.53), glass, 0.025, rot)
        for yy in (-1.35,1.35):
            bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.43, depth=0.22, location=(x+side*0.96,y+yy,0.48), rotation=(0,math.pi/2,angle))
            wheel=bpy.context.object; wheel.name="Vehicle | tyre"; wheel.data.materials.append(rubber)
            bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.22, depth=0.235, location=(x+side*1.085,y+yy,0.48), rotation=(0,math.pi/2,angle))
            hub=bpy.context.object; hub.name="Vehicle | alloy hub"; hub.data.materials.append(metal)
    for side in (-1,1):
        cube("Vehicle | headlamp", (x+side*0.66,y-2.23,0.84), (0.42,0.06,0.2), headlamp, 0.06, rot)
        cube("Vehicle | tail lamp", (x+side*0.68,y+2.23,0.84), (0.36,0.06,0.19), terracotta, 0.045, rot)
    cube("Vehicle | front grille", (x,y-2.26,0.66), (0.72,0.055,0.22), metal, 0.035, rot)
    cube("Vehicle | front bumper", (x,y-2.29,0.42), (1.9,0.18,0.16), frame, 0.05, rot)
    cube("Vehicle | rear bumper", (x,y+2.29,0.42), (1.9,0.18,0.16), frame, 0.05, rot)

def add_streetlamp(x, y):
    cylinder("Streetlight | tapered pole", (x,y,0), (x,y,6.2), 0.12, metal, 12, 0.075)
    cylinder("Streetlight | curved arm", (x,y,6.0), (x+0.9,y,6.25), 0.075, metal, 10, 0.055)
    cube("Streetlight | luminaire", (x+1.05,y,6.2), (0.62,0.32,0.16), frame, 0.08)
    cube("Streetlight | warm diffuser", (x+1.05,y,6.105), (0.48,0.23,0.035), headlamp, 0.025)

def add_bench(x, y):
    for z in (0.5,0.76):
        cube("Street furniture | bench timber slat", (x,y,z), (1.9,0.16,0.11), door_mat, 0.035)
    for xx in (-0.72,0.72):
        cube("Street furniture | bench support", (x+xx,y,0.36), (0.12,0.45,0.72), metal, 0.035)

def add_church():
    cx, cy = 47.0, 26.0
    cube("Landmark | church nave", (cx,cy,3.0), (12.0,9.0,6.0), church_mat, 0.1)
    cube("Landmark | church roof", (cx,cy,6.45), (13.0,10.0,0.45), roof_dark, 0.12)
    cube("Landmark | tower", (cx-3.7,cy-1.0,8.0), (3.1,3.1,5.4), church_mat, 0.08)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=2.1, radius2=0.05, depth=3.0, location=(cx-3.7,cy-1.0,12.2), rotation=(0,0,math.pi/4))
    bpy.context.object.name="Landmark | steeple roof"
    bpy.context.object.data.materials.append(terracotta)
    cube("Landmark | tower louvre", (cx-3.7,cy-2.58,8.4), (1.4,0.08,1.35), frame, 0.04)
    cylinder("Landmark | cross upright", (cx-3.7,cy-1.0,13.55), (cx-3.7,cy-1.0,15.1), 0.075, gold, 8)
    cylinder("Landmark | cross beam", (cx-4.25,cy-1.0,14.55), (cx-3.15,cy-1.0,14.55), 0.075, gold, 8)
    for xx in (-2.6,2.6):
        cube("Landmark | arched window surround", (cx+xx,cy-4.58,3.5), (1.55,0.18,2.55), frame, 0.06)
        cube("Landmark | stained glass", (cx+xx,cy-4.69,3.5), (1.24,0.06,2.25), glass, 0.045)
    cube("Landmark | main doors", (cx,cy-4.62,1.55), (2.4,0.18,3.0), door_mat, 0.06)

def add_skyline():
    for i in range(9 if not MOBILE else 5):
        x = -52 + i*13.0
        y = 39.0 + (i%2)*4.0
        h = 10.0 + (i*7 % 13)
        w = 7.5 + (i%3)*1.4
        cube("Distant skyline | low-rise silhouette", (x,y,h/2), (w,6.0,h), skyline_mat, 0.12)
        if not MOBILE:
            for row in range(max(1,int(h/3.0))):
                for col in range(2):
                    cube("Distant skyline | window band", (x-w*0.25+col*w*0.5,y-3.06,1.7+row*2.7), (0.8,0.035,1.15), glass, 0.02)
    # The skyline sits behind the lived-in street, softened by warm distance light.

# Road, kerbs and sidewalks.
cube("District | asphalt carriageway", (0,0,-0.22), (112,16.0,0.42), asphalt, 0.12)
for side in (-1,1):
    cube("District | raised sidewalk", (0,side*10.0,0.02), (112,3.6,0.34), concrete, 0.08)
    cube("District | kerb line", (0,side*8.18,0.08), (112,0.28,0.42), kerb, 0.06)
    for x in range(-52,53,4):
        cube("District | sidewalk joint", (x,side*10.0,0.195), (0.035,3.45,0.012), kerb, 0.005)

# Road markings, junctions and drainage.
for x in range(-50,51,7):
    cube("Road | broken centre line", (x,0,0.005), (3.5,0.14,0.012), white, 0.015)
for side in (-1,1):
    for x in range(-48,49,3):
        cube("Road | edge marking", (x,side*7.35,0.006), (1.4,0.075,0.012), white, 0.01)
for x in range(-4,5):
    cube("Road | crosswalk bar", (x*0.85,6.4,0.012), (0.52,2.2,0.016), white, 0.025)
for x in (-48,48):
    cube("Road | storm drain frame", (x,7.65,0.015), (1.3,0.5,0.05), frame, 0.035)
    for i in range(7):
        cube("Road | drain slot", (x-0.52+i*0.17,7.65,0.045), (0.055,0.37,0.012), metal, 0.008)

# Irregular reflective patches in the road surface.
for i,(x,y,sx,sy) in enumerate([(-32,-3,4.5,0.65),(-16,2.8,3.2,0.5),(8,-2.4,5.0,0.8),(27,3.1,4.0,0.55),(41,-1.0,2.7,0.5)]):
    obj=sphere("Road | shallow rain puddle", (x,y,0.006), (sx,sy,0.012), puddle_mat, 20, 8)
    obj.rotation_euler[2]=i*0.37

# Residences and compound frontages.
house_positions = [-38,-19,0,19,38] if not MOBILE else [-32,0,32]
for side in (-1,1):
    for index,x in enumerate(house_positions):
        add_house(x,side,index+(1 if side<0 else 0))

# Greenery and palms.
palm_positions = [(-49,12),(-23,12),(4,12),(31,12),(50,-12)] if not MOBILE else [(-38,12),(0,12),(38,-12)]
for i,(x,y) in enumerate(palm_positions):
    add_palm(x,y,8.2+(i%3)*0.7,i)
tree_positions = [(-43,-12),(-12,-12),(17,-12),(43,12)] if not MOBILE else [(-20,-12),(20,12)]
for i,(x,y) in enumerate(tree_positions):
    add_tree(x,y,0.95+(i%2)*0.12)

# Parked cars and street furniture.
add_car(-29,-5.5,car_paint,0.0)
add_car(14,5.4,car_paint_warm,math.pi)
if not MOBILE:
    add_car(39,-5.3,car_paint,0.0)
for x,y in [(-42,11.2),(0,11.2),(42,11.2)]:
    add_streetlamp(x,y)
add_bench(-7,11.0)
add_bench(26,-11.0)
cube("Street furniture | litter bin", (8,11.2,0.58), (0.58,0.58,1.12), metal, 0.12)
cube("Street furniture | bin lid", (8,11.2,1.16), (0.64,0.64,0.12), frame, 0.05)
cube("Street furniture | bus stop post", (-18,11.2,1.65), (0.12,0.12,3.3), metal, 0.035)
cube("Street furniture | bus stop sign", (-18,11.12,3.15), (0.82,0.12,0.92), plaster_light, 0.055)
cube("Street furniture | bus stop bench", (-18,10.55,0.56), (2.2,0.55,0.14), door_mat, 0.045)

# Church landmark and distant urban skyline.
add_church()
add_skyline()

# Warm golden-hour lighting.
world = bpy.data.worlds.new("Golden hour | blue-warm ambient")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.23,0.28,0.34,1)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.38

sun_data = bpy.data.lights.new("Golden hour sun", type="SUN")
sun_data.energy = 2.2
sun_data.color = (1.0,0.73,0.48)
sun = bpy.data.objects.new("Golden hour sun", sun_data)
scene.collection.objects.link(sun)
sun.rotation_euler = (math.radians(28), math.radians(-18), math.radians(-28))

area_data = bpy.data.lights.new("Warm street bounce", type="AREA")
area_data.energy = 1600
area_data.shape = "DISK"
area_data.size = 18
area = bpy.data.objects.new("Warm street bounce", area_data)
scene.collection.objects.link(area)
area.location = (0,-16,22)
area.rotation_euler = (math.radians(22),0,0)

# Preview camera gives a clear street-level view with the landmark and hero-scale environment.
camera_data = bpy.data.cameras.new("District preview camera")
camera = bpy.data.objects.new("District preview camera", camera_data)
scene.collection.objects.link(camera)
camera.location = (18,-32,15)
target = Vector((0,1,4.5))
camera.rotation_euler = (target-Vector(camera.location)).to_track_quat("-Z","Y").to_euler()
camera_data.lens = 42
scene.camera = camera

# Merge static meshes by material to keep the mobile draw-call count under control.
def merge_by_material():
    groups = {}
    for obj in list(scene.objects):
        if obj.type == "MESH" and len(obj.data.materials) == 1:
            groups.setdefault(obj.data.materials[0].name, []).append(obj)
    for mat_name, objects in groups.items():
        if len(objects) < 2:
            continue
        for obj in objects:
            bpy.context.view_layer.objects.active = obj
            for modifier in list(obj.modifiers):
                try:
                    bpy.ops.object.modifier_apply(modifier=modifier.name)
                except Exception:
                    pass
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            if obj.name in bpy.data.objects:
                obj.select_set(True)
        active = objects[0]
        bpy.context.view_layer.objects.active = active
        bpy.ops.object.join()
        active.name = "DistrictMesh_" + mat_name.replace(" ","_").replace("|","")
        active.data.name = active.name + "_Geometry"

merge_by_material()

os.makedirs(os.path.dirname(OUTPUT) or ".", exist_ok=True)
os.makedirs(os.path.dirname(PREVIEW) or ".", exist_ok=True)
bpy.ops.object.select_all(action="DESELECT")
for obj in scene.objects:
    if obj.type in {"MESH","LIGHT"}:
        obj.select_set(True)
bpy.context.view_layer.objects.active = next((o for o in scene.objects if o.type=="MESH"), None)
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format="GLB",
    export_apply=True,
    export_lights=True,
    export_cameras=False,
    export_materials="EXPORT",
    export_image_format="AUTO"
)
print("GOOD AND EVIL district exported:", OUTPUT, "mobile=", MOBILE)
# The GLB is written before the optional, reduced-resolution preview render.
try:
    scene.render.filepath = PREVIEW
    if hasattr(scene, "eevee"):
        scene.eevee.taa_render_samples = 8
    bpy.ops.render.render(write_still=True)
except Exception as error:
    print("District preview render skipped:", str(error))
