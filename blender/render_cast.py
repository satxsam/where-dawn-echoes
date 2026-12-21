"""Project just one saved armature and its collection per atlas entry."""
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
import bpy, sys, json
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base))
from shading import cel
s=bpy.context.scene
cam=s.camera
out=base/'renders'/'cast'
out.mkdir(parents=True,exist_ok=True)
s.render.film_transparent=True
s.render.use_persistent_data=True
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGBA'
s.render.resolution_percentage=100
s.cycles.samples=4
actors={o['actor']:o for o in s.objects if o.type=='ARMATURE' and 'actor' in o}
plan={}
for style in ('model','cel'):
    if style=='cel':cel()
    for key,actor in actors.items():
        for other in actors.values():other.users_collection[0].hide_render=other!=actor
        actor.location=(0,0,0)
        flight=key in ('spirit','bat')
        clips=dict(travel=list(range(1,17,2)),warn=[17,20,23,26,28,30,31,32],
                   attack=[33,35,37,39],recover=[41,43,45,47],defeat=[65,68,71,74,77,80])
        if flight:
            width,height,span,at,eye,units=200,196,7.6,(0,0,1.25),(14,-8,3.6),2.85
            if key=='spirit':del clips['defeat']
        elif key=='beetle':
            width,height,span,at,eye,units=180,140,5.6,(0,0,1.14),(7,-16,4.7),2.1
        else:
            width,height,span,at,eye,units=384,320,11,(.38,0,2.65),(9,-15,4.3),4.9 if key in ('dusk','dawn') else 4.48
            clips.update(draw=[49,51,53,55,56],lunge=[57,59,61,62,63,64])
        s.render.resolution_x=width;s.render.resolution_y=height
        cam.data.ortho_scale=span;cam.location=eye
        cam.rotation_euler=(Vector(at)-cam.location).to_track_quat('-Z','Y').to_euler()
        bpy.context.view_layer.update()
        origin=world_to_camera_view(s,cam,Vector(at if flight else (0,0,0)))
        plan[key]=dict(clips=clips,anchor=[round(width*origin.x),round(height*(1-origin.y))],
                       pixels=round(width*units/span))
        for f in sorted(set(sum(clips.values(),[]))):
            s.frame_set(f)
            s.render.filepath=str(out/f'{style}-{key}-{f}.png')
            bpy.ops.render.render(write_still=True)
(out/'frames.json').write_text(json.dumps(plan))
