"""Build the local, editable grinder animation from the two original Blender files."""
import bpy
import math
import random
import sys
from pathlib import Path
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

assert bpy.app.background and not bpy.data.filepath
folder=Path(__file__).resolve().parent
base=folder.parent
pi=math.pi
sin,cos=math.sin,math.cos
random.seed(71)
s=bpy.context.scene
for ob in list(s.objects):
    bpy.data.objects.remove(ob,do_unlink=True)
s.name="Penggiling R2 | Dua bungkus"
s.render.fps=24
s.frame_start,s.frame_end=1,380
try:
    s.render.engine="CYCLES"
except TypeError as exc:
    print(exc)
s.cycles.samples=12
s.cycles.use_denoising=True
s.cycles.max_bounces=4
s.render.resolution_x,s.render.resolution_y=1000,640
s.render.resolution_percentage=100

def enum(t,prop,value):
    return next(i.identifier for i in t.bl_rna.properties[prop].enum_items if i.identifier==value)

s.render.image_settings.file_format=enum(bpy.types.ImageFormatSettings,"file_format","PNG")
s.world.use_nodes=True
bg=next(n for n in s.world.node_tree.nodes if n.type=="BACKGROUND")
bg.inputs[0].default_value=(.67,.78,1,1)
bg.inputs[1].default_value=.32

def group(name):
    c=bpy.data.collections.new(name)
    s.collection.children.link(c)
    return c

machine=group("01 | Mesin dan panel")
cutting=group("02 | Talenan dan irisan sapi R2")
mince=group("03 | Gilingan dan mangkuk")
setc=group("04 | Meja dan latar")
studio=group("05 | Kamera dan lampu")

def make(c,name,data=None):
    o=bpy.data.objects.new(name,data)
    c.objects.link(o)
    if data is None: o.empty_display_size=.04
    return o

def rgb(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1,)

def mat(name,h,r=.42,metal=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.diffuse_color=rgb(h)
    bs=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value=rgb(h)
    bs.inputs["Metallic"].default_value=metal
    bs.inputs["Roughness"].default_value=r
    return m

def mesh(c,name,vs,fs,m,loc=(0,0,0)):
    data=bpy.data.meshes.new(name)
    data.from_pydata(vs,[],fs)
    data.update()
    data.materials.append(m)
    o=make(c,name,data)
    o.location=loc
    return o

def bevel(o,w):
    m=o.modifiers.new("Sudut halus",enum(bpy.types.Modifier,"type","BEVEL"))
    m.width=w
    m.segments=3
    return o

def box(c,name,at,size,m,w=0):
    vs=[(x*size[0]/2,y*size[1]/2,z*size[2]/2) for z in (-1,1)
        for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    fs=[(3,2,1,0),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)]
    o=mesh(c,name,vs,fs,m,at)
    return bevel(o,w) if w else o

def lathe(c,name,at,profile,m,n=64):
    vs=[(max(.00005,r)*cos(2*pi*i/n),max(.00005,r)*sin(2*pi*i/n),z)
        for r,z in profile for i in range(n)]
    fs=[]
    for j in range(len(profile)-1):
        for i in range(n):
            a,b=j*n+i,j*n+(i+1)%n
            fs.append((a,b,b+n,a+n))
    o=mesh(c,name,vs,fs,m,at)
    for p in o.data.polygons: p.use_smooth=True
    return o

def key(o,attr,v,f):
    setattr(o,attr,v)
    o.keyframe_insert(data_path=attr,frame=f)

def append(path,names):
    with bpy.data.libraries.load(str(path)) as (_,out): out.objects=names
    return out.objects

def subset(c,src,name,faces,center=(0,0,0)):
    ids=sorted(set(i for f in faces for i in f.vertices))
    lut={v:i for i,v in enumerate(ids)}
    ob=mesh(c,name,[src.data.vertices[i].co-V(center) for i in ids],
            [tuple(lut[j] for j in f.vertices) for f in faces],src.data.materials[0])
    for m in list(src.data.materials)[1:]: ob.data.materials.append(m)
    for p,old in zip(ob.data.polygons,faces):
        p.material_index=old.material_index
        p.use_smooth=old.use_smooth
    return ob

steel=mat("Baja satin","abb6b9",.29,.79)
black=mat("Karet antrasit","202729",.42)
ivory=mat("Porselen","fff4dc",.23)
teal=mat("Garis email","126b68",.27)
red=mat("Tombol merah","c52021",.24)
skin=mat("Lengan","d4a476")
wood=mat("Kayu akasia","ca884b",.53)
tile=mat("Keramik hijau pucat","a6c0bb",.41)
grout=mat("Nat","688385")
meats=[mat("Giling | "+h,h,.39) for h in ["b13a45","ce6262","ad3341","d5756a","bf4852","df9483"]]

body,table=append(next(base.glob("*R2_Interior.blend")),["Station_Grinder","Bench_Grinder"])
station=subset(machine,body,"Gilingan | Rangka asli",
               [p for p in body.data.polygons if p.material_index not in (5,6)])
bench=make(setc,"Meja stainless",table.data)
bench.location=(-.195,.017,-.89)
box(setc,"Dinding",(-.1,.61,.45),(5,.05,4),grout)
for i in range(-6,7):
    for j in range(-2,6):
        box(setc,"Ubin",(i*.325,.568,.325*j),(.322,.035,.322),tile,.0028)
box(setc,"Lantai",(0,0,-.914),(8,8,.04),grout)
box(cutting,"Talenan",(-.964,-.174,.009),(.35,.404,.018),wood,.008)
box(cutting,"Alas cadangan",(.584,-.144,.006),(.346,.406,.012),teal,.005)

# Native grinder coordinates in metres. The large actuator is separate from
# the two 30 mm radius pilot lights even though the original red mesh is shared.
def cap(name,x,y,z,r,h,m):
    o=lathe(machine,name,(x,y,z),[(0,0),(r*.94,0),(r,.002),(r,h-.003),(r*.94,h),(0,h)],m)
    o.rotation_euler.x=pi/2
    return o

button=cap("TEKAN | Tombol utama",.04,-.334,.431,.044,.043,red)
for frame,y in [(1,-.334),(220,-.334),(223,-.314),(226,-.314),(229,-.334)]:
    key(button,"location",(.04,y,.431),frame)

def point_light(name,at,col):
    l=bpy.data.lights.new(name,enum(bpy.types.Light,"type","POINT"))
    l.color=col
    l.shadow_soft_size=.032
    make(machine,name,l).location=at
    return l

start,stop=232,352
for label,x,off,on,col,times in [
    ("Proses",.299,"51131b","ff2716",(1,.024,.009),[(1,0),(231,0),(232,1),(351,1),(352,0)]),
    ("Selesai",.209,"104833","19fa79",(.018,1,.19),[(1,0),(351,0),(352,1)])]:
    ring=cap("Lis | "+label,x,-.285,.463,.035,.019,black)
    m=mat("Indikator "+label,off,.22)
    cap("Lensa | "+label,x,-.303,.463,.029,.014,m)
    node=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    node.inputs["Emission Color"].default_value=rgb(on)
    light=point_light("Cahaya | "+label,(x,-.342,.463),col)
    for frame,k in times:
        key(node.inputs["Emission Strength"],"default_value",4.8*k,frame)
        key(light,"energy",.19*k,frame)

# Preserve the same actual slice mesh and its corresponding marbling through
# pickup, flight, landing and compression. No substitute cubes in the funnel.
raw=append(base/"Daging_R2"/"Daging_Sapi_Vakum_R2.blend",
           ["Irisan "+i for i in "ABCD"]+["Marbling | Urat bercabang",
           "Vakum | Lipatan dan segel","Pantulan | Kerut halus"])
cuts,veins=raw[:4],raw[4]
board=V((-.964,-.174,.046))
def on_board(o,second,offset):
    # Keep the wrapped second packet together as it passes in front of the motor.
    path=[(1,board)]
    if second:
        spare=board+V((1.548,.03,-.006))
        path=[(1,spare),(94,spare),(101,(.37,-.60,.24)),
              (106,(-.28,-.66,.28)),(111,(-.79,-.56,.20)),(116,board)]
    for frame,location in path:
        key(o,"location",V(location)+offset,frame)
        key(o,"rotation_euler",(0,0,-pi/2),frame)
        key(o,"scale",(.95,)*3,frame)

for second,f in enumerate([1,116]):
    wrap=make(cutting,"Buka plastik | "+str(second+1))
    for source in raw[5:]:
        layer=make(cutting,source.name,source.data)
        layer.visible_shadow=False
        layer.parent=wrap
        for attr in ("hide_render","hide_viewport"):
            key(layer,attr,False,f+9)
            key(layer,attr,True,f+10)
    on_board(wrap,second,V())
    for step,x,z,angle,k in [(4,.054,.084,-.36,.84),(8,.23,.21,-1.1,.33),(10,.39,.28,-1.4,.01)]:
        key(wrap,"location",board+V((x,-x*.86,z)),f+step)
        key(wrap,"rotation_euler",(angle,0,-pi/2),f+step)
        key(wrap,"scale",(.95*k,.95*k,.95*k),f+step)
trees=[BVHTree.FromPolygons([v.co for v in ob.data.vertices],
       [p.vertices[:] for p in ob.data.polygons]) for ob in cuts]
vein_faces=[[] for _ in cuts]
for p in veins.data.polygons:
    idx=min(range(4),key=lambda i:trees[i].find_nearest(p.center)[3])
    vein_faces[idx].append(p)
order=[2,0,3,1,1,3,0,2]
feed_arm=box(cutting,"Lengan | Masukkan irisan",(0,0,0),(.121,.52,.12),skin,.014)
def reach(frame,tip,angle):
    key(feed_arm,"rotation_euler",(angle,0,0),frame)
    key(feed_arm,"location",V(tip)-V((0,.26*cos(angle),.26*sin(angle))),frame)

for slot,idx in enumerate(order):
    orig=cuts[idx]
    center=sum((V(c) for c in orig.bound_box),V())/8
    center.z=0
    label="ABCD"[idx]+str(1+slot//4)
    holder=make(cutting,"Irisan "+label)
    holder["Urutan"]=slot+1
    steak=subset(cutting,orig,"Sapi "+label,list(orig.data.polygons),center)
    vein=subset(cutting,veins,"Marbling "+label,vein_faces[idx],center)
    steak.parent=vein.parent=holder
    deck=board+V((center.y,-center.x,0))*.95
    lane=0 if slot in (0,7) else (-1 if slot%2 else 1)
    level=(slot+1)//2
    rest=V((-.253,lane*.076,.842+.051*level))
    yaw=.1+(.20 if slot%2 else -.16)
    def pose(f,pos,rot,scale=(.95,.95,.95)):
        key(holder,"location",pos,f)
        key(holder,"rotation_euler",rot,f)
        key(holder,"scale",scale,f)
    init=(0,0,-pi/2)
    on_board(holder,slot>=4,deck-board)
    f=10+slot*20+(26 if slot>=4 else 0)
    pose(f,deck,init)
    pose(f+4,deck+V((0,0,.18)),(.10,-.11,-1.43))
    pose(f+10,(-.702,-.10,.96),(.18,-.36,-.75))
    pose(f+14,(-.36,-.035,1.16),(.17,-.14,-.22))
    pose(f+17,rest+V((0,0,1.112-rest.z)),(.12,.04,yaw))
    pose(f+20,rest,(.04,-.04,yaw))
    pose(f+23,rest+V((0,0,.006)),(0,0,yaw))
    pose(f+26,rest,(0,0,yaw))
    if slot==0:
        reach(f-6,deck+V((0,-1.3,.16)),-.15)
    reach(f,deck+V((0,-.036,.075)),-.36)
    reach(f+4,deck+V((0,-.036,.25)),-.19)
    reach(f+10,(-.706,-.158,.99),.5)
    reach(f+14,(-.36,-.097,1.17),.37)
    reach(f+17,(-.30,-.25,1.10),.21)
    if slot==3:
        reach(f+20,(.19,-1.26,.45),.08)
    elif slot==7:
        reach(f+19,(-.78,-.53,.51),.08)
    else:
        reach(f+18.5,(-.79,-.46,.68),.13)
    # All layers descend together; each one folds only as it reaches the throat.
    for j in range(0,121,2):
        u=min(1,max(0,(j-12*slot)/27))
        down=min(.051*level,j*.0024)
        z=rest.z-down-.169*u
        k=1-.999*u*u
        turn=.006*j+.75*u
        pose(start+j,(-.253-rest.y*(1-u)*sin(turn)+.009*sin(j*.18),rest.y*(1-u)*cos(turn),z),
             (.06*sin(j*.4),.075*sin(j*.31)+u*.99,yaw+turn),
             (.95*k,.95*k,.95*k*(1-u*.6)))

# Bring the second packet around the outside edge of the grinder.
for f,loc in [(92,(.58,-.65,.18)),(94,(.584,-.265,.096)),
              (101,(.37,-.721,.296)),(106,(-.28,-.781,.336)),
              (111,(-.79,-.681,.256)),(116,(-.964,-.295,.102)),
              (120,(-.91,-.35,.18)),(124,(-.73,-.46,.27))]:
    reach(f,loc,-.24)

# A separate production bowl moves onto the pad after the eighth slice.
holder=make(mince,"Mangkuk | Dudukan")
bowl=lathe(mince,"Mangkuk produksi",(0,0,0),[(0,0),(.076,0),(.081,.006),(.083,.015),
    (.12,.038),(.149,.061),(.17,.092),(.18,.112),(.18,.119),(.177,.121),(.17,.119),
    (.164,.105),(.143,.069),(.105,.04),(.07,.022),(0,.019)],ivory)
bowl.parent=holder
for h,r in [(.096,.173),(.105,.177)]:
    band=lathe(mince,"Lis hijau",(0,0,0),[(r-.002,h-.003),(r+.001,h),(r+.002,h+.003)],teal)
    band.parent=holder
for f,loc in [(1,(-.969,.215,0)),(200,(-.969,.215,0)),(205,(-.78,-.03,.179)),
              (211,(-.625,-.046,.101)),(216,(-.597,0,.067))]:
    key(holder,"location",loc,f)
    if f>1:
        reach(f,V(loc)+V((.069,-.151,.073)),-.23)
reach(197,(-.9,-.3,.22),-.23)
reach(222,(-.52,-1.66,.06),-.22)
for attr in ("hide_render","hide_viewport"):
    key(feed_arm,attr,False,222)
    key(feed_arm,attr,True,223)

# A square-ended arm presses the red cap and releases it before the motor runs.
arm=box(machine,"Lengan | Tekan",(0,0,0),(.135,.51,.138),skin,.015)
for f,y,z in [(210,-1.6,.31),(217,-.86,.36),(220,-.632,.431),(223,-.612,.431),(226,-.612,.431),
              (229,-.632,.431),(232,-.86,.35),(240,-1.6,.12)]:
    key(arm,"location",(-.003,y,z-.025),f)
for f,value in [(1,True),(210,True),(211,False),(237,False),(238,True)]:
    for attr in ("hide_render","hide_viewport"): key(arm,attr,value,f)

def tube(name,points,r,m):
    data=bpy.data.curves.new(name,"CURVE")
    data.dimensions=enum(bpy.types.Curve,"dimensions","3D")
    data.bevel_depth=r
    data.bevel_resolution=2
    data.use_fill_caps=True
    sp=data.splines.new(enum(bpy.types.Spline,"type","POLY"))
    sp.points.add(len(points)-1)
    for p,co in zip(sp.points,points): p.co=(*co,1)
    data.materials.append(m)
    return make(mince,name,data)

# A continuous bed of coiled mince grows from the bottom to the rim.
heap=make(mince,"Gilingan | Isi bertahap")
heap.location=(-.597,0,.087)
key(heap,"scale",(0,0,0),start+8)
core=lathe(mince,"Dasar gilingan",(0,0,0),[(0,0),(.059,0),(.108,.025),(.139,.056),
    (.151,.085),(.134,.106),(.063,.125),(0,.128)],meats[0])
core.parent=heap
for i in range(59):
    angle=2.39996*i
    d=math.sqrt(i/59)
    points=[]
    for j in range(24):
        a=j/23*pi*1.76
        x=.135*d*cos(angle)+.019*cos(a+angle)
        y=.135*d*sin(angle)+.018*sin(a+angle)
        z=.133-.043*d*d+.006*sin(a*2+angle)
        points.append((x,y,z))
    coil=tube("Gulung %02d"%i,points,.0086,meats[random.randrange(6)])
    coil.parent=heap
for f in range(start+10,stop+1,2):
    u=max(.001,min(1,(f-start-9)/109))
    key(heap,"scale",(u**.42,u**.42,u**.79),f)

# Animate real curve points, not a stretched static bundle. Natural stagger
# at each perforation, curl on impact, then the last short tails break free.
for col in range(-2,3):
    for row in range(-2,3):
        if abs(row)==2 and abs(col)==2: continue
        k=(col+2)*5+row+2
        source=V((-.522,.042*col,.411+.042*row))
        strand=tube("Lubang %02d"%k,[source]*18,.009,meats[k%5])
        data=strand.data
        delay=k%4
        for f,val in [(1,0),(start+2+delay,0),(start+12+delay,1)]:
            key(data,"bevel_factor_end",val,f)
        for f,val in [(1,0),(stop-12+delay,0),(stop-3+delay,1)]:
            key(data,"bevel_factor_start",val,f)
        for f in range(start,stop+1,3):
            u=max(.001,min(1,(f-start-9)/109))
            phase=k*1.6+f*.18
            dest=V((-.597+.04*cos(phase),.047*sin(phase),.084+.133*u**.79))
            for j,pt in enumerate(data.splines[0].points):
                v=j/17
                pos=source.lerp(dest,v)
                pos.x-=.037*sin(pi*v)+.005*v*sin(phase+v*13)
                pos.y+=.007*v*sin(v*15-phase)
                pos.z=source.z+(dest.z-source.z)*v*v+.006*v*cos(phase+v*9)
                key(pt,"co",(*pos,1),f)

def aim(o,pos,target):
    o.location=pos
    o.rotation_euler=(V(target)-V(pos)).to_track_quat("-Z","Y").to_euler()
for name,pos,energy,size,tint in [
        ("Jendela",(-1.7,-2.3,3.1),165,2.2,(1,.88,.74)),
        ("Atas",(.93,.12,2.32),88,1.55,(.81,.9,1)),
        ("Pantulan",(-2.1,.12,1.17),44,1.1,(1,.92,.82))]:
    data=bpy.data.lights.new(name,enum(bpy.types.Light,"type","AREA"))
    data.energy,data.size,data.color=energy,size,tint
    aim(make(studio,name,data),pos,(-.2,0,.42))

def shot(name,frame,pos,target,width):
    data=bpy.data.cameras.new(name)
    data.type=enum(bpy.types.Camera,"type","ORTHO")
    data.ortho_scale=width
    cam=make(studio,name,data)
    aim(cam,pos,target)
    s.timeline_markers.new(name,frame=frame).camera=cam
    return cam

s.camera=shot("01 | Irisan utuh",1,(-.95,-2.5,4.24),(-.28,-.05,.411),2.29)
shot("01b | Masuk corong",165,(-1.12,-1.23,3.32),(-.52,-.036,.83),1.53)
shot("02 | Pasang mangkuk",195,(-2.26,-2.58,1.73),(-.314,0,.385),1.85)
shot("03 | Tombol merah",215,(1.43,-2.4,1.48),(.115,-.32,.433),.93)
shot("04 | Proses",238,(-2.30,-2.72,1.83),(-.21,0,.47),1.86)
shot("05 | Serat daging",276,(-1.85,-.94,.88),(-.555,0,.265),.934)
shot("06 | Selesai",331,(-2.30,-2.72,1.83),(-.21,0,.47),1.86)
for f,name in [(start,"MERAH | Motor aktif"),(stop,"HIJAU | Mangkuk siap"),(107,"Paket kedua")]:
    s.timeline_markers.new(name,frame=f)
for area in bpy.context.screen.areas:
    if area.type=="VIEW_3D":
        space=area.spaces.active
        space.overlay.show_overlays=False
        space.region_3d.view_perspective=enum(bpy.types.RegionView3D,"view_perspective","CAMERA")
        space.shading.type=enum(bpy.types.View3DShading,"type","MATERIAL")
s.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/"Penggiling_Daging_R2.blend"))
if "--" in sys.argv:
    s.render.resolution_percentage=62
    s.cycles.samples=5
    for f in map(int,sys.argv[sys.argv.index("--")+1:]):
        s.frame_set(f)
        s.render.filepath=str(folder/f"R2_{f:03}.png")
        bpy.ops.render.render(write_still=True)
