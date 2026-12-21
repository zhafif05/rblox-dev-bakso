"""Run on a background Blender copy of the approved R3. Never save the input scene."""
import bpy, sys, json, struct, hashlib
from mathutils import Vector
from pathlib import Path
from collections import defaultdict, Counter

src=Path(bpy.data.filepath)
assert src.name=='BAKSO_GANCOOKAN_1_5x_R3_Etalase.blend'
out=Path(sys.argv[sys.argv.index('--')+1])/src.with_suffix('.glb').name
assert out.parent.is_dir() and not out.exists()
scene=bpy.data.scenes['Gancookan | Architecture']
bpy.context.window.scene=scene
bpy.context.view_layer.update()
objs=sorted((o for o in scene.objects if o.get('Revision')=='Etalase R3'),key=lambda o:o.name)
assert len(objs)==36
bpy.ops.object.select_all(action='DESELECT')
counts=Counter()
manifest=[]
palette={}
spans={'Urat':104,'GorenganMekar':461,'Soun':791,'Tahu':328}
def srgb(x):
    return round(255*(12.92*x if x<=.0031308 else 1.055*x**(1/2.4)-.055))
def units(o):
    k=o.get('StockKey','')
    if k=='Mangkuk':
        # Ring count depends on the ceramic foot, painted flowers and exposed inner rim.
        spec=[]
        for stack,height in enumerate([5,5,6,5,4,6]):
            for level in range(height):
                length=18*(7+2*(level==0)+3*(level==height-1))+(240 if stack%2==0 else 0)
                spec.append((level,stack,length))
        return [(size,sorted(spec).index(t)+1) for t in spec for size in [t[2]]]
    if k in spans:
        n=spans[k]
        return [(n,counts[k]+j+1) for j in range(len(o.data.vertices)//n)]
    return [(len(o.data.vertices),1 if k else 0)]

for o in objs:
    k=o.get('StockKey','')
    me=o.data
    pts=[o.matrix_world@v.co for v in me.vertices]
    spec=units(o)
    assert sum(s for s,i in spec)==len(pts),o.name
    counts[k]+=len(spec)
    mapping=[i for s,i in spec for _ in range(s)]
    by=defaultdict(list)
    for f in me.polygons:
        i=mapping[f.vertices[0]]
        assert all(mapping[v]==i for v in f.vertices),(o.name,i,f.vertices[:])
        by[(i,f.material_index)].append(f)
    for (i,mi),fs in sorted(by.items()):
        mat=me.materials[mi]
        label=mat.name.split(' | ')[-1]
        if label not in palette:
            bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            rgb=[srgb(x) for x in mat.diffuse_color[:3]]
            palette[label]=[*rgb,'Metal' if bs.inputs['Metallic'].default_value>.48 else 'SmoothPlastic']
        ids=sorted(set(v for f in fs for v in f.vertices))
        idx={v:j for j,v in enumerate(ids)}
        vs=[pts[v] for v in ids]
        lo,hi=[Vector([fn(p[j] for p in vs) for j in range(3)]) for fn in (min,max)]
        center=(lo+hi)/2
        name='R3_%04d_%s'%(len(manifest)+1,k or o.name)
        m=bpy.data.meshes.new(name)
        m.from_pydata([p-center for p in vs],[],[[idx[v] for v in f.vertices] for f in fs])
        m.materials.append(mat)
        for f,old in zip(m.polygons,fs): f.use_smooth=old.use_smooth
        m.update()
        assert 0<len(m.loop_triangles)<=20000 and not m.validate(),name
        part=bpy.data.objects.new(name,m)
        scene.collection.objects.link(part)
        part.location=center
        part.select_set(True)
        manifest.append([o.name,k,i,label,*[round(x,7) for x in center],*[round(x,7) for x in hi-lo],len(m.loop_triangles)])
assert counts['Mangkuk']==31 and counts['Urat']==64 and counts['GorenganMekar']==24 and counts['Tahu']==16 and counts['Soun']==9
bpy.context.view_layer.update()
op=bpy.ops.export_scene.gltf
op(filepath=str(out),use_selection=True,export_apply=True,export_cameras=False,export_lights=False,export_yup=True,export_extras=False,use_active_scene=True)
raw=out.read_bytes()
gl=json.loads(raw[20:20+struct.unpack_from('<I',raw,12)[0]])
assert len(gl['nodes'])==len(manifest)==len(gl['meshes']) and not gl.get('images')
for node in gl['nodes']:
    rec=manifest[int(node['name'][3:7])-1]
    prim,=gl['meshes'][node['mesh']]['primitives']
    assert gl['accessors'][prim['indices']]['count']==3*rec[-1]
    assert gl['materials'][prim['material']]['name'].endswith(rec[3])
info={'palette':palette,'parts':manifest,'sha256':hashlib.sha256(raw).hexdigest()}
(src.parent/'r3_manifest.json').write_text(json.dumps(info,separators=(',',':')),encoding='utf8')
print('EXPORT',out,len(raw),counts,len(manifest),len(palette),max(r[-1] for r in manifest),sum(r[-1] for r in manifest),info['sha256'])
