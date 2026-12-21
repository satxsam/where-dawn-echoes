"""Assemble the rendered character studies in Blender's video sequencer."""
from pathlib import Path
import bpy as b, math
import numpy as np
folder=Path(__file__).resolve().parent/'renders'
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.view_settings.view_transform='Standard'
r=s.render
W,H=960,600
r.resolution_x=W;r.resolution_y=H;r.resolution_percentage=100;r.fps=24
r.image_settings.media_type='VIDEO'
r.ffmpeg.format='MPEG4';r.ffmpeg.codec='H264';r.ffmpeg.constant_rate_factor='HIGH'
r.filepath=str(folder/'OwlGuardian.mp4')
seq=s.sequence_editor_create().strips
def caption(txt,x,y,size,col,channel,start,length):
    q=seq.new_effect(txt,'TEXT',channel,start,length=length)
    q.text=txt;q.location=(x,y);q.font_size=size;q.color=col;q.blend_type='ALPHA_OVER'
def stage():
    y,x=np.mgrid[0:H,0:W]
    a=np.exp(-((x-500)/364)**2-((y-315)/307)**2)
    shadow=np.exp(-((x-477)/127)**2-((y-128)/13)**2)
    pixels=np.stack([.026+.153*a,.063+.264*a,.103+.29*a],axis=2)
    pixels*=1-.78*shadow[...,None]
    pixels[69:70,46:914,:]=[.31,.46,.5]
    bg=b.data.images.new('Backdrop',W,H,alpha=True)
    bg.pixels.foreach_set(np.dstack([pixels,np.ones_like(a)]).astype('float32').ravel())
    bg.filepath_raw=str(folder/'stage.png')
    bg.file_format='PNG';bg.save()
    return bg.filepath_raw
clips=[('Breathe',1,48,1),('Sprint',50,65,4),('Vault',67,102,1),('Lunge',104,135,1),('Turnaround',137,208,1)]
f=1
for j,(name,lo,hi,n) in enumerate(clips):
    paths=[folder/f'f_{i:04}.png' for i in list(range(lo,hi+1))*n]
    q=seq.new_image(name,str(paths[0]),2,f)
    for path in paths[1:]:q.elements.append(path.name)
    q.frame_final_duration=len(paths);q.blend_type='ALPHA_OVER'
    q.transform.offset_x=43;q.transform.offset_y=26
    caption('0%d   /   %s'%(j+1,name.upper()),.83,.057,18,(1,.84,.55,1),4,f,len(paths))
    f+=len(paths)
s.frame_end=f-1
q=seq.new_image('Ground',stage(),1,1);q.frame_final_duration=f-1
caption('WHERE DAWN ECHOES   /   OWL GUARDIAN',.236,.057,17,(.88,.95,1,1),3,1,f-1)
b.ops.render.render(animation=True)
