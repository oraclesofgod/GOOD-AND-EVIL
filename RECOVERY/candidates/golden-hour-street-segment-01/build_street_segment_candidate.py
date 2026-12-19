import bpy, math, sys
from mathutils import Vector

# Isolated Golden Hour street-segment study. Never writes to production district paths.
args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
def arg(flag, default):
    return args[args.index(flag)+1] if flag in args else default
OUT = arg("--output", "/tmp/golden-hour-street-segment-candidate.glb")
PREVIEW = arg("--preview", "/tmp/golden-hour-street-segment-candidate.png")
MOBILE = "--mobile" in args

bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.engine="BLENDER_EEVEE"
scene.render.resolution_x=1440; scene.render.resolution_y=810; scene.render.resolution_percentage=100  # Efficient 16:9 review render while retaining enough detail for inspection.
scene.render.image_settings.file_format="PNG"; scene.view_settings.view_transform="AgX"
scene.render.filepath=PREVIEW
scene.world=bpy.data.worlds.new("Golden Hour | soft blue sky")
scene.world.color=(.22,.25,.3)
scene.world.use_nodes=True
scene.world.node_tree.nodes["Background"].inputs["Color"].default_value=(0.32,0.40,0.52,1)
scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value=0.75
scene.view_settings.exposure=1.35
scene.view_settings.gamma=1.0

def mat(n,c,r=.7,m=0):
    x=bpy.data.materials.new(n); x.diffuse_color=(*c,1); x.use_nodes=True
    p=x.node_tree.nodes.get("Principled BSDF"); p.inputs["Base Color"].default_value=(*c,1); p.inputs["Roughness"].default_value=r; p.inputs["Metallic"].default_value=m
    return x
asphalt=mat("Road | charcoal asphalt",(0.075,.085,.092),.86)
concrete=mat("Walkways | warm poured concrete",(.43,.40,.34),.9)
kerb=mat("Kerbs | pale granite",(.64,.61,.54),.8)
ivory=mat("Facade | warm ivory",(.78,.69,.56),.86)
ochre=mat("Facade | ochre render",(.57,.36,.22),.88)
clay=mat("Facade | muted terracotta",(.49,.27,.20),.88)
roof=mat("Roof | dark standing seam",(.105,.13,.14),.62,.25)
glass=mat("Windows | deep reflective blue",(.035,.105,.15),.18,.55)
metal=mat("Metalwork | dark bronze",(.075,.08,.075),.35,.65)
wood=mat("Doors | dark timber",(.18,.085,.04),.55)
white=mat("Markings | warm white",(.88,.85,.76),.65)
green=mat("Planting | deep green",(.08,.19,.10),.9)
trunk=mat("Palm trunks",(.25,.14,.075),.9)

def cube(n,loc,dim,ma,bev=.04,rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=(0,0,rot))
    o=bpy.context.object; o.name=n; o.dimensions=dim; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(ma)
    if bev:
        b=o.modifiers.new("Architectural edge radius","BEVEL"); b.width=bev; b.segments=3
    return o
def cyl(n,a,b,rad,ma,verts=12):
    d=Vector(b)-Vector(a); mid=(Vector(a)+Vector(b))*.5
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=rad, depth=d.length, location=mid)
    o=bpy.context.object; o.name=n; o.rotation_mode="QUATERNION"; o.rotation_quaternion=d.to_track_quat("Z","Y"); o.data.materials.append(ma); return o
def uv(n,loc,scale,ma):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,location=loc)
    o=bpy.context.object; o.name=n; o.scale=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma)
    for p in o.data.polygons:p.use_smooth=True
    return o

# Continuous road, broad pedestrian realm and a real four-way junction.
cube("Road bed | main avenue",(0,0,-.22),(92,15,.44),asphalt,.02)
cube("Road bed | cross street",(9,0,-.215),(15,58,.43),asphalt,.02)
for y in (-8.2,8.2):
    cube("Raised kerb",(0,y,.12),(92,.34,.28),kerb,.07)
    cube("Continuous sidewalk",(0,y+ (1.45 if y>0 else -1.45),.10),(92,2.65,.20),concrete,.04)
for x in (1.2,16.8):
    cube("Junction kerb",(x,0,.12),(.34,58,.28),kerb,.07)
    cube("Junction sidewalk",(x+(1.45 if x>9 else -1.45),0,.1),(2.65,58,.20),concrete,.04)
# Lane dashes and stop lines
for x in range(-42,45,7): cube("Broken centre line",(x,0,.012),(3.2,.13,.025),white,.005)
for y in (-7.35,7.35):
    for i in range(7): cube("Crosswalk bar",(9-4.0+i*1.25,y,.025),(.72,.18,.035),white,.01)
for x in (1.6,16.4): cube("Stop line",(x,0,.025),(.18,14,.035),white,.01)

# Buildings: distinct frontage masses, deep openings, balconies, roofs, compound walls.
def building(x,y,w,d,h,ma,kind):
    cube(kind+" | main volume",(x,y,h/2),(w,d,h),ma,.12)
    front=y-d/2
    cube(kind+" | base plinth",(x,front-.035,.35),(w+.18,.18,.7),kerb,.035)
    # repeated individually framed windows with recess and sills
    floors=max(1,int(h/3.0))
    cols=max(2,int(w/3.0))
    for f in range(floors):
        z=1.65+f*2.55
        if z>h-.7: continue
        for c in range(cols):
            xx=x-w/2+(c+.5)*w/cols
            ww=min(1.35,w/cols*.58)
            cube(kind+" | window recess",(xx,front-.055,z),(ww+.18,.12,1.48),metal,.025)
            cube(kind+" | glazing",(xx,front-.125,z),(ww,.035,1.28),glass,.012)
            cube(kind+" | sill",(xx,front-.18,z-.76),(ww+.25,.25,.12),kerb,.025)
            cube(kind+" | lintel",(xx,front-.16,z+.76),(ww+.22,.18,.12),ivory,.02)
    # central recessed entrance, door and canopy
    cube(kind+" | entrance surround",(x,front-.09,1.35),(1.75,.22,2.7),ivory,.04)
    cube(kind+" | timber door",(x,front-.22,1.28),(1.28,.08,2.35),wood,.025)
    cube(kind+" | entrance canopy",(x,front-.55,2.85),(2.5,1.0,.16),roof,.035)
    # roof parapet and rooftop equipment silhouettes
    cube(kind+" | parapet",(x,y,h+.28),(w+.25,d+.2,.55),ma,.06)
    cube(kind+" | roof cap",(x,y,h+.58),(w+.38,d+.3,.12),roof,.025)
    for j in range(2):
        cube(kind+" | rooftop service housing",(x-w*.25+j*w*.5,y,h+.95),(1.0,1.2,.65),kerb,.05)
    # vertical facade pilasters and horizontal band
    for xx in (x-w/2+.18,x+w/2-.18):
        cube(kind+" | facade pilaster",(xx,front-.10,h*.5),(.22,.22,h-.25),ivory,.035)
    cube(kind+" | facade string course",(x,front-.13,min(h-1,3.2)),(w+.08,.20,.16),ivory,.025)

building(-24,-17,15,12,9.2,ivory,"Corner residence A")
building(-5,-18,17,13,12.0,ochre,"Mixed-use shopfront")
building(29,-18,17,13,10.0,clay,"Corner residence B")
building(-23,18,16,13,11.0,clay,"Residential frontage")
building(30,18,17,13,13.0,ivory,"Civic offices")

# Shopfront glazing, awnings and signs on the mixed-use block.
for x in (-10,-5,0):
    cube("Shopfront | display glazing",(x,-24.62,1.65),(3.6,.06,2.4),glass,.025)
    cube("Shopfront | bronze frame",(x,-24.68,1.65),(3.78,.10,2.58),metal,.025)
    cube("Shopfront | awning",(x,-25.2,3.15),(4.0,1.1,.18),clay,.035)
    cube("Shopfront | fascia sign panel",(x,-24.78,3.75),(3.7,.12,.48),ivory,.025)

# Street trees, planters, benches, lamps, bins and bollards.
def tree(x,y):
    cyl("Street tree | trunk",(x,y,.2),(x,y,5.2),.24,trunk)
    uv("Street tree | canopy",(x,y,5.65),(2.0,1.8,1.65),green)
    uv("Street tree | canopy crown",(x+.7,y,6.0),(1.35,1.3,1.25),green)
for x,y in [(-38,-10),(-18,-10),(4,-10),(24,-10),(40,-10),(-35,10),(-14,10),(27,10),(42,10)]:
    cube("Tree pit",(x,y,.08),(3.0,3.0,.16),kerb,.08); tree(x,y)
for x,y in [(-32,-10),(-12,-10),(23,-10),(39,10)]:
    cyl("Lamp post",(x,y,.2),(x,y,6.3),.075,metal,10)
    cyl("Lamp arm",(x,y,6.0),(x+.9,y,6.0),.055,metal,10)
    cube("Lamp head",(x+.95,y,5.98),(.65,.28,.18),white,.06)
for x,y in [(-28,-10),(-8,-10),(18,10),(36,10)]:
    cube("Public bench seat",(x,y,.58),(2.0,.55,.12),wood,.06)
    for z in (.35,.85): cube("Bench support",(x,y,z),(.12,.5,.45),metal,.025)
for x,y in [(-20,-10),(8,10),(33,-10)]:
    cube("Street litter bin",(x,y,.65),(.55,.55,1.25),metal,.08)
for x in (3,5,7,11,13,15):
    cyl("Pedestrian bollard",(x,-8.0,.1),(x,-8.0,.95),.11,metal,12)

# A legible pedestrian corner with tactile paving and a curb ramp.
for x in (1.9,16.1):
    cube("Tactile warning paving",(x,-8.9,.225),(1.8,1.1,.035),ochre,.015)
    cube("Curb ramp",(x,-8.45,.17),(1.8,.9,.12),concrete,.025)

# Ground plane and distant built context prevent an isolated floating diorama.
cube("District ground",(0,0,-.58),(140,100,.3),mat("Ground | compacted earth",(.22,.23,.19),.95),.02)
for x,y,w,d,h in [(-55,5,14,16,15),(54,4,18,18,19),(-52,-25,15,15,12),(54,-25,16,15,14),(-50,34,18,14,17),(55,34,15,15,16)]:
    cube("Background city mass",(x,y,h/2),(w,d,h),mat("Context concrete",(.31,.33,.32),.9),.1)

# Hero-height camera, golden-hour sun and soft sky fill.
bpy.ops.object.camera_add(location=(-43,-1.5,5.8))
cam=bpy.context.object; cam.name="Review camera | pedestrian eye height"
target=Vector((18,0,4.2)); cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler(); cam.data.lens=38; scene.camera=cam  # View runs along the avenue so the junction and both sidewalks remain visible.
bpy.ops.object.light_add(type="SUN",location=(-18,-24,34))
sun=bpy.context.object; sun.data.energy=3.2; sun.data.angle=math.radians(18)
sun.rotation_euler=(math.radians(28),math.radians(-24),math.radians(-32))
bpy.ops.object.light_add(type="AREA",location=(2,-12,18))
fill=bpy.context.object; fill.data.energy=1800; fill.data.shape="DISK"; fill.data.size=22
fill.rotation_euler=(math.radians(12),0,math.radians(8))
scene.render.image_settings.file_format="PNG"
bpy.ops.wm.save_as_mainfile(filepath=OUT.replace(".glb",".blend"))
bpy.ops.export_scene.gltf(filepath=OUT,export_format="GLB",export_apply=True)
bpy.ops.render.render(write_still=True)
print("CANDIDATE_EXPORT",OUT,"PREVIEW",PREVIEW,"MOBILE",MOBILE)
