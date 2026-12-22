"""Once, on a copy of the 294-frame Guardian rig. Run before floor.py."""
import bpy
from math import pi, sin, cos, radians, exp
from mathutils import Vector

scene=bpy.context.scene
assert scene.frame_end==294
rig=next(o for o in scene.objects if o.type=='ARMATURE')
bones=rig.pose.bones

# Longitudinal projection on the rest topology. The cloth has two gold
# chevrons at its tip and gold selvedges. Feather shafts branch into barbs.
def paint(name, cloth):
    image=bpy.data.images.new(name,width=256,height=96,alpha=False)
    pixels=[]
    for y in range(96):
        v=abs((y+.5)/48-1)
        for x in range(256):
            u=(x+.5)/256
            if cloth:
                h=u-.064*(1-v)
                gilded=v>.78 or .53<h<.577 or .627<h<.718
                rgb=(1,.63,.18) if gilded else (.89-.28*v,.078,.153)
            else:
                h=u-.14*v
                band=.44<h<.566 or .65<h<.719
                level=.68+.32*v+.22*(h>.79)
                if band:level*=.57
                if v<.076:level=1.18
                rgb=(level*.96,level*.97,level)
            pixels.extend((*rgb,1))
    image.pixels.foreach_set(pixels)
    image.update()
    image.pack()
    return image

for label,cloth in [('Ferryman braid',True),('Barred down',False)]:
    pattern=paint(label,cloth)
    variants={}
    for obj in scene.objects:
        if obj.type!='MESH' or not obj.name.startswith(('Ribbon',) if cloth else ('Swept ear','Crown','Mantle','Cheek')):
            continue
        mesh=obj.data
        uv=mesh.uv_layers.new(name='Pinion')
        for loop in mesh.loops:
            i,j=divmod(loop.vertex_index,12 if cloth else 16)
            uv.data[loop.index].uv=(i/48 if cloth else i/5,.5+.5*(sin(j*pi/6) if cloth else cos(j*pi/8)))
        original=mesh.materials[0]
        if original not in variants:
            mat=original.copy()
            mat.name=original.name+' • '+label
            tree=mat.node_tree
            tex=tree.nodes.new('ShaderNodeTexImage')
            tex.name='Woven detail'
            tex.image=pattern
            tex.extension='EXTEND'
            tex.location=(-810,310)
            mix=tree.nodes.new('ShaderNodeMixRGB')
            mix.name='Weave'
            mix.location=(-475,310)
            mix.blend_type='MULTIPLY'
            mix.inputs[0].default_value=1.
            mix.inputs[1].default_value=(1.,.94,.95,1.) if cloth else mat.diffuse_color
            tree.links.new(tex.outputs[0],mix.inputs[2])
            tree.links.new(mix.outputs[0],tree.nodes.get('Principled BSDF').inputs['Base Color'])
            if cloth:mat.diffuse_color=mix.inputs[1].default_value
            variants[original]=mat
        mesh.materials[0]=variants[original]

# Preserve the original planted feet. Author short gestures on top of the
# breathing cycle, including the six linked scarf joints.
def gesture(frame,src,nod,yaw,tilt,blink,lean,gust):
    scene.frame_set(src)
    def angle(name,x=0,y=0,z=0):
        r=bones[name].rotation_euler
        r.x+=radians(x)
        r.y+=radians(y)
        r.z+=radians(z)
    angle('Chest',y=lean)
    angle('Hand.R',y=-lean)
    angle('Head',tilt,nod,yaw)
    angle('Cloak',y=gust-lean)
    for j in range(6):
        angle('Scarf'+str(j),y=gust-lean if j==0 else gust*.45*sin(j*1.09-frame*.21))
    bones['Blink'].scale.z=blink
    for bone in bones:bone.keyframe_insert('rotation_euler',frame=frame,group=bone.name)
    bones['Hips'].keyframe_insert('location',frame=frame,group='Hips')
    bones['Blink'].keyframe_insert('scale',frame=frame,group='Blink')

for index,name in enumerate(['Peer over edge','Listen for echo','Preen','Last heart']):
    first=300+32*index
    scene.timeline_markers.new(f'{12+index:02}   {name}',frame=first)
    for i in range(15):
        t=i/14
        f=first+2*i
        u=sin(t*pi)**2
        if index==0:args=(29*u,-8*u,10*u,1,10*u,7*u)
        if index==1:args=(-19*u,-58*u,-11*u,1,0,8*u)
        if index==2:args=((39+7*cos(t*8*pi))*u,-48*u,11*u,max(.06,1-1.6*u),3*u,3*u)
        if index==3:args=(10+8*cos(t*2*pi),-10,4,.78-.19*cos(t*2*pi),9+4*cos(t*2*pi),-7)
        gesture(f,1+round(47*t),*args)
scene.frame_end=424
scene.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath)
