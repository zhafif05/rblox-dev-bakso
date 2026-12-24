"""Approved Pentol R1 props; run in a disposable Blender session with -- <upload folder>."""
import bpy, json, struct, sys
from pathlib import Path
from mathutils import Vector

src=Path(bpy.data.filepath)
assert bpy.app.background and src.name=="Membentuk_Pentol_R1.blend"
dest=Path(sys.argv[sys.argv.index("--")+1])/"Pentol_R1.glb"
assert dest.parent.is_dir() and not dest.exists()
s=bpy.context.scene
s.frame_set(159)
for obj in s.objects:
    obj.select_set(False)
    obj.hide_render=True

def enum(op,key,choice):
    return next(i.identifier for i in op.get_rna_type().properties[key].enum_items if i.identifier==choice)

def piece(name,coords,source,x):
    data=bpy.data.meshes.new(name)
    lo,hi=[Vector([fn(p[k] for p in coords) for k in range(3)]) for fn in (min,max)]
    data.from_pydata([p-(lo+hi)/2 for p in coords],[],[tuple(p.vertices) for p in source.polygons])
    for f in data.polygons: f.use_smooth=True
    data.update()
    o=bpy.data.objects.new(name,data)
    s.collection.objects.link(o)
    o.location=(x,0,(hi.z-lo.z)/2)
    return o

raw=bpy.data.objects["Pentol | Bentuk bertahap"].data
ball=piece("Bulat",[v.co for v in raw.vertices],raw,.18)
ball.data.materials.append(raw.materials[0])
ball.select_set(True)
bpy.context.view_layer.objects.active=ball
ops=bpy.ops.object
ops.mode_set(mode=enum(ops.mode_set,"mode","EDIT"))
bpy.ops.mesh.select_all(action=enum(bpy.ops.mesh.select_all,"action","SELECT"))
bpy.ops.uv.smart_project(angle_limit=1.1,island_margin=.013)
ops.mode_set(mode=enum(ops.mode_set,"mode","OBJECT"))
image=bpy.data.images.new("DagingPentolR1",512,512,alpha=False)
nodes=raw.materials[0].node_tree.nodes
target=nodes.new("ShaderNodeTexImage")
target.image=image
nodes.active=target
s.cycles.samples=1
ops.bake(type=enum(ops.bake,"type","DIFFUSE"),pass_filter={enum(ops.bake,"pass_filter","COLOR")},margin=3)
image.pack()
mat=bpy.data.materials.new("Sapi R1")
mat.use_nodes=True
nt=mat.node_tree
texture=nt.nodes.new("ShaderNodeTexImage")
texture.image=image
shader=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
nt.links.new(texture.outputs[0],shader.inputs["Base Color"])
shader.inputs["Roughness"].default_value=.4
ball.data.materials[0]=mat
parts=[ball]
loose=raw.shape_keys.key_blocks["Gumpalan"].data
for name,f,x in [("Gumpal",1,.56),("Padat",.49,.37)]:
    o=piece(name,[v.co.lerp(loose[v.index].co,f) for v in raw.vertices],raw,x)
    uv=o.data.uv_layers.new()
    for a,b in zip(uv.data,ball.data.uv_layers.active.data): a.uv=b.uv
    o.data.materials.append(mat)
    parts.append(o)
pan=bpy.data.objects["Nampan pentol mentah"].data
tray=piece("Nampan",[v.co for v in pan.vertices],pan,-.23)
tray.data.materials.append(pan.materials[0])
parts.append(tray)
bpy.context.view_layer.update()
for obj in parts:
    obj.select_set(True)
    print(obj.name,len(obj.data.loop_triangles),list(obj.location),list(obj.dimensions))
    assert 0<len(obj.data.loop_triangles)<=20000
bpy.ops.export_scene.gltf(filepath=str(dest),use_selection=True,export_apply=True,export_yup=True,
                          export_animations=False,export_cameras=False,export_lights=False)
buf=dest.read_bytes()
g=json.loads(buf[20:20+struct.unpack_from("<I",buf,12)[0]])
assert len(g["meshes"])==len(g["nodes"])==4 and len(g["images"])==1
print(dest,len(buf),[m["pbrMetallicRoughness"] for m in g["materials"]])
