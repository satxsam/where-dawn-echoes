"""Add paired wing controls on the 424-frame detailed source. Run once."""
import bpy
from math import radians
from mathutils import Vector, Matrix

scene=bpy.context.scene
rig=next(o for o in scene.objects if o.type=='ARMATURE')
assert 'Wing.R' not in rig.data.bones and scene.frame_end==424
scene.frame_set(1)
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for side,sign in [('R',-1),('L',1)]:
    for name,parent,x in [('Wing','Cloak',-.34),('Fan','Wing.'+side,-.51)]:
        bone=rig.data.edit_bones.new(name+'.'+side)
        bone.head=(x,.32*sign,2.56)
        bone.tail=bone.head+Vector((0,.19,0))
        bone.parent=rig.data.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')

# Split the existing feather layers. Preserve rest-space matrices so all other
# actions keep the folded mantle and the same projected silhouette.
for obj in scene.objects:
    if obj.parent_bone!='Cloak' or not obj.name.startswith(('Mantle','Gilt pinion')):
        continue
    center=sum((v.co for v in obj.data.vertices),Vector())/len(obj.data.vertices)
    side='R' if center.y<0 else 'L'
    far=max(abs(v.co.y) for v in obj.data.vertices)
    mid='Fan' if far>.56 else 'Wing'
    obj.parent_bone=mid+'.'+side
    obj.matrix_parent_inverse=Matrix.Translation(-rig.data.bones[obj.parent_bone].tail_local)

def rot(axis,angle):
    return Matrix.Rotation(radians(angle),3,axis)
# First frame is the airborne jump input. Open quickly, sweep down with the
# wrists trailing the shoulders, then bring the barred primaries back in.
# frame, spread, elevation, wrist lag, length
keys=[(220,0,0,0,1),(221,.44,24,6,1.18),(222,.84,37,12,1.43),
      (223,1,34,14,1.51),(224,1,18,18,1.55),(225,1,-6,21,1.55),
      (226,.97,-32,16,1.44),(227,.86,-51,10,1.24),(228,.65,-59,1,1.13),
      (229,.48,-54,-5,1.05),(230,.31,-42,-6,1),(231,.18,-37,-4,1),
      (232,.08,-33,-2,1),(233,0,0,0,1),(234,0,0,0,1)]
for frame,spread,elevation,lag,extension in keys:
    scene.frame_set(frame)
    parent=rig.pose.bones['Cloak'].matrix.to_3x3().normalized()
    for side,angle in [('R',19),('L',-122)]:
        upper=rig.pose.bones['Wing.'+side]
        wrist=rig.pose.bones['Fan.'+side]
        # Asymmetric yaw keeps both wings legible from the three-quarter camera.
        target=rot('Z',angle*spread)@rot('Y',40+elevation)
        strength=min(1,spread*1.6)
        upper.rotation_mode='QUATERNION'
        upper.rotation_quaternion=rot('Y',0).to_quaternion().slerp((parent.inverted()@target).to_quaternion(),strength)
        upper.scale=(extension,1+spread*.52,extension)
        wrist.rotation_mode='XYZ'
        wrist.rotation_euler.y=radians(lag)
        wrist.rotation_euler.z=radians((1 if side=='R' else -1)*spread*10)
        upper.keyframe_insert('rotation_quaternion',frame=frame,group=upper.name)
        upper.keyframe_insert('scale',frame=frame,group=upper.name)
        wrist.keyframe_insert('rotation_euler',frame=frame,group=wrist.name)
scene.frame_set(223)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath)
