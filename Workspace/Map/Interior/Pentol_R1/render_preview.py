"""Render a local 20 fps H.264 preview; keep the editable 30 fps project intact."""
import bpy
from pathlib import Path
from tempfile import mkdtemp
import shutil
import os

folder=Path(__file__).resolve().parent
assert bpy.app.background and Path(bpy.data.filepath).resolve()==folder/"Membentuk_Pentol_R1.blend"
scene=bpy.context.scene
scene.render.resolution_percentage=45
scene.render.use_persistent_data=True
scene.cycles.samples=2
scene.cycles.max_bounces=2
out=folder/"Membentuk_Pentol_R1.mp4"
cache=Path(os.environ["LOCALAPPDATA"])/"Temp"/"opencode"
cache.mkdir(parents=True,exist_ok=True)

def choose(owner,prop,value):
    items=owner.bl_rna.properties[prop].enum_items
    setattr(owner,prop,next(e.identifier for e in items if e.identifier==value))

def render(d):
    files=[]
    for i in range(168):
        t=1+1.5*i
        scene.frame_set(int(t),subframe=t-int(t))
        path=Path(d)/f"{i:03}.png"
        scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True)
        files.append(path)
    cut=bpy.data.scenes.new("Pratinjau Pentol")
    cut.frame_start,cut.frame_end=1,len(files)
    r=cut.render
    r.resolution_x,r.resolution_y,r.resolution_percentage=576,360,100
    r.fps=20
    cut.view_settings.view_transform="Standard"
    strip=cut.sequence_editor_create().strips.new_image("Pentol",str(files[0]),1,1)
    for file in files[1:]:
        strip.elements.append(file.name)
    strip.frame_final_duration=len(files)
    choose(r.image_settings,"media_type","VIDEO")
    choose(r.image_settings,"file_format","FFMPEG")
    choose(r.ffmpeg,"format","MPEG4")
    choose(r.ffmpeg,"codec","H264")
    choose(r.ffmpeg,"constant_rate_factor","HIGH")
    r.filepath=str(Path(d)/"pentol")
    bpy.ops.render.render(animation=True,scene=cut.name)
    shutil.copyfile(next(Path(d).glob("*.mp4")),out)
    print("Pratinjau:",out)

directory=mkdtemp(dir=cache,prefix="pentol_r1_")
print("Bingkai:",directory,flush=True)
render(directory)
shutil.rmtree(directory)
