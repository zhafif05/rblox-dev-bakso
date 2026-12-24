"""Export only the approved meat packet from a disposable background session."""
import bpy
import json
import struct
import sys
from pathlib import Path
from mathutils import Vector

src = Path(bpy.data.filepath)
assert bpy.app.background and src.name == "Daging_Sapi_Vakum_R2.blend"
dest = Path(sys.argv[sys.argv.index("--")+1])/src.with_suffix(".glb").name
assert dest.parent.is_dir() and not dest.exists()
scene = bpy.context.scene
assets = bpy.data.collections["ASET | Daging sapi vakum"]
for o in scene.objects:
    o.select_set(False)
    o.hide_render = True
pieces = []


def enum(op, name, choice):
    return next(it.identifier for it in op.get_rna_type().properties[name].enum_items
                if it.identifier == choice)


def part(name, source, accept):
    verts, faces, materials, labels, smooth = [], [], [], [], []
    for obj in source:
        lookup = {}
        for face in obj.data.polygons:
            m = obj.data.materials[face.material_index]
            if not accept(m.name):
                continue
            if m not in materials:
                materials.append(m)
            indices = []
            for idx in face.vertices:
                if idx not in lookup:
                    lookup[idx] = len(verts)
                    verts.append(obj.matrix_world @ obj.data.vertices[idx].co)
                indices.append(lookup[idx])
            faces.append(indices)
            labels.append(materials.index(m))
            smooth.append(face.use_smooth)
    bounds = [Vector([f(v[i] for v in verts) for i in range(3)]) for f in (min,max)]
    center = sum(bounds,Vector())/2
    data = bpy.data.meshes.new(name)
    data.from_pydata([v-center for v in verts],[],faces)
    for m in materials:
        data.materials.append(m)
    for face, label, sm in zip(data.polygons,labels,smooth):
        face.material_index=label
        face.use_smooth=sm
    data.update()
    obj=bpy.data.objects.new(name,data)
    scene.collection.objects.link(obj)
    obj.location=center
    pieces.append(obj)
    return obj


def finish(obj, tint, roughness, alpha=1):
    mat=bpy.data.materials.new(obj.name+" R2")
    mat.use_nodes=True
    tree=mat.node_tree
    shader=next(n for n in tree.nodes if n.type=="BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value=(*tint[:3],1)
    shader.inputs["Alpha"].default_value=alpha
    shader.inputs["Roughness"].default_value=roughness
    if alpha<1:
        mat.surface_render_method=next(i.identifier for i in bpy.types.Material.bl_rna.properties[
            "surface_render_method"].enum_items if i.identifier=="BLENDED")
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return tree,shader


meat=part("Sapi", [o for o in assets.objects if o.name.startswith("Irisan ")],lambda _: True)
meat.select_set(True)
bpy.context.view_layer.objects.active=meat
ops=bpy.ops.object
ops.mode_set(mode=enum(ops.mode_set,"mode","EDIT"))
bpy.ops.mesh.select_all(action=enum(bpy.ops.mesh.select_all,"action","SELECT"))
bpy.ops.uv.smart_project(angle_limit=1.1,island_margin=.006)
ops.mode_set(mode=enum(ops.mode_set,"mode","OBJECT"))
image=bpy.data.images.new("Serat_Sapi_R2",1024,1024,alpha=False)
for m in meat.data.materials:
    nodes=m.node_tree.nodes
    target=nodes.new("ShaderNodeTexImage")
    target.image=image
    nodes.active=target
scene.cycles.samples=1
bake=ops.bake
bake(type=enum(bake,"type","DIFFUSE"),pass_filter={enum(bake,"pass_filter","COLOR")},margin=4)
image.pack()
tree,shader=finish(meat,(1,1,1),.46)
tex=tree.nodes.new("ShaderNodeTexImage")
tex.image=image
tree.links.new(tex.outputs[0],shader.inputs["Base Color"])

# Keep hand-drawn veins and seal folds distinct at small screen sizes.
other=[o for o in assets.objects if o.type=="MESH" and not o.name.startswith("Irisan ")]
for name,material,alpha,rough in [
    ("Urat","Serat halus",1,.47),("Serabut","Selaput merah muda",1,.48),
    ("Vakum","Film bening",.045,.17),("Segel","Lipatan plastik",.32,.28),
    ("Kilau","Kilau kemasan",.59,.21)]:
    obj=part(name,other,lambda n:n==material)
    finish(obj,bpy.data.materials[material].diffuse_color,rough,alpha)
    obj.select_set(True)
bpy.context.view_layer.update()
for obj in pieces:
    print(obj.name,len(obj.data.loop_triangles),list(obj.location),list(obj.dimensions))
    assert 0<len(obj.data.loop_triangles)<=20000
export=bpy.ops.export_scene.gltf
export(filepath=str(dest),use_selection=True,use_active_scene=True,export_apply=True,
       export_animations=False,export_lights=False,export_cameras=False,export_yup=True)
raw=dest.read_bytes()
gl=json.loads(raw[20:20+struct.unpack_from("<I",raw,12)[0]])
assert len(gl["meshes"])==len(gl["nodes"])==len(pieces) and len(gl["images"])==1
for m in gl["meshes"]:
    p,=m["primitives"]
    print(m["name"],gl["accessors"][p["indices"]]["count"]//3,
          gl["materials"][p["material"]]["pbrMetallicRoughness"])
print(dest,len(raw))
