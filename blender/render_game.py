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
# Toon pass thresholds the actual surface normals into shadow, body and highlight.
def cel():
    s.view_settings.view_transform='Standard'
    s.view_settings.look='None'
    s.cycles.use_denoising=False
    for m in bpy.data.materials:
        if not m.node_tree:continue
        tree=m.node_tree
        color=m.diffuse_color[:3]
        tree.nodes.clear()
        def node(n):return tree.nodes.new('ShaderNode'+n)
        normal=node('NewGeometry')
        dot=node('VectorMath');dot.operation='DOT_PRODUCT'
        dot.inputs[1].default_value=(.54,-.48,.69)
        ramp=node('ValToRGB')
        ramp.color_ramp.interpolation='CONSTANT'
        a,z=ramp.color_ramp.elements
        a.color=tuple(v*t for v,t in zip(color,(.34,.36,.52)))+(1,)
        z.position=.74
        z.color=tuple(min(1,v*1.23+.016) for v in color)+(1,)
        mid=ramp.color_ramp.elements.new(.13)
        mid.color=tuple(v*.86 for v in color)+(1,)
        em=node('Emission')
        tree.links.new(normal.outputs['Normal'],dot.inputs[0])
        tree.links.new(dot.outputs['Value'],ramp.inputs[0])
        tree.links.new(ramp.outputs['Color'],em.inputs['Color'])
        tree.links.new(em.outputs[0],node('OutputMaterial').inputs['Surface'])
for style in ('model','cel'):
    if style=='cel':cel()
    for f in frames:
        s.frame_set(f)
        # Remove only the ballistic arc of the original vault, keeping the crouch.
        u=max(0,min(1,(f-73)/23))
        rig.location.z=-4*1.38*u*(1-u)
        s.render.filepath=str(out/f'{style}-{f}.png')
        bpy.ops.render.render(write_still=True)
(out/'frames.json').write_text(json.dumps(manifest))
