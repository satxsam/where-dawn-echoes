"""Render selected frames of the saved rig, leaving the editable source untouched."""
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
import json,bpy
s=bpy.context.scene
camera=s.camera
out=Path(__file__).resolve().parent/'renders'/'game'
out.mkdir(parents=True,exist_ok=True)
rig=next(o for o in s.objects if o.type=='ARMATURE')
clips={
 'idle':[1,5,9,13,17,19,21,22,24,27,31,35,39,43,47],
 'run':list(range(50,66)),
 'jump':[73,74,76,78,80,82,84,85],
 'land':[96,97,98,99,100,101,102],
 'heavy':[110,114,116,117,118,119,120,121,122,123,125,127,129,131,133,135],
 'fall':list(range(211,219)), 'double':list(range(221,234)),
 'dash':list(range(235,245)), 'light':list(range(247,258)),
 'hurt':list(range(259,270)), 'death':list(range(271,295,2))+[294]
}
for i,name in enumerate(('peer','listen','preen','weary')):
    clips[name]=list(range(300+i*32,329+i*32,2))
frames=sorted(set(sum(clips.values(),[])))
s.render.resolution_x=384;s.render.resolution_y=256;s.render.resolution_percentage=100
s.render.film_transparent=True;s.render.use_persistent_data=True
s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
s.render.engine='CYCLES';s.cycles.samples=4;s.cycles.use_denoising=True
camera.data.type='ORTHO';camera.data.ortho_scale=9.6
camera.location=(6,-18,3.8)
camera.rotation_euler=(Vector((.68,0,2.31))-camera.location).to_track_quat('-Z','Y').to_euler()
bpy.context.view_layer.update()
origin=world_to_camera_view(s,camera,Vector((0,0,0)))
manifest={'anchor':[round(origin.x*384),round((1-origin.y)*256)],'frames':frames,'clips':clips}
manifest['blade_tips']={}
sword=next(o for o in s.objects if o.name=='Sunblade')
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shading import cel
for style in ('model','cel'):
    if style=='cel':cel()
    for f in frames:
        s.frame_set(f)
        # Remove only the ballistic arc of the original vault, keeping the crouch.
        u=max(0,min(1,(f-73)/23))
        rig.location.z=-4*1.38*u*(1-u)
        if style=='model' and (f in clips['heavy'] or f in clips['light']):
            bpy.context.view_layer.update()
            tip=sword.matrix_world@Vector((2.34,-.55,1.33))
            uv=world_to_camera_view(s,camera,tip)
            manifest['blade_tips'][str(f)]=[round(uv.x*384)-manifest['anchor'][0],round((1-uv.y)*256)-manifest['anchor'][1]]
        s.render.filepath=str(out/f'{style}-{f}.png')
        bpy.ops.render.render(write_still=True)
(out/'frames.json').write_text(json.dumps(manifest))
