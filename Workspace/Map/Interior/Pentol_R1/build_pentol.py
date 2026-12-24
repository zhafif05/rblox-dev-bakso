"""One editable 8.4 second shaping cycle. Run with Blender --background --factory-startup."""
from pathlib import Path
from math import sin, cos, pi, sqrt, exp
from mathutils import Vector as V, Matrix, Quaternion
import bpy, random, sys

assert bpy.app.background and not bpy.data.filepath
folder=Path(__file__).resolve().parent
interior=folder.parent
rand=random.Random(61)
s=bpy.context.scene
for ob in list(s.objects):
    bpy.data.objects.remove(ob,do_unlink=True)
s.name="Pentol R1 | Ambil · Bulatkan · Taruh"
s.frame_start,s.frame_end,s.render.fps=1,252,30
try:
    s.render.engine="CYCLES"
except TypeError as e:
    raise RuntimeError(str(e))
s.cycles.samples=16
s.cycles.max_bounces=3
s.cycles.use_denoising=True
s.render.resolution_x,s.render.resolution_y=1280,800
s.render.resolution_percentage=100

def enum(t,prop,name):
    return next(i.identifier for i in t.bl_rna.properties[prop].enum_items if i.identifier==name)

def group(name):
    c=bpy.data.collections.new(name)
    s.collection.children.link(c)
    return c

rig=group("01 | Koki · lengan kotak")
food=group("02 | Pentol · adonan ke bola")
stock=group("03 | Mangkuk giling R2")
tray=group("04 | Nampan dan dua pentol")
stage=group("05 | Station_Shaping dan dapur")
studio=group("06 | Kamera dan pencahayaan")

def make(c,name,data=None,parent=None,at=(0,0,0)):
    ob=bpy.data.objects.new(name,data)
    c.objects.link(ob)
    ob.parent=parent
    ob.location=at
    if data is None: ob.empty_display_size=.028
    return ob

def key(o,prop,value,f):
    setattr(o,prop,value)
    o.keyframe_insert(data_path=prop,frame=f)

def rgb(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1,)

def mat(name,h,rough=.43,metal=0,grain=None):
    m=bpy.data.materials.new(name)
    m.diffuse_color=rgb(h)
    m.use_nodes=True
    nt=m.node_tree
    bs=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value=rgb(h)
    bs.inputs["Roughness"].default_value=rough
    bs.inputs["Metallic"].default_value=metal
    if grain:
        low,high,freq,amount=grain
        coord=nt.nodes.new("ShaderNodeTexCoord")
        noise=nt.nodes.new("ShaderNodeTexNoise")
        ramp=nt.nodes.new("ShaderNodeValToRGB")
        bump=nt.nodes.new("ShaderNodeBump")
        coord.location=(-980,210)
        noise.location=(-765,210)
        ramp.location=(-520,255)
        bump.location=(-510,-60)
        noise.inputs["Scale"].default_value=freq
        noise.inputs["Detail"].default_value=4
        for el,col,u in zip(ramp.color_ramp.elements,(low,high),(.27,.73)):
            el.color,el.position=rgb(col),u
        bump.inputs["Strength"].default_value=amount
        bump.inputs["Distance"].default_value=.0013
        for a,b in [(coord.outputs["Generated"],noise.inputs["Vector"]),
                    (noise.outputs[0],ramp.inputs[0]),(ramp.outputs[0],bs.inputs["Base Color"]),
                    (noise.outputs[0],bump.inputs["Height"]),(bump.outputs[0],bs.inputs["Normal"])]:
            nt.links.new(a,b)
    return m

def mesh(c,name,vs,fs,m,at=(0,0,0),parent=None,smooth=False):
    data=bpy.data.meshes.new(name)
    data.from_pydata(vs,[],fs)
    data.materials.append(m)
    data.update()
    if smooth:
        for p in data.polygons: p.use_smooth=True
    return make(c,name,data,parent,at)

def box(c,name,at,size,m,w=0,parent=None):
    vs=[(x*size[0]/2,y*size[1]/2,z*size[2]/2) for z in (-1,1)
        for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    fs=[(3,2,1,0),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)]
    o=mesh(c,name,vs,fs,m,at,parent)
    if w:
        mod=o.modifiers.new("Tepi lembut",enum(bpy.types.Modifier,"type","BEVEL"))
        mod.width,mod.segments=w,4
        mod.harden_normals=True
    return o

def orb(c,name,at,size,m,parent=None,n=20,shape=None):
    vs,fs=[],[]
    for j in range(n//2+1):
        a=pi*(.0001+.9998*j/(n//2)-.5)
        for i in range(n):
            b=2*pi*i/n
            v=V((cos(a)*cos(b),cos(a)*sin(b),sin(a)))
            vs.append((shape(v) if shape else v)*V(size))
            if j:
                k,l=(j-1)*n+i,(j-1)*n+(i+1)%n
                fs.append((k,l,l+n,k+n))
    fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
    return mesh(c,name,vs,fs,m,at,parent,True)

def cord(c,name,points,r,m,parent=None):
    data=bpy.data.curves.new(name,"CURVE")
    data.dimensions=enum(bpy.types.Curve,"dimensions","3D")
    data.bevel_depth,data.bevel_resolution,data.use_fill_caps=r,2,True
    spline=data.splines.new(enum(bpy.types.Spline,"type","POLY"))
    spline.points.add(len(points)-1)
    for p,v in zip(spline.points,points): p.co=(*v,1)
    data.materials.append(m)
    return make(c,name,data,parent)

def source(path,names):
    with bpy.data.libraries.load(str(path)) as (_,out):
        out.objects=names
    return out.objects

skin=mat("Lengan | Sawo matang","e1a36c",.49)
cream=mat("Seragam | Gading","fff5db")
dark=mat("Mata","2d2321")
teal=mat("Celemek | Hijau botol","0b514f",.62)
hem=mat("Jahitan hijau","24807a")
rust=mat("Setangan | Cabai","b22a21")
gold=mat("Kancing kuningan","e9ae55",.3,.53)
steel=mat("Nampan | Baja satin","b6c4c5",.31,.78)
rim=mat("Nampan | Bibir poles","e0e9ea",.2,.84)
cloth=mat("Alas | Tenun","165f5b",.69)
tile=mat("Ubin","afcac1",.34)
grout=mat("Nat ubin","799792")
meat=mat("Adonan sapi segar","b86053",.38,grain=("86302e","e59780",11,.34))
lean=mat("Urat halus","edb798",.45)
red=mat("Cincangan","933a36",.4)
pink=mat("Serabut","cf7367",.44)

# The original worktop and the same porcelain production bowl as in the grinder.
bench=source(next(interior.glob("*R2_Interior.blend")),["Station_Shaping"])[0]
make(stage,"Station_Shaping",bench.data,at=(0,0,-.89))
box(stage,"Dinding",(0,1.18,.15),(5,.04,3),grout)
for i in range(-5,6):
    for j in range(-4,6):
        box(stage,"Keramik",(i*.235,1.148,j*.235),(.232,.018,.232),tile,.002)
box(stage,"Lantai",(0,0,-.909),(5,5,.038),grout)
box(stage,"Alas kerja",(0,.038,.003),(1.194,.527,.006),cloth,.003)
for y in (-.201,-.189,.264,.276):
    box(stage,"Tenun",(0,y,.0062),(1.175,.004,.0005),cream)

bx,by=.32,.052
bowl=make(stock,"Mangkuk dari penggiling",at=(bx,by,.006))
for orig in source(interior/"Penggiling_R2"/"Penggiling_Daging_R2.blend",
                   ["Mangkuk produksi","Lis hijau","Lis hijau.001"]):
    make(stock,orig.name+" R2",orig.data,bowl)

# A shallow formed tray with a continuous rounded lip, recess and rolled edge.
tx,ty=-.303,.046
vs,fs=[],[]
profile=[(.218,.147,.006),(.235,.164,.009),(.25,.179,.048),(.253,.182,.052),
         (.253,.182,.056),(.25,.179,.058),(.245,.174,.058),(.243,.172,.054),
         (.228,.157,.022),(.22,.149,.017),(.214,.143,.017)]
for j,(w,h,z) in enumerate(profile):
    rad=.026
    for k,(x,y) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
        for i in range(9):
            a=pi/2*(k+i/8)
            vs.append((x*(w-rad)+rad*cos(a),y*(h-rad)+rad*sin(a),z))
    if j:
        for i in range(36):
            a,b=(j-1)*36+i,(j-1)*36+(i+1)%36
            fs.append((a,b,b+36,a+36))
fs.extend([tuple(reversed(range(36))),tuple(range(len(vs)-36,len(vs)))])
pan=mesh(tray,"Nampan pentol mentah",vs,fs,steel,(tx,ty,0),smooth=True)
pan.data.materials.append(rim)
for p in pan.data.polygons:
    if 2*36<=p.index<7*36: p.material_index=1
    if len(p.vertices)>4: p.use_smooth=False

def ease(x):
    x=min(1,max(0,x))
    return x*x*(3-2*x)

def between(f,a,b): return ease((f-a)/(b-a))

def track(f,keys):
    for (a,x),(b,y) in zip(keys,keys[1:]):
        if f<=b: return V(x).lerp(V(y),between(f,a,b))
    return V(keys[-1][1])

# Shallow scoop depression and a local change in height as a portion leaves.
heap=make(stock,"Adonan tersisa",parent=bowl,at=(0,0,.021))
def mound(v):
    x,y,z=v
    return V((x*(1+.18*z),y*(1+.18*z),z+.047*sin(14*x)*cos(8*y)))
base=orb(stock,"Isi mangkuk",(0,0,.058),(.144,.144,.072),meat,heap,64,mound)
for f,v in [(1,1),(31,1),(48,.9),(252,.9)]: key(heap,"scale",(1,1,v),f)
for i in range(69):
    d=sqrt((i+.4)/69)
    a=i*2.399963
    points=[]
    for j in range(17):
        q=j/16*4.8+a
        x,y=.132*d*cos(a)+.014*cos(q),.132*d*sin(a)+.014*sin(q)
        z=.061+.072*sqrt(max(.06,1-(x*x+y*y)/.024))+.004*sin(3*q+i)
        points.append((x,y,z))
    cord(stock,"Gilingan",points,.0065,[meat,pink,red,meat,meat][i%5],heap)

# One continuous mesh. Its irregular lobes, surface flecks and fine strands all
# follow the same local space while the player works the meat into a sphere.
radius=.06
def finish(v):
    x,y,z=v
    return v*(1+.016*sin(8*x+4*y)*cos(9*z-2*x)+.009*sin(17*y-5*z)*cos(13*x))

def rough(v):
    x,y,z=v
    r=1+.13*sin(5*x+4*y)*cos(6*z-2*x)+.086*sin(11*y-3*z)*cos(8*x)+.058*sin(13*z+4*y)*cos(15*x)
    return V((1.17*x+.095*z,.997*y,.87*z))*r

def flake_set(c,parent,name,seed):
    rng=random.Random(seed)
    vs,fs,ids,loose=[],[],[],[]
    for i in range(66):
        p=V((rng.uniform(-1,1),rng.uniform(-1,1),rng.uniform(-1,1))).normalized()
        a=p.orthogonal().normalized()
        a=Quaternion(p,rng.random()*pi)@a
        b=p.cross(a)
        k=len(vs)
        size=rng.uniform(.03,.091)
        for u,v,t in [(-1,0,0),(.1,-.56,0),(1,.15,0),(.22,.6,0),(0,0,.29),(0,0,-.7)]:
            q=(p+(u*a+v*b)*size).normalized()
            vs.append((finish(q)+p*t*size)*radius)
            loose.append((rough(q)+p*t*size)*radius)
        for j in range(4):
            fs.extend([(k+j,k+(j+1)%4,k+4),(k+(j+1)%4,k+j,k+5)])
            ids.extend([i%3]*2)
    o=mesh(c,name,vs,fs,lean,parent=parent)
    for m in [red,pink]: o.data.materials.append(m)
    for p,i in zip(o.data.polygons,ids): p.material_index=i
    return o,loose

for i,x in enumerate([tx-.121,tx+.121]):
    rest=make(tray,"Pentol "+str(i+1),at=(x,ty-.059,.077))
    rest.rotation_euler.z=i*2.2+.46
    orb(tray,"Pentol mentah",(0,0,0),(radius,)*3,meat,rest,48,finish)
    flake_set(tray,rest,"Urat",i+8)

portion=make(food,"03 | Satu takaran")
ball=orb(food,"Pentol | Bentuk bertahap",(0,0,0),(radius,)*3,meat,portion,72,finish)
bits,raw_bits=flake_set(food,portion,"Urat | Ikut berputar",32)
for o,verts in [(ball,[radius*rough(v.co.normalized()) for v in ball.data.vertices]),(bits,raw_bits)]:
    o.shape_key_add(name="Bulat")
    loose=o.shape_key_add(name="Gumpalan")
    for pt,v in zip(loose.data,verts): pt.co=v
    for f,value in [(1,1),(58,1),(78,.88),(99,.58),(123,.31),(145,.09),(158,0)]:
        key(loose,"value",value,f)
fibres=make(food,"Serat yang terlipat",parent=portion)
for i in range(16):
    a=2.39996*i
    pts=[]
    for j in range(12):
        q=j/11*3.2
        p=V((.68*cos(a)+.23*cos(a+q),.68*sin(a)+.23*sin(a+q),.56+.21*sin(q)))
        pts.append(rough(p.normalized())*radius)
    cord(food,"Serat",pts,.0033,[red,meat,pink][i%3],fibres)
for f,v in [(1,1),(63,1),(94,.89),(122,.64),(155,.53)]: key(fibres,"scale",(v,)*3,f)

# Block avatar with a tied apron. The two lower arms have plain square ends.
body=make(rig,"Koki | Badan")
box(rig,"Baju",(0,0,.272),(.51,.27,.63),cream,.047,body)
box(rig,"Celemek",(0,-.134,.205),(.46,.036,.52),teal,.018,body)
box(rig,"Pinggang",(0,-.13,.127),(.516,.053,.049),hem,.012,body)
box(rig,"Saku",(0,-.155,.304),(.223,.012,.112),hem,.006,body)
box(rig,"Saku depan",(0,-.162,.308),(.212,.01,.102),teal,.004,body)
for side in (-1,1):
    strap=box(rig,"Tali",(side*.146,-.136,.506),(.046,.039,.168),teal,.009,body)
    strap.rotation_euler.y=-side*.19
    orb(rig,"Kancing",(side*.161,-.161,.433),(.014,.005,.014),gold,body)
    box(rig,"Celana",(side*.126,0,-.408),(.234,.232,.804),teal,.024,body)
    box(rig,"Sepatu",(side*.126,-.025,-.819),(.243,.334,.14),dark,.028,body)
box(rig,"Leher",(0,0,.613),(.225,.204,.15),skin,.025,body)
box(rig,"Setangan",(0,-.023,.583),(.352,.273,.058),rust,.027,body)
box(rig,"Simpul",(0,-.169,.572),(.065,.05,.06),rust,.014,body)
head=make(rig,"Kepala",parent=body,at=(0,0,.648))
box(rig,"Wajah",(0,0,.159),(.386,.349,.332),skin,.074,head)
for side in (-1,1):
    orb(rig,"Mata",(side*.079,-.174,.168),(.013,.006,.022),dark,head)
cord(rig,"Senyum",[(.054*t,-.175,.084+.024*t*t) for t in [i/8 for i in range(-8,9)]],.005,dark,head)
box(rig,"Ikat kepala",(0,0,.298),(.403,.365,.079),teal,.028,head)
box(rig,"Topi",(0,.012,.362),(.42,.382,.144),cream,.052,head)
box(rig,"Lis topi",(0,-.176,.307),(.425,.118,.028),teal,.013,head)

arms=[]
for side,name in [(-1,"Kanan"),(1,"Kiri")]:
    upper=make(rig,name+" | Bahu")
    lower=make(rig,name+" | Siku")
    box(rig,name+" | Lengan atas",(0,.5,0),(.161,1,.158),cream,.018,upper)
    box(rig,name+" | Manset",(0,.906,0),(.169,.15,.166),teal,.01,upper)
    box(rig,name+" | Tepi manset",(0,.86,0),(.17,.02,.167),gold,.003,upper)
    box(rig,name+" | Lengan bawah",(0,.5,0),(.141,1,.116),skin,.016,lower)
    arms.append((upper,lower))

def segment(ob,start,end,f):
    axis=(end-start).normalized()
    x=axis.cross(V((0,0,1))).normalized()
    rot=Matrix((x,axis,x.cross(axis))).transposed().to_quaternion()
    if ob.rotation_quaternion.dot(rot)<0: rot.negate()
    ob.rotation_mode=enum(bpy.types.Object,"rotation_mode","QUATERNION")
    key(ob,"location",start,f)
    key(ob,"rotation_quaternion",rot,f)
    key(ob,"scale",(1,(end-start).length,1),f)

pick=(bx,by,.171)
centre=(0,-.019,.354)
seat=(tx,ty+.063,.077)
route=[(1,pick),(32,pick),(44,(.283,.036,.329)),(64,centre),(169,centre),
       (188,(-.21,.061,.302)),(201,(tx,.096,.259)),(208,(tx,.107,.231)),
       (213,(tx,.109,.181)),(218,seat),(221,(tx,ty+.063,.081)),(226,seat),(252,seat)]
for f in range(1,253):
    # A slight lean brings the working shoulder closer to the bowl, then the tray.
    lean_x=track(f,[(1,(0,.552,0)),(28,(.171,.455,-.065)),(41,(.145,.452,-.025)),
                    (66,(0,.514,0)),(167,(0,.514,0)),(201,(-.17,.458,-.03)),
                    (215,(-.176,.446,-.05)),(252,(0,.552,0))])
    key(body,"location",lean_x,f)
    key(head,"rotation_euler",(.19+.1*abs(lean_x.x),0,lean_x.x*1.6),f)
    t=min(1,max(0,(f-68)/91))
    phase=8*pi*(t-sin(2*pi*t)*.35/(2*pi))
    wave=between(f,65,79)*(1-between(f,145,161))
    orbit=V((.051*cos(phase),.055*sin(phase),0))*wave
    p=track(f,route)+orbit*.32+V((0,0,.007*sin(phase*2)*wave))
    if 213<f<218: p.z=.181-(.181-.077)*((f-213)/5)**2
    key(portion,"location",p,f)
    squash=.05*(.5+.5*sin(phase*2))*wave+.094*exp(-((f-218)/1.4)**2)
    key(portion,"scale",(1+.54*squash,1+.54*squash,1-squash),f)
    key(portion,"rotation_euler",(.29*between(f,32,61)+.73*sin(phase)*wave,
        .8*(1-cos(phase))*wave+.55*between(f,207,221),phase*.51),f)

    e_right=track(f,[(1,(-.351,.338,.27)),(30,(-.019,.165,.406)),
                  (43,(-.056,.188,.481)),(65,(-.328,.187,.45)),
                  (158,(-.328,.187,.45)),(175,(-.348,.245,.462)),
                  (202,(-.484,.28,.326)),(252,(-.351,.338,.27))])
    e_left=track(f,[(1,(.351,.338,.27)),(31,(.476,.285,.205)),(45,(.405,.273,.235)),
                 (64,(.331,.194,.25)),(170,(.331,.194,.25)),
                 (191,(.138,.178,.196)),(207,(.022,.203,.148)),
                 (217,(.018,.225,.151)),(252,(.351,.338,.27))])
    # Slide the two flat ends in opposite circles. The left arm supports the
    # meat until it rolls off the tip just above the steel tray.
    size=.107+.009*between(f,67,151)-.042*squash
    right=p+V((.022+.035*wave,.012,size))+orbit
    left=p+V((-.039-.014*wave,.012,-size))-orbit*.69
    e_right+=orbit*.26
    e_left-=orbit*.18
    idle_r=track(f,[(1,(-.176,.134,.235)),(18,(.184,.049,.392)),(30,(.313,.053,.31)),
                    (158,(-.037,.036,.51)),(172,(-.164,.081,.48)),
                    (201,(-.368,.064,.361)),(252,(-.176,.134,.235))])
    idle_l=track(f,[(1,(.176,.134,.235)),(27,(.129,.224,.162)),(38,(.124,.224,.165)),
                    (48,(.092,.063,.201)),(62,(-.033,.026,.232)),(203,(-.274,.139,.128)),
                    (215,(-.207,.195,.149)),(228,(-.066,.121,.208)),(252,(.176,.134,.235))])
    r=idle_r.lerp(right,between(f,18,30)*(1-between(f,158,175)))
    l=idle_l.lerp(left,between(f,47,64)*(1-between(f,205,215)))
    for i,(elbow,tip) in enumerate([(e_right,r),(e_left,l)]):
        shoulder=lean_x+V(((-1 if i==0 else 1)*.291,-.022,.48))
        segment(arms[i][0],shoulder,elbow,f)
        segment(arms[i][1],elbow,tip,f)

def aim(o,pos,target):
    o.location=pos
    o.rotation_euler=(V(target)-V(pos)).to_track_quat("-Z","Y").to_euler()

s.world.use_nodes=True
bg=next(n for n in s.world.node_tree.nodes if n.type=="BACKGROUND")
bg.inputs[0].default_value=(.72,.81,1,1)
bg.inputs[1].default_value=.34
for name,at,watt,size,tint in [
    ("Jendela",(-1.3,-1.5,2.25),97,1.52,(1,.86,.71)),
    ("Isian",(1.36,-.68,1.45),50,1.24,(.77,.9,1)),
    ("Pantulan",(.46,.84,1.73),62,.87,(1,.9,.75))]:
    light=bpy.data.lights.new(name,enum(bpy.types.Light,"type","AREA"))
    light.energy,light.size,light.color=watt,size,tint
    aim(make(studio,name,light),at,(0,0,.22))

def camera(name):
    data=bpy.data.cameras.new(name)
    data.type=enum(bpy.types.Camera,"type","ORTHO")
    return make(studio,name,data)

cam=camera("Utama | Membentuk pentol")
s.camera=cam
for f,target,delta,w in [
    (1,(0,.084,.257),(.36,-2.9,1.49),1.516),
    (31,(.173,.04,.22),(.47,-2.83,1.66),1.16),
    (66,(0,.03,.285),(.24,-2.92,1.22),1.24),
    (92,(0,.03,.319),(.105,-2.88,.886),.90),
    (153,(0,.03,.319),(-.16,-2.88,.83),.856),
    (171,(-.041,.039,.29),(-.21,-2.86,1.096),1.10),
    (212,(-.26,.061,.154),(-.49,-2.62,1.98),.932),
    (223,(-.26,.061,.154),(-.49,-2.62,1.98),.932),
    (252,(0,.084,.257),(.36,-2.9,1.49),1.516)]:
    aim(cam,V(target)+V(delta),target)
    key(cam,"location",cam.location.copy(),f)
    key(cam,"rotation_euler",cam.rotation_euler.copy(),f)
    key(cam.data,"ortho_scale",w,f)
wide=camera("Alternatif | Seluruh meja")
aim(wide,(.4,-3,1.68),(0,.06,.341))
wide.data.ortho_scale=1.84
for f,label in [(1,"Siap"),(30,"Ambil satu takaran"),(64,"Pindah ke kiri"),
                (68,"Mulai memutar"),(159,"Bulat"),(175,"Ke nampan"),(218,"Mendarat"),(252,"Siap lagi")]:
    s.timeline_markers.new(label,frame=f)
for area in bpy.context.screen.areas:
    if area.type=="VIEW_3D":
        view=area.spaces.active
        view.region_3d.view_perspective=enum(bpy.types.RegionView3D,"view_perspective","CAMERA")
        view.overlay.show_overlays=False
        view.shading.type=enum(bpy.types.View3DShading,"type","MATERIAL")
s.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/"Membentuk_Pentol_R1.blend"))
if "--" in sys.argv:
    s.render.resolution_percentage=50
    s.cycles.samples=4
    s.render.use_persistent_data=True
    for f in map(int,sys.argv[sys.argv.index("--")+1:]):
        s.frame_set(f)
        s.render.filepath=str(folder/f"Pentol_{f:03}.png")
        bpy.ops.render.render(write_still=True)
