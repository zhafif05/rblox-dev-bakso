"""Build the editable packet and a separate return-motion study in an empty Blender session."""
import bpy
import math
import random
from pathlib import Path
from mathutils import Vector

if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Use a new background session with --factory-startup")

folder = Path(__file__).parent
random.seed(9)
unit = .28  # metres per stud
scale = unit / 100
V = Vector
pi = math.pi
sin, cos = math.sin, math.cos


def option(kind, prop, value):
    return next(e.identifier for e in kind.bl_rna.properties[prop].enum_items if e.identifier == value)


def color(hex_code):
    return tuple(((int(hex_code[i:i+2], 16)/255 + .055)/1.055)**2.4 for i in (0, 2, 4)) + (1,)


def material(name, tint, rough=.45, alpha=1, grain=None, strength=.12):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color(tint)[:3], alpha)
    m.use_nodes = True
    nt = m.node_tree
    bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value = color(tint)
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Alpha"].default_value = alpha
    if alpha < 1:
        m.surface_render_method = option(bpy.types.Material, "surface_render_method", "BLENDED")
    if grain:
        a, b, freq, stretch = grain
        def node(kind, x, y):
            n = nt.nodes.new(kind)
            n.location = (x,y)
            return n
        coord = node("ShaderNodeTexCoord",-1130,260)
        warp = node("ShaderNodeVectorMath",-920,260)
        warp.operation = option(bpy.types.ShaderNodeVectorMath, "operation", "MULTIPLY")
        warp.inputs[1].default_value = stretch
        nt.links.new(coord.outputs["Generated"],warp.inputs[0])
        noise = node("ShaderNodeTexNoise",-690,260)
        noise.inputs["Scale"].default_value = freq
        noise.inputs["Detail"].default_value = 5.4
        noise.inputs["Roughness"].default_value = .68
        noise.inputs["Distortion"].default_value = .24
        nt.links.new(warp.outputs[0],noise.inputs["Vector"])
        ramp = node("ShaderNodeValToRGB",-440,310)
        for e, col, pos in zip(ramp.color_ramp.elements,(a,b),(.23,.77)):
            e.position = pos
            e.color = color(col)
        nt.links.new(noise.outputs["Fac"],ramp.inputs[0])
        nt.links.new(ramp.outputs[0],bs.inputs["Base Color"])
        bump = node("ShaderNodeBump",-405,-30)
        bump.inputs["Strength"].default_value = strength
        bump.inputs["Distance"].default_value = .00048
        nt.links.new(noise.outputs["Fac"],bump.inputs["Height"])
        nt.links.new(bump.outputs[0],bs.inputs["Normal"])
    return m


def scene_setup(s):
    try:
        s.render.engine = "CYCLES"
    except TypeError as error:
        print(error)
    s.cycles.samples = 14
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 5
    s.render.resolution_x, s.render.resolution_y = 1024, 820
    s.render.resolution_percentage = 100
    s.render.image_settings.file_format = option(bpy.types.ImageFormatSettings,"file_format","PNG")
    s.render.fps = 30
    s.world = bpy.data.worlds.new("Cahaya | "+s.name)
    s.world.use_nodes = True
    bg = next(n for n in s.world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (.65,.75,.93,1)
    bg.inputs[1].default_value = .24
    s.view_settings.exposure=-.42


def collection(scene, name):
    c = bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c


def obj(c,name,data=None):
    o=bpy.data.objects.new(name,data)
    c.objects.link(o)
    if not data:
        o.empty_display_size = .035
    return o


def mesh(c,name,vs,fs,mats,indices=None,parent=None,smooth=False):
    data=bpy.data.meshes.new(name)
    data.from_pydata([V(v)*scale for v in vs],[],fs)
    for mat in mats:
        data.materials.append(mat)
    for face in data.polygons:
        if indices:
            face.material_index=indices[face.index]
        face.use_smooth=smooth
    data.update()
    o=obj(c,name,data)
    o.parent=parent
    return o


def box(c,name,at,size,mat,radius=.25):
    vs=[(x*size[0]/2,y*size[1]/2,z*size[2]/2) for z in [-1,1] for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    fs=[(3,2,1,0),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)]
    o=mesh(c,name,vs,fs,[mat])
    o.location=V(at)*scale
    if radius:
        bevel=o.modifiers.new("Sudut halus",option(bpy.types.Modifier,"type","BEVEL"))
        bevel.width=radius*scale
        bevel.segments=3
    return o


def studio(s,c,focus,eye,width):
    def aim(o,pt):
        o.location=V(pt)*scale
        o.rotation_euler=(V(focus)*scale-o.location).to_track_quat("-Z","Y").to_euler()
    cam=obj(c,"Kamera | "+s.name,bpy.data.cameras.new(s.name))
    cam.data.type=option(bpy.types.Camera,"type","ORTHO")
    cam.data.ortho_scale=width*scale
    cam.data.clip_start=.005
    aim(cam,eye)
    s.camera=cam
    for name,xyz,energy,w,h,col in [
        ("Jendela",(-118,-58,169),4.9,.44,.31,(1,.91,.82)),
        ("Pantul",(116,28,114),2.7,.19,.47,(.85,.93,1)),
        ("Aksen",(-24,126,79),3.1,.42,.075,(1,.92,.86)),
        ("Pantulan film",(-55,108,210),2.5,.40,.032,(.95,.98,1))]:
        light=bpy.data.lights.new(name,option(bpy.types.Light,"type","AREA"))
        light.shape=option(bpy.types.AreaLight,"shape","RECTANGLE")
        light.energy,light.size,light.size_y,light.color=energy,w,h,col
        aim(obj(c,name,light),V(focus)+V(xyz))


hero=bpy.context.scene
for ob in list(hero.objects):
    bpy.data.objects.remove(ob,do_unlink=True)
hero.name="01 | Daging sapi R2"
scene_setup(hero)
asset=collection(hero,"ASET | Daging sapi vakum")
stage=collection(hero,"Pratinjau | Meja dan lampu")
root=obj(asset,"DagingSapi_R2")
root["Stud_to_metre"]=unit
root["StockKey"]="Daging"
root["Packs"]=1
root["Pivot"]="Pusat kemasan"

muscle=[material("Daging | "+label,t,.46,grain=(lo,hi,14,(1.2,3.7,1.7)),strength=.28)
        for label,t,lo,hi in [("Merah tua","912e39","450819","b93940"),
                              ("Merah segar","af4048","6a0b24","c8454b"),
                              ("Merah delima","9d3340","590b21","ba374c")]]
for m in muscle:
    next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Specular IOR Level"].default_value=.13
fat=material("Lapisan lemak","f3d4ba",.42,grain=("dc947e","ffe3c4",9,(1,2,2)))
side=material("Sisi potong","802732",.44,grain=("631725","c35154",8,(4,4,.6)))
seam=material("Selaput merah muda","b76568",.48)
fine=material("Serat halus","dc9890",.47)
wrap=material("Film bening","edf5ff",.17,.045)
nt=wrap.node_tree
out=next(n for n in nt.nodes if n.type=="OUTPUT_MATERIAL")
plastic=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
plastic.inputs["Base Color"].default_value=(.003,.003,.003,1)
plastic.inputs["Alpha"].default_value=1
plastic.inputs["Roughness"].default_value=.105
plastic.inputs["IOR"].default_value=1.45
plastic.location=(-230,200)
out.location=(480,200)
clear=nt.nodes.new("ShaderNodeBsdfTransparent")
clear.location=(-180,470)
mix=nt.nodes.new("ShaderNodeMixShader")
mix.location=(210,240)
mix.inputs[0].default_value=.29
nt.links.new(clear.outputs[0],mix.inputs[1])
nt.links.new(plastic.outputs[0],mix.inputs[2])
nt.links.new(mix.outputs[0],out.inputs[0])
edge=material("Lipatan plastik","dce6f1",.28,.32)
shine=material("Kilau kemasan","fbfcff",.21,.59)
wood=material("Talenan kayu","c9915a",.57,grain=("92542f","e2b579",7,(1.4,28,2)),strength=.08)
box(stage,"Talenan",(0,0,-14.1),(340,320,6),wood,1)

# Each outline winds around a distinct cut. The last list is fat width at
# the corresponding contour points, concentrated on the outside of the loin.
cuts=[
    ("A",[(-53,-23),(-50,-36),(-32,-39),(-24,-38),(-17,-26),(-11,-9),(-8,1),(-16,4),(-37,-1),(-51,-6)],
     [4.7,5,3,.7,.25,1,4,2.7,1.7,4],8.0,.016,-.024),
    ("B",[(-22,-39),(6,-41),(28,-38),(42,-32),(50,-14),(47,-6),(31,-3),(9,4),(-5,1),(-13,-20)],
     [1.3,1,4,6.6,5.2,3,1,.5,1,.18],9.15,-.018,-.024),
    ("C",[(-51,-4),(-30,2),(-14,6),(0,4),(6,11),(-3,32),(-9,40),(-38,36),(-52,26)],
     [2,.35,1,.4,1.5,1.2,4,6.5,4],8.55,.025,.013),
    ("D",[(3,5),(19,4),(40,-3),(51,-3),(53,17),(48,34),(31,40),(5,39),(-2,36),(8,13)],
     [2.1,1.2,.6,2.5,5.2,6.2,4,1,.3,1.4],9.7,.017,-.018),
]
strokes=[]
def stroke(points,width,mat,z,group=strokes):
    vs=[]; fs=[]
    for i,pt in enumerate(points):
        v=V(points[min(len(points)-1,i+1)])-V(points[max(i-1,0)])
        perp=V((-v.y,v.x)).normalized()
        weight=width*(.036+max(0,sin(pi*i/(len(points)-1)))**.62)*random.uniform(.69,1.16)
        for sign in (-1,1):
            p=V(pt)+perp*sign*weight
            vs.append((p.x,p.y,z(p.x,p.y)))
        if i: fs.append((2*i-2,2*i,2*i+1,2*i-1))
    group.append((vs,fs,mat))


def join_strokes(name,group):
    vs=[]; fs=[]; mats=[]; ids=[]
    for verts,faces,mat in group:
        if mat not in mats: mats.append(mat)
        ids.extend([mats.index(mat)]*len(faces))
        fs.extend([tuple(len(vs)+j for j in f) for f in faces])
        vs.extend(verts)
    return mesh(asset,name,vs,fs,mats,ids,root)


planes=[]
for k,(label,poly,widths,height,dx,dy) in enumerate(cuts):
    def z(x,y,h=height,ax=dx,ay=dy): return h+ax*x+ay*y
    planes.append(z)
    pts=[V((*p,w)) for p,w in zip(poly,widths)]
    for step in range(2):
        pts=[a.lerp(b,u) for a,b in zip(pts,pts[1:]+pts[:1]) for u in (.16,.84)]
    n=len(pts)
    centre=sum([p.xy for p in pts],V((0,0)))/n
    vs=[]; fs=[]; ids=[]
    def ring(size,level,mat,trim=0):
        offset=len(vs)
        for i,q in enumerate(pts):
            perp=(centre-q.xy).normalized()
            xy=centre.lerp(q.xy,size)+perp*(trim*q.z)
            x,y=xy
            vs.append((x,y,level(x,y,i)))
        if offset:
            for i in range(n):
                a=offset+i; b=offset+(i+1)%n
                fs.append((a-n,b-n,b,a))
                ids.append(mat(pts[i].z) if callable(mat) else mat)
    ring(.87,lambda x,y,i:-10,0)
    ring(.982,lambda x,y,i:-8+sin(i*1.37),2)
    # The scalloped fat cap tapers into a thin membrane on the inside edge.
    ring(1,lambda x,y,i:max(-6.5,z(x,y)-.68-1.92*pts[i].z*(1+.28*sin(i*1.55))),2)
    ring(.988,lambda x,y,i:z(x,y)-.24-.31*pts[i].z,1)
    ring(.965,lambda x,y,i:z(x,y),1)
    ring(.965,lambda x,y,i:z(x,y),1,.78)
    ring(.947,lambda x,y,i:z(x,y),3,.78)
    fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
    ids.extend([2,0])
    o=mesh(asset,"Irisan "+label,vs,fs,[muscle[[1,0,2,1][k]],fat,side,seam],ids,root)
    for face in list(o.data.polygons)[:-2]: face.use_smooth=True

# Tapered branching marbling. Geometry keeps the design legible without textures.
veins=[
 [(-46,-13),(-41,-14),(-36,-18),(-29,-17),(-23,-20),(-19,-19)],
 [(-39,-32),(-36,-26),(-37,-22),(-36,-18),(-32,-10),(-32,-7)],
 [(-32,-17),(-29,-19),(-28,-23),(-23,-28)],
 [(-46,-22),(-41,-21),(-37,-23),(-33,-24)],
 [(-13,-27),(-4,-24),(4,-23),(9,-18),(17,-16),(21,-11),(33,-10),(39,-8)],
 [(8,-36),(9,-29),(5,-24),(6,-20),(4,-15),(7,-8),(5,-3)],
 [(18,-16),(24,-17),(33,-25),(37,-26)],
 [(12,-19),(17,-22),(17,-26),(23,-31)],
 [(-47,18),(-35,21),(-28,20),(-22,16),(-11,15),(-6,10),(-1,10)],
 [(-29,30),(-27,26),(-28,20),(-25,17),(-24,12),(-17,9)],
 [(-36,6),(-34,12),(-26,16),(-22,16)],
 [(-12,15),(-14,21),(-11,28),(-12,33)],
 [(12,33),(14,29),(20,26),(23,19),(31,14),(35,9),(43,7)],
 [(11,14),(18,18),(23,19),(32,22),(36,26),(42,26)],
 [(12,29),(17,22),(15,17),(18,9)],
 [(26,33),(30,28),(29,21),(30,16),(27,7)],
]
for i,line in enumerate(veins):
    f=planes[i//4]
    softened=[V(line[0])]
    for a,b in zip(line,line[1:]):
        v=V(b)-V(a)
        normal=V((-v.y,v.x)).normalized()
        for t in (.16,.46,.68,.86):
            softened.append(V(a)+v*t+normal*random.uniform(-.28,.28))
    softened.append(V(line[-1]))
    stroke(softened,[.52,.36,.22,.17][i%4],fine if i%4==0 else seam,lambda x,y:f(x,y)+.056+.012*(i%4))
    for a,b in zip(line[1:-1],line[2:]):
        p=V(a)
        v=V(b)-p
        q=V((-v.y,v.x)).normalized()*random.uniform(-4,4)
        stroke([p,p+.19*v+.25*q,p+.28*v+q],.155,fine,lambda x,y:f(x,y)+.12)
join_strokes("Marbling | Urat bercabang",strokes)

# The bag is drawn down on the meat, then compressed into a wide crimped seam.
def outline(x,y):
    return (x*(1+.009*sin(y*.4)+.007*cos(.52*y)),y*(1+.014*sin(x*.33)+.01*cos(.46*x)))

vs=[]; fs=[]; ids=[]
contour=[]
for cx,cy,a0 in [(45,32,0),(-45,32,90),(-45,-32,180),(45,-32,270)]:
    for j in range(7):
        a=math.radians(a0+90*j/6)
        contour.append(V((cx+10*cos(a),cy+10*sin(a))))
rim=[]
for p,q in zip(contour,contour[1:]+contour[:1]):
    subdivisions=max(1,round((p-q).length/5))
    rim.extend([p.lerp(q,j/subdivisions) for j in range(subdivisions)])
n=len(rim)
def wrapring(rx,ry,h,matid,wave):
    off=len(vs)
    for i,p in enumerate(rim):
        x,y=outline(p.x*rx,p.y*ry)
        ripple=wave*(.49*sin(i*1.34)+.68*cos(.83*i)+.41*sin(2.38*i))
        if rx>1.075:
            flare=(abs(x)/62*abs(y)/47)**3
            x*=1+.087*flare
            y*=1+.077*flare
            ripple+=flare*(4.6*sin(.3*x)+2*cos(y*.52))
        if h>=10.8:
            ripple+=.27*sin(.38*x+.41*y)+.19*cos(.58*y-.12*x)
            ripple-=1.25*math.exp(-((y+2.1*sin(.1*x))/4.3)**2)
        vs.append((x,y,h+ripple))
    if off:
        for i in range(n):
            a=off+i;b=off+(i+1)%n
            fs.append((a-n,b-n,b,a))
            ids.append(matid)
wrapring(.94,.94,-10.6,0,.23)
wrapring(1,1,-8,0,.52)
wrapring(1.034,1.027,-3.2,0,.92)
wrapring(1.125,1.145,-2.3,1,1.85)
wrapring(1.118,1.137,-2.05,1,1.81)
wrapring(1.092,1.115,-1.98,0,1.75)
wrapring(1.081,1.106,-2.12,2,1.7)
wrapring(1.034,1.027,-2.65,0,.93)
wrapring(1.01,1.01,6.1,0,.91)
wrapring(.979,.977,9.8,0,.54)
wrapring(.945,.947,10.86,0,.18)
for j in range(1,8):
    wrapring(.945*(1-j/8),.947*(1-j/8),10.95,0,.10)
fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
ids.extend([0,0])
film=mesh(asset,"Vakum | Lipatan dan segel",vs,fs,[wrap,edge,shine],ids,root,True)
film.visible_shadow=False
glints=[]
for line in [[(-45,28),(-39,32),(-36,34),(-25,35),(-15,35)],[(9,33),(15,35),(32,36),(39,35)],
             [(-46,-31),(-42,-34),(-39,-35),(-32,-35)],[(-50,20),(-51,13),(-51,8),(-49,1)],
             [(44,-20),(48,-12),(49,-4),(48,5),(50,16)],[(12,-37),(25,-36),(30,-34),(35,-33)]]:
    stroke(line,.47,shine,lambda x,y:11.64,glints)
for line in [[(-49,-4),(-37,-1),(-29,2),(-23,2)],[(14,4),(25,1),(31,-1),(43,-3)],
             [(-7,1),(-11,-8),(-13,-12),(-18,-23)],[(5,14),(3,20),(-1,30),(-6,36)]]:
    stroke(line,.61,edge,lambda x,y:11.48,glints)
for i in range(30):
    x=random.uniform(-47,47)
    y=random.choice((-1,1))*random.uniform(28,36)
    length=random.uniform(2,8)
    stroke([(x,y),(x+length*.6,y+.42),(x+length,y+1.72)],.14,edge,lambda x,y:11.33,glints)
join_strokes("Pantulan | Kerut halus",glints).visible_shadow=False
studio(hero,stage,(0,0,0),(58,-125,209),174)

# A separate linked copy illustrates a right-hand return above the front rim.
demo=bpy.data.scenes.new("02 | Kembalikan 1")
scene_setup(demo)
demo.frame_start,demo.frame_end=1,40
demo.render.resolution_x,demo.render.resolution_y=1280,860
setc=collection(demo,"Pratinjau | Rak freezer")
moving=collection(demo,"Gerak | Tangan ke rak")
def packet_copy(c,name):
    holder=obj(c,name)
    for source in asset.objects:
        if source==root: continue
        linked=source.copy()
        linked.data=source.data
        linked.parent=holder
        c.objects.link(linked)
    return holder
blue=material("Freezer | Dinding","d7e6e8")
steel=material("Freezer | Bibir","71848a")
liner=material("Freezer | Dasar","96b6bd")
skin=material("Rig | Telapak","c4936c")
sleeve=material("Rig | Lengan","263e4a")
box(setc,"Rak",(0,0,-19),(445,169,16),liner,2)
for x in (-219,-71,71,219):
    box(setc,"Pembatas",(x,0,3),(5,169,28),blue,1)
for y in (83,-83):
    box(setc,"Dinding",(0,y,54),(444,10,142),blue,1)
    box(setc,"Bibir",(0,y,126),(448,13,5),steel,1.7)
for x in (-146,146):
    holder=packet_copy(setc,"Paket rak")
    holder.location.x=x*scale
box(setc,"Lantai",(0,-125,-120),(1500,1400,6),steel)
hand=obj(moving,"Telapak | R15")
for name,p,size,mat in [("Tangan",(0,1,-44),(70,75,60),skin),("Lengan",(0,-83,-61),(74,94,71),sleeve)]:
    part=box(moving,name,p,size,mat,8)
    part.parent=hand
packet=packet_copy(moving,"Kembalikan | Daging kanan")
for marker,frame in [("Dipegang",1),("Angkat",7),("Lewati bibir",16),("Turunkan",22),("Masuk rak",31)]:
    demo.timeline_markers.new(marker,frame=frame)
def ease(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)
for frame in range(1,41):
    reach=ease((frame-7)/10)
    release=ease((frame-16)/6)
    withdraw=ease((frame-18)/10)
    drop=ease((frame-22)/9)
    above=V((70-54*reach,-191+119*reach,154+64*ease((frame-7)/6)))
    packet.location=above.lerp(V((0,0,194)),release)*(1-drop)*scale
    packet.rotation_euler=(.1*reach*(1-release),-.05*reach*(1-release),.15*(1-reach))
    hand.location=above.lerp(V((70,-191,154)),withdraw)*scale
    hand.rotation_euler.x=.1*reach*(1-withdraw)
    for o in (packet,hand):
        o.keyframe_insert(data_path="location",frame=frame)
        o.keyframe_insert(data_path="rotation_euler",frame=frame)
studio(demo,setc,(0,-74,70),(105,-226,680),595)
demo.frame_set(1)

for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=="VIEW_3D":
            space=area.spaces.active
            space.region_3d.view_perspective=option(bpy.types.RegionView3D,"view_perspective","CAMERA")
            space.region_3d.view_camera_zoom=8
            space.overlay.show_overlays=False
            space.shading.color_type=option(bpy.types.View3DShading,"color_type","MATERIAL")
            space.shading.show_xray=False
            space.shading.type=option(bpy.types.View3DShading,"type","MATERIAL")
bpy.context.view_layer.update()
print("Asset triangles",sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in asset.objects if o.type=="MESH"))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/"Daging_Sapi_Vakum_R2.blend"))
hero.render.filepath=str(folder/"Daging_R2.png")
bpy.ops.render.render(write_still=True,scene=hero.name)
demo.render.resolution_percentage=40
demo.cycles.samples=5
bpy.context.window.scene=demo
for frame in (5,16,19,34):
    demo.frame_set(frame)
    demo.render.filepath=str(folder/f"Gerak_{frame}.png")
    bpy.ops.render.render(write_still=True,scene=demo.name)
